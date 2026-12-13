import AppKit
import CoreGraphics
import CoreMedia
import CoreVideo
import QuartzCore
@preconcurrency import ScreenCaptureKit
import os

/// A capturable display, or an on-screen window of another application, as listed in the source picker.
struct WindowOption: Identifiable, Hashable, Sendable {
    enum Kind: Sendable { case display, window }
    let kind: Kind
    /// `CGDirectDisplayID` for a display, `CGWindowID` for a window.
    let sourceID: UInt32
    let title: String
    let appName: String
    let processID: pid_t
    /// Native backing-store size in pixels (even, ≥ 64).
    let width: Int
    let height: Int
    /// Refresh rate of the display this source resides on.
    let refreshHz: Int
    /// Display ID that contains this display/window (used for same-display feedback warnings).
    let displayID: CGDirectDisplayID
    /// Whether the window is currently visible on an active Space (false for fullscreen windows on other Spaces).
    let isOnScreen: Bool

    /// Tag used in the shared "Video" picker, next to capture device unique IDs.
    var id: String { (kind == .display ? Self.displayPrefix : Self.windowPrefix) + String(sourceID) }
    var label: String {
        if kind == .display { return title }
        return title.isEmpty || title == appName ? appName : "\(appName) — \(title)"
    }

    static let windowPrefix = "window:"
    static let displayPrefix = "display:"
    static func isScreenTag(_ tag: String) -> Bool { tag.hasPrefix(windowPrefix) || tag.hasPrefix(displayPrefix) }
    static func isDisplayTag(_ tag: String) -> Bool { tag.hasPrefix(displayPrefix) }

    /// Native pixel resolution plus aspect-preserving hardware-downscaled presets (1440p, 1080p, 900p, 720p)
    /// strictly smaller than native, so Retina displays/windows can be captured at 1080p/720p for fast AI FG + Upscaling.
    var formats: [FormatOption] {
        let rates = ([refreshHz] + [120, 60, 30].filter { $0 < refreshHz }).reduce(into: [Int]()) { acc, hz in
            let clamped = max(hz, 1)
            if !acc.contains(clamped) { acc.append(clamped) }
        }

        var sizes: [(w: Int, h: Int, isNative: Bool)] = [(width, height, true)]
        let presets = [1440, 1080, 900, 720]
        if height > 0 && width > 0 {
            let aspect = Double(width) / Double(height)
            for presetH in presets where height > presetH + 40 {
                let scaledH = max(64, presetH & ~1)
                let scaledW = max(64, Int((Double(scaledH) * aspect).rounded()) & ~1)
                if !sizes.contains(where: { $0.w == scaledW && $0.h == scaledH }) {
                    sizes.append((scaledW, scaledH, false))
                }
            }
        }

        var result: [FormatOption] = []
        result.reserveCapacity(sizes.count * rates.count)
        for s in sizes {
            for fps in rates {
                result.append(FormatOption(
                    id: "\(s.w)x\(s.h)@\(fps):BGRA",
                    width: s.w,
                    height: s.h,
                    fps: fps,
                    codec: "BGRA",
                    rank: 2,
                    isNative: s.isNative
                ))
            }
        }
        return result
    }
}

enum WindowCaptureError: LocalizedError {
    case sourceNotFound
    case permissionDenied
    case cancelled

    var errorDescription: String? {
        switch self {
        case .sourceNotFound:
            return "The selected window or display is no longer available. Pick it again from the list."
        case .permissionDenied:
            return "Screen Recording permission is required to capture displays or windows."
        case .cancelled:
            return "Capture start was cancelled."
        }
    }
}

/// Captures a display or a single window of another application through ScreenCaptureKit and hands its frames to the
/// same pipeline as the capture card, as IOSurface-backed BGRA pixel buffers stamped in CACurrentMediaTime seconds.
final class WindowCaptureSource: NSObject, SCStreamOutput, SCStreamDelegate, @unchecked Sendable {
    private static let logger = Logger(subsystem: "seis", category: "window-capture")

    /// System UI bundle IDs whose invisible/chrome windows should never clutter the source picker.
    private static let excludedBundleIDs: Set<String> = [
        "com.apple.dock",
        "com.apple.WindowManager",
        "com.apple.controlcenter",
        "com.apple.notificationcenterui",
        "com.apple.Spotlight",
        "com.apple.SystemUIServer",
        "com.apple.wallpaper.agent",
        "com.apple.loginwindow",
        "com.apple.screencaptureui",
    ]

    /// Lightweight MainActor snapshot of `NSScreen` metadata so `SCShareableContent` enumeration runs off MainActor.
    private struct ScreenInfo: Sendable {
        let displayID: CGDirectDisplayID
        let name: String
        let bounds: CGRect       // CoreGraphics global display coordinates (top-left origin, matches SCWindow.frame)
        let scale: CGFloat
        let refreshHz: Int
    }

    private let queue = DispatchQueue(label: "seis.window-capture", qos: .userInteractive)
    private let lock = NSLock()
    private var stream: SCStream?
    private var syncClock: CMClock?
    private var config = SCStreamConfiguration()
    private var sourceKind: WindowOption.Kind = .window
    private var pixelScale: CGFloat = 2
    /// `nil` = follow native backing-store pixels; non-nil = preserve aspect ratio capped at this height.
    private var maxCaptureHeight: Int?
    private var resizing = false
    private var pendingResizeWork: DispatchWorkItem?
    private var activeRunID: UInt64 = 0

    var onFrame: ((CVPixelBuffer, CFTimeInterval) -> Void)?
    var onStopped: ((String) -> Void)?
    var onDimensionsChanged: ((Int, Int) -> Void)?

    deinit {
        lock.lock()
        activeRunID &+= 1
        pendingResizeWork?.cancel()
        pendingResizeWork = nil
        let activeStream = stream
        stream = nil
        syncClock = nil
        lock.unlock()
        if let activeStream {
            Task { try? await activeStream.stopCapture() }
        }
    }

    /// Displays, then capturable application windows (on-screen first, then largest first).
    /// Runs `SCShareableContent` enumeration off the MainActor to prevent UI hitches.
    static func sources() async throws -> [WindowOption] {
        let screens: [ScreenInfo] = await MainActor.run {
            NSScreen.screens.compactMap { screen in
                guard let num = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
                    return nil
                }
                let id = CGDirectDisplayID(num.uint32Value)
                let bounds = CGDisplayBounds(id)
                let scale = max(screen.backingScaleFactor, 1)
                let hz = max(screen.maximumFramesPerSecond, 30)
                return ScreenInfo(displayID: id, name: screen.localizedName, bounds: bounds, scale: scale, refreshHz: hz)
            }
        }
        let maxHz = screens.map(\.refreshHz).max() ?? 60
        let ownPID = ProcessInfo.processInfo.processIdentifier

        // Enumerate off-screen spaces too so native fullscreen games on another Space remain selectable,
        // while filtering out minimized/hidden/utility windows below.
        let content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: false)

        let displays: [WindowOption] = content.displays.map { d in
            let info = screens.first { $0.displayID == d.displayID }
            let scale = info?.scale ?? CGFloat(SCShareableContent.info(for: SCContentFilter(display: d, excludingWindows: [])).pointPixelScale)
            let w = Self.evenDimension(CGFloat(d.width) * scale)
            let h = Self.evenDimension(CGFloat(d.height) * scale)
            return WindowOption(
                kind: .display,
                sourceID: d.displayID,
                title: info?.name ?? "Display \(d.displayID)",
                appName: "",
                processID: 0,
                width: w,
                height: h,
                refreshHz: info?.refreshHz ?? maxHz,
                displayID: d.displayID,
                isOnScreen: true
            )
        }

        let displaySizes: Set<String> = Set(content.displays.map { "\($0.width)x\($0.height)" })

        let windows: [WindowOption] = content.windows
            .compactMap { w -> WindowOption? in
                guard w.windowLayer == 0,
                      w.frame.width >= 160,
                      w.frame.height >= 120,
                      let app = w.owningApplication,
                      app.processID != ownPID
                else { return nil }

                if excludedBundleIDs.contains(app.bundleIdentifier) { return nil }

                let title = (w.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let appName = app.applicationName.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !title.isEmpty || !appName.isEmpty else { return nil }

                // Include all normal on-screen windows, plus off-Space fullscreen windows (e.g. a fullscreen game on Space 2).
                let isFullscreenSize = displaySizes.contains("\(Int(w.frame.width.rounded()))x\(Int(w.frame.height.rounded()))")
                guard w.isOnScreen || (isFullscreenSize && !title.isEmpty) else { return nil }

                let screen = Self.bestScreen(for: w.frame, in: screens)
                let scale = screen?.scale ?? 2.0
                let pxW = Self.evenDimension(w.frame.width * scale)
                let pxH = Self.evenDimension(w.frame.height * scale)

                return WindowOption(
                    kind: .window,
                    sourceID: w.windowID,
                    title: title,
                    appName: appName.isEmpty ? "Window" : appName,
                    processID: app.processID,
                    width: pxW,
                    height: pxH,
                    refreshHz: screen?.refreshHz ?? maxHz,
                    displayID: screen?.displayID ?? 0,
                    isOnScreen: w.isOnScreen
                )
            }
            .sorted {
                if $0.isOnScreen != $1.isOnScreen { return $0.isOnScreen && !$1.isOnScreen }
                return $0.width * $0.height > $1.width * $1.height
            }

        return displays + windows
    }

    /// Starts capturing `source` at the requested pixel size and frame rate.
    /// Safe against concurrent `start()` / `stop()` calls via a monotonic run generation token.
    func start(source: WindowOption, width: Int, height: Int, fps: Int, maxHeight: Int?, showsCursor: Bool) async throws {
        // Reserve a new run ID and immediately stop delivering frames from any previous stream.
        let myRunID: UInt64 = lock.withLock {
            activeRunID &+= 1
            pendingResizeWork?.cancel()
            pendingResizeWork = nil
            return activeRunID
        }
        await stopCurrentStream()

        guard isCurrentRun(myRunID) else { throw WindowCaptureError.cancelled }

        let content: SCShareableContent
        do {
            content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: false)
        } catch {
            throw Self.mappedError(error)
        }
        guard isCurrentRun(myRunID) else { throw WindowCaptureError.cancelled }

        let filter: SCContentFilter
        let nativePtSize: CGSize
        switch source.kind {
        case .window:
            guard let window = content.windows.first(where: { $0.windowID == source.sourceID }) else {
                throw WindowCaptureError.sourceNotFound
            }
            filter = SCContentFilter(desktopIndependentWindow: window)
            nativePtSize = window.frame.size
        case .display:
            guard let display = content.displays.first(where: { $0.displayID == source.sourceID }) else {
                throw WindowCaptureError.sourceNotFound
            }
            // Exclude Seis's own windows so display capture never creates an infinite mirror feedback loop.
            let ownPID = ProcessInfo.processInfo.processIdentifier
            let ownApps = content.applications.filter { $0.processID == ownPID }
            if !ownApps.isEmpty {
                filter = SCContentFilter(display: display, excludingApplications: ownApps, exceptingWindows: [])
            } else {
                let ownWindows = content.windows.filter { $0.owningApplication?.processID == ownPID }
                filter = SCContentFilter(display: display, excludingWindows: ownWindows)
            }
            nativePtSize = CGSize(width: display.width, height: display.height)
        }

        let scale = max(CGFloat(SCShareableContent.info(for: filter).pointPixelScale), 1)
        let nativeW = Self.evenDimension(nativePtSize.width * scale)
        let nativeH = Self.evenDimension(nativePtSize.height * scale)
        let target = Self.resolvedTargetSize(nativeW: nativeW, nativeH: nativeH, requestedW: width, requestedH: height, maxHeight: maxHeight)

        let config = Self.makeConfiguration(width: target.w, height: target.h, fps: fps, showsCursor: showsCursor)
        let stream = SCStream(filter: filter, configuration: config, delegate: self)
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)

        // Publish run state before `startCapture()` so initial callbacks delivered immediately on start are accepted.
        let installed: Bool = lock.withLock {
            guard activeRunID == myRunID else { return false }
            self.stream = stream
            self.syncClock = stream.synchronizationClock
            self.config = config
            self.sourceKind = source.kind
            self.pixelScale = scale
            self.maxCaptureHeight = maxHeight
            self.resizing = false
            return true
        }
        guard installed else { throw WindowCaptureError.cancelled }

        do {
            try await stream.startCapture()
        } catch {
            lock.withLock {
                if self.stream === stream {
                    self.stream = nil
                    self.syncClock = nil
                }
            }
            throw Self.mappedError(error)
        }

        // If `stop()` or another `start()` ran while `startCapture()` was awaiting, tear this stream down immediately.
        if !isCurrentRun(myRunID) {
            lock.withLock {
                if self.stream === stream {
                    self.stream = nil
                    self.syncClock = nil
                }
            }
            try? await stream.stopCapture()
            throw WindowCaptureError.cancelled
        }

        lock.withLock {
            if self.stream === stream {
                self.syncClock = stream.synchronizationClock
            }
        }
    }

    /// Updates resolution, FPS, or cursor visibility live on an active stream without restarting it.
    func update(width: Int, height: Int, fps: Int, maxHeight: Int?, showsCursor: Bool) {
        let evenW = Self.evenDimension(CGFloat(width))
        let evenH = Self.evenDimension(CGFloat(height))
        let interval = CMTime(value: 1, timescale: CMTimeScale(max(fps, 1)))

        let payload: (SCStream, SCStreamConfiguration, UInt64)? = lock.withLock {
            guard let stream else { return nil }
            pendingResizeWork?.cancel()
            pendingResizeWork = nil
            maxCaptureHeight = maxHeight
            let updated = Self.clonedConfig(config)
            updated.width = evenW
            updated.height = evenH
            updated.minimumFrameInterval = interval
            updated.showsCursor = showsCursor
            return (stream, updated, activeRunID)
        }
        guard let (stream, updated, runID) = payload else { return }

        stream.updateConfiguration(updated) { [weak self] error in
            guard let self else { return }
            if let error {
                Self.logger.warning("Live stream reconfigure failed: \(error.localizedDescription, privacy: .public)")
                return
            }
            self.lock.withLock {
                guard self.activeRunID == runID, self.stream === stream else { return }
                self.config = updated
            }
        }
    }

    /// Stops capture immediately: invalidates frame delivery synchronously before awaiting `SCStream.stopCapture()`.
    func stop() async {
        lock.withLock {
            activeRunID &+= 1
            pendingResizeWork?.cancel()
            pendingResizeWork = nil
            resizing = false
        }
        await stopCurrentStream()
    }

    private func stopCurrentStream() async {
        let oldStream: SCStream? = lock.withLock {
            defer {
                self.stream = nil
                self.syncClock = nil
                self.pendingResizeWork?.cancel()
                self.pendingResizeWork = nil
                self.resizing = false
            }
            return self.stream
        }
        guard let oldStream else { return }
        try? await oldStream.stopCapture()
        try? oldStream.removeStreamOutput(self, type: .screen)
    }

    private func isCurrentRun(_ runID: UInt64) -> Bool {
        lock.withLock { activeRunID == runID }
    }

    // MARK: SCStreamOutput

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen, sampleBuffer.isValid else { return }

        // Fast reject if this stream was already stopped or replaced.
        let (isActive, clock): (Bool, CMClock?) = lock.withLock {
            (self.stream === stream, self.syncClock)
        }
        guard isActive else { return }

        guard let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]],
              let info = attachments.first,
              let rawStatus = info[.status] as? Int,
              SCFrameStatus(rawValue: rawStatus) == .complete,
              let pb = CMSampleBufferGetImageBuffer(sampleBuffer)
        else { return } // idle / blank / suspended: content did not change, keep showing the last frame

        scheduleDebouncedResizeIfNeeded(stream, info: info)

        let now = CACurrentMediaTime()
        let t = Self.captureTimestamp(for: sampleBuffer, syncClock: clock, now: now)
        onFrame?(pb, t)
    }

    /// Debounces dynamic window/display resizes (150 ms) so dragging a window border does not thrash
    /// `updateConfiguration`, Metal texture pools, VideoToolbox sessions, or `vfg-stream` worker processes.
    private func scheduleDebouncedResizeIfNeeded(_ stream: SCStream, info: [SCStreamFrameInfo: Any]) {
        guard let rectDict = info[.contentRect] as? NSDictionary,
              let rect = CGRect(dictionaryRepresentation: rectDict) else { return }
        let contentScale = info[.contentScale] as? CGFloat ?? 1
        guard contentScale > 0 else { return }

        let scheduled: (DispatchWorkItem, TimeInterval)? = lock.withLock {
            guard self.stream === stream else { return nil }
            let scale = max(info[.scaleFactor] as? CGFloat ?? pixelScale, 1)
            let nativeW = Self.evenDimension(rect.width / contentScale * scale)
            let nativeH = Self.evenDimension(rect.height / contentScale * scale)
            let target = Self.resolvedTargetSize(nativeW: nativeW, nativeH: nativeH,
                                                 requestedW: nativeW, requestedH: nativeH,
                                                 maxHeight: maxCaptureHeight)
            guard !resizing, abs(target.w - config.width) > 2 || abs(target.h - config.height) > 2 else {
                return nil
            }
            let runID = activeRunID
            pendingResizeWork?.cancel()
            let work = DispatchWorkItem { [weak self] in
                self?.applyResize(stream: stream, runID: runID, width: target.w, height: target.h, scale: scale)
            }
            pendingResizeWork = work
            return (work, 0.15)
        }

        if let (work, delay) = scheduled {
            queue.asyncAfter(deadline: .now() + delay, execute: work)
        }
    }

    private func applyResize(stream: SCStream, runID: UInt64, width: Int, height: Int, scale: CGFloat) {
        let updated: SCStreamConfiguration? = lock.withLock {
            guard activeRunID == runID, self.stream === stream, !resizing else { return nil }
            guard abs(width - config.width) > 2 || abs(height - config.height) > 2 else { return nil }
            resizing = true
            let copy = Self.clonedConfig(config)
            copy.width = width
            copy.height = height
            return copy
        }
        guard let updated else { return }

        stream.updateConfiguration(updated) { [weak self] error in
            guard let self else { return }
            var notifyDims: (Int, Int)?
            self.lock.withLock {
                self.resizing = false
                if error == nil, self.activeRunID == runID, self.stream === stream {
                    self.config = updated
                    self.pixelScale = scale
                    notifyDims = (width, height)
                }
            }
            if let error {
                Self.logger.warning("Window resize reconfigure failed: \(error.localizedDescription, privacy: .public)")
            } else if let (w, h) = notifyDims {
                self.onDimensionsChanged?(w, h)
            }
        }
    }

    // MARK: SCStreamDelegate

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        let shouldNotify: Bool = lock.withLock {
            guard self.stream === stream else { return false }
            self.stream = nil
            self.syncClock = nil
            self.pendingResizeWork?.cancel()
            self.pendingResizeWork = nil
            self.resizing = false
            return true
        }
        if shouldNotify {
            onStopped?(Self.friendlyStopReason(for: error))
        }
    }

    // MARK: Helpers

    private static func makeConfiguration(width: Int, height: Int, fps: Int, showsCursor: Bool) -> SCStreamConfiguration {
        let config = SCStreamConfiguration()
        config.width = evenDimension(CGFloat(width))
        config.height = evenDimension(CGFloat(height))
        config.minimumFrameInterval = CMTime(value: 1, timescale: CMTimeScale(max(fps, 1)))
        config.pixelFormat = kCVPixelFormatType_32BGRA
        config.colorSpaceName = CGColorSpace.sRGB
        config.backgroundColor = CGColor.black
        config.showsCursor = showsCursor
        config.scalesToFit = true
        config.preservesAspectRatio = true
        config.ignoreShadowsSingleWindow = true
        config.shouldBeOpaque = true
        config.includeChildWindows = true
        config.captureResolution = .best
        // 5-surface pool prevents IOSurface starvation when Seis retains prev + cur + pacer + in-flight GPU buffers
        // during Frame Generation, without adding FIFO latency.
        config.queueDepth = 5
        config.capturesAudio = false
        return config
    }

    private static func clonedConfig(_ src: SCStreamConfiguration) -> SCStreamConfiguration {
        if let copy = src.copy() as? SCStreamConfiguration { return copy }
        return makeConfiguration(width: src.width, height: src.height,
                                 fps: max(Int((1.0 / max(src.minimumFrameInterval.seconds, 1.0 / 240.0)).rounded()), 1),
                                 showsCursor: src.showsCursor)
    }

    private static func evenDimension(_ value: CGFloat) -> Int {
        max(64, Int(value.rounded()) & ~1)
    }

    private static func resolvedTargetSize(nativeW: Int, nativeH: Int, requestedW: Int, requestedH: Int, maxHeight: Int?) -> (w: Int, h: Int) {
        if let maxH = maxHeight, maxH >= 64, nativeH > maxH {
            let h = max(64, maxH & ~1)
            let w = max(64, Int((Double(nativeW) * Double(h) / Double(max(nativeH, 1))).rounded()) & ~1)
            return (w, h)
        }
        if requestedW >= 64, requestedH >= 64, maxHeight == nil {
            return (evenDimension(CGFloat(nativeW)), evenDimension(CGFloat(nativeH)))
        }
        return (evenDimension(CGFloat(max(requestedW, 64))), evenDimension(CGFloat(max(requestedH, 64))))
    }

    private static func bestScreen(for frame: CGRect, in screens: [ScreenInfo]) -> ScreenInfo? {
        guard !screens.isEmpty else { return nil }
        var best: (screen: ScreenInfo, area: CGFloat)?
        for s in screens {
            let intersection = frame.intersection(s.bounds)
            guard !intersection.isNull else { continue }
            let area = intersection.width * intersection.height
            if best == nil || area > best!.area {
                best = (s, area)
            }
        }
        return best?.screen ?? screens.first
    }

    private static func captureTimestamp(for sampleBuffer: CMSampleBuffer, syncClock: CMClock?, now: CFTimeInterval) -> CFTimeInterval {
        let pts = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
        if let syncClock, pts.isNumeric {
            let host = CMSyncConvertTime(pts, from: syncClock, to: CMClockGetHostTimeClock())
            if host.isNumeric, abs(host.seconds - now) < 1 {
                return min(host.seconds, now)
            }
        }
        if pts.isNumeric, abs(pts.seconds - now) < 1 {
            return min(pts.seconds, now)
        }
        return now
    }

    private static func mappedError(_ error: Error) -> Error {
        let ns = error as NSError
        if ns.domain == SCStreamErrorDomain, ns.code == SCStreamError.userDeclined.rawValue {
            return WindowCaptureError.permissionDenied
        }
        return error
    }

    private static func friendlyStopReason(for error: Error) -> String {
        let ns = error as NSError
        if ns.domain == SCStreamErrorDomain {
            switch SCStreamError.Code(rawValue: ns.code) {
            case .userStopped:
                return "Stopped from macOS menu bar."
            case .userDeclined:
                return "Screen Recording permission was revoked."
            case .systemStoppedStream:
                return "The captured window or display closed."
            default:
                break
            }
        }
        return error.localizedDescription
    }
}
