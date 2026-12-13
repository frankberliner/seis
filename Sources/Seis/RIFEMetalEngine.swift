import Foundation
import Metal
import MetalPerformanceShaders
import MetalPerformanceShadersGraph

/// Native Apple Silicon Metal (`MPSGraph`) implementation of **RIFE 4.25 (IFNet)**
/// real-time AI video frame interpolation.
///
/// - Zero Python / ONNX / child-process overhead: compiles once to an `MPSGraphExecutable`
///   and encodes directly into the active `MTLCommandBuffer`.
/// - Uses mixed precision (FP16 convolutions + FP32 optical-flow accumulation & grid warping)
///   for high accuracy without FP16 flow quantization artifacts.
/// - Supports arbitrary timestep `phase` (`2×`, `3×`, `4×`) and optional half-res UHD flow
///   pyramid (`scale = 0.5`) for fast 1080p/4K inference.
final class RIFEMetalEngine {
    private let device: MTLDevice
    private let packPipe: MTLComputePipelineState
    private let unpackPipe: MTLComputePipelineState

    private var weightsPath = ""
    private var weightsSignature = ""
    private var weights: [String: (shape: [Int], data: Data)] = [:]

    private static let slotCount = 6 // Safe for 4x (3 phases x 2 in-flight command buffers)
    private static let cacheVersion = "rife425-v2-l1-fp16w"

    private struct IOSlot {
        let img0: MTLBuffer
        let img1: MTLBuffer
        let tBuf: MTLBuffer
        let out: MTLBuffer
        let td0: MPSGraphTensorData
        let td1: MPSGraphTensorData
        let tdT: MPSGraphTensorData
        let tdOut: MPSGraphTensorData
    }

    private struct CompiledPlan {
        let key: String
        let w: Int, h: Int
        let padW: Int, padH: Int
        let executable: MPSGraphExecutable
        let slots: [IOSlot]
    }

    private var plan: CompiledPlan?
    private var slotIndex = 0

    init?(device: MTLDevice) {
        self.device = device
        guard let lib = try? device.makeLibrary(source: Self.metalSource, options: nil),
              let fPack = lib.makeFunction(name: "rifePackRGB"),
              let fUnpack = lib.makeFunction(name: "rifeUnpackBGRA"),
              let pPack = try? device.makeComputePipelineState(function: fPack),
              let pUnpack = try? device.makeComputePipelineState(function: fUnpack)
        else { return nil }
        self.packPipe = pPack
        self.unpackPipe = pUnpack
    }

    /// Encodes one RIFE 4.25 interpolated frame into `mpsCommandBuffer` (which safely supports
    /// internal `commitAndContinue()` splits performed by `MPSGraphExecutable`).
    /// - Parameters:
    ///   - flowDownscale: Internal IFNet flow-estimation downscale factor (`1` = full res,
    ///     `2` = 0.5× UHD mode, `4` = 0.25× real-time 60→120 fps at 1080p). Output pixels are
    ///     always warped at full native resolution.
    func encodeInterpolate(commandBuffer mpsCB: MPSCommandBuffer,
                           prev: MTLTexture, next: MTLTexture, output: MTLTexture,
                           phase: Float, weightsPath: String, flowDownscale: Int = 2) -> Bool {
        encodeInterpolatePhases(commandBuffer: mpsCB,
                                prev: prev, next: next,
                                outputs: [output], phases: [phase],
                                weightsPath: weightsPath, flowDownscale: flowDownscale)
    }

    /// Encodes one or more interpolated phases for the same `(prev, next)` frame pair,
    /// packing `prev` and `next` into NHWC FP16 buffers only ONCE per frame pair.
    func encodeInterpolatePhases(commandBuffer mpsCB: MPSCommandBuffer,
                                 prev: MTLTexture, next: MTLTexture,
                                 outputs: [MTLTexture], phases: [Float],
                                 weightsPath: String? = nil, flowDownscale: Int = 2) -> Bool {
        let w = prev.width, h = prev.height
        guard !outputs.isEmpty, outputs.count == phases.count,
              w >= 64, h >= 64, next.width == w, next.height == h,
              outputs.allSatisfy({ $0.width == w && $0.height == h })
        else { return false }

        let resolvedWeights = weightsPath ?? self.weightsPath
        guard !resolvedWeights.isEmpty else { return false }

        let down = (flowDownscale == 4) ? 4 : (flowDownscale == 2 ? 2 : 1)
        guard ensureWeights(path: resolvedWeights),
              let plan = ensurePlan(w: w, h: h, flowDownscale: down)
        else { return false }

        // Reserve one slot per phase from the 6-slot ring; pack prev/next once into the first slot.
        var phaseSlots: [IOSlot] = []
        phaseSlots.reserveCapacity(phases.count)
        for _ in 0..<phases.count {
            phaseSlots.append(plan.slots[slotIndex])
            slotIndex = (slotIndex + 1) % plan.slots.count
        }
        let pairSlot = phaseSlots[0]

        var dims = SIMD4<UInt32>(UInt32(w), UInt32(h), UInt32(plan.padW), UInt32(plan.padH))
        let tg = MTLSize(width: 16, height: 16, depth: 1)
        let gridPad = MTLSize(width: plan.padW, height: plan.padH, depth: 1)
        let gridOut = MTLSize(width: w, height: h, depth: 1)

        // 1. Pack prev & next BGRA8 textures ONCE into NHWC [1, padH, padW, 3] FP16 RGB buffers.
        guard let enc1 = mpsCB.makeComputeCommandEncoder() else { return false }
        enc1.setComputePipelineState(packPipe)
        enc1.setBytes(&dims, length: MemoryLayout<SIMD4<UInt32>>.size, index: 0)
        enc1.setTexture(prev, index: 0)
        enc1.setBuffer(pairSlot.img0, offset: 0, index: 1)
        enc1.dispatchThreads(gridPad, threadsPerThreadgroup: tg)
        enc1.setTexture(next, index: 0)
        enc1.setBuffer(pairSlot.img1, offset: 0, index: 1)
        enc1.dispatchThreads(gridPad, threadsPerThreadgroup: tg)
        enc1.endEncoding()

        // 2. Run compiled RIFE 4.25 MPSGraph for each phase sharing packed img0/img1, then unpack.
        for (idx, phase) in phases.enumerated() {
            let slot = phaseSlots[idx]
            var t16 = Float16(phase)
            memcpy(slot.tBuf.contents(), &t16, 2)

            plan.executable.encode(to: mpsCB,
                                   inputs: [pairSlot.td0, pairSlot.td1, slot.tdT],
                                   results: [slot.tdOut],
                                   executionDescriptor: nil)

            guard let enc2 = mpsCB.makeComputeCommandEncoder() else { return false }
            enc2.setComputePipelineState(unpackPipe)
            enc2.setBytes(&dims, length: MemoryLayout<SIMD4<UInt32>>.size, index: 0)
            enc2.setBuffer(slot.out, offset: 0, index: 1)
            enc2.setTexture(outputs[idx], index: 0)
            enc2.dispatchThreads(gridOut, threadsPerThreadgroup: tg)
            enc2.endEncoding()
        }
        return true
    }

    // MARK: - Graph Compilation & On-Disk Cache

    private func makeCompilationDescriptor() -> MPSGraphCompilationDescriptor {
        let desc = MPSGraphCompilationDescriptor()
        desc.optimizationLevel = .level1
        desc.reducedPrecisionFastMath = .allowFP16Intermediates
        return desc
    }

    private func cachePackageURL(padW: Int, padH: Int, flowDownscale: Int) -> URL? {
        guard let cachesDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            return nil
        }
        let dir = cachesDir.appendingPathComponent("Seis/RIFE", isDirectory: true)
        let devClean = device.name
            .replacingOccurrences(of: " ", with: "_")
            .filter { $0.isLetter || $0.isNumber || $0 == "_" || $0 == "-" }
        let name = "\(Self.cacheVersion)-\(padW)x\(padH)-d\(flowDownscale)-\(devClean)-\(weightsSignature).mpsgraphpackage"
        return dir.appendingPathComponent(name, isDirectory: true)
    }

    private func loadCachedExecutable(padW: Int, padH: Int, flowDownscale: Int,
                                      descriptor: MPSGraphCompilationDescriptor) -> MPSGraphExecutable? {
        guard let pkgURL = cachePackageURL(padW: padW, padH: padH, flowDownscale: flowDownscale) else {
            return nil
        }
        let markerURL = pkgURL.appendingPathComponent(".seis_ready")
        let manifestURL = pkgURL.appendingPathComponent("manifest.plist")
        let fm = FileManager.default
        guard fm.fileExists(atPath: markerURL.path), fm.fileExists(atPath: manifestURL.path) else {
            return nil
        }
        let exe = MPSGraphExecutable(package: pkgURL, descriptor: descriptor)
        exe.options = .none
        return exe
    }

    private func saveCachedExecutable(_ executable: MPSGraphExecutable,
                                      padW: Int, padH: Int, flowDownscale: Int) {
        guard let pkgURL = cachePackageURL(padW: padW, padH: padH, flowDownscale: flowDownscale) else { return }
        let fm = FileManager.default
        let dir = pkgURL.deletingLastPathComponent()
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let tmpURL = dir.appendingPathComponent(".\(pkgURL.lastPathComponent).tmp-\(UUID().uuidString)", isDirectory: true)
        let sd = MPSGraphExecutableSerializationDescriptor()
        sd.append = false
        sd.deploymentPlatform = .macOS
        executable.serialize(package: tmpURL, descriptor: sd)
        let manifestURL = tmpURL.appendingPathComponent("manifest.plist")
        guard fm.fileExists(atPath: manifestURL.path) else {
            try? fm.removeItem(at: tmpURL)
            return
        }
        let markerURL = tmpURL.appendingPathComponent(".seis_ready")
        _ = fm.createFile(atPath: markerURL.path, contents: Data("ok".utf8))
        try? fm.removeItem(at: pkgURL)
        do {
            try fm.moveItem(at: tmpURL, to: pkgURL)
        } catch {
            try? fm.removeItem(at: tmpURL)
        }
    }

    private func ensurePlan(w: Int, h: Int, flowDownscale: Int) -> CompiledPlan? {
        // Internal IFNet runs at (padW / flowDownscale, padH / flowDownscale) to estimate flow + mask,
        // then upsamples flow (×flowDownscale) and mask to warp crisp full-resolution input pixels.
        let padMultiple = 64 * flowDownscale
        let padW = ((w + padMultiple - 1) / padMultiple) * padMultiple
        let padH = ((h + padMultiple - 1) / padMultiple) * padMultiple
        let key = "\(w)x\(h)-pad\(padW)x\(padH)-d\(flowDownscale)"
        if let plan, plan.key == key { return plan }

        let compDesc = makeCompilationDescriptor()
        let executable: MPSGraphExecutable
        if let cached = loadCachedExecutable(padW: padW, padH: padH, flowDownscale: flowDownscale, descriptor: compDesc) {
            executable = cached
        } else {
            guard let built = buildExecutable(padW: padW, padH: padH, flowDownscale: flowDownscale, descriptor: compDesc) else {
                return nil
            }
            executable = built
            saveCachedExecutable(built, padW: padW, padH: padH, flowDownscale: flowDownscale)
        }

        let elemCount = padH * padW * 3
        let imgBytes = elemCount * 2 // FP16
        let shape: [NSNumber] = [1, NSNumber(value: padH), NSNumber(value: padW), 3]
        let tShape: [NSNumber] = [1, 1, 1, 1]

        var slots: [IOSlot] = []
        slots.reserveCapacity(Self.slotCount)
        for _ in 0..<Self.slotCount {
            guard let b0 = device.makeBuffer(length: imgBytes, options: .storageModePrivate),
                  let b1 = device.makeBuffer(length: imgBytes, options: .storageModePrivate),
                  let bt = device.makeBuffer(length: 16, options: .storageModeShared),
                  let bout = device.makeBuffer(length: imgBytes, options: .storageModePrivate)
            else { return nil }
            slots.append(IOSlot(
                img0: b0, img1: b1, tBuf: bt, out: bout,
                td0: MPSGraphTensorData(b0, shape: shape, dataType: .float16),
                td1: MPSGraphTensorData(b1, shape: shape, dataType: .float16),
                tdT: MPSGraphTensorData(bt, shape: tShape, dataType: .float16),
                tdOut: MPSGraphTensorData(bout, shape: shape, dataType: .float16)
            ))
        }

        let newPlan = CompiledPlan(key: key, w: w, h: h, padW: padW, padH: padH,
                                   executable: executable, slots: slots)
        self.plan = newPlan
        self.slotIndex = 0
        return newPlan
    }

    private func buildExecutable(padW: Int, padH: Int, flowDownscale: Int,
                                 descriptor: MPSGraphCompilationDescriptor) -> MPSGraphExecutable? {
        let g = MPSGraph()
        g.options = .none
        let imgShape: [NSNumber] = [1, NSNumber(value: padH), NSNumber(value: padW), 3]
        let img0Full = g.placeholder(shape: imgShape, dataType: .float16, name: "img0")
        let img1Full = g.placeholder(shape: imgShape, dataType: .float16, name: "img1")
        let tScalar = g.placeholder(shape: [1, 1, 1, 1], dataType: .float16, name: "t")

        // Internal flow-estimation grid: 1/flowDownscale of padded full resolution.
        let downscaled = flowDownscale > 1
        let netW = padW / flowDownscale
        let netH = padH / flowDownscale
        let scaleList = [16, 8, 4, 2, 1]

        func resize(_ x: MPSGraphTensor, toH: Int, toW: Int, curH: Int, curW: Int) -> MPSGraphTensor {
            if toH == curH && toW == curW { return x }
            return g.resize(x, size: [NSNumber(value: toH), NSNumber(value: toW)],
                            mode: .bilinear, centerResult: true, alignCorners: false, layout: .NHWC, name: nil)
        }

        let img0 = resize(img0Full, toH: netH, toW: netW, curH: padH, curW: padW)
        let img1 = resize(img1Full, toH: netH, toW: netW, curH: padH, curW: padW)
        let timestep = g.broadcast(tScalar, shape: [1, NSNumber(value: netH), NSNumber(value: netW), 1], name: nil)

        func const(_ key: String, shape overrideShape: [Int]? = nil) -> MPSGraphTensor? {
            guard let entry = weights[key] else { return nil }
            let sh = (overrideShape ?? entry.shape).map { NSNumber(value: $0) }
            return g.constant(entry.data, shape: sh, dataType: .float16)
        }

        func conv2d(_ x: MPSGraphTensor, _ prefix: String, stride: Int = 1, pad: Int = 1) -> MPSGraphTensor? {
            guard let wOHWI = const("\(prefix).weight"),
                  let bRaw = weights["\(prefix).bias"],
                  let b = const("\(prefix).bias", shape: [1, 1, 1, bRaw.shape[0]])
            else { return nil }
            // MLX Conv2d weight is [O, kH, kW, I] -> MPSGraph HWIO [kH, kW, I, O] (constant-folded at compile time).
            let wHWIO = g.transpose(wOHWI, permutation: [1, 2, 3, 0], name: nil)
            let desc = MPSGraphConvolution2DOpDescriptor(
                strideInX: stride, strideInY: stride,
                dilationRateInX: 1, dilationRateInY: 1, groups: 1,
                paddingLeft: pad, paddingRight: pad, paddingTop: pad, paddingBottom: pad,
                paddingStyle: .explicit, dataLayout: .NHWC, weightsLayout: .HWIO
            )!
            let c = g.convolution2D(x, weights: wHWIO, descriptor: desc, name: nil)
            return g.addition(c, b, name: nil)
        }

        func convTranspose2d(_ x: MPSGraphTensor, _ prefix: String, outH: Int, outW: Int, outC: Int) -> MPSGraphTensor? {
            guard let wMLX = const("\(prefix).weight"),
                  let bRaw = weights["\(prefix).bias"],
                  let b = const("\(prefix).bias", shape: [1, 1, 1, bRaw.shape[0]])
            else { return nil }
            // MLX ConvTranspose2d weight is [O, kH, kW, I]; forward Conv2d(O->I) HWIO weight is [kH, kW, O, I].
            let wHWIO = g.transpose(wMLX, permutation: [1, 2, 0, 3], name: nil)
            let desc = MPSGraphConvolution2DOpDescriptor(
                strideInX: 2, strideInY: 2,
                dilationRateInX: 1, dilationRateInY: 1, groups: 1,
                paddingLeft: 1, paddingRight: 1, paddingTop: 1, paddingBottom: 1,
                paddingStyle: .explicit, dataLayout: .NHWC, weightsLayout: .HWIO
            )!
            let c = g.convolution2DDataGradient(
                x, weights: wHWIO,
                outputShape: [1, NSNumber(value: outH), NSNumber(value: outW), NSNumber(value: outC)],
                forwardConvolutionDescriptor: desc, name: nil
            )
            return g.addition(c, b, name: nil)
        }

        func lrelu(_ x: MPSGraphTensor) -> MPSGraphTensor {
            g.leakyReLU(with: x, alpha: 0.2, name: nil)
        }

        func head(_ img: MPSGraphTensor) -> MPSGraphTensor? {
            guard let c0 = conv2d(img, "encode.cnn0", stride: 2, pad: 1),
                  let c1 = conv2d(lrelu(c0), "encode.cnn1", stride: 1, pad: 1),
                  let c2 = conv2d(lrelu(c1), "encode.cnn2", stride: 1, pad: 1),
                  let c3 = convTranspose2d(lrelu(c2), "encode.cnn3", outH: netH, outW: netW, outC: 4)
            else { return nil }
            return c3
        }

        func warp(_ src: MPSGraphTensor, _ flow2: MPSGraphTensor) -> MPSGraphTensor {
            g.sampleGrid(
                withSourceTensor: src, coordinateTensor: flow2, layout: .NHWC,
                normalizeCoordinates: false, relativeCoordinates: true, alignCorners: true,
                paddingMode: .clampToEdge, samplingMode: .bilinear, constantValue: 0, name: nil
            )
        }

        func ifBlock(_ idx: Int, x: MPSGraphTensor, flowF32: MPSGraphTensor?, scale: Int) -> (flowF32: MPSGraphTensor, mask: MPSGraphTensor, feat: MPSGraphTensor)? {
            let sH = netH / scale
            let sW = netW / scale
            var inp = resize(x, toH: sH, toW: sW, curH: netH, curW: netW)
            if let flowF32 {
                let invScale = g.constant(1.0 / Double(scale), dataType: .float32)
                let scaledFlow = g.multiplication(resize(flowF32, toH: sH, toW: sW, curH: netH, curW: netW), invScale, name: nil)
                inp = g.concatTensors([inp, g.cast(scaledFlow, to: .float16, name: nil)], dimension: 3, name: nil)
            }
            let prefix = "block\(idx)"
            guard let s0 = conv2d(inp, "\(prefix).conv0.0.conv", stride: 2, pad: 1),
                  let s1 = conv2d(lrelu(s0), "\(prefix).conv0.1.conv", stride: 2, pad: 1)
            else { return nil }
            var feat = lrelu(s1)
            for b in 0..<8 {
                guard let c = conv2d(feat, "\(prefix).convblock.\(b).conv", stride: 1, pad: 1),
                      let beta = const("\(prefix).convblock.\(b).beta")
                else { return nil }
                feat = lrelu(g.addition(g.multiplication(c, beta, name: nil), feat, name: nil))
            }
            // lastconv upsamples from (sH/4, sW/4) -> (sH/2, sW/2), 52 ch -> PixelShuffle(2) -> (sH, sW), 13 ch.
            let halfH = sH / 2
            let halfW = sW / 2
            guard let lc = convTranspose2d(feat, "\(prefix).lastconv", outH: halfH, outW: halfW, outC: 52) else { return nil }
            let r = g.reshape(lc, shape: [1, NSNumber(value: halfH), NSNumber(value: halfW), 13, 2, 2], name: nil)
            let tr = g.transpose(r, permutation: [0, 1, 4, 2, 5, 3], name: nil)
            var tmp = g.reshape(tr, shape: [1, NSNumber(value: sH), NSNumber(value: sW), 13], name: nil)
            tmp = resize(tmp, toH: netH, toW: netW, curH: sH, curW: sW)

            let rawFlow = g.sliceTensor(tmp, dimension: 3, start: 0, length: 4, name: nil)
            let flowOut = g.multiplication(g.cast(rawFlow, to: .float32, name: nil),
                                           g.constant(Double(scale), dataType: .float32), name: nil)
            let maskOut = g.sliceTensor(tmp, dimension: 3, start: 4, length: 1, name: nil)
            let featOut = g.sliceTensor(tmp, dimension: 3, start: 5, length: 8, name: nil)
            return (flowOut, maskOut, featOut)
        }

        // Full IFNet forward pass (5 coarse-to-fine blocks).
        guard let f0 = head(img0), let f1 = head(img1) else { return nil }

        var flowF32: MPSGraphTensor? = nil
        var mask: MPSGraphTensor? = nil
        var feat: MPSGraphTensor? = nil
        var warped0 = img0
        var warped1 = img1

        for i in 0..<5 {
            if let curFlow = flowF32, let curMask = mask, let curFeat = feat {
                let flow0 = g.sliceTensor(curFlow, dimension: 3, start: 0, length: 2, name: nil)
                let flow1 = g.sliceTensor(curFlow, dimension: 3, start: 2, length: 2, name: nil)
                let wf0 = warp(f0, flow0)
                let wf1 = warp(f1, flow1)
                let cat = g.concatTensors([warped0, warped1, wf0, wf1, timestep, curMask, curFeat], dimension: 3, name: nil)
                guard let (fd, m0, ft) = ifBlock(i, x: cat, flowF32: curFlow, scale: scaleList[i]) else { return nil }
                flowF32 = g.addition(curFlow, fd, name: nil)
                mask = m0
                feat = ft
            } else {
                let cat = g.concatTensors([img0, img1, f0, f1, timestep], dimension: 3, name: nil)
                guard let (fl, m0, ft) = ifBlock(i, x: cat, flowF32: nil, scale: scaleList[i]) else { return nil }
                flowF32 = fl
                mask = m0
                feat = ft
            }
            if i < 4 || !downscaled {
                let flow0 = g.sliceTensor(flowF32!, dimension: 3, start: 0, length: 2, name: nil)
                let flow1 = g.sliceTensor(flowF32!, dimension: 3, start: 2, length: 2, name: nil)
                warped0 = warp(img0, flow0)
                warped1 = warp(img1, flow1)
            }
        }

        guard let finalFlow = flowF32, let finalMask = mask else { return nil }
        let outW0: MPSGraphTensor
        let outW1: MPSGraphTensor
        let outMask: MPSGraphTensor
        if downscaled {
            // Upsample flow (×flowDownscale pixel scale) & mask to full resolution and warp crisp full-res input images.
            let fullFlow = g.multiplication(resize(finalFlow, toH: padH, toW: padW, curH: netH, curW: netW),
                                            g.constant(Double(flowDownscale), dataType: .float32), name: nil)
            let f0Full = g.sliceTensor(fullFlow, dimension: 3, start: 0, length: 2, name: nil)
            let f1Full = g.sliceTensor(fullFlow, dimension: 3, start: 2, length: 2, name: nil)
            outW0 = warp(img0Full, f0Full)
            outW1 = warp(img1Full, f1Full)
            outMask = resize(finalMask, toH: padH, toW: padW, curH: netH, curW: netW)
        } else {
            outW0 = warped0
            outW1 = warped1
            outMask = finalMask
        }

        let m = g.sigmoid(with: outMask, name: nil)
        let oneMinusM = g.subtraction(g.constant(1.0, dataType: .float16), m, name: nil)
        let merged = g.addition(g.multiplication(outW0, m, name: nil),
                                g.multiplication(outW1, oneMinusM, name: nil), name: nil)
        let clamped = g.clamp(merged,
                              min: g.constant(0.0, dataType: .float16),
                              max: g.constant(1.0, dataType: .float16), name: nil)

        let mpsDevice = MPSGraphDevice(mtlDevice: device)
        let feeds: [MPSGraphTensor: MPSGraphShapedType] = [
            img0Full: MPSGraphShapedType(shape: imgShape, dataType: .float16),
            img1Full: MPSGraphShapedType(shape: imgShape, dataType: .float16),
            tScalar: MPSGraphShapedType(shape: [1, 1, 1, 1], dataType: .float16),
        ]
        let exe = g.compile(with: mpsDevice, feeds: feeds, targetTensors: [clamped], targetOperations: nil, compilationDescriptor: descriptor)
        exe.options = .none
        return exe
    }

    // MARK: - Safetensors Reader (FP16)

    private func ensureWeights(path: String) -> Bool {
        if weightsPath == path && !weights.isEmpty { return true }
        guard let fileData = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe),
              fileData.count > 8
        else { return false }

        let headerLen = fileData.withUnsafeBytes { Int($0.loadUnaligned(as: UInt64.self).littleEndian) }
        guard headerLen > 0, 8 + headerLen <= fileData.count else { return false }

        let headerData = fileData.subdata(in: 8..<(8 + headerLen))
        guard let json = try? JSONSerialization.jsonObject(with: headerData) as? [String: Any] else { return false }

        let dataBase = 8 + headerLen
        var loaded: [String: (shape: [Int], data: Data)] = [:]
        loaded.reserveCapacity(json.count)

        for (key, val) in json {
            if key == "__metadata__" { continue }
            guard let info = val as? [String: Any],
                  let dtype = info["dtype"] as? String, dtype == "F16",
                  let shape = info["shape"] as? [Int],
                  let offsets = info["data_offsets"] as? [Int], offsets.count == 2
            else { continue }
            let start = dataBase + offsets[0]
            let end = dataBase + offsets[1]
            guard start >= dataBase, end <= fileData.count, end >= start else { continue }
            loaded[key] = (shape, fileData.subdata(in: start..<end))
        }

        guard loaded.count >= 150 else { return false }
        weights = loaded
        weightsPath = path
        weightsSignature = "\(fileData.count)-\(loaded.count)"
        plan = nil
        return true
    }

    // MARK: - Pack / Unpack Metal Kernels

    private static let metalSource = """
    #include <metal_stdlib>
    using namespace metal;

    struct RifeDims {
        uint srcW;
        uint srcH;
        uint padW;
        uint padH;
    };

    kernel void rifePackRGB(
        texture2d<half, access::read> src [[texture(0)]],
        constant RifeDims& d [[buffer(0)]],
        device half* dst [[buffer(1)]],
        uint2 gid [[thread_position_in_grid]]
    ) {
        if (gid.x >= d.padW || gid.y >= d.padH) return;
        uint2 sc = uint2(min(gid.x, d.srcW - 1), min(gid.y, d.srcH - 1));
        half4 c = src.read(sc);
        size_t idx = (size_t(gid.y) * size_t(d.padW) + size_t(gid.x)) * 3;
        dst[idx + 0] = c.r;
        dst[idx + 1] = c.g;
        dst[idx + 2] = c.b;
    }

    kernel void rifeUnpackBGRA(
        constant RifeDims& d [[buffer(0)]],
        device const half* src [[buffer(1)]],
        texture2d<half, access::write> dst [[texture(0)]],
        uint2 gid [[thread_position_in_grid]]
    ) {
        if (gid.x >= d.srcW || gid.y >= d.srcH) return;
        size_t idx = (size_t(gid.y) * size_t(d.padW) + size_t(gid.x)) * 3;
        half3 rgb = clamp(half3(src[idx + 0], src[idx + 1], src[idx + 2]), half3(0.0h), half3(1.0h));
        dst.write(half4(rgb, 1.0h), gid);
    }
    """
}
