import AVFoundation
import CoreMediaIO
import CoreMediaIO.CMIOSampleBuffer
import QuartzCore
import os

struct FormatOption: Identifiable, Hashable {
    let id: String
    let width: Int
    let height: Int
    let fps: Int
    let codec: String
    /// Latency preference of the pixel format (higher = closer to what the card sends natively).
    var rank = 1
    /// True for the native pixel-exact resolution option of a ScreenCaptureKit display or window.
    var isNative = false
    var label: String { "\(width)×\(height) · \(fps) fps · \(codec)" }

    /// "1080p · 1920×1080" for 16:9, otherwise just the dimensions (prefixed with "Native · " for native SCK sources).
    var resolutionLabel: String {
        let base = width * 9 == height * 16 ? "\(height)p · \(width)×\(height)" : "\(width)×\(height)"
        return isNative ? "Native · \(base)" : base
    }
    /// "1080p · 60 fps", compact enough for the control bar.
    var shortLabel: String {
        (width * 9 == height * 16 ? "\(height)p" : "\(width)×\(height)") + " · \(fps) fps"
    }
    var codecLabel: String {
        rank >= 2 ? "\(codec) · raw" : rank == 0 ? "\(codec) · compressed" : codec
    }
}

enum CaptureBackend: Equatable {
    case avFoundation
    case coreMediaIO
}

enum CaptureError: LocalizedError {
    case cannotAddInput
    var errorDescription: String? { "Could not add device to session. Another application may be using it." }
}

enum CoreMediaIOError: LocalizedError, Equatable {
    case deviceNotFound(String)
    case noVideoInputStream
    case unsupportedFormat(String)
    case configurationFailed(OSStatus)
    case bufferQueueFailed(OSStatus)
    case startStreamFailed(OSStatus)

    var errorDescription: String? {
        switch self {
        case .deviceNotFound(let uid):
            return "CMIO device not found (\(uid))."
        case .noVideoInputStream:
            return "No suitable video input stream found on CMIO device."
        case .unsupportedFormat(let detail):
            return "Unsupported CMIO raw video format (\(detail))."
        case .configurationFailed(let status):
            return "Failed to configure CMIO stream format (OSStatus \(status))."
        case .bufferQueueFailed(let status):
            return "Failed to create CMIO buffer queue (OSStatus \(status))."
        case .startStreamFailed(let status):
            return "Failed to start CMIO stream (OSStatus \(status))."
        }
    }
}

/// Experimental direct CoreMediaIO capture backend that reads raw pixel buffers straight from `CMIOStream`'s
/// `CMSimpleQueue`, bypassing `AVCaptureSession` graph/output overhead.
final class CoreMediaIOCapture: @unchecked Sendable {
    struct ParsedFormatID: Equatable {
        let width: Int
        let height: Int
        let fps: Int
        let codec: String?

        static func parse(_ id: String?) -> ParsedFormatID? {
            guard let id, !id.isEmpty else { return nil }
            let colonParts = id.split(separator: ":", maxSplits: 1).map(String.init)
            let base = colonParts[0]
            let codec = colonParts.count > 1 && !colonParts[1].isEmpty ? colonParts[1] : nil
            let atParts = base.split(separator: "@", maxSplits: 1)
            guard atParts.count == 2, let fps = Int(atParts[1]), fps > 0 else { return nil }
            let dimParts = atParts[0].split(separator: "x", maxSplits: 1)
            guard dimParts.count == 2,
                  let w = Int(dimParts[0]), w > 0,
                  let h = Int(dimParts[1]), h > 0 else { return nil }
            return ParsedFormatID(width: w, height: h, fps: fps, codec: codec)
        }
    }

    struct FormatCandidate {
        let description: CMFormatDescription
        let width: Int
        let height: Int
        let subType: FourCharCode
        let frameRateRanges: [AudioValueRange]
    }

    /// Uncompressed pixel formats that `Processor` and `Renderer` consume directly with zero extra decode.
    static let supportedPixelFormats: Set<OSType> = [
        kCVPixelFormatType_422YpCbCr8_yuvs,
        kCVPixelFormatType_422YpCbCr8,
        kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
        kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
        kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange,
        kCVPixelFormatType_420YpCbCr10BiPlanarFullRange,
        kCVPixelFormatType_32BGRA,
    ]

    private final class CallbackContext {
        let lock = NSLock()
        var active = true
        var queue: CMSimpleQueue?
        var streamClock: CMClock?
        var onFrame: ((CVPixelBuffer, CFTimeInterval) -> Void)?
        var onDrop: (() -> Void)?

        init(streamClock: CMClock?,
             onFrame: @escaping (CVPixelBuffer, CFTimeInterval) -> Void,
             onDrop: @escaping () -> Void) {
            self.streamClock = streamClock
            self.onFrame = onFrame
            self.onDrop = onDrop
        }

        func handleQueueAltered() {
            lock.lock()
            guard active, let queue else {
                if let queue {
                    _ = CoreMediaIOCapture.drainAndDiscardAll(from: queue)
                }
                lock.unlock()
                return
            }
            let (newest, dropped) = CoreMediaIOCapture.drainLatest(from: queue)
            let clock = streamClock
            let frameHandler = onFrame
            let dropHandler = onDrop
            lock.unlock()

            if dropped > 0, let dropHandler {
                for _ in 0..<dropped { dropHandler() }
            }
            guard let newest, let pb = CMSampleBufferGetImageBuffer(newest) else { return }
            let captureTime = CoreMediaIOCapture.captureTimestamp(for: newest, streamClock: clock)
            frameHandler?(pb, captureTime)
        }

        func deactivateAndClearHandlers() {
            lock.lock()
            active = false
            onFrame = nil
            onDrop = nil
            streamClock = nil
            lock.unlock()
        }

        func drainAndReleaseQueue() {
            lock.lock()
            if let queue {
                _ = CoreMediaIOCapture.drainAndDiscardAll(from: queue)
            }
            queue = nil
            lock.unlock()
        }
    }

    private struct ActiveStream {
        let deviceID: CMIODeviceID
        let streamID: CMIOStreamID
        let context: CallbackContext
        let unmanagedContext: Unmanaged<CallbackContext>
    }

    private let stateLock = NSLock()
    private var activeStream: ActiveStream?

    var isRunning: Bool {
        stateLock.lock()
        defer { stateLock.unlock() }
        return activeStream != nil
    }

    deinit {
        stop()
    }

    // MARK: - C Callback

    private static let queueAlteredCallback: @convention(c) (CMIOStreamID, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void = { _, _, refCon in
        guard let refCon else { return }
        let context = Unmanaged<CallbackContext>.fromOpaque(refCon).takeUnretainedValue()
        context.handleQueueAltered()
    }

    // MARK: - Device & Stream Enumeration

    static func propertyAddress(_ selector: Int,
                                scope: Int = kCMIOObjectPropertyScopeGlobal,
                                element: Int = kCMIOObjectPropertyElementMain) -> CMIOObjectPropertyAddress {
        CMIOObjectPropertyAddress(
            mSelector: CMIOObjectPropertySelector(selector),
            mScope: CMIOObjectPropertyScope(scope),
            mElement: CMIOObjectPropertyElement(element)
        )
    }

    static func allDevices() -> [CMIODeviceID] {
        var addr = propertyAddress(kCMIOHardwarePropertyDevices)
        var dataSize: UInt32 = 0
        guard CMIOObjectGetPropertyDataSize(CMIOObjectID(kCMIOObjectSystemObject), &addr, 0, nil, &dataSize) == kCMIOHardwareNoError,
              dataSize >= MemoryLayout<CMIODeviceID>.size else {
            return []
        }
        let count = Int(dataSize) / MemoryLayout<CMIODeviceID>.size
        var devices = [CMIODeviceID](repeating: 0, count: count)
        var used: UInt32 = 0
        let status = devices.withUnsafeMutableBytes { buf -> OSStatus in
            guard let base = buf.baseAddress else { return OSStatus(kCMIOHardwareUnspecifiedError) }
            return CMIOObjectGetPropertyData(CMIOObjectID(kCMIOObjectSystemObject), &addr, 0, nil, dataSize, &used, base)
        }
        guard status == kCMIOHardwareNoError else { return [] }
        let actualCount = min(count, Int(used) / MemoryLayout<CMIODeviceID>.size)
        return Array(devices.prefix(actualCount))
    }

    static func deviceUID(for deviceID: CMIODeviceID) -> String? {
        var addr = propertyAddress(kCMIODevicePropertyDeviceUID)
        guard CMIOObjectHasProperty(deviceID, &addr) else { return nil }
        var cfStr: Unmanaged<CFString>?
        var used: UInt32 = 0
        let status = CMIOObjectGetPropertyData(
            deviceID, &addr, 0, nil,
            UInt32(MemoryLayout<Unmanaged<CFString>?>.size), &used, &cfStr
        )
        guard status == kCMIOHardwareNoError, let uid = cfStr?.takeRetainedValue() else { return nil }
        return uid as String
    }

    static func deviceID(forUniqueID uniqueID: String) -> CMIODeviceID? {
        guard !uniqueID.isEmpty else { return nil }
        for id in allDevices() {
            if deviceUID(for: id) == uniqueID {
                return id
            }
        }
        return nil
    }

    static func inputStreams(for deviceID: CMIODeviceID) -> [CMIOStreamID] {
        let scoped = streams(for: deviceID, scope: kCMIODevicePropertyScopeInput)
        if !scoped.isEmpty { return scoped }
        return streams(for: deviceID, scope: kCMIOObjectPropertyScopeGlobal).filter { isInputStream($0) }
    }

    private static func streams(for deviceID: CMIODeviceID, scope: Int) -> [CMIOStreamID] {
        var addr = propertyAddress(kCMIODevicePropertyStreams, scope: scope)
        var dataSize: UInt32 = 0
        guard CMIOObjectGetPropertyDataSize(deviceID, &addr, 0, nil, &dataSize) == kCMIOHardwareNoError,
              dataSize >= MemoryLayout<CMIOStreamID>.size else {
            return []
        }
        let count = Int(dataSize) / MemoryLayout<CMIOStreamID>.size
        var list = [CMIOStreamID](repeating: 0, count: count)
        var used: UInt32 = 0
        let status = list.withUnsafeMutableBytes { buf -> OSStatus in
            guard let base = buf.baseAddress else { return OSStatus(kCMIOHardwareUnspecifiedError) }
            return CMIOObjectGetPropertyData(deviceID, &addr, 0, nil, dataSize, &used, base)
        }
        guard status == kCMIOHardwareNoError else { return [] }
        let actualCount = min(count, Int(used) / MemoryLayout<CMIOStreamID>.size)
        return Array(list.prefix(actualCount))
    }

    private static func isInputStream(_ streamID: CMIOStreamID) -> Bool {
        var addr = propertyAddress(kCMIOStreamPropertyDirection)
        guard CMIOObjectHasProperty(streamID, &addr) else { return true }
        var direction: UInt32 = 0
        var used: UInt32 = 0
        let status = CMIOObjectGetPropertyData(streamID, &addr, 0, nil, UInt32(MemoryLayout<UInt32>.size), &used, &direction)
        return status != kCMIOHardwareNoError || direction == 1
    }

    // MARK: - Format & Frame Rate Inspection / Selection

    static func currentFormatDescription(for streamID: CMIOStreamID) -> CMFormatDescription? {
        var addr = propertyAddress(kCMIOStreamPropertyFormatDescription)
        guard CMIOObjectHasProperty(streamID, &addr) else { return nil }
        var desc: Unmanaged<CMFormatDescription>?
        var used: UInt32 = 0
        let status = CMIOObjectGetPropertyData(
            streamID, &addr, 0, nil,
            UInt32(MemoryLayout<Unmanaged<CMFormatDescription>?>.size), &used, &desc
        )
        guard status == kCMIOHardwareNoError else { return nil }
        return desc?.takeRetainedValue()
    }

    static func formatDescriptions(for streamID: CMIOStreamID) -> [CMFormatDescription] {
        var addr = propertyAddress(kCMIOStreamPropertyFormatDescriptions)
        if CMIOObjectHasProperty(streamID, &addr) {
            var cfArray: Unmanaged<CFArray>?
            var used: UInt32 = 0
            let status = CMIOObjectGetPropertyData(
                streamID, &addr, 0, nil,
                UInt32(MemoryLayout<Unmanaged<CFArray>?>.size), &used, &cfArray
            )
            if status == kCMIOHardwareNoError, let array = cfArray?.takeRetainedValue() {
                let count = CFArrayGetCount(array)
                var result: [CMFormatDescription] = []
                result.reserveCapacity(count)
                let expectedTypeID = CMFormatDescriptionGetTypeID()
                for i in 0..<count {
                    guard let raw = CFArrayGetValueAtIndex(array, i) else { continue }
                    let cfObj = Unmanaged<CFTypeRef>.fromOpaque(raw).takeUnretainedValue()
                    if CFGetTypeID(cfObj) == expectedTypeID {
                        result.append(Unmanaged<CMFormatDescription>.fromOpaque(raw).takeUnretainedValue())
                    }
                }
                if !result.isEmpty { return result }
            }
        }
        return currentFormatDescription(for: streamID).map { [$0] } ?? []
    }

    static func frameRateRanges(for streamID: CMIOStreamID, format: CMFormatDescription) -> [AudioValueRange] {
        var qualPtr: UnsafeMutableRawPointer = Unmanaged.passUnretained(format).toOpaque()
        let qualSize = UInt32(MemoryLayout<UnsafeMutableRawPointer>.size)

        var rangeAddr = propertyAddress(kCMIOStreamPropertyFrameRateRanges)
        if CMIOObjectHasProperty(streamID, &rangeAddr) {
            var dataSize: UInt32 = 0
            if CMIOObjectGetPropertyDataSize(streamID, &rangeAddr, qualSize, &qualPtr, &dataSize) == kCMIOHardwareNoError,
               dataSize >= MemoryLayout<AudioValueRange>.size {
                let count = Int(dataSize) / MemoryLayout<AudioValueRange>.size
                var ranges = [AudioValueRange](repeating: AudioValueRange(mMinimum: 0, mMaximum: 0), count: count)
                var used: UInt32 = 0
                let status = ranges.withUnsafeMutableBytes { buf -> OSStatus in
                    guard let base = buf.baseAddress else { return OSStatus(kCMIOHardwareUnspecifiedError) }
                    return CMIOObjectGetPropertyData(streamID, &rangeAddr, qualSize, &qualPtr, dataSize, &used, base)
                }
                if status == kCMIOHardwareNoError {
                    let actualCount = min(count, Int(used) / MemoryLayout<AudioValueRange>.size)
                    if actualCount > 0 { return Array(ranges.prefix(actualCount)) }
                }
            }
        }

        var rateAddr = propertyAddress(kCMIOStreamPropertyFrameRates)
        if CMIOObjectHasProperty(streamID, &rateAddr) {
            var dataSize: UInt32 = 0
            if CMIOObjectGetPropertyDataSize(streamID, &rateAddr, qualSize, &qualPtr, &dataSize) == kCMIOHardwareNoError,
               dataSize >= MemoryLayout<Float64>.size {
                let count = Int(dataSize) / MemoryLayout<Float64>.size
                var rates = [Float64](repeating: 0, count: count)
                var used: UInt32 = 0
                let status = rates.withUnsafeMutableBytes { buf -> OSStatus in
                    guard let base = buf.baseAddress else { return OSStatus(kCMIOHardwareUnspecifiedError) }
                    return CMIOObjectGetPropertyData(streamID, &rateAddr, qualSize, &qualPtr, dataSize, &used, base)
                }
                if status == kCMIOHardwareNoError {
                    let actualCount = min(count, Int(used) / MemoryLayout<Float64>.size)
                    if actualCount > 0 {
                        return rates.prefix(actualCount).map { AudioValueRange(mMinimum: $0, mMaximum: $0) }
                    }
                }
            }
        }
        return []
    }

    static func currentFrameRate(for streamID: CMIOStreamID) -> Float64? {
        var addr = propertyAddress(kCMIOStreamPropertyFrameRate)
        guard CMIOObjectHasProperty(streamID, &addr) else { return nil }
        var fps: Float64 = 0
        var used: UInt32 = 0
        let status = CMIOObjectGetPropertyData(streamID, &addr, 0, nil, UInt32(MemoryLayout<Float64>.size), &used, &fps)
        return status == kCMIOHardwareNoError ? fps : nil
    }

    static func streamClock(for streamID: CMIOStreamID) -> CMClock? {
        var addr = propertyAddress(kCMIOStreamPropertyClock)
        guard CMIOObjectHasProperty(streamID, &addr) else { return nil }
        var clockRef: Unmanaged<CFTypeRef>?
        var used: UInt32 = 0
        let status = CMIOObjectGetPropertyData(
            streamID, &addr, 0, nil,
            UInt32(MemoryLayout<Unmanaged<CFTypeRef>?>.size), &used, &clockRef
        )
        guard status == kCMIOHardwareNoError, let cfClock = clockRef?.takeRetainedValue() else { return nil }
        guard CFGetTypeID(cfClock) == CMClockGetTypeID() else { return nil }
        return (cfClock as! CMClock)
    }

    /// Selects the best uncompressed renderable candidate matching `requested`, preferring native 4:2:2 (`yuvs`/`2vuy`)
    /// over NV12 (`420v`/`420f`) and avoiding MJPEG/compressed formats. Returns `nil` if no uncompressed format matches
    /// the requested resolution and FPS (triggering clean fallback to `AVCaptureSession`).
    static func selectCandidate(from candidates: [FormatCandidate],
                                requested: ParsedFormatID?) -> (description: CMFormatDescription, targetFPS: Float64?)? {
        let uncompressed = candidates.filter { supportedPixelFormats.contains($0.subType) }
        guard !uncompressed.isEmpty else { return nil }

        if let req = requested {
            let dimMatches = uncompressed.filter { $0.width == req.width && $0.height == req.height }
            guard !dimMatches.isEmpty else { return nil }

            var best: (candidate: FormatCandidate, fps: Float64, exactCodec: Int, rank: Int)?
            for cand in dimMatches {
                let matchedFPS: Float64?
                if cand.frameRateRanges.isEmpty {
                    matchedFPS = Float64(req.fps)
                } else {
                    matchedFPS = closestSupportedFPS(Double(req.fps), in: cand.frameRateRanges)
                }
                guard let fps = matchedFPS else { continue }
                let exactCodec = (req.codec != nil && CaptureSource.codecName(cand.subType) == req.codec) ? 1 : 0
                let r = CaptureSource.rank(cand.subType)
                if let cur = best {
                    if (exactCodec, r) > (cur.exactCodec, cur.rank) {
                        best = (cand, fps, exactCodec, r)
                    }
                } else {
                    best = (cand, fps, exactCodec, r)
                }
            }
            guard let best else { return nil }
            return (best.candidate.description, best.fps)
        }

        var best: (candidate: FormatCandidate, maxFPS: Float64, area: Int, rank: Int)?
        for cand in uncompressed {
            let area = cand.width * cand.height
            let maxFPS = cand.frameRateRanges.map(\.mMaximum).max() ?? 0
            let r = CaptureSource.rank(cand.subType)
            if let cur = best {
                if (area, Int(maxFPS.rounded()), r) > (cur.area, Int(cur.maxFPS.rounded()), cur.rank) {
                    best = (cand, maxFPS, area, r)
                }
            } else {
                best = (cand, maxFPS, area, r)
            }
        }
        guard let best else { return nil }
        return (best.candidate.description, best.maxFPS > 0 ? best.maxFPS : nil)
    }

    private static func closestSupportedFPS(_ target: Double, in ranges: [AudioValueRange]) -> Float64? {
        var bestFPS: Float64?
        var bestDelta = Double.greatestFiniteMagnitude
        for range in ranges {
            if target >= range.mMinimum - 0.5 && target <= range.mMaximum + 0.5 {
                let clamped = min(max(target, range.mMinimum), range.mMaximum)
                let delta = abs(clamped - target)
                if delta < bestDelta {
                    bestDelta = delta
                    bestFPS = clamped
                }
            }
        }
        return bestFPS
    }

    private static func isPropertySettable(_ objectID: CMIOObjectID, address: inout CMIOObjectPropertyAddress) -> Bool {
        var settable: DarwinBoolean = false
        let status = CMIOObjectIsPropertySettable(objectID, &address, &settable)
        return status == kCMIOHardwareNoError && settable.boolValue
    }

    // MARK: - Queue Draining & Timestamp Conversion

    /// Drains every sample buffer currently in `queue`, releasing all older ones via ARC and returning only the newest.
    static func drainLatest(from queue: CMSimpleQueue) -> (newest: CMSampleBuffer?, dropped: Int) {
        var newest: CMSampleBuffer?
        var dropped = 0
        while let raw = CMSimpleQueueDequeue(queue) {
            let sb = Unmanaged<CMSampleBuffer>.fromOpaque(raw).takeRetainedValue()
            if newest != nil { dropped += 1 }
            newest = sb
        }
        return (newest, dropped)
    }

    @discardableResult
    static func drainAndDiscardAll(from queue: CMSimpleQueue) -> Int {
        var count = 0
        while let raw = CMSimpleQueueDequeue(queue) {
            _ = Unmanaged<CMSampleBuffer>.fromOpaque(raw).takeRetainedValue()
            count += 1
        }
        return count
    }

    /// Computes frame capture timestamp in `CACurrentMediaTime()` (host clock) seconds, matching
    /// `AVCaptureVideoDataOutput`'s `synchronizationClock -> CMClockGetHostTimeClock()` conversion.
    static func captureTimestamp(for sampleBuffer: CMSampleBuffer,
                                 streamClock: CMClock?,
                                 now: CFTimeInterval = CACurrentMediaTime()) -> CFTimeInterval {
        let pts = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
        if let streamClock, pts.isNumeric {
            let host = CMSyncConvertTime(pts, from: streamClock, to: CMClockGetHostTimeClock())
            if host.isNumeric, abs(host.seconds - now) < 1 {
                return host.seconds
            }
        }
        if pts.isNumeric, abs(pts.seconds - now) < 1 {
            return pts.seconds
        }
        if let hostTimeKey = kCMIOSampleBufferAttachmentKey_HostTime?.takeUnretainedValue(),
           let hostTimeObj = CMGetAttachment(sampleBuffer, key: hostTimeKey, attachmentModeOut: nil),
           let hostNs = (hostTimeObj as? NSNumber)?.int64Value, hostNs > 0 {
            let hostSec = Double(hostNs) * 1e-9
            if abs(hostSec - now) < 1 {
                return hostSec
            }
        }
        return now
    }

    // MARK: - Start / Stop Lifecycle

    func start(uniqueID: String,
               formatID: String?,
               onFrame: @escaping (CVPixelBuffer, CFTimeInterval) -> Void,
               onDrop: @escaping () -> Void) throws {
        stop()

        guard let deviceID = Self.deviceID(forUniqueID: uniqueID) else {
            throw CoreMediaIOError.deviceNotFound(uniqueID)
        }

        let inputStreams = Self.inputStreams(for: deviceID)
        guard let streamID = Self.pickVideoStream(from: inputStreams) else {
            throw CoreMediaIOError.noVideoInputStream
        }

        let parsedFormat = ParsedFormatID.parse(formatID)
        try configureStream(streamID, requested: parsedFormat)

        let clock = Self.streamClock(for: streamID)
        let context = CallbackContext(streamClock: clock, onFrame: onFrame, onDrop: onDrop)
        let unmanaged = Unmanaged.passRetained(context)

        var queueRef: Unmanaged<CMSimpleQueue>?
        let copyStatus = CMIOStreamCopyBufferQueue(streamID, Self.queueAlteredCallback, unmanaged.toOpaque(), &queueRef)
        guard copyStatus == kCMIOHardwareNoError, let queue = queueRef?.takeRetainedValue() else {
            context.deactivateAndClearHandlers()
            unmanaged.release()
            throw CoreMediaIOError.bufferQueueFailed(copyStatus)
        }

        context.lock.lock()
        context.queue = queue
        context.lock.unlock()

        let startStatus = CMIODeviceStartStream(deviceID, streamID)
        guard startStatus == kCMIOHardwareNoError else {
            teardown(deviceID: deviceID, streamID: streamID, context: context, unmanagedContext: unmanaged, stopStream: false)
            throw CoreMediaIOError.startStreamFailed(startStatus)
        }

        stateLock.lock()
        activeStream = ActiveStream(deviceID: deviceID, streamID: streamID, context: context, unmanagedContext: unmanaged)
        stateLock.unlock()
    }

    func stop() {
        stateLock.lock()
        let active = activeStream
        activeStream = nil
        stateLock.unlock()

        guard let active else { return }
        teardown(
            deviceID: active.deviceID,
            streamID: active.streamID,
            context: active.context,
            unmanagedContext: active.unmanagedContext,
            stopStream: true
        )
    }

    private func teardown(deviceID: CMIODeviceID,
                          streamID: CMIOStreamID,
                          context: CallbackContext,
                          unmanagedContext: Unmanaged<CallbackContext>,
                          stopStream: Bool) {
        // 1. Mark inactive and release user closures first so no callback can invoke onFrame/onDrop.
        context.deactivateAndClearHandlers()

        // 2. Stop the stream outside any callback lock to prevent deadlock with an in-flight alteredProc.
        if stopStream {
            _ = CMIODeviceStopStream(deviceID, streamID)
        }

        // 3. Unregister alteredProc so the stream drops our callback pointer and refCon.
        var unusedQueue: Unmanaged<CMSimpleQueue>?
        _ = CMIOStreamCopyBufferQueue(streamID, nil, nil, &unusedQueue)
        _ = unusedQueue?.takeRetainedValue()

        // 4. Drain and release any sample buffers remaining in the queue, then drop the queue reference.
        context.drainAndReleaseQueue()

        // 5. Defer final release of the empty CallbackContext shell slightly so even a preempted CMIO thread
        //    that loaded refCon just before unregistration sees `active == false` safely instead of UAF.
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 0.25) {
            unmanagedContext.release()
        }
    }

    private static func pickVideoStream(from streams: [CMIOStreamID]) -> CMIOStreamID? {
        for streamID in streams {
            let descs = formatDescriptions(for: streamID)
            if descs.contains(where: { CMFormatDescriptionGetMediaType($0) == kCMMediaType_Video }) {
                return streamID
            }
        }
        return streams.first
    }

    private func configureStream(_ streamID: CMIOStreamID, requested: ParsedFormatID?) throws {
        let descriptions = Self.formatDescriptions(for: streamID)
            .filter { CMFormatDescriptionGetMediaType($0) == kCMMediaType_Video }
        let candidates: [FormatCandidate] = descriptions.map { desc in
            let dims = CMVideoFormatDescriptionGetDimensions(desc)
            let sub = CMFormatDescriptionGetMediaSubType(desc)
            let ranges = Self.frameRateRanges(for: streamID, format: desc)
            return FormatCandidate(
                description: desc,
                width: Int(dims.width),
                height: Int(dims.height),
                subType: sub,
                frameRateRanges: ranges
            )
        }

        guard let chosen = Self.selectCandidate(from: candidates, requested: requested) else {
            let detail = requested.map { "\($0.width)x\($0.height)@\($0.fps)" + ($0.codec.map { ":\($0)" } ?? "") } ?? "no suitable raw format"
            throw CoreMediaIOError.unsupportedFormat(detail)
        }

        // Set format description if different from current.
        var fmtAddr = Self.propertyAddress(kCMIOStreamPropertyFormatDescription)
        let currentDesc = Self.currentFormatDescription(for: streamID)
        let alreadyMatches = currentDesc.map { CMFormatDescriptionEqual($0, otherFormatDescription: chosen.description) } ?? false
        if !alreadyMatches {
            if Self.isPropertySettable(streamID, address: &fmtAddr) {
                var rawDesc: UnsafeMutableRawPointer = Unmanaged.passUnretained(chosen.description).toOpaque()
                let status = CMIOObjectSetPropertyData(
                    streamID, &fmtAddr, 0, nil,
                    UInt32(MemoryLayout<UnsafeMutableRawPointer>.size), &rawDesc
                )
                if status != kCMIOHardwareNoError {
                    throw CoreMediaIOError.configurationFailed(status)
                }
            } else if let currentDesc {
                let dims = CMVideoFormatDescriptionGetDimensions(currentDesc)
                let sub = CMFormatDescriptionGetMediaSubType(currentDesc)
                let matchesReq = requested.map { Int(dims.width) == $0.width && Int(dims.height) == $0.height } ?? true
                guard Self.supportedPixelFormats.contains(sub), matchesReq else {
                    throw CoreMediaIOError.unsupportedFormat("stream format is not changeable")
                }
            }
        }

        // Verify the active format is actually uncompressed renderable (never feed MJPEG/H.264 to Metal).
        if let activeDesc = Self.currentFormatDescription(for: streamID) {
            let activeSub = CMFormatDescriptionGetMediaSubType(activeDesc)
            guard Self.supportedPixelFormats.contains(activeSub) else {
                throw CoreMediaIOError.unsupportedFormat(CaptureSource.codecName(activeSub))
            }
        }

        // Set frame rate if requested and settable.
        if let targetFPS = chosen.targetFPS, targetFPS > 0 {
            var fpsAddr = Self.propertyAddress(kCMIOStreamPropertyFrameRate)
            if CMIOObjectHasProperty(streamID, &fpsAddr), Self.isPropertySettable(streamID, address: &fpsAddr) {
                var fps = targetFPS
                let status = CMIOObjectSetPropertyData(
                    streamID, &fpsAddr, 0, nil,
                    UInt32(MemoryLayout<Float64>.size), &fps
                )
                if status != kCMIOHardwareNoError,
                   let actual = Self.currentFrameRate(for: streamID),
                   abs(actual - targetFPS) > 5 {
                    throw CoreMediaIOError.configurationFailed(status)
                }
            }
        }
    }
}

/// Capture card / camera input. Delivers renderable pixel buffers stamped in CACurrentMediaTime seconds.
final class CaptureSource: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    private static let logger = Logger(subsystem: "seis", category: "capture")

    let session = AVCaptureSession()
    private let audioSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let audioPreview = AVCaptureAudioPreviewOutput()
    private let queue = DispatchQueue(label: "seis.capture", qos: .userInteractive)
    private let cmio = CoreMediaIOCapture()
    private let backendLock = NSLock()
    private var _activeBackend: CaptureBackend = .avFoundation
    var activeBackend: CaptureBackend {
        backendLock.lock()
        defer { backendLock.unlock() }
        return _activeBackend
    }
    private func setActiveBackend(_ backend: CaptureBackend) {
        backendLock.lock()
        _activeBackend = backend
        backendLock.unlock()
    }
    var onFrame: ((CVPixelBuffer, CFTimeInterval) -> Void)?
    var onDrop: (() -> Void)?
    var onFallback: ((String) -> Void)?

    override init() {
        super.init()
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            kCVPixelBufferMetalCompatibilityKey as String: true,
        ]
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.setSampleBufferDelegate(self, queue: queue)
    }

    static func videoDevices() -> [AVCaptureDevice] {
        AVCaptureDevice.DiscoverySession(
            deviceTypes: [.external, .builtInWideAngleCamera, .continuityCamera],
            mediaType: .video, position: .unspecified
        ).devices
    }

    static func audioDevices() -> [AVCaptureDevice] {
        AVCaptureDevice.DiscoverySession(deviceTypes: [.microphone], mediaType: .audio, position: .unspecified).devices
    }

    /// One entry per resolution + fps + pixel format. Within the same resolution and fps the lowest-latency
    /// format sorts first (see `rank`), so `first` is always the best default.
    static func formats(of device: AVCaptureDevice) -> [FormatOption] {
        var best: [String: FormatOption] = [:]
        for f in device.formats {
            let dims = CMVideoFormatDescriptionGetDimensions(f.formatDescription)
            let sub = CMFormatDescriptionGetMediaSubType(f.formatDescription)
            let name = codecName(sub)
            let rank = rank(sub)
            for r in f.videoSupportedFrameRateRanges {
                let fps = Int(r.maxFrameRate.rounded())
                let key = "\(dims.width)x\(dims.height)@\(fps):\(name)"
                if let cur = best[key], cur.rank >= rank { continue }
                best[key] = FormatOption(id: key, width: Int(dims.width), height: Int(dims.height), fps: fps, codec: name, rank: rank)
            }
        }
        return best.values.sorted { ($0.width * $0.height, $0.fps, $0.rank) > ($1.width * $1.height, $1.fps, $1.rank) }
    }

    /// Accepts "WxH@fps:codec", or the older "WxH@fps" (best pixel format wins).
    private static func match(_ id: String, on device: AVCaptureDevice) -> (AVCaptureDevice.Format, AVFrameRateRange)? {
        let parts = id.split(separator: ":", maxSplits: 1).map(String.init)
        let base = parts.first ?? id
        let codec = parts.count > 1 ? parts[1] : nil
        var found: (AVCaptureDevice.Format, AVFrameRateRange, Int)?
        for f in device.formats {
            let dims = CMVideoFormatDescriptionGetDimensions(f.formatDescription)
            let sub = CMFormatDescriptionGetMediaSubType(f.formatDescription)
            if let codec, codecName(sub) != codec { continue }
            let rank = rank(sub)
            for r in f.videoSupportedFrameRateRanges where "\(dims.width)x\(dims.height)@\(Int(r.maxFrameRate.rounded()))" == base {
                if found == nil || found!.2 < rank { found = (f, r, rank) }
            }
        }
        return found.map { ($0.0, $0.1) }
    }

    /// Blocking: call off the main thread.
    func start(video: AVCaptureDevice, formatID: String?, audio: AVCaptureDevice?, volume: Float, useCoreMediaIO: Bool = false) throws {
        stop()

        if useCoreMediaIO {
            do {
                try cmio.start(
                    uniqueID: video.uniqueID,
                    formatID: formatID,
                    onFrame: { [weak self] pb, t in self?.onFrame?(pb, t) },
                    onDrop: { [weak self] in self?.onDrop?() }
                )
                setActiveBackend(.coreMediaIO)
                startAudioSession(audio: audio, volume: volume)
                return
            } catch {
                cmio.stop()
                let reason = error.localizedDescription
                Self.logger.warning("CoreMediaIO start failed (\(reason, privacy: .public)); falling back to AVCaptureSession")
                onFallback?(reason)
            }
        }

        // Hold the device lock across configuration + startRunning so macOS never overrides activeFormat
        // with a session preset (`AVCaptureSession.Preset.inputPriority` is unavailable on macOS).
        let locked = (try? video.lockForConfiguration()) != nil
        defer { if locked { video.unlockForConfiguration() } }

        let matched = formatID.flatMap { Self.match($0, on: video) }
        let targetSubType = CMFormatDescriptionGetMediaSubType((matched?.0 ?? video.activeFormat).formatDescription)

        session.beginConfiguration()
        session.inputs.forEach(session.removeInput)
        session.outputs.forEach(session.removeOutput)
        let input = try AVCaptureDeviceInput(device: video)
        guard session.canAddInput(input) else { session.commitConfiguration(); throw CaptureError.cannotAddInput }
        session.addInput(input)
        if session.canAddOutput(videoOutput) { session.addOutput(videoOutput) }
        if locked, let (format, range) = matched {
            video.activeFormat = format
            video.activeVideoMinFrameDuration = range.minFrameDuration
            video.activeVideoMaxFrameDuration = range.minFrameDuration
        }
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: Self.outputFormat(for: targetSubType),
            kCVPixelBufferMetalCompatibilityKey as String: true,
        ]
        session.commitConfiguration()

        startAudioSession(audio: audio, volume: volume)
        setActiveBackend(.avFoundation)
        session.startRunning()
    }

    private func startAudioSession(audio: AVCaptureDevice?, volume: Float) {
        // Audio gets its own session: sharing one makes the audio device the session clock, and converting video
        // timestamps through it jittered capture latency between 12 and 25 ms, which also broke FG pacing.
        audioSession.beginConfiguration()
        audioSession.inputs.forEach(audioSession.removeInput)
        audioSession.outputs.forEach(audioSession.removeOutput)
        if let audio, let ain = try? AVCaptureDeviceInput(device: audio), audioSession.canAddInput(ain) {
            audioSession.addInput(ain)
            if audioSession.canAddOutput(audioPreview) { audioSession.addOutput(audioPreview) }
            audioPreview.volume = volume
        }
        audioSession.commitConfiguration()
        if !audioSession.inputs.isEmpty { audioSession.startRunning() }
    }

    func stop() {
        cmio.stop()
        if session.isRunning { session.stopRunning() }
        if audioSession.isRunning { audioSession.stopRunning() }
        setActiveBackend(.avFoundation)
    }

    func setVolume(_ v: Float) { audioPreview.volume = v }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pb = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let now = CACurrentMediaTime()
        var t = now
        if let clock = session.synchronizationClock {
            let host = CMSyncConvertTime(CMSampleBufferGetPresentationTimeStamp(sampleBuffer), from: clock, to: CMClockGetHostTimeClock())
            if host.isNumeric, abs(host.seconds - now) < 1 { t = host.seconds }
        }
        onFrame?(pb, t)
    }

    func captureOutput(_ output: AVCaptureOutput, didDrop sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        onDrop?()
    }

    /// Pixel formats the renderer can draw directly, so the device's own format reaches us with no conversion.
    static let renderable: Set<OSType> = [
        kCVPixelFormatType_422YpCbCr8_yuvs, kCVPixelFormatType_422YpCbCr8,
        kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
    ]

    private static func outputFormat(for sub: FourCharCode) -> OSType {
        renderable.contains(sub) ? sub : kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
    }

    /// Measured on a MacroSilicon (fifine) card at 1080p60: native YUY2 out 17.4 ms PTS→callback (p95 17.5),
    /// its NV12 variant 20.1 ms (p95 21.4). UVC devices send 4:2:2 natively; NV12 entries are converted for us.
    static func rank(_ sub: FourCharCode) -> Int {
        switch sub {
        case kCVPixelFormatType_422YpCbCr8_yuvs, kCVPixelFormatType_422YpCbCr8: 3
        case kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr8BiPlanarFullRange: 2
        case kCMVideoCodecType_JPEG, kCMVideoCodecType_JPEG_OpenDML, kCMVideoCodecType_H264, kCMVideoCodecType_HEVC: 0
        default: 1
        }
    }

    static func codecName(_ sub: FourCharCode) -> String {
        switch sub {
        case kCMVideoCodecType_JPEG, kCMVideoCodecType_JPEG_OpenDML: return "MJPEG"
        case kCMVideoCodecType_H264: return "H.264"
        case kCMVideoCodecType_HEVC: return "HEVC"
        case kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr8BiPlanarFullRange: return "NV12"
        case kCVPixelFormatType_422YpCbCr8_yuvs, kCVPixelFormatType_422YpCbCr8: return "YUY2"
        case kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr10BiPlanarFullRange: return "P010"
        default: return "RAW"
        }
    }
}
