import Foundation
import Metal
import Darwin

// MARK: - C ABI Mirrors (byte-for-byte compatible with fsr4-native-macos & Netal)
// Source references:
// - UzenUPoZiTiV4ik/fsr4-native-macos: src/common/fsr4_input.h, src/live/fsr4_live.h, src/netal/netal_live.h
// - nschlaepfer/Netal: SR Preset K Metal runtime (integrated via fsr4_netal_encode_live_frame)
// - gtrg55/dlss5-macos-overlay & Mappsnet7/DLSSMac: NR.dlss model bundle layout

struct Fsr4InputSurface {
    var width: UInt32 = 0
    var height: UInt32 = 0
    var offsetX: UInt32 = 0
    var offsetY: UInt32 = 0
}

struct Fsr4InputGeometry {
    var color = Fsr4InputSurface()
    var depth = Fsr4InputSurface()
    var motion = Fsr4InputSurface()
    var output = Fsr4InputSurface()
    var maxInputWidth: UInt32 = 0
    var maxInputHeight: UInt32 = 0
}

struct Fsr4LiveFrame {
    var device: UnsafeMutableRawPointer?
    var commandBuffer: UnsafeMutableRawPointer?
    var owner: UnsafeMutableRawPointer?
    var color: UnsafeMutableRawPointer?
    var depth: UnsafeMutableRawPointer?
    var motion: UnsafeMutableRawPointer?
    var output: UnsafeMutableRawPointer?
    var exposure: UnsafeMutableRawPointer?
    var rw: UInt32 = 0
    var rh: UInt32 = 0
    var uw: UInt32 = 0
    var uh: UInt32 = 0
    var jitterX: Float = 0
    var jitterY: Float = 0
    var mvScaleX: Float = 1
    var mvScaleY: Float = 1
    var preExposure: Float = 1
    var reset: Int32 = 0
    var depthReversed: Int32 = 0
    var jitteredMV: Int32 = 0
    var outputResMV: Int32 = 0
    var autoExposure: Int32 = 0
    var mvOffX: UInt32 = 0
    var mvOffY: UInt32 = 0
}

struct Fsr4LiveFrameV2 {
    var structSize: UInt32 = UInt32(MemoryLayout<Fsr4LiveFrameV2>.stride)
    var abiVersion: UInt32 = 2
    var frame = Fsr4LiveFrame()
    var geometry = Fsr4InputGeometry()
    var inputContentProperties: Int32 = 0
    var reserved: UInt32 = 0
}

// Function pointer typedefs for dlsym.
private typealias Fsr4EncodeV2Fn = @convention(c) (UnsafeRawPointer) -> Int32
private typealias Fsr4EncodeWithFenceV2Fn = @convention(c) (UnsafeRawPointer, UnsafeMutableRawPointer?) -> Int32
private typealias Fsr4OwnerFn = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void

struct RuntimeAvailability: Equatable {
    var fsr4Ready = false
    var fsr4Path: String?
    var netalReady = false
    var netalPath: String?
    var dlss5ModelReady = false
    var dlss5ModelPath: String?
    var dlss5RuntimePath: String?
    var dlss5Ready: Bool { dlss5ModelReady && dlss5RuntimePath != nil }
    var vfgWeightsPath: String?
    /// `vfg-stream` (Tools/vfg-stream), installed next to `mlxdlss` so it shares its `mlx.metallib`.
    var vfgStreamPath: String?
    var vfgReady: Bool { vfgWeightsPath != nil && vfgStreamPath != nil }
    var rifeWeightsPath: String?
    var rifeReady: Bool { rifeWeightsPath != nil }
}

/// Discovers and dynamically loads external native Metal runtimes installed on the user's Mac:
/// - **FSR 4.1.2 INT8 Lite** (`UzenUPoZiTiV4ik/fsr4-native-macos` — `libfsr4hook.dylib`)
/// - **NVIDIA DLSS SR Preset K** (`nschlaepfer/Netal` / `fsr4_netal_encode_live_frame`)
/// - **NVIDIA DLSS 5 Neural Rendering** (`gtrg55/dlss5-macos-overlay` / `Mappsnet7/DLSSMac` — `NR.dlss`)
///
/// Zero proprietary weights are bundled with Seis; if a runtime is present on disk, Seis calls it
/// directly in the Metal command buffer with real `VTOpticalFlow` motion vectors.
final class ExternalRuntimes {
    private let lock = NSLock()
    private let defaults = UserDefaults.standard

    private var fsr4Handle: UnsafeMutableRawPointer?
    private var fsr4EncodeV2: Fsr4EncodeV2Fn?
    private var fsr4Invalidate: Fsr4OwnerFn?
    private var fsr4Release: Fsr4OwnerFn?

    private var netalHandle: UnsafeMutableRawPointer?
    private var netalEncode: Fsr4EncodeWithFenceV2Fn?
    private var netalInvalidate: Fsr4OwnerFn?
    private var netalRelease: Fsr4OwnerFn?

    private(set) var availability = RuntimeAvailability()

    // Stable non-null owner tokens for per-scaler temporal history.
    private let fsr4OwnerToken = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
    private let fsr4PrewarmOwnerToken = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
    private let netalOwnerToken = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)

    private let prewarmQueue = DispatchQueue(label: "seis.fsr4.prewarm", qos: .utility)
    private var prewarmedKeys: Set<String> = []
    private var warmedFSR4Keys: Set<String> = []
    private var lastFSR4Sharpness: Float = -1

    private static let fsr4PathKey = "customFSR4DylibPath"
    private static let netalPathKey = "customNetalDylibPath"
    private static let dlss5PathKey = "customDLSS5ModelPath"

    init() {
        rescan()
    }

    deinit {
        fsr4OwnerToken.deallocate()
        fsr4PrewarmOwnerToken.deallocate()
        netalOwnerToken.deallocate()
    }

    var customFSR4Path: String? {
        get { defaults.string(forKey: Self.fsr4PathKey) }
        set { defaults.set(newValue, forKey: Self.fsr4PathKey); rescan() }
    }

    var customNetalPath: String? {
        get { defaults.string(forKey: Self.netalPathKey) }
        set { defaults.set(newValue, forKey: Self.netalPathKey); rescan() }
    }

    var customDLSS5Path: String? {
        get { defaults.string(forKey: Self.dlss5PathKey) }
        set { defaults.set(newValue, forKey: Self.dlss5PathKey); rescan() }
    }

    /// Scans standard installation directories and user-selected paths.
    @discardableResult
    func rescan() -> RuntimeAvailability {
        lock.lock()
        defer { lock.unlock() }

        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let fm = FileManager.default
        let res = Bundle.main.resourcePath
        let cwd = fm.currentDirectoryPath

        // 1. FSR 4.1.2 INT8 Lite (embedded inside Seis.app first, then Application Support / custom)
        let fsr4Candidates: [String] = [
            defaults.string(forKey: Self.fsr4PathKey),
            res.map { "\($0)/FSR4/libfsr4_seis.dylib" },
            "\(cwd)/Vendor/Runtimes/FSR4/libfsr4_seis.dylib",
            "\(home)/Library/Application Support/fsr4-native-macos/libfsr4_seis.dylib",
            "\(home)/Library/Application Support/fsr4-native-macos/libfsr4hook.dylib",
            "\(home)/Library/Application Support/fsr4-native-macos/dist/crossover/libfsr4hook.dylib",
            "\(home)/Library/Application Support/fsr4-native-macos/libfsr4.dylib",
            "/Applications/FSR4 Installer.app/Contents/Resources/libfsr4hook.dylib",
        ].compactMap { $0 }.filter { !$0.isEmpty }

        var avail = RuntimeAvailability()

        if let found = fsr4Candidates.first(where: { fm.fileExists(atPath: $0) }) {
            // Point FSR4_ROOT at the directory containing build/fsr412_model before dlopen/encode.
            let dir = (found as NSString).deletingLastPathComponent
            var resolvedFSR4Root = dir
            if fm.fileExists(atPath: (dir as NSString).appendingPathComponent("build/fsr412_model")) {
                setenv("FSR4_ROOT", dir, 1)
                resolvedFSR4Root = dir
            } else {
                let parent = (dir as NSString).deletingLastPathComponent
                if fm.fileExists(atPath: (parent as NSString).appendingPathComponent("build/fsr412_model")) {
                    setenv("FSR4_ROOT", parent, 1)
                    resolvedFSR4Root = parent
                }
            }

            // Configure writable cache directory for compiled FSR 4.1.2 metallibs so read-only .app bundles
            // work cleanly and git-tracked Vendor/Runtimes/FSR4/build is never mutated.
            Self.configureFSR4Environment(fsr4Root: resolvedFSR4Root)
            lastFSR4Sharpness = -1

            if let handle = loadDylib(found, existing: &fsr4Handle) {
                fsr4EncodeV2 = resolve(handle, "fsr412_encode_live_frame", as: Fsr4EncodeV2Fn.self)
                    ?? resolve(handle, "fsr4_encode_live_frame_v2", as: Fsr4EncodeV2Fn.self)
                fsr4Invalidate = resolve(handle, "fsr412_invalidate_owner", as: Fsr4OwnerFn.self)
                    ?? resolve(handle, "fsr4_invalidate_live_owner", as: Fsr4OwnerFn.self)
                fsr4Release = resolve(handle, "fsr412_release_owner", as: Fsr4OwnerFn.self)
                    ?? resolve(handle, "fsr4_release_live_owner", as: Fsr4OwnerFn.self)

                avail.fsr4Ready = fsr4EncodeV2 != nil
                avail.fsr4Path = found

                // Only treat Netal as ready if linked with real Netal SR (not stub).
                if let netalSym = resolve(handle, "fsr4_netal_encode_live_frame", as: Fsr4EncodeWithFenceV2Fn.self),
                   resolve(handle, "netal_sr_session_create", as: UnsafeMutableRawPointer.self) != nil {
                    netalEncode = netalSym
                    netalInvalidate = resolve(handle, "fsr4_netal_invalidate_owner", as: Fsr4OwnerFn.self)
                    netalRelease = resolve(handle, "fsr4_netal_release_owner", as: Fsr4OwnerFn.self)
                    avail.netalReady = true
                    avail.netalPath = found
                }
            }
        }

        // 2. Standalone Netal DLSS SR runtime (nschlaepfer/Netal, embedded inside Seis.app first)
        if !avail.netalReady {
            let netalCandidates: [String] = [
                defaults.string(forKey: Self.netalPathKey),
                res.map { "\($0)/Netal/libnetal_sr.dylib" },
                "\(cwd)/Vendor/Runtimes/Netal/libnetal_sr.dylib",
                "\(home)/Library/Application Support/Netal/libnetal_sr.dylib",
                "\(home)/Library/Application Support/Netal/runtime/libnetal_sr.dylib",
                "/Applications/Netal.app/Contents/Resources/libnetal_sr.dylib",
            ].compactMap { $0 }.filter { !$0.isEmpty }

            if let found = netalCandidates.first(where: { fm.fileExists(atPath: $0) }) {
                let dir = (found as NSString).deletingLastPathComponent
                let srBundle = (dir as NSString).appendingPathComponent("sr-runtime")
                if fm.fileExists(atPath: (srBundle as NSString).appendingPathComponent("manifest.json")) {
                    setenv("FSR4_NETAL_RUNTIME", srBundle, 1)
                    setenv("NEURALSTUDIO_SR_ALLOW_ANY_MOTION_SCALE", "1", 1)
                    setenv("NEURALSTUDIO_SR_ALLOW_ANY_JITTER", "1", 1)
                    setenv("NEURALSTUDIO_SR_PWIN_PIPELINE", "1", 1)
                }
                if let handle = loadDylib(found, existing: &netalHandle) {
                    netalEncode = resolve(handle, "fsr4_netal_encode_live_frame", as: Fsr4EncodeWithFenceV2Fn.self)
                        ?? resolve(handle, "netal_sr_encode_live_frame", as: Fsr4EncodeWithFenceV2Fn.self)
                    netalInvalidate = resolve(handle, "fsr4_netal_invalidate_owner", as: Fsr4OwnerFn.self)
                    netalRelease = resolve(handle, "fsr4_netal_release_owner", as: Fsr4OwnerFn.self)
                    avail.netalReady = netalEncode != nil
                    avail.netalPath = found
                }
            }
        }

        // 3. DLSS 5 Neural Rendering model bundle + mlxdlss runtime (embedded inside Seis.app first)
        let dlss5Candidates: [String] = [
            defaults.string(forKey: Self.dlss5PathKey),
            res.map { "\($0)/DLSS5/models/NeuralRendering.dlssmodel" },
            "\(cwd)/Vendor/Runtimes/DLSS5/models/NeuralRendering.dlssmodel",
            "/Applications/DLSSMac.app/Contents/Resources/models/NeuralRendering.dlssmodel",
            "/Applications/DLSSMac.app/Contents/Resources/NR.dlss",
            "/Applications/DLSS_5_APPLE_SILICON.app/Contents/Resources/NR.dlss",
            "\(home)/Library/Application Support/DLSSMac/NR.dlss",
            "\(home)/Library/Application Support/NeuralScreen/NR.dlss",
        ].compactMap { $0 }.filter { !$0.isEmpty }

        if let found = dlss5Candidates.first(where: { Self.isValidNRBundle(at: $0) }) {
            avail.dlss5ModelReady = true
            avail.dlss5ModelPath = found
        }

        let dlss5RuntimeCandidates: [String] = [
            res.map { "\($0)/DLSS5/runtime/mlxdlss" },
            "\(cwd)/Vendor/Runtimes/DLSS5/runtime/mlxdlss",
            "/Applications/DLSSMac.app/Contents/Resources/runtime/mlxdlss",
            "\(home)/Library/Application Support/DLSSMac/runtime/mlxdlss",
        ].compactMap { $0 }.filter { !$0.isEmpty }

        if let runtime = dlss5RuntimeCandidates.first(where: { fm.isExecutableFile(atPath: $0) }) {
            avail.dlss5RuntimePath = runtime
        }

        // 4. NVIDIA VFG (Video Frame Generation) fp16 weights (extracted from libnvidia-ngx-dlssg.so)
        let vfgCandidates: [String] = [
            res.map { "\($0)/VFG/dlssg-weights-fp16.safetensors" },
            "\(cwd)/Vendor/Runtimes/VFG/dlssg-weights-fp16.safetensors",
            "\(home)/Library/Application Support/Seis/VFG/dlssg-weights-fp16.safetensors",
        ].compactMap { $0 }.filter { !$0.isEmpty }
        if let vfg = vfgCandidates.first(where: { fm.fileExists(atPath: $0) }) {
            avail.vfgWeightsPath = vfg
        }
        // VFG runs on Seis's own vfg-stream, never on `mlxdlss framegen-stream`, which leaks one frame per call.
        let vfgStreamCandidates: [String] = [
            res.map { "\($0)/DLSS5/runtime/vfg-stream" },
            "\(cwd)/Vendor/Runtimes/DLSS5/runtime/vfg-stream",
        ].compactMap { $0 }
        avail.vfgStreamPath = vfgStreamCandidates.first(where: { fm.isExecutableFile(atPath: $0) })

        // 5. RIFE 4.25 AI Video Frame Interpolation fp16 weights (MIT, native Metal MPSGraph)
        let rifeCandidates: [String] = [
            res.map { "\($0)/RIFE/rife425-fp16.safetensors" },
            "\(cwd)/Vendor/Runtimes/RIFE/rife425-fp16.safetensors",
            "\(home)/Library/Application Support/Seis/RIFE/rife425-fp16.safetensors",
        ].compactMap { $0 }.filter { !$0.isEmpty }
        if let rife = rifeCandidates.first(where: { fm.fileExists(atPath: $0) }) {
            avail.rifeWeightsPath = rife
        }

        availability = avail
        return avail
    }

    // MARK: - Live Metal Command Buffer Encoders

    /// Encodes AMD FSR 4.1.2 INT8 Lite directly into `commandBuffer`. Returns true if consumed.
    func encodeFSR4(device: MTLDevice, commandBuffer: MTLCommandBuffer,
                    color: MTLTexture, depth: MTLTexture, motion: MTLTexture, output: MTLTexture,
                    reset: Bool, sharpness: Float = 0.0) -> Bool {
        lock.lock()
        let fn = fsr4EncodeV2
        let clampedSharp = min(max(sharpness, 0.0), 1.0)
        if abs(clampedSharp - lastFSR4Sharpness) > 0.005 {
            setenv("FSR4_RCAS", clampedSharp > 0.005 ? "1" : "0", 1)
            setenv("FSR4_SHARPNESS", String(format: "%.3f", clampedSharp), 1)
            lastFSR4Sharpness = clampedSharp
        }
        lock.unlock()
        guard let fn else { return false }

        let v2 = makeV2Frame(device: device, commandBuffer: commandBuffer, owner: fsr4OwnerToken,
                             color: color, depth: depth, motion: motion, output: output,
                             reset: reset, depthReversed: 1)
        let ok = withUnsafePointer(to: v2) { fn(UnsafeRawPointer($0)) } == 1
        if ok {
            let key = "\(color.width)x\(color.height)>\(output.width)x\(output.height)"
            lock.lock()
            prewarmedKeys.insert(key)
            warmedFSR4Keys.insert(key)
            lock.unlock()
        }
        return ok
    }

    /// Returns true if FSR 4.1.2 shaders for `(renderW, renderH) -> (displayW, displayH)` are already compiled/warmed.
    func isFSR4Warmed(renderW: Int, renderH: Int, displayW: Int, displayH: Int) -> Bool {
        let key = "\(renderW)x\(renderH)>\(displayW)x\(displayH)"
        lock.lock()
        let ready = warmedFSR4Keys.contains(key)
        lock.unlock()
        return ready
    }

    /// Asynchronously pre-compiles & caches FSR 4.1.2 INT8 Lite shaders for `(renderW, renderH) -> (displayW, displayH)`
    /// off the render thread so switching resolutions never stalls presentation for 5–8 seconds.
    func prewarmFSR4Async(renderW: Int, renderH: Int, displayW: Int, displayH: Int) {
        guard renderW >= 64, renderH >= 64, displayW >= renderW, displayH >= renderH else { return }
        let key = "\(renderW)x\(renderH)>\(displayW)x\(displayH)"
        lock.lock()
        let fn = fsr4EncodeV2
        let rel = fsr4Release
        let already = prewarmedKeys.contains(key)
        if fn != nil && !already {
            prewarmedKeys.insert(key)
        }
        lock.unlock()
        guard let fn, !already else { return }

        let owner = fsr4PrewarmOwnerToken
        prewarmQueue.async { [weak self] in
            guard let self,
                  let dev = MTLCreateSystemDefaultDevice(),
                  let queue = dev.makeCommandQueue(),
                  let cb = queue.makeCommandBuffer()
            else { return }

            func makeTex(_ w: Int, _ h: Int, _ fmt: MTLPixelFormat) -> MTLTexture? {
                let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: fmt, width: w, height: h, mipmapped: false)
                d.usage = [.shaderRead, .shaderWrite]
                d.storageMode = .private
                return dev.makeTexture(descriptor: d)
            }
            guard let color = makeTex(renderW, renderH, .bgra8Unorm),
                  let depth = makeTex(renderW, renderH, .r32Float),
                  let mv = makeTex(renderW, renderH, .rg16Float),
                  let out = makeTex(displayW, displayH, .bgra8Unorm)
            else { return }

            let v2 = self.makeV2Frame(device: dev, commandBuffer: cb, owner: owner,
                                      color: color, depth: depth, motion: mv, output: out,
                                      reset: true, depthReversed: 1)
            let ok = withUnsafePointer(to: v2) { fn(UnsafeRawPointer($0)) } == 1
            cb.commit()
            cb.waitUntilCompleted()
            let devPtr = Unmanaged.passUnretained(dev as AnyObject).toOpaque()
            rel?(devPtr, owner)
            if ok {
                self.lock.lock()
                self.warmedFSR4Keys.insert(key)
                self.lock.unlock()
            }
        }
    }

    /// Encodes NVIDIA DLSS SR (Preset K via Netal) directly into `commandBuffer`. Returns true if consumed.
    func encodeNetalDLSS(device: MTLDevice, commandBuffer: MTLCommandBuffer,
                         color: MTLTexture, depth: MTLTexture, motion: MTLTexture, output: MTLTexture,
                         reset: Bool) -> Bool {
        lock.lock()
        let fn = netalEncode
        lock.unlock()
        guard let fn else { return false }

        // Matches every precondition in fsr4_netal_input_reason (netal_live.h):
        // depthReversed=1, preExposure=1, jitteredMV=0, outputResMV=0, autoExposure=0, zero offsets.
        let v2 = makeV2Frame(device: device, commandBuffer: commandBuffer, owner: netalOwnerToken,
                             color: color, depth: depth, motion: motion, output: output,
                             reset: reset, depthReversed: 1)
        return withUnsafePointer(to: v2) { fn(UnsafeRawPointer($0), nil) } == 1
    }

    func invalidateAll(device: MTLDevice) {
        let devPtr = Unmanaged.passUnretained(device as AnyObject).toOpaque()
        lock.lock()
        let fInv = fsr4Invalidate
        let nInv = netalInvalidate
        lock.unlock()
        fInv?(devPtr, fsr4OwnerToken)
        nInv?(devPtr, netalOwnerToken)
    }

    // MARK: - Private Helpers

    private func makeV2Frame(device: MTLDevice, commandBuffer: MTLCommandBuffer, owner: UnsafeMutableRawPointer,
                             color: MTLTexture, depth: MTLTexture, motion: MTLTexture, output: MTLTexture,
                             reset: Bool, depthReversed: Int32) -> Fsr4LiveFrameV2 {
        var v2 = Fsr4LiveFrameV2()
        v2.frame.device = Unmanaged.passUnretained(device as AnyObject).toOpaque()
        v2.frame.commandBuffer = Unmanaged.passUnretained(commandBuffer as AnyObject).toOpaque()
        v2.frame.owner = owner
        v2.frame.color = Unmanaged.passUnretained(color as AnyObject).toOpaque()
        v2.frame.depth = Unmanaged.passUnretained(depth as AnyObject).toOpaque()
        v2.frame.motion = Unmanaged.passUnretained(motion as AnyObject).toOpaque()
        v2.frame.output = Unmanaged.passUnretained(output as AnyObject).toOpaque()
        v2.frame.rw = UInt32(color.width)
        v2.frame.rh = UInt32(color.height)
        v2.frame.uw = UInt32(output.width)
        v2.frame.uh = UInt32(output.height)
        v2.frame.mvScaleX = 1.0
        v2.frame.mvScaleY = 1.0
        v2.frame.preExposure = 1.0
        v2.frame.reset = reset ? 1 : 0
        v2.frame.depthReversed = depthReversed
        v2.frame.jitteredMV = 0
        v2.frame.outputResMV = 0
        v2.frame.autoExposure = 0

        v2.geometry.color = Fsr4InputSurface(width: UInt32(color.width), height: UInt32(color.height))
        v2.geometry.depth = Fsr4InputSurface(width: UInt32(depth.width), height: UInt32(depth.height))
        v2.geometry.motion = Fsr4InputSurface(width: UInt32(motion.width), height: UInt32(motion.height))
        v2.geometry.output = Fsr4InputSurface(width: UInt32(output.width), height: UInt32(output.height))
        v2.geometry.maxInputWidth = UInt32(color.width)
        v2.geometry.maxInputHeight = UInt32(color.height)
        return v2
    }

    private func loadDylib(_ path: String, existing: inout UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
        if let existing { return existing }
        guard let handle = dlopen(path, RTLD_LAZY | RTLD_LOCAL) else { return nil }
        existing = handle
        return handle
    }

    private func resolve<T>(_ handle: UnsafeMutableRawPointer, _ name: String, as type: T.Type) -> T? {
        guard let sym = dlsym(handle, name) else { return nil }
        return unsafeBitCast(sym, to: T.self)
    }

    private static func configureFSR4Environment(fsr4Root: String) {
        // Gamma-encoded BGRA8 capture frames require non_linear colorspace (avoids cs0 log-HDR 2x distortion),
        // and int8-lite-pixfix widens POST reconstruction where temporal history is rejected (eliminates 2x2 pixelization).
        setenv("FSR4_COLORSPACE", "non_linear", 1)
        setenv("FSR4_PROFILE", "int8-lite-pixfix", 1)
        setenv("FSR4_RCAS", "1", 1)
        setenv("FSR4_SHARPNESS", "0.000", 1)

        // Stage writable FSR4_BUILD_DIR inside ~/Library/Caches/Seis/FSR4 so read-only .app bundles
        // can compile variants without mutating Vendor/Runtimes/FSR4/build.
        let fm = FileManager.default
        guard let cachesDir = fm.urls(for: .cachesDirectory, in: .userDomainMask).first else { return }
        let buildDir = cachesDir.appendingPathComponent("Seis/FSR4", isDirectory: true)
        do {
            try fm.createDirectory(at: buildDir, withIntermediateDirectories: true)
            let srcBuild = (fsr4Root as NSString).appendingPathComponent("build")
            // Symlink read-only reference assets only (never mutable variant dirs like fsr412_1080_*).
            for asset in ["fsr412_model"] {
                let srcPath = (srcBuild as NSString).appendingPathComponent(asset)
                let dstPath = buildDir.appendingPathComponent(asset).path
                if fm.fileExists(atPath: srcPath) {
                    if fm.fileExists(atPath: dstPath) {
                        // Refresh stale symlink if source root changed.
                        if let target = try? fm.destinationOfSymbolicLink(atPath: dstPath), target != srcPath {
                            try? fm.removeItem(atPath: dstPath)
                            try? fm.createSymbolicLink(atPath: dstPath, withDestinationPath: srcPath)
                        }
                    } else {
                        try? fm.createSymbolicLink(atPath: dstPath, withDestinationPath: srcPath)
                    }
                }
            }
            setenv("FSR4_BUILD_DIR", buildDir.path, 1)
        } catch {
            // Fall back silently if Caches is unavailable.
        }
    }

    private static func isValidNRBundle(at path: String) -> Bool {
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: path, isDirectory: &isDir) else { return false }
        if !isDir.boolValue { return path.hasSuffix(".dlss") || path.hasSuffix(".safetensors") }
        let manifest = (path as NSString).appendingPathComponent("manifest.json")
        return FileManager.default.fileExists(atPath: manifest) || path.hasSuffix(".dlss") || path.hasSuffix(".dlssmodel")
    }
}
