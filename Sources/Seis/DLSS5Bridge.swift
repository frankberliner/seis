import Foundation
import CoreVideo
import VideoToolbox
import QuartzCore
import Darwin

enum DLSS5NetworkSize: Int, CaseIterable, Identifiable {
    case p640 = 640
    case p960 = 960
    case p1280 = 1280

    var id: Int { rawValue }
    var title: String {
        switch self {
        case .p640: "640p"
        case .p960: "960p"
        case .p1280: "1280p"
        }
    }
}

enum DLSS5Mode: Int, CaseIterable, Identifiable {
    case singleFrame = 1
    case temporal = 2

    var id: Int { rawValue }
    var title: String {
        switch self {
        case .singleFrame: "Single Frame"
        case .temporal: "Temporal"
        }
    }
}

struct DLSS5Config: Equatable {
    var enabled = false
    var networkSize: DLSS5NetworkSize = .p640
    var mode: DLSS5Mode = .singleFrame
    var intensity: Float = 1.0
    var matchedResidual = true
}

enum DLSS5State: Equatable {
    case stopped
    case starting
    case ready
    case failed(String)

    var label: String {
        switch self {
        case .stopped: "Off"
        case .starting: "Loading model…"
        case .ready: "Active"
        case .failed(let msg): "Error: \(msg)"
        }
    }
}

/// Manages the embedded `mlxdlss game-server` process and binary loopback socket
/// (`DLM1` 64-byte header + native `BGRA8` pixel payload) for live DLSS 5 Neural Rendering.
final class DLSS5Bridge: @unchecked Sendable {
    private let lock = NSLock()
    private let lifecycleQueue = DispatchQueue(label: "seis.dlss5.lifecycle", qos: .userInitiated)
    private var process: Process?
    private var sockFD: Int32 = -1
    private var logDir: URL?
    private var currentRuntimePath = ""
    private var currentModelPath = ""
    private var sequence: UInt32 = 0
    private var needsReset = true
    private var _state: DLSS5State = .stopped
    private var activePort: UInt16 = 0

    // Pixel format helpers (used only from `Processor.queue`).
    private var transfer: VTPixelTransferSession?
    private var bgraPool: CVPixelBufferPool?
    private var bgraPoolKey = ""
    private var scratchIn = Data()
    private var scratchOut = Data()

    var state: DLSS5State {
        lock.lock()
        defer { lock.unlock() }
        return _state
    }

    init() {
        VTPixelTransferSessionCreate(allocator: nil, pixelTransferSessionOut: &transfer)
    }

    deinit {
        stop()
    }

    /// Starts the local `mlxdlss game-server` daemon asynchronously if not already running.
    func ensureStarted(runtimePath: String, modelPath: String) {
        lock.lock()
        let samePaths = (currentRuntimePath == runtimePath && currentModelPath == modelPath)
        if samePaths && (_state == .starting || _state == .ready) {
            lock.unlock()
            return
        }
        _state = .starting
        currentRuntimePath = runtimePath
        currentModelPath = modelPath
        lock.unlock()

        lifecycleQueue.async { [weak self] in
            self?.launchServer(runtimePath: runtimePath, modelPath: modelPath)
        }
    }

    /// Synchronously starts and connects (intended for tests or blocking warm-up).
    @discardableResult
    func startSync(runtimePath: String, modelPath: String, timeout: TimeInterval = 20) -> Bool {
        ensureStarted(runtimePath: runtimePath, modelPath: modelPath)
        let deadline = CACurrentMediaTime() + timeout
        while CACurrentMediaTime() < deadline {
            switch state {
            case .ready: return true
            case .failed, .stopped: return false
            case .starting: Thread.sleep(forTimeInterval: 0.05)
            }
        }
        return state == .ready
    }

    /// Stops the `mlxdlss` child process and closes the socket cleanly.
    func stop() {
        lock.lock()
        let fd = sockFD
        sockFD = -1
        let proc = process
        process = nil
        let dir = logDir
        logDir = nil
        _state = .stopped
        needsReset = true
        activePort = 0
        lock.unlock()

        if fd >= 0 { Darwin.close(fd) }
        if let proc {
            if proc.isRunning {
                proc.terminate()
                let deadline = CACurrentMediaTime() + 0.6
                while proc.isRunning && CACurrentMediaTime() < deadline {
                    Thread.sleep(forTimeInterval: 0.02)
                }
                if proc.isRunning {
                    kill(proc.processIdentifier, SIGKILL)
                }
            }
        }
        if let dir {
            try? FileManager.default.removeItem(at: dir)
        }
    }

    func resetHistory() {
        lock.lock()
        needsReset = true
        lock.unlock()
    }

    /// Enhances a single capture frame via `mlxdlss game-server`.
    /// Returns `nil` immediately while the daemon is still starting or if an error occurs (caller passes original through).
    func processFrame(_ input: CVPixelBuffer, config: DLSS5Config) -> (buffer: CVPixelBuffer, ms: Double)? {
        lock.lock()
        guard _state == .ready, sockFD >= 0 else {
            lock.unlock()
            return nil
        }
        let fd = sockFD
        let seq = sequence
        sequence &+= 1
        let doReset = needsReset
        needsReset = false
        lock.unlock()

        let w = CVPixelBufferGetWidth(input)
        let h = CVPixelBufferGetHeight(input)
        guard w >= 64, h >= 64, w <= 7680, h <= 4320,
              let pool = ensureBGRAPool(w: w, h: h)
        else { return nil }

        // Ensure BGRA8 source buffer.
        let srcBGRA: CVPixelBuffer
        if CVPixelBufferGetPixelFormatType(input) == kCVPixelFormatType_32BGRA {
            srcBGRA = input
        } else {
            guard let transfer, let converted = makeBuffer(pool) else { return nil }
            CVBufferPropagateAttachments(input, converted)
            guard VTPixelTransferSessionTransferImage(transfer, from: input, to: converted) == noErr else { return nil }
            srcBGRA = converted
        }

        let payloadBytes = w * h * 4
        if scratchIn.count != payloadBytes { scratchIn = Data(count: payloadBytes) }
        if scratchOut.count != payloadBytes { scratchOut = Data(count: payloadBytes) }

        // Pack BGRA rows tightly into scratchIn.
        CVPixelBufferLockBaseAddress(srcBGRA, .readOnly)
        guard let srcBase = CVPixelBufferGetBaseAddress(srcBGRA) else {
            CVPixelBufferUnlockBaseAddress(srcBGRA, .readOnly)
            return nil
        }
        let srcStride = CVPixelBufferGetBytesPerRow(srcBGRA)
        let rowBytes = w * 4
        scratchIn.withUnsafeMutableBytes { dst in
            guard let dstPtr = dst.baseAddress else { return }
            if srcStride == rowBytes {
                memcpy(dstPtr, srcBase, payloadBytes)
            } else {
                for y in 0..<h {
                    memcpy(dstPtr.advanced(by: y * rowBytes), srcBase.advanced(by: y * srcStride), rowBytes)
                }
            }
        }
        CVPixelBufferUnlockBaseAddress(srcBGRA, .readOnly)

        // Build 64-byte DLM1 header matching Mappsnet7/DLSSMac GameServerCommand.swift.
        var words = [UInt32](repeating: 0, count: 16)
        words[0] = 0x314D4C44 // "DLM1"
        words[1] = 1          // protocol version 1
        words[2] = seq
        words[3] = UInt32(w)
        words[4] = UInt32(h)
        words[5] = 87         // DXGI_FORMAT_B8G8R8A8_UNORM (native macOS BGRA8)
        words[6] = UInt32(payloadBytes)
        words[7] = UInt32(config.mode.rawValue) // 1 = first-frame, 2 = temporal
        var flags: UInt32 = 0
        if doReset { flags |= 1 }
        if config.matchedResidual { flags |= 8 } // full-res sharpness via residual composite
        words[8] = flags
        words[9] = UInt32(config.networkSize.rawValue) // 640 / 960 / 1280
        words[10] = 0
        words[11] = 0 // default neutral style
        words[12] = 1000 // tone = 1.0
        words[13] = 1000 // structure = 1.0
        words[14] = UInt32(max(0, min(2000, Int((config.intensity * 1000).rounded()))))
        words[15] = 0

        let t0 = CACurrentMediaTime()
        let headerOK = words.withUnsafeBytes { raw in
            Self.writeAll(fd, raw.baseAddress!, 64)
        }
        guard headerOK,
              scratchIn.withUnsafeBytes({ raw in Self.writeAll(fd, raw.baseAddress!, payloadBytes) })
        else {
            handleIOFailure("Socket write error")
            return nil
        }

        var replyWords = [UInt32](repeating: 0, count: 16)
        let replyHeaderOK = replyWords.withUnsafeMutableBytes { raw in
            Self.readAll(fd, raw.baseAddress!, 64)
        }
        guard replyHeaderOK else {
            handleIOFailure("Server did not respond")
            return nil
        }

        if replyWords[0] == 0x454D4C44 { // "DLME" error packet
            let errLen = min(Int(replyWords[6]), 2048)
            var errData = Data(count: errLen)
            if errLen > 0 {
                _ = errData.withUnsafeMutableBytes { Self.readAll(fd, $0.baseAddress!, errLen) }
            }
            let msg = String(data: errData, encoding: .utf8) ?? "DLSS 5 error"
            handleIOFailure(msg)
            return nil
        }

        guard replyWords[0] == 0x314D4C44, Int(replyWords[6]) == payloadBytes else {
            handleIOFailure("Invalid response packet")
            return nil
        }

        let replyBodyOK = scratchOut.withUnsafeMutableBytes { raw in
            Self.readAll(fd, raw.baseAddress!, payloadBytes)
        }
        guard replyBodyOK else {
            handleIOFailure("Incomplete frame data")
            return nil
        }

        let elapsedMs = (CACurrentMediaTime() - t0) * 1000

        guard let outBuf = makeBuffer(pool) else { return nil }
        CVBufferPropagateAttachments(srcBGRA, outBuf)
        CVPixelBufferLockBaseAddress(outBuf, [])
        if let dstBase = CVPixelBufferGetBaseAddress(outBuf) {
            let dstStride = CVPixelBufferGetBytesPerRow(outBuf)
            scratchOut.withUnsafeBytes { src in
                guard let srcPtr = src.baseAddress else { return }
                if dstStride == rowBytes {
                    memcpy(dstBase, srcPtr, payloadBytes)
                } else {
                    for y in 0..<h {
                        memcpy(dstBase.advanced(by: y * dstStride), srcPtr.advanced(by: y * rowBytes), rowBytes)
                    }
                }
            }
        }
        CVPixelBufferUnlockBaseAddress(outBuf, [])
        return (outBuf, elapsedMs)
    }

    // MARK: - Server Process Management

    private func launchServer(runtimePath: String, modelPath: String) {
        // Tear down any previous instance first.
        lock.lock()
        let oldFD = sockFD; sockFD = -1
        let oldProc = process; process = nil
        let oldDir = logDir; logDir = nil
        lock.unlock()
        if oldFD >= 0 { Darwin.close(oldFD) }
        if let oldProc, oldProc.isRunning { oldProc.terminate() }
        if let oldDir { try? FileManager.default.removeItem(at: oldDir) }

        guard let port = Self.findFreePort() else {
            setState(.failed("No free local port found"))
            return
        }

        let tmpLog = FileManager.default.temporaryDirectory
            .appendingPathComponent("seis-dlss5-\(getpid())-\(port)", isDirectory: true)
        try? FileManager.default.createDirectory(at: tmpLog, withIntermediateDirectories: true)

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: runtimePath)
        proc.currentDirectoryURL = URL(fileURLWithPath: runtimePath).deletingLastPathComponent()
        proc.arguments = ["game-server", modelPath, "--port", "\(port)", "--log", tmpLog.path]

        let stderrPipe = Pipe()
        proc.standardError = stderrPipe
        proc.standardOutput = FileHandle.nullDevice

        do {
            try proc.run()
        } catch {
            try? FileManager.default.removeItem(at: tmpLog)
            setState(.failed("Failed to launch mlxdlss: \(error.localizedDescription)"))
            return
        }

        lock.lock()
        if _state == .stopped {
            // Cancelled while starting.
            lock.unlock()
            proc.terminate()
            try? FileManager.default.removeItem(at: tmpLog)
            return
        }
        process = proc
        logDir = tmpLog
        activePort = port
        lock.unlock()

        // Wait for "Native game bridge ready:" on stderr (or process exit / timeout).
        let readySem = DispatchSemaphore(value: 0)
        let readyLock = NSLock()
        var isReady = false
        var lastErrorLine = ""

        let fh = stderrPipe.fileHandleForReading
        DispatchQueue.global(qos: .utility).async {
            var acc = Data()
            while true {
                let chunk = fh.availableData
                if chunk.isEmpty { break }
                acc.append(chunk)
                if let text = String(data: acc, encoding: .utf8) {
                    if text.contains("Native game bridge ready:") {
                        readyLock.lock()
                        let already = isReady
                        isReady = true
                        readyLock.unlock()
                        if !already { readySem.signal() }
                    } else if let line = text.split(separator: "\n").last {
                        readyLock.lock()
                        lastErrorLine = String(line)
                        readyLock.unlock()
                    }
                    if acc.count > 8192 { acc.removeFirst(acc.count - 4096) }
                }
            }
            readyLock.lock()
            let already = isReady
            readyLock.unlock()
            if !already { readySem.signal() }
        }

        _ = readySem.wait(timeout: .now() + 15)

        readyLock.lock()
        let becameReady = isReady
        let errLine = lastErrorLine
        readyLock.unlock()

        guard becameReady, proc.isRunning else {
            let reason = errLine.isEmpty ? "mlxdlss timed out" : errLine
            stop()
            setState(.failed(reason))
            return
        }

        guard let fd = Self.connectLoopback(port: port) else {
            stop()
            setState(.failed("Could not connect to 127.0.0.1:\(port)"))
            return
        }

        lock.lock()
        if _state == .stopped {
            lock.unlock()
            Darwin.close(fd)
            return
        }
        sockFD = fd
        needsReset = true
        _state = .ready
        lock.unlock()
    }

    private func handleIOFailure(_ message: String) {
        lock.lock()
        let fd = sockFD
        sockFD = -1
        let runtime = currentRuntimePath
        let model = currentModelPath
        let wasRunning = (_state == .ready)
        if wasRunning { _state = .failed(message) }
        lock.unlock()
        if fd >= 0 { Darwin.close(fd) }

        // Try reconnecting once if the server process is still alive.
        if wasRunning, !runtime.isEmpty, !model.isEmpty {
            lifecycleQueue.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                guard let self else { return }
                self.lock.lock()
                let alive = self.process?.isRunning ?? false
                let port = self.activePort
                let shouldRetry = (self._state != .stopped)
                self.lock.unlock()
                guard shouldRetry else { return }
                if alive, port > 0, let newFD = Self.connectLoopback(port: port) {
                    self.lock.lock()
                    if self._state != .stopped {
                        self.sockFD = newFD
                        self.needsReset = true
                        self._state = .ready
                        self.lock.unlock()
                        return
                    }
                    self.lock.unlock()
                    Darwin.close(newFD)
                }
            }
        }
    }

    private func setState(_ newState: DLSS5State) {
        lock.lock()
        _state = newState
        lock.unlock()
    }

    // MARK: - Buffers & Socket Helpers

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

    private static func findFreePort() -> UInt16? {
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        guard fd >= 0 else { return nil }
        defer { Darwin.close(fd) }
        var addr = sockaddr_in()
        addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_addr.s_addr = inet_addr("127.0.0.1")
        addr.sin_port = 0
        let bound = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                Darwin.bind(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard bound == 0 else { return nil }
        var len = socklen_t(MemoryLayout<sockaddr_in>.size)
        let got = withUnsafeMutablePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                getsockname(fd, $0, &len)
            }
        }
        guard got == 0 else { return nil }
        return UInt16(bigEndian: addr.sin_port)
    }

    private static func connectLoopback(port: UInt16) -> Int32? {
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        guard fd >= 0 else { return nil }
        var yes: Int32 = 1
        setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &yes, socklen_t(MemoryLayout.size(ofValue: yes)))
        setsockopt(fd, IPPROTO_TCP, TCP_NODELAY, &yes, socklen_t(MemoryLayout.size(ofValue: yes)))
        var timeout = timeval(tv_sec: 15, tv_usec: 0)
        setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &timeout, socklen_t(MemoryLayout<timeval>.size))
        setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &timeout, socklen_t(MemoryLayout<timeval>.size))

        var addr = sockaddr_in()
        addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_addr.s_addr = inet_addr("127.0.0.1")
        addr.sin_port = port.bigEndian

        let rc = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                Darwin.connect(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard rc == 0 else {
            Darwin.close(fd)
            return nil
        }
        return fd
    }

    private static func writeAll(_ fd: Int32, _ ptr: UnsafeRawPointer, _ count: Int) -> Bool {
        var offset = 0
        while offset < count {
            let n = Darwin.send(fd, ptr.advanced(by: offset), count - offset, 0)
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
            let n = Darwin.recv(fd, ptr.advanced(by: offset), count - offset, 0)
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
