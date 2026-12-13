import Foundation
import CoreVideo
import VideoToolbox
import Accelerate
import QuartzCore
import Darwin

/// Manages a persistent `vfg-stream` process (Tools/vfg-stream) running NVIDIA Video Frame Generation (VFG)
/// natively on Apple Silicon via MLX/Metal (`dlssg-weights-fp16.safetensors`, extracted from `libnvidia-ngx-dlssg.so`).
/// Frames travel through a file both processes map (`vfg-stream --shm`): BGRA8 in, BGRA8 out, one command byte and one
/// reply byte per frame on the pipes. At 1080p this keeps the whole round trip close to the inference time itself.
final class NVIDIAVFGBridge: @unchecked Sendable {
    /// The shared frame file and its mapping. Unmapped and deleted when the last reference goes, so `stop()` from another
    /// thread can never pull the mapping out from under a frame that is being copied.
    private final class SharedFrames {
        let base: UnsafeMutableRawPointer
        let size: Int
        let path: String

        init?(size: Int) {
            let path = FileManager.default.temporaryDirectory
                .appendingPathComponent("seis-vfg-\(getpid())-\(UUID().uuidString).shm").path
            let fd = open(path, O_RDWR | O_CREAT | O_EXCL, 0o600)
            guard fd >= 0 else { return nil }
            defer { close(fd) }
            guard ftruncate(fd, off_t(size)) == 0,
                  let mapped = mmap(nil, size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0), mapped != MAP_FAILED
            else {
                unlink(path)
                return nil
            }
            self.base = mapped
            self.size = size
            self.path = path
        }

        deinit {
            munmap(base, size)
            unlink(path)
        }
    }

    private let lock = NSLock()
    private var process: Process?
    private var stdinFD: Int32 = -1
    private var stdoutFD: Int32 = -1
    private var shared: SharedFrames?
    private var sessionKey = ""
    private var pendingReset = false

    // Pixel conversion buffers (owned by `Processor.queue`).
    private var transfer: VTPixelTransferSession?
    private var bgraPool: CVPixelBufferPool?
    private var bgraPoolKey = ""
    private var fullRangeSrcPool: CVPixelBufferPool?
    private var fullRangeSrcPoolKey = ""

    // Safety net: an MLX worker that keeps growing would end in tens of GB of swap and a full disk
    // (upstream `mlxdlss framegen-stream` did, at one frame per call). `vfg-stream` stays flat (~80 MB at 480p),
    // so this only fires if a regression reappears; the worker is then recycled instead of filling the disk.
    private static let footprintLimitBytes: UInt64 = 3 * 1024 * 1024 * 1024
    private static let footprintCheckInterval = 30
    private var framesSinceCheck = 0

    init() {
        VTPixelTransferSessionCreate(allocator: nil, pixelTransferSessionOut: &transfer)
    }

    deinit {
        stop()
    }

    /// Terminates the running `vfg-stream` child process cleanly.
    func stop() {
        lock.lock()
        let inFD = stdinFD; stdinFD = -1
        let outFD = stdoutFD; stdoutFD = -1
        let proc = process; process = nil
        shared = nil
        sessionKey = ""
        pendingReset = false
        lock.unlock()

        if inFD >= 0 { Darwin.close(inFD) }
        if outFD >= 0 { Darwin.close(outFD) }
        if let proc {
            if proc.isRunning {
                proc.terminate()
                let deadline = CACurrentMediaTime() + 0.5
                while proc.isRunning && CACurrentMediaTime() < deadline {
                    Thread.sleep(forTimeInterval: 0.02)
                }
                if proc.isRunning {
                    kill(proc.processIdentifier, SIGKILL)
                }
            }
        }
    }

    /// Resets the temporal frame pair (e.g. after a capture discontinuity) WITHOUT killing/respawning `vfg-stream`.
    /// The next submitted frame starts a new pair; no frame is generated across the discontinuity.
    func reset() {
        lock.lock()
        pendingReset = true
        lock.unlock()
    }

    /// Feeds one live frame (`cur`) and returns `factor - 1` synthesized intermediate frames (`CVPixelBuffer` BGRA8)
    /// between the previous frame and `cur`, plus elapsed latency in ms.
    /// First frame primes the window and returns `([], 0)`.
    func submitFrame(_ input: CVPixelBuffer, factor: Int, runtimePath: String, weightsPath: String,
                     maxWidth: Int = 0) -> (frames: [CVPixelBuffer], ms: Double)? {
        guard factor >= 2 else { return nil }
        let srcW = CVPixelBufferGetWidth(input)
        let srcH = CVPixelBufferGetHeight(input)
        guard srcW >= 64, srcH >= 64 else { return nil }

        // Optional speed cap (e.g. 1280x720 for real-time 60->120 fps on 1080p sources in Fast mode).
        let targetW: Int
        let targetH: Int
        if maxWidth > 0 && srcW > maxWidth {
            targetW = maxWidth & ~1
            targetH = max(64, Int((Double(srcH) * Double(targetW) / Double(srcW)).rounded()) & ~1)
        } else {
            targetW = srcW
            targetH = srcH
        }

        let key = "\(targetW)x\(targetH)-f\(factor)-\(weightsPath)"
        recycleIfLeaking()
        if !ensureRunning(key: key, w: targetW, h: targetH, factor: factor,
                          runtimePath: runtimePath, weightsPath: weightsPath) {
            return nil
        }

        guard let pool = ensureBGRAPool(w: targetW, h: targetH) else { return nil }

        // Ensure BGRA8 at (targetW, targetH).
        let srcBGRA: CVPixelBuffer
        if CVPixelBufferGetPixelFormatType(input) == kCVPixelFormatType_32BGRA &&
           srcW == targetW && srcH == targetH {
            srcBGRA = input
        } else if SignalRange.shared.isFull(input),
                  let fullPool = (srcW == targetW && srcH == targetH) ? pool : ensureFullRangeSrcPool(w: srcW, h: srcH),
                  let fullBGRA = makeBuffer(fullPool), Self.convertFullRangeYUV(input, to: fullBGRA) {
            // VTPixelTransfer takes the range from the (always video-range) pixel format tag, so a full-range
            // signal would decode brighter than the real frames the renderer draws, making FG output flicker.
            if srcW == targetW && srcH == targetH {
                srcBGRA = fullBGRA
            } else {
                guard let transfer, let scaled = makeBuffer(pool) else { return nil }
                CVBufferPropagateAttachments(input, scaled)
                guard VTPixelTransferSessionTransferImage(transfer, from: fullBGRA, to: scaled) == noErr else { return nil }
                srcBGRA = scaled
            }
        } else {
            guard let transfer, let converted = makeBuffer(pool) else { return nil }
            CVBufferPropagateAttachments(input, converted)
            guard VTPixelTransferSessionTransferImage(transfer, from: input, to: converted) == noErr else { return nil }
            srcBGRA = converted
        }

        return interpolate(srcBGRA: srcBGRA, targetW: targetW, targetH: targetH, factor: factor, pool: pool)
    }

    /// Full-range YUY2/UYVY/NV12 -> BGRA8 with vImage (BT.709, or BT.601 when tagged). Returns false for other formats.
    private static func convertFullRangeYUV(_ src: CVPixelBuffer, to dst: CVPixelBuffer) -> Bool {
        let fmt = CVPixelBufferGetPixelFormatType(src)
        let matrix = CVBufferCopyAttachment(src, kCVImageBufferYCbCrMatrixKey, nil) as? String
        let m = matrix == (kCVImageBufferYCbCrMatrix_ITU_R_601_4 as String)
            ? kvImage_YpCbCrToARGBMatrix_ITU_R_601_4.pointee : kvImage_YpCbCrToARGBMatrix_ITU_R_709_2.pointee
        var range = vImage_YpCbCrPixelRange(Yp_bias: 0, CbCr_bias: 128, YpRangeMax: 255, CbCrRangeMax: 255,
                                            YpMax: 255, YpMin: 0, CbCrMax: 255, CbCrMin: 0)
        var info = vImage_YpCbCrToARGB()
        var matrixCopy = m
        let type: vImageYpCbCrType
        switch fmt {
        case kCVPixelFormatType_422YpCbCr8_yuvs: type = kvImage422YpCbYpCr8
        case kCVPixelFormatType_422YpCbCr8: type = kvImage422CbYpCrYp8
        case kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange: type = kvImage420Yp8_CbCr8
        default: return false
        }
        guard vImageConvert_YpCbCrToARGB_GenerateConversion(&matrixCopy, &range, &info, type, kvImageARGB8888,
                                                            vImage_Flags(kvImageNoFlags)) == kvImageNoError else { return false }
        CVPixelBufferLockBaseAddress(src, .readOnly)
        CVPixelBufferLockBaseAddress(dst, [])
        defer {
            CVPixelBufferUnlockBaseAddress(dst, [])
            CVPixelBufferUnlockBaseAddress(src, .readOnly)
        }
        let w = vImagePixelCount(CVPixelBufferGetWidth(src)), h = vImagePixelCount(CVPixelBufferGetHeight(src))
        guard let dBase = CVPixelBufferGetBaseAddress(dst) else { return false }
        var out = vImage_Buffer(data: dBase, height: h, width: w, rowBytes: CVPixelBufferGetBytesPerRow(dst))
        let bgra: [UInt8] = [3, 2, 1, 0]  // ARGB -> BGRA
        if type == kvImage420Yp8_CbCr8 {
            guard let y = CVPixelBufferGetBaseAddressOfPlane(src, 0), let c = CVPixelBufferGetBaseAddressOfPlane(src, 1) else { return false }
            var yb = vImage_Buffer(data: y, height: h, width: w, rowBytes: CVPixelBufferGetBytesPerRowOfPlane(src, 0))
            var cb = vImage_Buffer(data: c, height: h / 2, width: w / 2, rowBytes: CVPixelBufferGetBytesPerRowOfPlane(src, 1))
            return vImageConvert_420Yp8_CbCr8ToARGB8888(&yb, &cb, &out, &info, bgra, 255, vImage_Flags(kvImageNoFlags)) == kvImageNoError
        }
        guard let s = CVPixelBufferGetBaseAddress(src) else { return false }
        var sb = vImage_Buffer(data: s, height: h, width: w, rowBytes: CVPixelBufferGetBytesPerRow(src))
        let r = type == kvImage422YpCbYpCr8
            ? vImageConvert_422YpCbYpCr8ToARGB8888(&sb, &out, &info, bgra, 255, vImage_Flags(kvImageNoFlags))
            : vImageConvert_422CbYpCrYp8ToARGB8888(&sb, &out, &info, bgra, 255, vImage_Flags(kvImageNoFlags))
        return r == kvImageNoError
    }

    private func interpolate(srcBGRA: CVPixelBuffer, targetW: Int, targetH: Int, factor: Int,
                             pool: CVPixelBufferPool) -> (frames: [CVPixelBuffer], ms: Double)? {
        let rowBytes = targetW * 4
        let slotBytes = rowBytes * targetH

        lock.lock()
        let inFD = stdinFD
        let outFD = stdoutFD
        let frames = shared
        let shouldReset = pendingReset
        pendingReset = false
        lock.unlock()
        guard inFD >= 0, outFD >= 0, let frames, frames.size >= slotBytes * factor else { return nil }

        let t0 = CACurrentMediaTime()
        guard Self.copyRows(from: srcBGRA, to: frames.base, rowBytes: rowBytes, rows: targetH) else { return nil }

        // 'r' drops the previous frame so nothing is generated across a discontinuity; 'f' submits the input slot.
        var commands: [UInt8] = shouldReset ? [UInt8(ascii: "r"), UInt8(ascii: "f")] : [UInt8(ascii: "f")]
        var answer: UInt8 = 0
        guard Self.writeAll(inFD, &commands, commands.count), Self.readAll(outFD, &answer, 1) else {
            stop()
            return nil
        }
        // 0: first frame of a pair, nothing generated yet.
        guard answer == 1 else { return ([], 0) }

        var produced: [CVPixelBuffer] = []
        produced.reserveCapacity(factor - 1)
        for k in 0..<(factor - 1) {
            guard let outPB = makeBuffer(pool),
                  Self.copyRows(from: frames.base + slotBytes * (k + 1), to: outPB, rowBytes: rowBytes, rows: targetH)
            else { return nil }
            produced.append(outPB)
        }
        withExtendedLifetime(frames) {}

        let elapsedMs = (CACurrentMediaTime() - t0) * 1000
        return (produced, elapsedMs)
    }

    // MARK: - Private

    /// Restarts the worker when its physical footprint passes `footprintLimitBytes`.
    /// The next frame respawns it and primes a fresh window, so output pauses for one frame pair.
    private func recycleIfLeaking() {
        framesSinceCheck += 1
        guard framesSinceCheck >= Self.footprintCheckInterval else { return }
        framesSinceCheck = 0
        lock.lock()
        let pid = process?.isRunning == true ? process?.processIdentifier : nil
        lock.unlock()
        guard let pid, let footprint = Self.physicalFootprint(pid: pid),
              footprint > Self.footprintLimitBytes else { return }
        NSLog("Seis: recycling vfg-stream (footprint %llu MB)", footprint / (1024 * 1024))
        stop()
    }

    private static func physicalFootprint(pid: pid_t) -> UInt64? {
        var info = rusage_info_v4()
        let rc = withUnsafeMutablePointer(to: &info) { ptr in
            ptr.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) {
                proc_pid_rusage(pid, RUSAGE_INFO_V4, $0)
            }
        }
        return rc == 0 ? info.ri_phys_footprint : nil
    }

    private func ensureRunning(key: String, w: Int, h: Int, factor: Int,
                               runtimePath: String, weightsPath: String) -> Bool {
        lock.lock()
        if sessionKey == key, let proc = process, proc.isRunning, stdinFD >= 0, stdoutFD >= 0 {
            lock.unlock()
            return true
        }
        lock.unlock()

        stop()

        // One BGRA input slot followed by factor-1 BGRA output slots.
        guard let frames = SharedFrames(size: w * h * 4 * factor) else { return false }

        let inPipe = Pipe()
        let outPipe = Pipe()
        let errPipe = Pipe()

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: runtimePath)
        proc.currentDirectoryURL = URL(fileURLWithPath: runtimePath).deletingLastPathComponent()
        proc.arguments = [
            "framegen-stream",
            "--weights", weightsPath,
            "--width", "\(w)",
            "--height", "\(h)",
            "--factor", "\(factor)",
            "--precision", "float16",
            "--shm", frames.path,
        ]
        proc.standardInput = inPipe
        proc.standardOutput = outPipe
        proc.standardError = errPipe

        // Ignore SIGPIPE so a broken pipe never crashes the app.
        signal(SIGPIPE, SIG_IGN)

        do {
            try proc.run()
        } catch {
            return false
        }

        // Duplicate FDs so closing Pipes doesn't race with read/write, and drain stderr asynchronously.
        let dupIn = dup(inPipe.fileHandleForWriting.fileDescriptor)
        let dupOut = dup(outPipe.fileHandleForReading.fileDescriptor)
        inPipe.fileHandleForWriting.closeFile()
        outPipe.fileHandleForReading.closeFile()

        let errFH = errPipe.fileHandleForReading
        DispatchQueue.global(qos: .utility).async {
            while !errFH.availableData.isEmpty {}
        }

        guard dupIn >= 0, dupOut >= 0 else {
            if dupIn >= 0 { Darwin.close(dupIn) }
            if dupOut >= 0 { Darwin.close(dupOut) }
            proc.terminate()
            return false
        }

        lock.lock()
        process = proc
        stdinFD = dupIn
        stdoutFD = dupOut
        shared = frames
        sessionKey = key
        pendingReset = false
        lock.unlock()
        return true
    }

    private func ensureFullRangeSrcPool(w: Int, h: Int) -> CVPixelBufferPool? {
        let key = "\(w)x\(h)"
        if key == fullRangeSrcPoolKey, let fullRangeSrcPool { return fullRangeSrcPool }
        fullRangeSrcPoolKey = key
        let attrs: [String: Any] = [
            kCVPixelBufferWidthKey as String: w,
            kCVPixelBufferHeightKey as String: h,
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
            kCVPixelBufferMetalCompatibilityKey as String: true,
        ]
        var pool: CVPixelBufferPool?
        CVPixelBufferPoolCreate(nil, nil, attrs as CFDictionary, &pool)
        fullRangeSrcPool = pool
        return pool
    }

    private func ensureBGRAPool(w: Int, h: Int) -> CVPixelBufferPool? {
        let key = "\(w)x\(h)"
        if key == bgraPoolKey, let bgraPool { return bgraPool }
        bgraPoolKey = key
        let attrs: [String: Any] = [
            kCVPixelBufferWidthKey as String: w,
            kCVPixelBufferHeightKey as String: h,
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
            kCVPixelBufferMetalCompatibilityKey as String: true,
        ]
        var pool: CVPixelBufferPool?
        CVPixelBufferPoolCreate(nil, nil, attrs as CFDictionary, &pool)
        bgraPool = pool
        return pool
    }

    private func makeBuffer(_ pool: CVPixelBufferPool) -> CVPixelBuffer? {
        var pb: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pb)
        return pb
    }

    /// Copies a BGRA pixel buffer into a packed `rowBytes`-stride slot.
    private static func copyRows(from pb: CVPixelBuffer, to dst: UnsafeMutableRawPointer, rowBytes: Int, rows: Int) -> Bool {
        CVPixelBufferLockBaseAddress(pb, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pb, .readOnly) }
        guard let src = CVPixelBufferGetBaseAddress(pb), CVPixelBufferGetHeight(pb) == rows,
              CVPixelBufferGetWidth(pb) * 4 == rowBytes else { return false }
        let stride = CVPixelBufferGetBytesPerRow(pb)
        if stride == rowBytes {
            memcpy(dst, src, rowBytes * rows)
        } else {
            for y in 0..<rows { memcpy(dst + y * rowBytes, src + y * stride, rowBytes) }
        }
        return true
    }

    /// Copies a packed `rowBytes`-stride slot into a BGRA pixel buffer.
    private static func copyRows(from src: UnsafeMutableRawPointer, to pb: CVPixelBuffer, rowBytes: Int, rows: Int) -> Bool {
        CVPixelBufferLockBaseAddress(pb, [])
        defer { CVPixelBufferUnlockBaseAddress(pb, []) }
        guard let dst = CVPixelBufferGetBaseAddress(pb), CVPixelBufferGetHeight(pb) == rows,
              CVPixelBufferGetWidth(pb) * 4 == rowBytes else { return false }
        let stride = CVPixelBufferGetBytesPerRow(pb)
        if stride == rowBytes {
            memcpy(dst, src, rowBytes * rows)
        } else {
            for y in 0..<rows { memcpy(dst + y * stride, src + y * rowBytes, rowBytes) }
        }
        return true
    }

    private static func writeAll(_ fd: Int32, _ ptr: UnsafeRawPointer, _ count: Int) -> Bool {
        var offset = 0
        while offset < count {
            let n = Darwin.write(fd, ptr.advanced(by: offset), count - offset)
            if n < 0 {
                if errno == EINTR { continue }
                return false
            }
            if n == 0 { return false }
            offset += n
        }
        return true
    }

    private static func readAll(_ fd: Int32, _ ptr: UnsafeMutableRawPointer, _ count: Int) -> Bool {
        var offset = 0
        while offset < count {
            let n = Darwin.read(fd, ptr.advanced(by: offset), count - offset)
            if n < 0 {
                if errno == EINTR { continue }
                return false
            }
            if n == 0 { return false }
            offset += n
        }
        return true
    }
}
