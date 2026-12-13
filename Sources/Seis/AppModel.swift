@preconcurrency import AVFoundation
import AppKit
import Observation
import UniformTypeIdentifiers

enum ExternalRuntimeKind {
    case fsr4, netal, dlss5
}

/// Wires capture → processor → renderer and holds everything the UI shows. Settings persist in UserDefaults.
@Observable @MainActor
final class AppModel {
    private let defaults = UserDefaults.standard
    let stats = Stats()
    let runtimes = ExternalRuntimes()
    let renderer: Renderer
    @ObservationIgnored private let capture = CaptureSource()
    @ObservationIgnored private let windowCapture = WindowCaptureSource()
    @ObservationIgnored private let processor: Processor
    @ObservationIgnored private let sessionQueue = DispatchQueue(label: "seis.session")
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var activity: NSObjectProtocol?
    @ObservationIgnored private let logStats = ProcessInfo.processInfo.environment["SEIS_STATS"] != nil
    @ObservationIgnored private var suppressingRestart = false
    @ObservationIgnored private var startGeneration: UInt64 = 0
    @ObservationIgnored private var startTask: Task<Void, Never>?
    @ObservationIgnored private var hasLoadedWindows = false

    var videoDevices: [AVCaptureDevice] = []
    var audioDevices: [AVCaptureDevice] = []
    /// Displays and windows of other applications that can be used as the source instead of a capture device.
    var windows: [WindowOption] = []
    var windowListError: String?
    var screenRecordingAuthorized = CGPreflightScreenCaptureAccess()
    /// Live capture dimensions reported after a dynamic window resize while streaming.
    var liveWindowSize: (w: Int, h: Int)?
    /// Menu-sized pre-rasterized application icons for the window list, keyed by process ID.
    var windowIcons: [pid_t: NSImage] = [:]
    var formats: [FormatOption] = []
    var running = false
    var starting = false
    var snapshot = StatsSnapshot()
    var runtimeAvailability = RuntimeAvailability()
    var dlss5State: DLSS5State = .stopped
    var message: String?
    var cmioFallbackReason: String?

    var videoID: String {
        didSet {
            guard videoID != oldValue else { return }
            defaults.set(videoID, forKey: "videoID")
            liveWindowSize = nil
            let wasSuppressing = suppressingRestart
            suppressingRestart = true
            pairAudio()
            refreshFormats()
            suppressingRestart = wasSuppressing
            applyModes()
            restartIfRunning()
        }
    }
    var formatID: String {
        didSet {
            guard formatID != oldValue else { return }
            defaults.set(formatID, forKey: "formatID")
            liveWindowSize = nil
            applyModes()
            if !suppressingRestart {
                if running && isWindowSource {
                    updateLiveWindowConfigIfRunning()
                } else {
                    restartIfRunning()
                }
            }
        }
    }
    var audioID: String {
        didSet {
            guard audioID != oldValue else { return }
            defaults.set(audioID, forKey: "audioID")
            if !suppressingRestart && !isWindowSource { restartIfRunning() }
        }
    }
    var useCoreMediaIO: Bool {
        didSet {
            guard useCoreMediaIO != oldValue else { return }
            defaults.set(useCoreMediaIO, forKey: "seis.useCoreMediaIO")
            if !suppressingRestart && !isWindowSource { restartIfRunning() }
        }
    }
    var showScreenCursor: Bool {
        didSet {
            guard showScreenCursor != oldValue else { return }
            defaults.set(showScreenCursor, forKey: "showScreenCursor")
            updateLiveWindowConfigIfRunning()
        }
    }
    var inputRange: InputRange { didSet { defaults.set(inputRange.rawValue, forKey: "inputRange"); SignalRange.shared.setMode(inputRange) } }
    /// Measured luma range of the live signal (refreshed with the stats timer).
    var signalStatus = SignalRange.Status()
    var volume: Double { didSet { defaults.set(volume, forKey: "volume"); capture.setVolume(Float(volume)) } }
    var fgMode: FGMode { didSet { defaults.set(fgMode.rawValue, forKey: "fgMode"); applyModes() } }
    var fgEngine: FGEngine { didSet { defaults.set(fgEngine.rawValue, forKey: "fgEngine"); applyModes() } }
    var autoHUDLock: Bool { didSet { defaults.set(autoHUDLock, forKey: "autoHUDLock"); applyModes() } }
    var dedup30fps: Bool { didSet { defaults.set(dedup30fps, forKey: "dedup30fps"); applyModes() } }
    var motionQuality: MotionQuality { didSet { defaults.set(motionQuality.rawValue, forKey: "motionQuality"); applyModes() } }
    var upscaleEnabled: Bool { didSet { defaults.set(upscaleEnabled, forKey: "upscaleEnabled"); applyModes() } }
    var upscale: UpscaleMode { didSet { defaults.set(upscale.rawValue, forKey: "upscale"); applyModes() } }
    var targetSize: TargetSize { didSet { defaults.set(targetSize.rawValue, forKey: "targetSize"); renderer.setTargetSize(targetSize) } }
    var srMotionSource: SRMotionSource { didSet { defaults.set(srMotionSource.rawValue, forKey: "srMotionSource"); applyModes() } }
    var antiAliasing: Bool { didSet { defaults.set(antiAliasing, forKey: "antiAliasing"); applyModes() } }
    var sharpness: Double { didSet { defaults.set(sharpness, forKey: "sharpness"); renderer.setSharpness(Float(sharpness)) } }
    var dlss5Enabled: Bool { didSet { defaults.set(dlss5Enabled, forKey: "dlss5Enabled"); applyModes() } }
    var dlss5NetworkSize: DLSS5NetworkSize { didSet { defaults.set(dlss5NetworkSize.rawValue, forKey: "dlss5NetworkSize"); applyModes() } }
    var dlss5Mode: DLSS5Mode { didSet { defaults.set(dlss5Mode.rawValue, forKey: "dlss5Mode"); applyModes() } }
    var dlss5Intensity: Double { didSet { defaults.set(dlss5Intensity, forKey: "dlss5Intensity"); applyModes() } }
    var imageAdjustments: ImageAdjustments {
        didSet {
            guard imageAdjustments != oldValue else { return }
            renderer.setImageAdjustments(imageAdjustments)
            if let data = try? JSONEncoder().encode(imageAdjustments) { defaults.set(data, forKey: "imageAdjustments") }
        }
    }
    var showHUD: Bool { didSet { defaults.set(showHUD, forKey: "showHUD") } }
    var hudStyle: HUDStyle { didSet { defaults.set(hudStyle.rawValue, forKey: "hudStyle") } }
    var vsyncEnabled: Bool {
        didSet {
            defaults.set(vsyncEnabled, forKey: "vsyncEnabled")
            applyPresentationSettings()
        }
    }
    /// LSFG 3.1-style queue target: 0 = Ultra Low, 1 = Balanced, 2 = Smooth.
    var queueTargetRaw: Int {
        didSet {
            let clamped = min(max(queueTargetRaw, 0), 2)
            if clamped != queueTargetRaw {
                queueTargetRaw = clamped
                return
            }
            defaults.set(clamped, forKey: "queueTargetRaw")
            applyPresentationSettings()
        }
    }

    init() {
        let stats = self.stats
        let runtimes = self.runtimes
        renderer = Renderer(stats: stats, runtimes: runtimes)!
        processor = Processor(stats: stats, runtimes: runtimes)
        runtimeAvailability = runtimes.availability

        videoID = defaults.string(forKey: "videoID") ?? ""
        formatID = defaults.string(forKey: "formatID") ?? ""
        audioID = defaults.string(forKey: "audioID") ?? ""
        useCoreMediaIO = defaults.object(forKey: "seis.useCoreMediaIO") as? Bool ?? false
        showScreenCursor = defaults.object(forKey: "showScreenCursor") as? Bool ?? false
        let savedRange = InputRange(rawValue: defaults.string(forKey: "inputRange") ?? "") ?? .auto
        inputRange = savedRange
        SignalRange.shared.setMode(savedRange)
        volume = defaults.object(forKey: "volume") as? Double ?? 1
        fgMode = FGMode(rawValue: defaults.string(forKey: "fgMode") ?? "") ?? .off
        fgEngine = FGEngine(rawValue: defaults.string(forKey: "fgEngine") ?? "") ?? .fsr3Flow
        autoHUDLock = defaults.object(forKey: "autoHUDLock") as? Bool ?? true
        dedup30fps = defaults.object(forKey: "dedup30fps") as? Bool ?? true
        motionQuality = MotionQuality(rawValue: defaults.string(forKey: "motionQuality") ?? "") ?? .balanced
        let savedUpscale = UpscaleMode(rawValue: defaults.string(forKey: "upscale") ?? "") ?? .metalFX
        upscaleEnabled = defaults.object(forKey: "upscaleEnabled") as? Bool ?? (savedUpscale != .off)
        upscale = savedUpscale == .off ? .metalFX : savedUpscale
        targetSize = TargetSize(rawValue: defaults.string(forKey: "targetSize") ?? "") ?? .auto
        srMotionSource = SRMotionSource(rawValue: defaults.string(forKey: "srMotionSource") ?? "") ?? .zeroMotion
        antiAliasing = defaults.object(forKey: "antiAliasing") as? Bool ?? false
        sharpness = defaults.object(forKey: "sharpness") as? Double ?? 0.75
        dlss5Enabled = defaults.object(forKey: "dlss5Enabled") as? Bool ?? false
        dlss5NetworkSize = DLSS5NetworkSize(rawValue: defaults.integer(forKey: "dlss5NetworkSize")) ?? .p640
        dlss5Mode = DLSS5Mode(rawValue: defaults.integer(forKey: "dlss5Mode")) ?? .singleFrame
        dlss5Intensity = defaults.object(forKey: "dlss5Intensity") as? Double ?? 1.0
        imageAdjustments = defaults.data(forKey: "imageAdjustments")
            .flatMap { try? JSONDecoder().decode(ImageAdjustments.self, from: $0) } ?? .neutral
        showHUD = defaults.object(forKey: "showHUD") as? Bool ?? true
        hudStyle = HUDStyle(rawValue: defaults.string(forKey: "hudStyle") ?? "") ?? .detailed
        vsyncEnabled = defaults.object(forKey: "vsyncEnabled") as? Bool ?? true
        queueTargetRaw = min(max(defaults.object(forKey: "queueTargetRaw") as? Int ?? 1, 0), 2)

        renderer.setTargetSize(targetSize)
        renderer.setAntiAliasing(antiAliasing)
        renderer.setSharpness(Float(sharpness))
        renderer.setImageAdjustments(imageAdjustments)
        applyPresentationSettings()

        let processor = self.processor, renderer = self.renderer
        capture.onFrame = { pb, t in
            stats.source(w: CVPixelBufferGetWidth(pb), h: CVPixelBufferGetHeight(pb), lagMs: max(0, (CACurrentMediaTime() - t) * 1000))
            SignalRange.shared.observe(pb)
            processor.submit(pb, at: t)
        }
        windowCapture.onFrame = { pb, t in
            stats.source(w: CVPixelBufferGetWidth(pb), h: CVPixelBufferGetHeight(pb), lagMs: max(0, (CACurrentMediaTime() - t) * 1000))
            processor.submit(pb, at: t)
        }
        windowCapture.onDimensionsChanged = { [weak self] w, h in
            DispatchQueue.main.async {
                guard let self, self.running, self.isWindowSource else { return }
                self.liveWindowSize = (w, h)
                self.applyModes()
            }
        }
        windowCapture.onStopped = { [weak self] reason in
            DispatchQueue.main.async {
                guard let self, (self.running || self.starting), self.isWindowSource else { return }
                self.stop()
                self.screenRecordingAuthorized = CGPreflightScreenCaptureAccess()
                self.message = "Screen capture stopped: \(reason)"
                self.refreshWindows()
            }
        }
        capture.onDrop = { stats.drop() }
        capture.onFallback = { [weak self] reason in
            DispatchQueue.main.async { self?.cmioFallbackReason = reason }
        }
        processor.onOutput = { renderer.enqueue($0) }

        for name in [AVCaptureDevice.wasConnectedNotification, AVCaptureDevice.wasDisconnectedNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refreshDevices() }
            })
        }
        // Coming back from the app whose window will be captured is the usual moment its window list changed.
        observers.append(NotificationCenter.default.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.screenRecordingAuthorized = CGPreflightScreenCaptureAccess()
                self.autoRefreshWindows()
            }
        })
        observers.append(NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.stop()
                self?.processor.stopExternalProcesses()
            }
        })
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.windowRefreshTick += 1
                if self.windowRefreshTick % 6 == 0 { self.autoRefreshWindows() }
                var s = self.stats.snapshot()
                s.displayHz = self.renderer.displayHz
                self.snapshot = s
                let signal = SignalRange.shared.status
                if signal != self.signalStatus { self.signalStatus = signal }
                self.dlss5State = self.processor.dlss5Bridge.state
                if self.logStats, self.running {
                    print(String(format: "game %.0f gen %.0f late %d busy %d | ",
                                 s.contentFPS, s.generatedFPS, s.lateDropsPerSec, s.busyDropsPerSec), terminator: "")
                    print(String(format: "src %.0f out %.0f | app %.1f e2e %.1f = card %.1f + proc %.1f (fg %.1f sr %.1f nr %.1f gpu %.2f) + pacer %.1f + display %.1f | drop %d",
                                 s.sourceFPS, s.outputFPS, s.appLatencyMs, s.latencyMs, s.captureMs, s.processingMs, s.fgMs, s.srMs, s.nrMs, s.gpuMs, s.pacingDelayMs, s.displayMs, s.dropped))
                    fflush(stdout)
                }
            }
        }
        requestAccess()
        applyModes()
        autoRefreshWindows()
    }

    // MARK: External Runtimes

    func rescanRuntimes() {
        runtimeAvailability = runtimes.rescan()
        applyModes()
    }

    func pickRuntime(for kind: ExternalRuntimeKind) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = (kind == .dlss5)
        panel.allowsMultipleSelection = false
        switch kind {
        case .fsr4:
            panel.message = "Select fsr4-native-macos libfsr4hook.dylib"
        case .netal:
            panel.message = "Select Netal DLSS SR dylib (libnetal_sr.dylib or libfsr4hook.dylib)"
        case .dlss5:
            panel.message = "Select DLSS 5 NR.dlss model package (DLSSMac or dlss5-macos-overlay)"
        }
        if panel.runModal() == .OK, let url = panel.url {
            switch kind {
            case .fsr4: runtimes.customFSR4Path = url.path
            case .netal: runtimes.customNetalPath = url.path
            case .dlss5: runtimes.customDLSS5Path = url.path
            }
            runtimeAvailability = runtimes.availability
            applyModes()
        }
    }

    // MARK: Devices

    private func requestAccess() {
        AVCaptureDevice.requestAccess(for: .video) { _ in
            AVCaptureDevice.requestAccess(for: .audio) { _ in
                DispatchQueue.main.async {
                    self.refreshDevices()
                    if self.defaults.bool(forKey: "autostart") { self.start() }
                    if self.defaults.bool(forKey: "fullscreen") {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { NSApp.windows.first?.toggleFullScreen(nil) }
                    }
                }
            }
        }
    }

    func refreshDevices() {
        videoDevices = CaptureSource.videoDevices()
        audioDevices = CaptureSource.audioDevices()
        // Do not overwrite a saved display/window tag before the initial window list loads.
        let waitingForSavedScreen = isWindowSource && !hasLoadedWindows
        if !waitingForSavedScreen, selectedWindow == nil, !videoDevices.contains(where: { $0.uniqueID == videoID }) {
            if let pick = preferredCaptureDevice() {
                suppressingRestart = true
                videoID = pick.uniqueID
                suppressingRestart = false
            }
        }
        if !audioID.isEmpty, !audioDevices.contains(where: { $0.uniqueID == audioID }) {
            suppressingRestart = true
            audioID = ""
            suppressingRestart = false
        }
        if running, !isWindowSource, !videoDevices.contains(where: { $0.uniqueID == videoID }) {
            stop()
            message = "Video device disconnected."
        }
        refreshFormats()
    }

    private func preferredCaptureDevice() -> AVCaptureDevice? {
        let hints = ["capture", "hdmi", "cam link", "elgato", "macrosilicon", "usb video"]
        let card = videoDevices.first { d in hints.contains { "\(d.localizedName) \(d.manufacturer)".lowercased().contains($0) } }
        return card ?? videoDevices.first
    }

    private func pairAudio() {
        guard let video = videoDevice else { return }
        let brand = video.localizedName.split(separator: " ").first.map(String.init) ?? video.localizedName
        let twin = audioDevices.first { $0.uniqueID.contains(video.localizedName) || $0.localizedName == video.localizedName }
            ?? audioDevices.first { $0.localizedName.hasPrefix(brand + " ") }
        if let twin, twin.uniqueID != audioID { audioID = twin.uniqueID }
    }

    private func refreshFormats() {
        if let window = selectedWindow {
            formats = window.formats
            if !formats.contains(where: { $0.id == formatID }) {
                // Keep the frame rate across screen-source switches and resizes; otherwise the display's own refresh
                // rate (the first entry), so the stream is not capped below what the monitor shows.
                let previousFPS = formatID.hasSuffix(":BGRA")
                    ? Int(formatID.split(separator: "@").last?.split(separator: ":").first ?? "") : nil
                formatID = (formats.first { $0.fps == previousFPS } ?? formats.first)?.id ?? ""
            }
            return
        }
        formats = videoDevice.map(CaptureSource.formats(of:)) ?? []
        if !formats.contains(where: { $0.id == formatID }) {
            // A saved id from before pixel formats were selectable ("WxH@fps") maps to its best format.
            let legacy = formats.first { $0.id.hasPrefix(formatID + ":") }
            formatID = (legacy ?? formats.first)?.id ?? ""
        }
    }

    @ObservationIgnored private var windowRefreshTick = 0
    @ObservationIgnored private var windowRefreshInFlight = false

    /// Keeps the window list current without a click: on launch, on activation and every 3 s while idle. Only once
    /// Screen Recording access exists, so it never shows the permission prompt on its own, and never while running,
    /// where a resized window would change the format and restart capture.
    private func autoRefreshWindows() {
        guard !running, !starting, !windowRefreshInFlight, CGPreflightScreenCaptureAccess() else { return }
        refreshWindows()
    }

    /// Lists displays and windows of other applications. The first call shows the Screen Recording permission prompt.
    func refreshWindows() {
        guard !windowRefreshInFlight else { return }
        windowRefreshInFlight = true
        Task { @MainActor in
            defer { windowRefreshInFlight = false }
            do {
                let list = try await WindowCaptureSource.sources()
                hasLoadedWindows = true
                screenRecordingAuthorized = true
                if windowListError != nil { windowListError = nil }
                // The 3 s auto refresh would otherwise redraw open menus and pickers with an identical list.
                if list != windows {
                    windows = list
                    var icons: [pid_t: NSImage] = [:]
                    for pid in Set(windows.map(\.processID)) where pid > 0 {
                        if let cached = windowIcons[pid] { icons[pid] = cached; continue }
                        if let rasterized = Self.makeMenuIcon(for: pid) {
                            icons[pid] = rasterized
                        }
                    }
                    windowIcons = icons
                }
            } catch {
                hasLoadedWindows = true
                screenRecordingAuthorized = CGPreflightScreenCaptureAccess()
                windows = []
                windowIcons = [:]
                windowListError = "Screen Recording access is needed to capture displays and windows (System Settings › Privacy & Security › Screen & System Audio Recording)."
            }
            if isWindowSource, selectedWindow == nil, !running, !starting {
                suppressingRestart = true
                videoID = preferredCaptureDevice()?.uniqueID ?? windows.first(where: { $0.kind == .display })?.id ?? ""
                suppressingRestart = false
                refreshFormats()
            } else {
                refreshFormats()
            }
            applyModes()
        }
    }

    /// Pre-rasterizes an app's icon into a tiny 16 pt (@2x = 32×32 px) bitmap so the full 1024 px multi-rep NSImage
    /// is never retained inside a drawing-handler closure.
    private static func makeMenuIcon(for pid: pid_t) -> NSImage? {
        guard let icon = NSRunningApplication(processIdentifier: pid)?.icon else { return nil }
        let px = 32
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: px,
            pixelsHigh: px,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return nil }
        rep.size = NSSize(width: 16, height: 16)
        NSGraphicsContext.saveGraphicsState()
        if let ctx = NSGraphicsContext(bitmapImageRep: rep) {
            NSGraphicsContext.current = ctx
            ctx.imageInterpolation = .high
            icon.draw(in: NSRect(x: 0, y: 0, width: 16, height: 16),
                      from: .zero, operation: .copy, fraction: 1.0)
        }
        NSGraphicsContext.restoreGraphicsState()
        let out = NSImage(size: NSSize(width: 16, height: 16))
        out.addRepresentation(rep)
        return out
    }

    func openScreenRecordingSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    /// True for any ScreenCaptureKit source: a display or a window.
    var isWindowSource: Bool { WindowOption.isScreenTag(videoID) }
    var isDisplaySource: Bool { WindowOption.isDisplayTag(videoID) }
    var selectedWindow: WindowOption? { windows.first { $0.id == videoID } }
    var hasSource: Bool { videoDevice != nil || selectedWindow != nil }
    var sourceName: String? { videoDevice?.localizedName ?? selectedWindow?.label }
    var sourceIcon: String {
        if let selected = selectedWindow {
            return selected.kind == .display ? "display" : "macwindow"
        }
        return isDisplaySource ? "display" : isWindowSource ? "macwindow" : "video"
    }

    /// True when capturing the same display that Seis's own window is currently on.
    var isCapturingOwnDisplay: Bool {
        guard let selected = selectedWindow, selected.kind == .display,
              let screen = (NSApp.keyWindow ?? NSApp.mainWindow)?.screen,
              let num = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
        else { return false }
        return CGDirectDisplayID(num.uint32Value) == selected.displayID
    }

    var videoDevice: AVCaptureDevice? { videoDevices.first { $0.uniqueID == videoID } }
    var audioDevice: AVCaptureDevice? { audioDevices.first { $0.uniqueID == audioID } }
    var format: FormatOption? { formats.first { $0.id == formatID } }

    /// Effective source dimensions used for capability checks (tracks live resized window size while streaming).
    var effectiveSourceDims: (w: Int, h: Int)? {
        if isWindowSource, let live = liveWindowSize { return live }
        return format.map { ($0.width, $0.height) }
    }

    // MARK: Capability checks for the current format

    var fgAvailable: Bool { effectiveSourceDims.map { Processor.fgSupported(w: $0.w, h: $0.h, engine: fgEngine) } ?? true }
    var aiScale: Float? { effectiveSourceDims.flatMap { Processor.srScale(w: $0.w, h: $0.h) } }
    var aiAvailable: Bool { effectiveSourceDims == nil || aiScale != nil }

    func upscaleDisabledReason(_ mode: UpscaleMode) -> String? {
        switch mode {
        case .appleAI:
            return !aiAvailable ? "Source must be ≤ 1280 px · falling back to MetalFX" : nil
        case .fsr4:
            return !runtimeAvailability.fsr4Ready ? "libfsr4hook.dylib not installed · falling back to FSR 3 Temporal" : nil
        case .dlss:
            return !runtimeAvailability.netalReady ? "Netal SR dylib not installed · falling back to MetalFX Temporal" : nil
        default:
            return nil
        }
    }

    func fgEngineAvailable(_ engine: FGEngine) -> Bool {
        switch engine {
        case .nvidiaVFG: runtimeAvailability.vfgReady
        case .rife: runtimeAvailability.rifeReady
        default: true
        }
    }

    func fgEngineLabel(_ engine: FGEngine) -> String {
        fgEngineAvailable(engine) ? engine.shortTitle : "\(engine.shortTitle) (Not installed)"
    }

    private func applyPresentationSettings() {
        renderer.setVSync(vsyncEnabled)
        renderer.setQueueTarget(QueueTarget(rawValue: queueTargetRaw) ?? .balanced)
    }

    var effectiveUpscale: UpscaleMode { upscaleEnabled ? upscale : .off }

    private func applyModes() {
        let fg = fgAvailable ? fgMode : .off
        let activeUpscale = effectiveUpscale
        let needMotion = activeUpscale.usesMotionInput && srMotionSource == .opticalFlow
        let dlss5 = DLSS5Config(
            enabled: dlss5Enabled && runtimeAvailability.dlss5Ready,
            networkSize: dlss5NetworkSize,
            mode: dlss5Mode,
            intensity: Float(dlss5Intensity),
            matchedResidual: true
        )
        processor.setModes(fg: fg, aiSR: activeUpscale == .appleAI && aiAvailable, fgEngine: fgEngine,
                           needMotion: needMotion, autoHUDLock: autoHUDLock,
                           dedup30fps: dedup30fps, motionQuality: motionQuality, dlss5: dlss5)
        dlss5State = processor.dlss5Bridge.state
        renderer.setPaced(fg != .off)
        renderer.setMotionSource(srMotionSource)
        renderer.setAntiAliasing(upscaleEnabled && antiAliasing)
        renderer.setUpscale(activeUpscale == .appleAI ? (aiAvailable ? .off : .metalFX) : activeUpscale)
    }

    // MARK: Run

    func toggle() { (running || starting) ? stop() : start() }

    func start() {
        guard hasSource else { return }
        startGeneration &+= 1
        let gen = startGeneration
        startTask?.cancel()
        startTask = nil

        message = nil
        cmioFallbackReason = nil
        starting = true
        liveWindowSize = nil
        stats.resetDrops()
        stats.fail(nil)
        SignalRange.shared.reset()
        processor.reset(releaseResources: false)

        let capture = self.capture
        let windowCapture = self.windowCapture
        let sessionQueue = self.sessionQueue

        if let window = selectedWindow {
            let fmt = format
            let targetW = fmt?.width ?? window.width
            let targetH = fmt?.height ?? window.height
            let fps = fmt?.fps ?? window.refreshHz
            let maxHeight: Int? = (fmt?.isNative ?? true) ? nil : fmt?.height
            let showsCursor = showScreenCursor

            startTask = Task { @MainActor in
                // Ensure any previous capture card session finishes stopping before starting ScreenCaptureKit.
                await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
                    sessionQueue.async {
                        capture.stop()
                        cont.resume()
                    }
                }
                guard self.startGeneration == gen, !Task.isCancelled else { return }

                do {
                    try await windowCapture.start(source: window, width: targetW, height: targetH,
                                                  fps: fps, maxHeight: maxHeight, showsCursor: showsCursor)
                    guard self.startGeneration == gen, !Task.isCancelled else {
                        await windowCapture.stop()
                        return
                    }
                    self.didStart()
                } catch WindowCaptureError.cancelled {
                    return
                } catch is CancellationError {
                    return
                } catch {
                    guard self.startGeneration == gen else { return }
                    self.starting = false
                    self.running = false
                    self.screenRecordingAuthorized = CGPreflightScreenCaptureAccess()
                    self.message = error.localizedDescription
                }
            }
            return
        }

        guard let video = videoDevice else {
            starting = false
            return
        }
        let audio = audioDevice, formatID = formatID, volume = Float(volume), useCMIO = useCoreMediaIO

        startTask = Task { @MainActor in
            // Ensure any active ScreenCaptureKit stream stops completely before starting the capture card.
            await windowCapture.stop()
            guard self.startGeneration == gen, !Task.isCancelled else { return }

            do {
                try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
                    sessionQueue.async {
                        do {
                            try capture.start(video: video, formatID: formatID, audio: audio, volume: volume, useCoreMediaIO: useCMIO)
                            cont.resume()
                        } catch {
                            cont.resume(throwing: error)
                        }
                    }
                }
                guard self.startGeneration == gen, !Task.isCancelled else {
                    sessionQueue.async { capture.stop() }
                    return
                }
                self.didStart()
            } catch {
                guard self.startGeneration == gen else { return }
                self.starting = false
                self.running = false
                self.message = error.localizedDescription
            }
        }
    }

    private func updateLiveWindowConfigIfRunning() {
        guard running, isWindowSource, let window = selectedWindow else { return }
        let fmt = format
        let w = fmt?.width ?? window.width
        let h = fmt?.height ?? window.height
        let fps = fmt?.fps ?? window.refreshHz
        let maxHeight: Int? = (fmt?.isNative ?? true) ? nil : fmt?.height
        windowCapture.update(width: w, height: h, fps: fps, maxHeight: maxHeight, showsCursor: showScreenCursor)
    }

    private func didStart() {
        starting = false
        running = true
        if activity == nil {
            activity = ProcessInfo.processInfo.beginActivity(
                options: [.userInitiated, .latencyCritical, .idleDisplaySleepDisabled], reason: "Live capture")
        }
    }

    func stop() {
        startGeneration &+= 1
        startTask?.cancel()
        startTask = nil

        let capture = self.capture, windowCapture = self.windowCapture
        starting = false
        running = false
        liveWindowSize = nil
        cmioFallbackReason = nil

        // Invalidate Processor immediately so no in-flight GPU/VT frame can reach Renderer after clear().
        processor.reset(releaseResources: true)
        processor.dlss5Bridge.resetHistory()
        processor.nvidiaVFGBridge.reset()
        renderer.clear()

        sessionQueue.async { capture.stop() }
        Task { await windowCapture.stop() }

        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
    }

    private func restartIfRunning() {
        if !suppressingRestart, (running || starting) { start() }
    }

    func toggleFullScreen() {
        NSApp.keyWindow?.toggleFullScreen(nil)
    }
}
