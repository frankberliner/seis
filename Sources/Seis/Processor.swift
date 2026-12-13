import VideoToolbox
import QuartzCore
import Metal
import MetalFX
import MetalPerformanceShaders
import CoreVideo

enum FGMode: String, CaseIterable, Identifiable {
    case off, x2, x3, x4
    var id: Self { self }
    var title: String {
        switch self {
        case .off: "Off"
        case .x2: "2×"
        case .x3: "3×"
        case .x4: "4×"
        }
    }
    /// Points between the previous and current frame to synthesize.
    var phases: [Float] {
        switch self {
        case .off: []
        case .x2: [0.5]
        case .x3: [1.0 / 3.0, 2.0 / 3.0]
        case .x4: [0.25, 0.5, 0.75]
        }
    }
}

enum FGEngine: String, CaseIterable, Identifiable {
    case nvidiaVFG, rife, appleAI, videoToolbox, metalFX, fsr3Flow
    var id: Self { self }
    var title: String {
        switch self {
        case .nvidiaVFG: "NVIDIA VFG (DLSS Video FG)"
        case .rife: "RIFE 4.25 AI (Metal GPU)"
        case .appleAI: "Apple AI (Cinematic FRC)"
        case .videoToolbox: "Apple VT (Low Latency)"
        case .metalFX: "MetalFX Frame Interpolator"
        case .fsr3Flow: "FSR 3 Optical Flow"
        }
    }
    var detail: String {
        switch self {
        case .nvidiaVFG: "NVIDIA DLSS Video FG (MLX/Metal · 720p/Fast ~11 ms, 1080p ~25 ms, 2×/3×/4×)"
        case .rife: "RIFE 4.25 neural video frame generation (native Metal MPSGraph, 2×/3×/4×)"
        case .appleAI: "Apple neural AI frame synthesis (VTFrameRateConversion · 1080p ~13 ms, very clean)"
        case .videoToolbox: "Apple Low-Latency Frame Interpolation (≤ 1080p, ~4 ms lowest latency)"
        case .metalFX: "MetalFX Frame Interpolator + Refined Optical Flow (2×)"
        case .fsr3Flow: "Bidirectional refined optical flow warping (any resolution, 2×/3×/4×)"
        }
    }
}

enum TargetSize: String, CaseIterable, Identifiable {
    case auto, p1080, p1440, p2160, p2880
    var id: Self { self }
    var title: String {
        switch self {
        case .auto: "Display"
        case .p1080: "1080p"
        case .p1440: "2K"
        case .p2160: "4K"
        case .p2880: "5K"
        }
    }
    /// Target long-edge / standard 16:9 height. `nil` means match window/screen fit size.
    var targetDims: (w: Int, h: Int)? {
        switch self {
        case .auto: nil
        case .p1080: (1920, 1080)
        case .p1440: (2560, 1440)
        case .p2160: (3840, 2160)
        case .p2880: (5120, 2880)
        }
    }
    /// Computes aspect-preserving SR output dimensions for a given source & display fit rect.
    func resolvedSize(srcW: Int, srcH: Int, fit: PixelRect) -> (w: Int, h: Int) {
        guard let target = targetDims, srcW > 0, srcH > 0 else { return (fit.w, fit.h) }
        let aspect = Double(srcW) / Double(srcH)
        let targetAspect = Double(target.w) / Double(target.h)
        let (w, h): (Int, Int)
        if aspect >= targetAspect {
            w = target.w
            h = max(2, Int((Double(target.w) / aspect).rounded()) & ~1)
        } else {
            h = target.h
            w = max(2, Int((Double(target.h) * aspect).rounded()) & ~1)
        }
        return (max(w, srcW), max(h, srcH))
    }
}

enum SRMotionSource: String, CaseIterable, Identifiable {
    case zeroMotion, opticalFlow
    var id: Self { self }
    var title: String {
        switch self {
        case .zeroMotion: "Zero motion"
        case .opticalFlow: "Optical flow"
        }
    }
    var detail: String {
        switch self {
        case .zeroMotion: "0 ms overhead · zero block artifacts on video sources (recommended)"
        case .opticalFlow: "Hardware VTMotionEstimation (~2 ms) · temporal reconstruction"
        }
    }
}

enum UpscaleMode: String, CaseIterable, Identifiable {
    case off, metalFX, metalFXTemporal, sgsr, nis, fsr1, fsr3, fsr4, dlss, appleAI
    var id: Self { self }
    var title: String {
        switch self {
        case .off: "Bilinear"
        case .metalFX: "MetalFX Spatial"
        case .metalFXTemporal: "MetalFX Temporal"
        case .sgsr: "Qualcomm SGSR v1"
        case .nis: "NVIDIA NIS"
        case .fsr1: "AMD FSR 1 (EASU + RCAS)"
        case .fsr3: "AMD FSR 3 (Temporal)"
        case .fsr4: "AMD FSR 4.1.2 INT8"
        case .dlss: "NVIDIA DLSS 4 · K (Netal)"
        case .appleAI: "Apple AI Super Resolution"
        }
    }
    var detail: String {
        switch self {
        case .off: "Standard scaling, zero overhead"
        case .metalFX: "Apple MetalFX Spatial · ~0.8 ms, sharp and consistent for video"
        case .metalFXTemporal: "Apple MetalFX Temporal · Zero motion or Optical flow"
        case .sgsr: "Single-pass edge-directed 2D spatial SR · ~0.3 ms, zero ghosting"
        case .nis: "NVIDIA Image Scaling (6-tap directional + sharpening) · ~0.4 ms"
        case .fsr1: "FidelityFX EASU + RCAS · ~0.5 ms, zero ghosting"
        case .fsr3: "EASU + temporal accumulation + RCAS · ~0.6 ms"
        case .fsr4: "AMD FSR 4.1.2 INT8 Lite (Metal 4 MPP neural) · ~2 ms"
        case .dlss: "NVIDIA Transformer Preset K (Netal) · heavy (~50 ms, quality-focused)"
        case .appleAI: "Apple VideoToolbox AI SR · ~2 ms, source up to 1280 px"
        }
    }
    var symbol: String {
        switch self {
        case .off: "square.resize"
        case .metalFX: "sparkles.rectangle.stack"
        case .metalFXTemporal: "wand.and.sparkles"
        case .sgsr: "bolt.shield"
        case .nis: "viewfinder"
        case .fsr1: "bolt.horizontal.circle"
        case .fsr3: "flame"
        case .fsr4: "brain.head.profile"
        case .dlss: "cube.transparent"
        case .appleAI: "cpu"
        }
    }

    var usesMotionInput: Bool {
        switch self {
        case .metalFXTemporal, .fsr3, .fsr4, .dlss: true
        default: false
        }
    }

    var supportsSharpness: Bool {
        switch self {
        case .metalFX, .sgsr, .nis, .fsr1, .fsr3, .fsr4: true
        default: false
        }
    }
}

/// Runs frame interpolation (VideoToolbox, MetalFX Frame Interpolator, FSR 3 Optical-Flow, RIFE, NVIDIA VFG),
/// optical-flow motion estimation, and Apple AI super resolution on a dedicated queue.
/// Always processes the newest frame; frames that arrive while busy replace the waiting one and count as dropped.
final class Processor {
    private let queue = DispatchQueue(label: "seis.process", qos: .userInteractive)
    private let srQueue = DispatchQueue(label: "seis.sr", qos: .userInteractive)
    private let lock = NSLock()
    private var pending: (CVPixelBuffer, CFTimeInterval)?
    private var busy = false
    private var fgMode = FGMode.off
    private var fgEngine = FGEngine.videoToolbox
    private var aiSR = false
    private var needMotion = false
    private var autoHUDLock = true
    private var dedup30fps = true
    private var motionQuality = MotionQuality.balanced
    private var dlss5Config = DLSS5Config()
    private var consecutiveSkips = 0
    private var sessionGeneration: UInt64 = 0
    private let stats: Stats
    private let runtimes: ExternalRuntimes?
    let dlss5Bridge = DLSS5Bridge()
    var onOutput: (([OutFrame]) -> Void)?
    /// Optional streaming hook for multi-frame VT/FRC outputs (emits each synthesized frame as soon as ready).
    /// When `nil`, full batches are delivered via `onOutput` for backwards compatibility.
    var onStreamedFrame: ((OutFrame) -> Void)?

    // Owned by `queue`.
    private var transfer: VTPixelTransferSession?
    private var fg: Session? { didSet { Self.retire(oldValue, replacedBy: fg) } }
    private var frc: Session? { didSet { Self.retire(oldValue, replacedBy: frc) } }
    private var frcSequential = false
    private var previous: (CVPixelBuffer, CFTimeInterval)?
    private var previousNV12: (CVPixelBuffer, CFTimeInterval)?
    /// Last unique capture frame exactly as it arrived (before DLSS 5 or any engine-specific format conversion).
    /// Duplicate and scene-cut detection compare raw input to raw input, because `previous` holds a converted copy
    /// for Apple AI / Apple VT and a comparison across pixel formats never matches.
    private var dedupReference: (CVPixelBuffer, CFTimeInterval)?
    /// Recent intervals between different pictures and their median: the game's own frame period.
    private var contentIntervals: [CFTimeInterval] = []
    private var contentCadence: CFTimeInterval?
    /// Time of the last frame whose picture changed. Content intervals are measured from here, never from a repeat
    /// let through as a still picture: a game hitch (one frame held for 3 signal frames) lets one repeat through,
    /// and measuring the next real frame from it recorded a signal-rate interval, which pulled the cadence to 16.7 ms
    /// and then let every repeat through (30 fps game shown as 120 fps of duplicated 2x output).
    private var lastContentTime: CFTimeInterval?
    /// Previous frame as fed to VFG (BGRA), for restoring static detail after a reduced-resolution pass.
    private var vfgPrevBGRA: CVPixelBuffer?
    /// Real content frame interval (EMA, s), learned only from intervals the processor kept up with.
    private var vfgContentInterval: CFTimeInterval?
    /// Measured VFG cost (EMA, ms) per "width-factor" pass; a factor change makes a different pass.
    private var vfgCost: [String: Double] = [:]
    /// Current rung of `vfgLadder` (0 = native), votes for leaving it, and samples taken since the last switch.
    private var vfgLevel = 0
    private var vfgDownVotes = 0
    private var vfgUpVotes = 0
    private var vfgSamplesSinceSwitch = 0
    /// A rung that just failed is not retried before this time, so the choice settles instead of flapping.
    private var vfgRetryAfter: [Int: CFTimeInterval] = [:]
    private var vfgLadderKey = ""
    /// Signal frames replaced while busy since the last processed frame (guarded by `lock`): the overload signal.
    private var busyDropsSinceProcess = 0
    private let opticalFlow = OpticalFlowEstimator()
    private var cacheFlushCounter = 0

    // Owned by `srQueue`.
    private var sr: Session? { didSet { Self.retire(oldValue, replacedBy: sr) } }
    private var srTransfer: VTPixelTransferSession?

    private static let retireQueue = DispatchQueue(label: "seis.vt-retire", qos: .utility)

    /// VideoToolbox keeps the processor alive inside a completion block it releases on its own queue. If that block
    /// holds the last reference, `-[VTFrameProcessor dealloc]` runs on that queue and its `endSession` does a
    /// `dispatch_sync` onto the same queue, which aborts the app. Ending the session here and holding the processor
    /// a little longer makes the final release happen on `retireQueue` instead.
    private static func retire(_ old: Session?, replacedBy new: Session?) {
        guard let p = old?.processor, p !== new?.processor else { return }
        retireQueue.async {
            p.endSession()
            retireQueue.asyncAfter(deadline: .now() + 2) { withExtendedLifetime(p) {} }
        }
    }

    // Metal resources for MetalFX / FSR 3 Flow / RIFE frame generation (owned by `queue`).
    // Double-buffered ring slots guarded by `gpuInFlight` eliminate GPU texture races completely.
    private struct FGSlot {
        let depth: MTLTexture
        let bwdMotion: MTLTexture
        let fwdMotion: MTLTexture
        let prevBGRA: MTLTexture
        let curBGRA: MTLTexture
        let mfxOutput: MTLTexture
        var depthValue: Float? = nil
    }
    private let device: MTLDevice?
    private let commandQueue: MTLCommandQueue?
    private let fsrEngine: FSRMetalEngine?
    private let rifeEngine: RIFEMetalEngine?
    let nvidiaVFGBridge = NVIDIAVFGBridge()
    private var textureCache: CVMetalTextureCache?
    private var bgraPool: CVPixelBufferPool?
    private var bgraPoolKey = ""
    private var mfxInterpolator: MTLFXFrameInterpolator?
    private var mfxInterpolatorKey = ""
    private var mfxNeedsReset = true
    private var fgSlots: [FGSlot] = []
    private var fgSlotIndex = 0
    private var fgAuxKey = ""
    private let gpuInFlight = DispatchSemaphore(value: 2)

    private struct Session {
        let key: String
        let processor: VTFrameProcessor
        let sourcePool: CVPixelBufferPool
        let destinationPool: CVPixelBufferPool
        let acceptedSourceFormats: Set<OSType>
        let srcW: Int
        let srcH: Int
        var outW = 0, outH = 0
    }

    init(stats: Stats, runtimes: ExternalRuntimes? = nil) {
        self.stats = stats
        self.runtimes = runtimes
        VTPixelTransferSessionCreate(allocator: nil, pixelTransferSessionOut: &transfer)
        VTPixelTransferSessionCreate(allocator: nil, pixelTransferSessionOut: &srTransfer)
        let dev = MTLCreateSystemDefaultDevice()
        self.device = dev
        self.commandQueue = dev?.makeCommandQueue()
        self.fsrEngine = dev.flatMap(FSRMetalEngine.init(device:))
        self.rifeEngine = dev.flatMap(RIFEMetalEngine.init(device:))
        if let dev {
            CVMetalTextureCacheCreate(nil, nil, dev, nil, &textureCache)
        }
    }

    func setModes(fg: FGMode, aiSR: Bool, fgEngine: FGEngine = .videoToolbox, needMotion: Bool = false,
                  autoHUDLock: Bool = true, dedup30fps: Bool = true, motionQuality: MotionQuality = .balanced,
                  dlss5: DLSS5Config = DLSS5Config()) {
        lock.lock()
        let wasDLSS5 = dlss5Config.enabled
        let wasVFG = (fgMode != .off && self.fgEngine == .nvidiaVFG)
        let engineChanged = (self.fgEngine != fgEngine || self.fgMode != fg)
        fgMode = fg
        self.aiSR = aiSR
        self.fgEngine = fgEngine
        self.needMotion = needMotion
        self.autoHUDLock = autoHUDLock
        self.dedup30fps = dedup30fps
        self.motionQuality = motionQuality
        self.dlss5Config = dlss5
        let isPassthrough = (fg == .off && !aiSR && !needMotion && !dlss5.enabled)
        lock.unlock()

        if engineChanged || isPassthrough {
            queue.async { [weak self] in
                guard let self else { return }
                self.mfxNeedsReset = true
                if isPassthrough {
                    self.fg = nil
                    self.frc = nil
                    self.frcSequential = false
                    self.previous = nil
                    self.previousNV12 = nil
                    self.dedupReference = nil
                    self.lastContentTime = nil
                    self.vfgPrevBGRA = nil
                    self.opticalFlow.reset()
                }
            }
        }
        if !aiSR {
            srQueue.async { [weak self] in self?.sr = nil }
        }

        if dlss5.enabled, let avail = runtimes?.availability,
           let runtimePath = avail.dlss5RuntimePath, let modelPath = avail.dlss5ModelPath {
            dlss5Bridge.ensureStarted(runtimePath: runtimePath, modelPath: modelPath)
        } else if wasDLSS5 && !dlss5.enabled {
            DispatchQueue.global(qos: .utility).async { [dlss5Bridge] in
                dlss5Bridge.stop()
            }
        }
        if wasVFG && !(fg != .off && fgEngine == .nvidiaVFG) {
            DispatchQueue.global(qos: .utility).async { [nvidiaVFGBridge] in
                nvidiaVFGBridge.stop()
            }
        }
    }

    func stopExternalProcesses() {
        dlss5Bridge.stop()
        nvidiaVFGBridge.stop()
    }

    /// Invalidates any in-flight frame processing so stale frames cannot reach `Renderer` after stop or source switch.
    /// When `releaseResources` is true (e.g. on Stop), releases cached pixel buffers, pools, VT sessions, and GPU slots.
    func reset(releaseResources: Bool) {
        lock.lock()
        sessionGeneration &+= 1
        pending = nil
        lock.unlock()

        queue.async { [weak self] in
            guard let self else { return }
            self.previous = nil
            self.previousNV12 = nil
            self.dedupReference = nil
            self.vfgPrevBGRA = nil
            self.vfgContentInterval = nil
            self.contentIntervals = []
            self.contentCadence = nil
            self.lastContentTime = nil
            self.consecutiveSkips = 0
            self.frcSequential = false
            self.mfxNeedsReset = true
            self.opticalFlow.reset()
            if let cache = self.textureCache {
                CVMetalTextureCacheFlush(cache, 0)
            }
            if releaseResources {
                self.fg = nil
                self.frc = nil
                self.fgSlots.removeAll()
                self.fgAuxKey = ""
                self.bgraPool = nil
                self.bgraPoolKey = ""
                self.mfxInterpolator = nil
                self.mfxInterpolatorKey = ""
                self.fsrEngine?.releaseScratch()
            }
        }
        if releaseResources {
            srQueue.async { [weak self] in
                self?.sr = nil
            }
        }
    }

    private func isCurrentGeneration(_ gen: UInt64) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return sessionGeneration == gen
    }

    func submit(_ buffer: CVPixelBuffer, at time: CFTimeInterval) {
        lock.lock()
        // Fast-path passthrough: when no FG / AI SR / optical flow / DLSS 5 is active and queue is idle,
        // forward straight to renderer without an extra queue hop. 30 fps dedup only matters for FG (a repeated
        // frame redraws the same picture), so it no longer forces plain capture through the processing queue.
        if fgMode == .off && !aiSR && !needMotion && !dlss5Config.enabled && !busy && pending == nil {
            let callback = onOutput
            lock.unlock()
            callback?([OutFrame(buffer: buffer, contentTime: time, captureTime: time, generated: false)])
            return
        }
        if pending != nil {
            stats.busyDrop()
            busyDropsSinceProcess += 1
        }
        pending = (buffer, time)
        let start = !busy
        busy = true
        lock.unlock()
        if start { queue.async { self.drain() } }
    }

    private func drain() {
        while true {
            lock.lock()
            guard let job = pending else { busy = false; lock.unlock(); return }
            pending = nil
            let gen = sessionGeneration
            let mode = fgMode, engine = fgEngine, wantSR = aiSR, wantMotion = needMotion
            let hudLock = autoHUDLock, dedup = dedup30fps, mq = motionQuality, d5 = dlss5Config
            lock.unlock()
            opticalFlow.setQuality(mq)
            process(job.0, at: job.1, generation: gen, mode: mode, engine: engine, aiSR: wantSR,
                    needMotion: wantMotion, hudLock: hudLock, dedup: dedup,
                    motionQuality: mq, dlss5: d5)
        }
    }

    static func fgSupported(w: Int, h: Int, engine: FGEngine = .videoToolbox) -> Bool {
        switch engine {
        case .nvidiaVFG, .rife:
            return w >= 64 && h >= 64
        case .appleAI:
            return VTFrameRateConversionConfiguration.isSupported && w >= 64 && h >= 64
        case .videoToolbox:
            guard VTLowLatencyFrameInterpolationConfiguration.isSupported,
                  let maxDim = VTLowLatencyFrameInterpolationConfiguration.maximumDimension(forSpatialScaleFactor: 1),
                  let maxPx = VTLowLatencyFrameInterpolationConfiguration.maximumPixelCount(forSpatialScaleFactor: 1)
            else { return false }
            return max(w, h) <= maxDim && w * h <= maxPx
        case .metalFX, .fsr3Flow:
            return w >= 64 && h >= 64
        }
    }

    static func srScale(w: Int, h: Int) -> Float? {
        guard VTLowLatencySuperResolutionScalerConfiguration.isSupported else { return nil }
        return VTLowLatencySuperResolutionScalerConfiguration.supportedScaleFactors(frameWidth: w, frameHeight: h).max()
    }

    private func process(_ rawInput: CVPixelBuffer, at t: CFTimeInterval, generation: UInt64,
                         mode: FGMode, engine: FGEngine,
                         aiSR: Bool, needMotion: Bool, hudLock: Bool, dedup: Bool,
                         motionQuality: MotionQuality, dlss5: DLSS5Config) {
        guard isCurrentGeneration(generation) else { return }
        var input = rawInput
        if dlss5.enabled {
            if let enhanced = dlss5Bridge.processFrame(rawInput, config: dlss5) {
                stats.nrTime(enhanced.ms)
                input = enhanced.buffer
            }
        }
        guard isCurrentGeneration(generation) else { return }

        let w = CVPixelBufferGetWidth(input), h = CVPixelBufferGetHeight(input)
        var outs: [OutFrame] = []
        var source = input
        var motionField: MotionField?

        // A resized window or switched source must never interpolate against a differently-sized previous frame.
        let sameSize = previous.map { CVPixelBufferGetWidth($0.0) == w && CVPixelBufferGetHeight($0.0) == h } ?? false
        if !sameSize && previous != nil {
            previous = nil
            previousNV12 = nil
            dedupReference = nil
            lastContentTime = nil
            vfgPrevBGRA = nil
            consecutiveSkips = 0
            mfxNeedsReset = true
            frcSequential = false
            opticalFlow.reset()
            nvidiaVFGBridge.reset()
        }

        // Repeated-frame removal: a game rendering below the signal rate (30 fps over 60 Hz HDMI, 20 fps, 15 fps,
        // 60 fps over 120 Hz) repeats each frame. Repeats are dropped (< 0.01 ms luma check), so every engine
        // interpolates between the real content frames at their real times and the output follows the game's
        // own rate times the FG factor (30 -> 60, 60 -> 120) instead of filling the signal rate.
        // A repeat is only dropped while it is earlier than the game's own next frame would be (`contentCadence`,
        // learned from real picture changes). Once the picture stays still past that point (paused game, static
        // menu) the repeat goes through as the next content frame, so a still picture keeps the game's rate
        // (30 fps game: 30 -> 60 with 2x) instead of falling to whatever the longest dropped run allows.
        let reference = dedupReference
        // Set when this frame is a repeat let through at the content cadence: the picture did not change.
        var stillPicture = false
        if dedup && !dlss5.enabled, let (refPB, refT) = reference, t > refT, t - refT < Self.duplicateWindow {
            if Self.isNearlyIdentical(refPB, rawInput) {
                if consecutiveSkips < Self.maxDuplicateRun && !repeatIsDue(elapsed: t - refT, refT: refT) {
                    consecutiveSkips += 1
                    return
                }
                stillPicture = true
            } else {
                recordContentInterval(t - (lastContentTime ?? refT))
            }
        }
        consecutiveSkips = 0
        dedupReference = (rawInput, t)
        if !stillPicture {
            lastContentTime = t
            stats.content()
        }

        let maxGap: CFTimeInterval = dlss5.enabled ? 0.35 : 0.1
        let continuous = sameSize && (previous.map { t > $0.1 && t - $0.1 < maxGap } ?? false)
        let sceneCut: Bool = {
            guard continuous, let (refPB, _) = reference else { return false }
            return Self.isSceneCut(refPB, rawInput)
        }()
        if !continuous || sceneCut {
            mfxNeedsReset = true
            frcSequential = false
        }

        if mode != .off && Self.fgSupported(w: w, h: h, engine: engine) {
            switch engine {
            case .nvidiaVFG:
                fg = nil
                frc = nil
                frcSequential = false
                if let avail = runtimes?.availability,
                   let runtimePath = avail.vfgStreamPath, let weightsPath = avail.vfgWeightsPath {
                    let prevTime = previous?.1
                    if !continuous {
                        nvidiaVFGBridge.reset()
                        vfgPrevBGRA = nil
                    }
                    let factor = mode.phases.count + 1
                    lock.lock()
                    let overloaded = busyDropsSinceProcess > 0
                    busyDropsSinceProcess = 0
                    lock.unlock()
                    let maxW = vfgWidth(w: w, h: h, factor: factor, interval: prevTime.map { t - $0 },
                                        continuous: continuous, overloaded: overloaded, now: t)
                    // Feed VFG the same GPU YCbCr->BGRA conversion the Renderer applies to the real frame; a
                    // different decode (VTPixelTransfer guesses the matrix when the capture leaves it untagged)
                    // tints every generated frame, which flickers once real and generated frames alternate.
                    let vfgInput = gpuBGRA(input, w: w, h: h) ?? input
                    if stillPicture, continuous, let prevT = prevTime {
                        // Between two identical pictures every in-between frame is that picture: skip the model
                        // (no model run, no added delay, no synthesis artifacts on a still screen). The worker only
                        // takes this frame as its new previous one (a reset plus a priming frame, ~1 ms), so a slow
                        // fade that stays under the repeat threshold never leaves it a stale picture.
                        nvidiaVFGBridge.reset()
                        _ = nvidiaVFGBridge.submitFrame(vfgInput, factor: factor, runtimePath: runtimePath,
                                                        weightsPath: weightsPath, maxWidth: maxW)
                        outs = mode.phases.map {
                            OutFrame(buffer: vfgInput, contentTime: prevT + Double($0) * (t - prevT), captureTime: t,
                                     generated: true, isSceneCut: false)
                        }
                    } else if let res = nvidiaVFGBridge.submitFrame(vfgInput, factor: factor,
                                                             runtimePath: runtimePath, weightsPath: weightsPath,
                                                             maxWidth: maxW) {
                        if let first = res.frames.first {
                            recordVFGCost(ms: res.ms, w: CVPixelBufferGetWidth(first), factor: factor)
                        }
                        if !res.frames.isEmpty, let prevT = prevTime, continuous {
                            stats.fgTime(res.ms)
                            let times = mode.phases.map { prevT + Double($0) * (t - prevT) }
                            let upscalePool = (maxW > 0 && w > maxW) ? ensureBGRAPool(w: w, h: h) : nil
                            outs = zip(res.frames, times).map { genBuf, contentT in
                                // Restore source dimensions so the Renderer never reallocates work textures & scalers.
                                let matched: CVPixelBuffer
                                if let upscalePool,
                                   CVPixelBufferGetWidth(genBuf) != w || CVPixelBufferGetHeight(genBuf) != h,
                                   let resized = conform(genBuf, to: upscalePool, expectedFormat: kCVPixelFormatType_32BGRA, expectedW: w, expectedH: h) {
                                    matched = resized
                                } else {
                                    matched = genBuf
                                }
                                return OutFrame(buffer: matched, contentTime: contentT, captureTime: t, generated: true, isSceneCut: sceneCut)
                            }
                            // A reduced-resolution pass loses detail that the real frames on either side keep; put the
                            // real pixels back wherever the picture did not change, so static detail (HUD, text,
                            // background, repeated frames) is identical in real and generated frames.
                            if upscalePool != nil, let prevBGRA = vfgPrevBGRA {
                                restoreStaticDetail(outs.map(\.buffer), prev: prevBGRA, next: vfgInput)
                            }
                        }
                    }
                    vfgPrevBGRA = vfgInput
                    if needMotion, let (prevNV12, _) = previousNV12, continuous,
                       let curNV12 = opticalFlow.prepareNV12(input) {
                        motionField = opticalFlow.estimate(prev: prevNV12, cur: curNV12, bidirectional: false)
                        previousNV12 = (curNV12, t)
                    } else if needMotion, let curNV12 = opticalFlow.prepareNV12(input) {
                        previousNV12 = (curNV12, t)
                    }
                    previous = (input, t)
                } else {
                    stats.fail("NVIDIA VFG weights not found.")
                    previous = nil
                    previousNV12 = nil
                }

            case .appleAI:
                fg = nil
                if let session = frcSession(w: w, h: h, quality: motionQuality),
                   let copy = conform(input, for: session) {
                    source = copy
                    if let (prev, prevT) = previous, continuous {
                        outs = interpolateFRC(session, prev: prev, prevT: prevT, cur: copy, t: t,
                                              phases: mode.phases, sequential: frcSequential, sceneCut: sceneCut)
                        frcSequential = !outs.isEmpty
                        if needMotion {
                            motionField = opticalFlow.estimate(prev: prev, cur: copy, bidirectional: false)
                        }
                    } else {
                        frcSequential = false
                    }
                    previous = (copy, t)
                    previousNV12 = (copy, t)
                } else {
                    frc = nil
                    frcSequential = false
                    previous = nil
                    previousNV12 = nil
                }

            case .videoToolbox:
                frc = nil
                frcSequential = false
                if let session = fgSession(w: w, h: h, mode: mode),
                   let copy = conform(input, for: session) {
                    source = copy
                    if let (prev, prevT) = previous, continuous {
                        // VTLowLatencyFrameInterpolation supports binary points (0.25, 0.5, 0.75);
                        // map 3x to [0.25, 0.75] instead of unsupported [1/3, 2/3].
                        let vtPhases: [Float] = (mode == .x3) ? [0.25, 0.75] : mode.phases
                        outs = interpolateVT(session, prev: prev, prevT: prevT, cur: copy, t: t,
                                             phases: vtPhases, sceneCut: sceneCut)
                        if needMotion {
                            motionField = opticalFlow.estimate(prev: prev, cur: copy, bidirectional: false)
                        }
                    }
                    previous = (copy, t)
                    previousNV12 = (copy, t)
                } else {
                    fg = nil
                    previous = nil
                    previousNV12 = nil
                }

            case .rife, .metalFX, .fsr3Flow:
                fg = nil
                frc = nil
                frcSequential = false
                // Convert input to NV12 only when hardware motion estimation is needed (RIFE computes its own neural flow).
                // YUY2/NV12 -> BGRA happens zero-copy on GPU inside `enqueueGPUInterpolation` (no sync VTPixelTransfer copy).
                let wantOF = (engine != .rife) || needMotion
                let curNV12 = wantOF ? opticalFlow.prepareNV12(input) : nil
                if let pool = ensureBGRAPool(w: w, h: h) {
                    source = input
                    if let (prevBuf, prevT) = previous, continuous {
                        // Compute bidirectional flow concurrently on Apple Silicon's Media Engine for FSR 3 Flow,
                        // multi-phase FG, MetalFX (Balanced/High for FB occlusion & border refinement), or MetalFX fallback.
                        let needBidir = (engine == .fsr3Flow)
                            || (engine != .rife && mode.phases.count > 1)
                            || (engine == .metalFX && (motionQuality != .performance || ensureMetalFXInterpolator(w: w, h: h) == nil))
                        let tMotion = CACurrentMediaTime()
                        if wantOF, let (prevNV12, _) = previousNV12, let curNV12 {
                            motionField = opticalFlow.estimate(prev: prevNV12, cur: curNV12, bidirectional: needBidir)
                        }
                        let motionMs = wantOF ? (CACurrentMediaTime() - tMotion) * 1000 : 0
                        let realFrame = OutFrame(buffer: input, contentTime: t, captureTime: t,
                                                 generated: false, motion: motionField, isSceneCut: sceneCut)
                        if enqueueGPUInterpolation(engine: engine, generation: generation,
                                                   prev: prevBuf, prevT: prevT, cur: input, t: t,
                                                   motion: motionField, phases: mode.phases, pool: pool,
                                                   realFrame: realFrame, w: w, h: h, motionMs: motionMs,
                                                   hudLock: hudLock, motionQuality: motionQuality,
                                                   aiSR: aiSR, isSceneCut: sceneCut) {
                            previous = (input, t)
                            if let curNV12 { previousNV12 = (curNV12, t) }
                            return
                        }
                    }
                    previous = (input, t)
                    if let curNV12 { previousNV12 = (curNV12, t) }
                } else {
                    previous = nil
                    previousNV12 = nil
                }
            }
        } else {
            fg = nil
            frc = nil
            frcSequential = false
            if needMotion {
                let curNV12 = opticalFlow.prepareNV12(input)
                if let (prevNV12, prevT) = previousNV12, t > prevT, t - prevT < 0.1, let curNV12 {
                    motionField = opticalFlow.estimate(prev: prevNV12, cur: curNV12,
                                                       bidirectional: motionQuality != .performance)
                }
                previous = (input, t)
                if let curNV12 { previousNV12 = (curNV12, t) }
            } else {
                previous = dedup ? (input, t) : nil
                previousNV12 = nil
                opticalFlow.reset()
            }
        }

        outs.append(OutFrame(buffer: source, contentTime: t, captureTime: t, generated: false,
                             motion: motionField, isSceneCut: sceneCut))

        if aiSR {
            outs = applyAISROnQueue(outs, w: w, h: h)
        }
        guard isCurrentGeneration(generation) else { return }
        stats.generated(outs.reduce(0) { $0 + ($1.generated ? 1 : 0) })
        onOutput?(outs)
    }

    // MARK: - Apple AI Frame Rate Conversion (Neural Optical Flow + Synthesis)

    private func interpolateFRC(_ s: Session, prev: CVPixelBuffer, prevT: CFTimeInterval, cur: CVPixelBuffer,
                                t: CFTimeInterval, phases: [Float], sequential: Bool, sceneCut: Bool) -> [OutFrame] {
        let dests = phases.compactMap { _ in makeBuffer(s.destinationPool) }
        guard dests.count == phases.count,
              let src = VTFrameProcessorFrame(buffer: prev, presentationTimeStamp: cmTime(prevT)),
              let next = VTFrameProcessorFrame(buffer: cur, presentationTimeStamp: cmTime(t))
        else { return [] }
        let times = phases.map { prevT + Double($0) * (t - prevT) }
        let frames = zip(dests, times).compactMap { VTFrameProcessorFrame(buffer: $0, presentationTimeStamp: cmTime($1)) }
        guard frames.count == phases.count,
              let params = VTFrameRateConversionParameters(sourceFrame: src, nextFrame: next, opticalFlow: nil,
                                                           interpolationPhase: phases,
                                                           submissionMode: (sequential && !sceneCut) ? .sequential : .random,
                                                           destinationFrames: frames)
        else { return [] }
        let start = CACurrentMediaTime()
        let outFrames = zip(dests, times).map { OutFrame(buffer: $0, contentTime: $1, captureTime: t, generated: true, isSceneCut: sceneCut) }
        let error = runVT(s.processor, params, outFrames: outFrames)
        if let error {
            stats.fail("Apple AI FG: \(error.localizedDescription)")
            frc = nil
            frcSequential = false
            return []
        }
        stats.fgTime((CACurrentMediaTime() - start) * 1000)
        return outFrames
    }

    // MARK: - VideoToolbox Frame Interpolation

    private func interpolateVT(_ s: Session, prev: CVPixelBuffer, prevT: CFTimeInterval, cur: CVPixelBuffer,
                               t: CFTimeInterval, phases: [Float], sceneCut: Bool) -> [OutFrame] {
        let dests = phases.compactMap { _ in makeBuffer(s.destinationPool) }
        guard dests.count == phases.count,
              let src = VTFrameProcessorFrame(buffer: cur, presentationTimeStamp: cmTime(t)),
              let prv = VTFrameProcessorFrame(buffer: prev, presentationTimeStamp: cmTime(prevT))
        else { return [] }
        let times = phases.map { prevT + Double($0) * (t - prevT) }
        let frames = zip(dests, times).compactMap { VTFrameProcessorFrame(buffer: $0, presentationTimeStamp: cmTime($1)) }
        guard frames.count == phases.count,
              let params = VTLowLatencyFrameInterpolationParameters(sourceFrame: src, previousFrame: prv, interpolationPhase: phases, destinationFrames: frames)
        else { return [] }
        let start = CACurrentMediaTime()
        let outFrames = zip(dests, times).map { OutFrame(buffer: $0, contentTime: $1, captureTime: t, generated: true, isSceneCut: sceneCut) }
        let error = runVT(s.processor, params, outFrames: outFrames)
        if let error {
            stats.fail("Frame generation: \(error.localizedDescription)")
            fg = nil
            return []
        }
        stats.fgTime((CACurrentMediaTime() - start) * 1000)
        return outFrames
    }

    // MARK: - Race-Free Ring-Buffered Async GPU Frame Interpolation (MetalFX / FSR 3 Optical-Flow / RIFE)

    private func enqueueGPUInterpolation(engine: FGEngine, generation: UInt64,
                                         prev: CVPixelBuffer, prevT: CFTimeInterval, cur: CVPixelBuffer,
                                         t: CFTimeInterval, motion: MotionField?, phases: [Float],
                                         pool: CVPixelBufferPool, realFrame: OutFrame, w: Int, h: Int,
                                         motionMs: Double, hudLock: Bool, motionQuality: MotionQuality,
                                         aiSR: Bool, isSceneCut: Bool) -> Bool {
        guard let queue = commandQueue, let fsr = fsrEngine,
              ensureFGAuxSlots(w: w, h: h), !fgSlots.isEmpty
        else { return false }

        // Periodically flush CVMetalTextureCache so recycled IOSurfaces don't accumulate.
        cacheFlushCounter += 1
        if cacheFlushCounter >= 60, let cache = textureCache {
            cacheFlushCounter = 0
            CVMetalTextureCacheFlush(cache, 0)
        }

        // Never overwrite an in-flight ring slot; prevents GPU texture tearing completely.
        gpuInFlight.wait()
        let idx = fgSlotIndex
        fgSlotIndex = (fgSlotIndex + 1) % fgSlots.count
        let slot = fgSlots[idx]

        guard let cb = queue.makeCommandBuffer() else {
            gpuInFlight.signal()
            return false
        }
        let mpsCB: MPSCommandBuffer? = (engine == .rife) ? MPSCommandBuffer(commandBuffer: cb) : nil
        let prepCB: MTLCommandBuffer = mpsCB ?? cb

        var keepAlive: [CVMetalTexture] = []
        var keepAliveBuffers: [CVPixelBuffer] = [prev, cur]
        let retainedMotion = motion

        guard let prevTex = bindOrConvertBGRA(prev, into: slot.prevBGRA, commandBuffer: prepCB,
                                              fsr: fsr, pool: pool,
                                              keepAlive: &keepAlive, keepAliveBuffers: &keepAliveBuffers),
              let curTex = bindOrConvertBGRA(cur, into: slot.curBGRA, commandBuffer: prepCB,
                                             fsr: fsr, pool: pool,
                                             keepAlive: &keepAlive, keepAliveBuffers: &keepAliveBuffers)
        else {
            gpuInFlight.signal()
            return false
        }

        let useMidpointOnly = (engine == .metalFX) && phases.count == 1
        let activeMFXInterp = useMidpointOnly ? ensureMetalFXInterpolator(w: w, h: h) : nil

        var hasBwd = false
        var hasFwd = false
        if engine != .rife {
            // MetalFX Frame Interpolator uses non-reversed depth = 0.5.
            let targetDepth: Float = 0.5
            if slot.depthValue != targetDepth {
                fsr.encodeFillDepth(commandBuffer: cb, depth: slot.depth, value: targetDepth)
                fgSlots[idx].depthValue = targetDepth
            }
            let bwdBlock = motion.flatMap { flowTexture($0.backward) }
            let fwdBlock = motion?.forward.flatMap { flowTexture($0) }
            if let bwdBlock { keepAlive.append(bwdBlock.ref) }
            if let fwdBlock { keepAlive.append(fwdBlock.ref) }

            if let motion, let bwdBlock {
                fsr.encodeExpandMotion(commandBuffer: cb,
                                       blocks: bwdBlock.texture,
                                       denseMotion: slot.bwdMotion,
                                       coverage: motion.coverage,
                                       vectorScale: motion.vectorScale,
                                       lumaGuide: curTex,
                                       dstFrame: prevTex,
                                       oppositeBlocks: fwdBlock?.texture,
                                       hudLock: hudLock,
                                       slotIndex: idx)
                hasBwd = true
            } else {
                fsr.encodeZeroMotion(commandBuffer: cb, motion: slot.bwdMotion)
            }

            // MetalFX 2x only consumes `bwdMotion`; skip expanding `fwdMotion` unless FSR 3 Flow or fallback needs it.
            let needDenseFwd = (activeMFXInterp == nil)
            if needDenseFwd {
                if let motion, let fwdBlock {
                    fsr.encodeExpandMotion(commandBuffer: cb,
                                           blocks: fwdBlock.texture,
                                           denseMotion: slot.fwdMotion,
                                           coverage: motion.coverage,
                                           vectorScale: motion.vectorScale,
                                           lumaGuide: prevTex,
                                           dstFrame: curTex,
                                           oppositeBlocks: bwdBlock?.texture,
                                           hudLock: hudLock,
                                           slotIndex: idx)
                    hasFwd = true
                } else {
                    fsr.encodeZeroMotion(commandBuffer: cb, motion: slot.fwdMotion)
                }
            }
        }

        var generated: [OutFrame] = []
        let tSubmit = CACurrentMediaTime()

        if engine == .rife, let mpsCB, let rife = rifeEngine, let weightsPath = runtimes?.availability.rifeWeightsPath {
            let flowDown: Int = switch motionQuality {
            case .performance: 4
            case .balanced: 2
            case .quality: 1
            }
            var outBufs: [CVPixelBuffer] = []
            var outTexs: [MTLTexture] = []
            var activePhases: [Float] = []
            outBufs.reserveCapacity(phases.count)
            outTexs.reserveCapacity(phases.count)
            activePhases.reserveCapacity(phases.count)
            for phase in phases {
                guard let outBuf = makeBuffer(pool), let outTex = bgraTexture(outBuf) else { continue }
                keepAlive.append(outTex.ref)
                outBufs.append(outBuf)
                outTexs.append(outTex.texture)
                activePhases.append(phase)
            }
            // Pack prev/next once per frame pair across all 2x/3x/4x phases.
            let ok = !outTexs.isEmpty && rife.encodeInterpolatePhases(
                commandBuffer: mpsCB,
                prev: prevTex, next: curTex,
                outputs: outTexs, phases: activePhases,
                weightsPath: weightsPath, flowDownscale: flowDown
            )
            for i in 0..<outBufs.count {
                if !ok {
                    fsr.encodeFlowInterpolate(commandBuffer: mpsCB.commandBuffer, prev: prevTex, next: curTex,
                                              forwardFlow: slot.fwdMotion, backwardFlow: slot.bwdMotion, output: outTexs[i],
                                              phase: activePhases[i], hasFlow: false, hudLock: hudLock, isSceneCut: isSceneCut)
                } else if hudLock {
                    fsr.encodeHUDLock(commandBuffer: mpsCB.commandBuffer, prev: prevTex, next: curTex, generated: outTexs[i])
                }
                generated.append(OutFrame(buffer: outBufs[i], contentTime: prevT + Double(activePhases[i]) * (t - prevT),
                                          captureTime: t, generated: true, isSceneCut: isSceneCut))
            }
        } else if useMidpointOnly, let outBuf = makeBuffer(pool), let outTex = bgraTexture(outBuf) {
            keepAlive.append(outTex.ref)
            var handled = false
            var usedPrivateOutput = false

            if hasBwd, let interp = activeMFXInterp {
                // Respect MTLFXFrameInterpolator contract: fieldOfView in degrees (60.0), non-reversed depth (0.5),
                // explicit history reset on first frame/discontinuity/scene cut, and `.private` output texture + blit.
                interp.colorTexture = curTex
                interp.prevColorTexture = prevTex
                interp.depthTexture = slot.depth
                interp.motionTexture = slot.bwdMotion
                interp.outputTexture = slot.mfxOutput
                interp.motionVectorScaleX = 1.0
                interp.motionVectorScaleY = 1.0
                interp.deltaTime = Float(max(t - prevT, 1.0 / 240.0))
                interp.nearPlane = 0.1
                interp.farPlane = 1000.0
                interp.fieldOfView = 60.0
                interp.aspectRatio = Float(w) / Float(max(h, 1))
                interp.isDepthReversed = false
                interp.shouldResetHistory = mfxNeedsReset || isSceneCut
                interp.encode(commandBuffer: cb)
                mfxNeedsReset = false
                handled = true
                usedPrivateOutput = true
            }

            if !handled {
                fsr.encodeFlowInterpolate(commandBuffer: cb, prev: prevTex, next: curTex,
                                          forwardFlow: slot.fwdMotion, backwardFlow: slot.bwdMotion, output: outTex.texture,
                                          phase: 0.5, hasFlow: hasFwd && hasBwd, hudLock: hudLock, isSceneCut: isSceneCut)
            } else if usedPrivateOutput {
                if hudLock {
                    fsr.encodeHUDLock(commandBuffer: cb, prev: prevTex, next: curTex, generated: slot.mfxOutput)
                }
                if let blit = cb.makeBlitCommandEncoder() {
                    blit.copy(from: slot.mfxOutput, to: outTex.texture)
                    blit.endEncoding()
                }
            } else if hudLock {
                fsr.encodeHUDLock(commandBuffer: cb, prev: prevTex, next: curTex, generated: outTex.texture)
            }
            generated.append(OutFrame(buffer: outBuf, contentTime: prevT + 0.5 * (t - prevT),
                                      captureTime: t, generated: true, isSceneCut: isSceneCut))
        } else {
            for phase in phases {
                guard let outBuf = makeBuffer(pool), let outTex = bgraTexture(outBuf) else { continue }
                keepAlive.append(outTex.ref)
                fsr.encodeFlowInterpolate(commandBuffer: cb, prev: prevTex, next: curTex,
                                          forwardFlow: slot.fwdMotion, backwardFlow: slot.bwdMotion, output: outTex.texture,
                                          phase: phase, hasFlow: hasFwd && hasBwd, hudLock: hudLock, isSceneCut: isSceneCut)
                generated.append(OutFrame(buffer: outBuf, contentTime: prevT + Double(phase) * (t - prevT),
                                          captureTime: t, generated: true, isSceneCut: isSceneCut))
            }
        }

        generated.append(realFrame)
        let batch = generated
        let callback = self.onOutput
        let stats = self.stats
        let sem = self.gpuInFlight
        let finalCB: MTLCommandBuffer = mpsCB?.commandBuffer ?? cb
        let isRife = (mpsCB != nil)
        let runAISR = aiSR && Self.srScale(w: w, h: h) != nil
        finalCB.addCompletedHandler { [weak self] finished in
            _ = keepAlive
            _ = keepAliveBuffers
            _ = retainedMotion
            sem.signal()
            guard let self, self.isCurrentGeneration(generation) else { return }
            let elapsedMs = isRife
                ? (CACurrentMediaTime() - tSubmit) * 1000
                : max(0, (finished.gpuEndTime - finished.gpuStartTime) * 1000)
            stats.fgTime(motionMs + elapsedMs)
            stats.generated(batch.reduce(0) { $0 + ($1.generated ? 1 : 0) })
            if runAISR {
                self.srQueue.async { [weak self] in
                    guard let self, self.isCurrentGeneration(generation) else { return }
                    let upscaled = self.applyAISRLocked(batch, w: w, h: h)
                    guard self.isCurrentGeneration(generation) else { return }
                    callback?(upscaled)
                }
            } else {
                callback?(batch)
            }
        }
        if let mpsCB {
            mpsCB.commit()
        } else {
            cb.commit()
        }
        return true
    }

    // MARK: - Apple AI Super Resolution

    private func applyAISROnQueue(_ frames: [OutFrame], w: Int, h: Int) -> [OutFrame] {
        srQueue.sync { applyAISRLocked(frames, w: w, h: h) }
    }

    private func applyAISRLocked(_ frames: [OutFrame], w: Int, h: Int) -> [OutFrame] {
        guard let scale = Self.srScale(w: w, h: h), let session = srSession(w: w, h: h, scale: scale) else {
            sr = nil
            return frames
        }
        return frames.map { upscale($0, session) }
    }

    private func upscale(_ f: OutFrame, _ s: Session) -> OutFrame {
        guard let src = conform(f.buffer, for: s, using: srTransfer), let dst = makeBuffer(s.destinationPool),
              let sf = VTFrameProcessorFrame(buffer: src, presentationTimeStamp: cmTime(f.contentTime)),
              let df = VTFrameProcessorFrame(buffer: dst, presentationTimeStamp: cmTime(f.contentTime))
        else { return f }
        let start = CACurrentMediaTime()
        if let error = run(s.processor, VTLowLatencySuperResolutionScalerParameters(sourceFrame: sf, destinationFrame: df)) {
            stats.fail("Super resolution: \(error.localizedDescription)")
            sr = nil
            return f
        }
        stats.srTime((CACurrentMediaTime() - start) * 1000)
        return OutFrame(buffer: dst, contentTime: f.contentTime, captureTime: f.captureTime,
                        generated: f.generated, motion: f.motion, isSceneCut: f.isSceneCut)
    }

    // MARK: - Sessions & Resource Pools

    private func frcSession(w: Int, h: Int, quality: MotionQuality) -> Session? {
        let q: VTFrameRateConversionConfiguration.QualityPrioritization = (quality == .quality) ? .quality : .normal
        let key = "frc-\(w)x\(h)-\(q.rawValue)"
        if let frc, frc.key == key { return frc }
        frc = nil
        frcSequential = false
        previous = nil
        guard let cfg = VTFrameRateConversionConfiguration(frameWidth: w, frameHeight: h, usePrecomputedFlow: false,
                                                           qualityPrioritization: q, revision: .revision1)
        else { stats.fail("Apple AI FG could not be opened at this resolution."); return nil }
        frc = start(key: key, cfg, sourceAttrs: cfg.sourcePixelBufferAttributes, destAttrs: cfg.destinationPixelBufferAttributes, w: w, h: h, outW: w, outH: h)
        return frc
    }

    private func fgSession(w: Int, h: Int, mode: FGMode) -> Session? {
        let key = "\(w)x\(h)-\(mode.rawValue)"
        if let fg, fg.key == key { return fg }
        fg = nil
        previous = nil
        guard let cfg = VTLowLatencyFrameInterpolationConfiguration(frameWidth: w, frameHeight: h, numberOfInterpolatedFrames: (mode == .x3 || mode == .x4) ? 2 : 1)
        else { stats.fail("Frame generation could not be opened at this resolution."); return nil }
        fg = start(key: key, cfg, sourceAttrs: cfg.sourcePixelBufferAttributes, destAttrs: cfg.destinationPixelBufferAttributes, w: w, h: h, outW: w, outH: h)
        return fg
    }

    private func srSession(w: Int, h: Int, scale: Float) -> Session? {
        let key = "\(w)x\(h)-\(scale)"
        if let sr, sr.key == key { return sr }
        sr = nil
        let cfg = VTLowLatencySuperResolutionScalerConfiguration(frameWidth: w, frameHeight: h, scaleFactor: scale)
        let outW = Int((Float(w) * scale).rounded()), outH = Int((Float(h) * scale).rounded())
        sr = start(key: key, cfg, sourceAttrs: cfg.sourcePixelBufferAttributes, destAttrs: cfg.destinationPixelBufferAttributes, w: w, h: h, outW: outW, outH: outH)
        return sr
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

    private func ensureFGAuxSlots(w: Int, h: Int) -> Bool {
        let key = "\(w)x\(h)"
        if key == fgAuxKey, fgSlots.count == 2 { return true }
        fgAuxKey = key
        fgSlots.removeAll()
        fgSlotIndex = 0
        guard let device else { return false }
        let dDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r32Float, width: w, height: h, mipmapped: false)
        dDesc.usage = [.shaderRead, .shaderWrite]
        dDesc.storageMode = .private
        let mDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rg16Float, width: w, height: h, mipmapped: false)
        mDesc.usage = [.shaderRead, .shaderWrite]
        mDesc.storageMode = .private
        let bgraDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: w, height: h, mipmapped: false)
        bgraDesc.usage = [.shaderRead, .shaderWrite]
        bgraDesc.storageMode = .private
        let oDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: w, height: h, mipmapped: false)
        oDesc.usage = [.shaderRead, .shaderWrite, .renderTarget]
        oDesc.storageMode = .private
        for _ in 0..<2 {
            guard let d = device.makeTexture(descriptor: dDesc),
                  let b = device.makeTexture(descriptor: mDesc),
                  let f = device.makeTexture(descriptor: mDesc),
                  let pBGRA = device.makeTexture(descriptor: bgraDesc),
                  let cBGRA = device.makeTexture(descriptor: bgraDesc),
                  let o = device.makeTexture(descriptor: oDesc)
            else { return false }
            fgSlots.append(FGSlot(depth: d, bwdMotion: b, fwdMotion: f, prevBGRA: pBGRA, curBGRA: cBGRA, mfxOutput: o))
        }
        return fgSlots.count == 2
    }

    private func ensureMetalFXInterpolator(w: Int, h: Int) -> MTLFXFrameInterpolator? {
        let key = "\(w)x\(h)"
        if key == mfxInterpolatorKey { return mfxInterpolator }
        mfxInterpolatorKey = key
        mfxInterpolator = nil
        mfxNeedsReset = true
        guard let device else { return nil }
        let d = MTLFXFrameInterpolatorDescriptor()
        d.colorTextureFormat = .bgra8Unorm
        d.outputTextureFormat = .bgra8Unorm
        d.depthTextureFormat = .r32Float
        d.motionTextureFormat = .rg16Float
        d.inputWidth = w
        d.inputHeight = h
        d.outputWidth = w
        d.outputHeight = h
        d.requiresPrevColorTexture = true
        mfxInterpolator = d.makeFrameInterpolator(device: device)
        return mfxInterpolator
    }

    private func bgraTexture(_ pb: CVPixelBuffer) -> (texture: MTLTexture, ref: CVMetalTexture)? {
        guard let cache = textureCache else { return nil }
        var ref: CVMetalTexture?
        CVMetalTextureCacheCreateTextureFromImage(nil, cache, pb, nil, .bgra8Unorm,
                                                  CVPixelBufferGetWidth(pb), CVPixelBufferGetHeight(pb), 0, &ref)
        guard let ref, let tex = CVMetalTextureGetTexture(ref) else { return nil }
        return (tex, ref)
    }

    private func planeTexture(_ pb: CVPixelBuffer, plane: Int, format: MTLPixelFormat, w: Int, h: Int) -> (texture: MTLTexture, ref: CVMetalTexture)? {
        guard let cache = textureCache else { return nil }
        var ref: CVMetalTexture?
        CVMetalTextureCacheCreateTextureFromImage(nil, cache, pb, nil, format, w, h, plane, &ref)
        guard let ref, let tex = CVMetalTextureGetTexture(ref) else { return nil }
        return (tex, ref)
    }

    /// Binds BGRA inputs zero-copy or converts YUY2/UYVY/NV12/P010 inputs into `dst` on the GPU
    /// inside the active command buffer (eliminating synchronous `VTPixelTransferSession` copies).
    private func bindOrConvertBGRA(_ pb: CVPixelBuffer, into dst: MTLTexture, commandBuffer cb: MTLCommandBuffer,
                                   fsr: FSRMetalEngine, pool: CVPixelBufferPool,
                                   keepAlive: inout [CVMetalTexture],
                                   keepAliveBuffers: inout [CVPixelBuffer]) -> MTLTexture? {
        let fmt = CVPixelBufferGetPixelFormatType(pb)
        let w = CVPixelBufferGetWidth(pb), h = CVPixelBufferGetHeight(pb)
        let hasSurface = CVPixelBufferGetIOSurface(pb) != nil

        if hasSurface && w == dst.width && h == dst.height {
            if fmt == kCVPixelFormatType_32BGRA, let t = bgraTexture(pb) {
                keepAlive.append(t.ref)
                return t.texture
            }
            let isFull = SignalRange.shared.isFull(pb)
            let matrix = CVBufferCopyAttachment(pb, kCVImageBufferYCbCrMatrixKey, nil) as? String
            let isBT601 = matrix == (kCVImageBufferYCbCrMatrix_ITU_R_601_4 as String)

            if fmt == kCVPixelFormatType_422YpCbCr8_yuvs || fmt == kCVPixelFormatType_422YpCbCr8 {
                let isYUYV = (fmt == kCVPixelFormatType_422YpCbCr8_yuvs)
                let mtlFmt: MTLPixelFormat = isYUYV ? .gbgr422 : .bgrg422
                if let t = planeTexture(pb, plane: 0, format: mtlFmt, w: w, h: h) {
                    keepAlive.append(t.ref)
                    fsr.encodeConvertYUY2ToBGRA(commandBuffer: cb, yuy2: t.texture, output: dst,
                                                isYUYV: isYUYV, isFullRange: isFull, isBT601: isBT601)
                    return dst
                }
            } else if CVPixelBufferGetPlaneCount(pb) == 2 {
                let tenBit = fmt == kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange
                    || fmt == kCVPixelFormatType_420YpCbCr10BiPlanarFullRange
                let yFmt: MTLPixelFormat = tenBit ? .r16Unorm : .r8Unorm
                let cFmt: MTLPixelFormat = tenBit ? .rg16Unorm : .rg8Unorm
                if let yT = planeTexture(pb, plane: 0, format: yFmt,
                                         w: CVPixelBufferGetWidthOfPlane(pb, 0),
                                         h: CVPixelBufferGetHeightOfPlane(pb, 0)),
                   let cT = planeTexture(pb, plane: 1, format: cFmt,
                                         w: CVPixelBufferGetWidthOfPlane(pb, 1),
                                         h: CVPixelBufferGetHeightOfPlane(pb, 1)) {
                    keepAlive.append(yT.ref)
                    keepAlive.append(cT.ref)
                    fsr.encodeConvertNV12ToBGRA(commandBuffer: cb, yPlane: yT.texture, cbcrPlane: cT.texture,
                                                output: dst, isFullRange: isFull, isBT601: isBT601)
                    return dst
                }
            }
        }

        // Fallback for non-IOSurface or exotic pixel buffers.
        guard let bgra = conform(pb, to: pool, expectedFormat: kCVPixelFormatType_32BGRA,
                                 expectedW: dst.width, expectedH: dst.height),
              let t = bgraTexture(bgra)
        else { return nil }
        keepAliveBuffers.append(bgra)
        keepAlive.append(t.ref)
        return t.texture
    }

    // MARK: - NVIDIA VFG Resolution Choice

    /// Reduced VFG pass widths, tried in order when the pass above does not fit; a source narrower than a rung skips it.
    private static let vfgReducedWidths = [1600, 1280, 960, 640]
    /// Share of the content frame interval a pass may take; the rest covers capture, conversion and rendering.
    private static let vfgBudgetShare = 0.8
    /// A higher rung is only tried when its predicted cost leaves this much of the budget free.
    private static let vfgUpShare = 0.7
    /// Frames in a row over budget (or dropping frames) before stepping down, and within budget before stepping up.
    /// A switch restarts the VFG worker, so stepping down is quick and stepping up is slow.
    private static let vfgDownFrames = 6
    private static let vfgUpFrames = 90
    /// Cost samples ignored after a switch while the new worker warms up.
    private static let vfgWarmupSamples = 3
    /// How long a rung that failed is not retried.
    private static let vfgRetryDelay: CFTimeInterval = 30

    /// Native width first, then the reduced widths below it.
    private func vfgLadder(w: Int) -> [Int] {
        [w] + Self.vfgReducedWidths.filter { $0 < w }
    }

    /// Picks the VFG pass width (0 = native) so the selected factor is always delivered: every real game frame gets its
    /// `factor - 1` generated frames on whatever Mac this runs on. The highest rung whose measured cost fits between two
    /// real game frames is used. Dropped signal frames while busy mean it does not fit, whatever the cost estimate says:
    /// once frames are lost the measured interval between processed frames grows and would hide the overload.
    private func vfgWidth(w: Int, h: Int, factor: Int, interval: CFTimeInterval?, continuous: Bool,
                          overloaded: Bool, now: CFTimeInterval) -> Int {
        let ladder = vfgLadder(w: w)
        let key = "\(w)x\(h)-f\(factor)"
        if key != vfgLadderKey {
            // New source size or factor: start native again and learn this pass from scratch.
            vfgLadderKey = key
            vfgLevel = 0
            vfgDownVotes = 0
            vfgUpVotes = 0
            vfgSamplesSinceSwitch = 0
            vfgRetryAfter = [:]
        }
        vfgLevel = min(vfgLevel, ladder.count - 1)

        if continuous, !overloaded, let interval, interval > 0 {
            vfgContentInterval = vfgContentInterval.map { $0 + (interval - $0) * 0.1 } ?? interval
        }
        let budgetMs = (vfgContentInterval ?? 1.0 / 30.0) * 1000 * Self.vfgBudgetShare
        let width = ladder[vfgLevel]
        // A (re)started worker loads weights and drops frames meanwhile: judge a rung only once it is warm.
        guard vfgSamplesSinceSwitch > Self.vfgWarmupSamples else { return vfgLevel == 0 ? 0 : width }
        let measured = vfgCost["\(width)-f\(factor)"]

        if overloaded || (measured.map { $0 > budgetMs } ?? false) {
            vfgUpVotes = 0
            vfgDownVotes += 1
            if vfgDownVotes >= Self.vfgDownFrames, vfgLevel < ladder.count - 1 {
                vfgRetryAfter[vfgLevel] = now + Self.vfgRetryDelay
                switchVFGLevel(to: vfgLevel + 1)
                NSLog("Seis: VFG %dx -> %d px wide (over budget %.1f ms)", factor, ladder[vfgLevel], budgetMs)
            }
        } else {
            vfgDownVotes = 0
            if vfgLevel > 0, now >= (vfgRetryAfter[vfgLevel - 1] ?? 0),
               let up = predictedVFGCost(width: ladder[vfgLevel - 1], factor: factor), up < budgetMs / Self.vfgBudgetShare * Self.vfgUpShare {
                vfgUpVotes += 1
                if vfgUpVotes >= Self.vfgUpFrames {
                    switchVFGLevel(to: vfgLevel - 1)
                    NSLog("Seis: VFG %dx -> %d px wide (fits)", factor, ladder[vfgLevel])
                }
            } else {
                vfgUpVotes = 0
            }
        }
        return vfgLevel == 0 ? 0 : ladder[vfgLevel]
    }

    private func switchVFGLevel(to level: Int) {
        vfgLevel = level
        vfgDownVotes = 0
        vfgUpVotes = 0
        vfgSamplesSinceSwitch = 0
    }

    /// Measured cost of a pass, or, when it has not run yet, the nearest measured pass scaled by pixel count.
    private func predictedVFGCost(width: Int, factor: Int) -> Double? {
        if let ms = vfgCost["\(width)-f\(factor)"] { return ms }
        let measured = vfgCost.compactMap { key, ms -> (Int, Double)? in
            let parts = key.split(separator: "-")
            guard parts.count == 2, parts[1] == "f\(factor)", let w = Int(parts[0]) else { return nil }
            return (w, ms)
        }
        guard let nearest = measured.min(by: { abs($0.0 - width) < abs($1.0 - width) }) else { return nil }
        let ratio = Double(width) / Double(nearest.0)
        return nearest.1 * ratio * ratio
    }

    private func recordVFGCost(ms: Double, w: Int, factor: Int) {
        guard ms > 0, w > 0 else { return }
        vfgSamplesSinceSwitch += 1
        guard vfgSamplesSinceSwitch > Self.vfgWarmupSamples else { return }
        let key = "\(w)-f\(factor)"
        vfgCost[key] = vfgCost[key].map { $0 + (ms - $0) * 0.1 } ?? ms
    }

    /// Replaces generated pixels with the real frame wherever `prev` and `next` match (the HUD-lock static test),
    /// on the GPU, before the frames are handed on.
    private func restoreStaticDetail(_ generated: [CVPixelBuffer], prev: CVPixelBuffer, next: CVPixelBuffer) {
        guard let queue = commandQueue, let fsr = fsrEngine, let cb = queue.makeCommandBuffer(),
              let prevTex = bgraTexture(prev), let nextTex = bgraTexture(next)
        else { return }
        var refs: [CVMetalTexture] = [prevTex.ref, nextTex.ref]
        for buffer in generated {
            guard let genTex = bgraTexture(buffer),
                  genTex.texture.width == nextTex.texture.width, genTex.texture.height == nextTex.texture.height
            else { continue }
            refs.append(genTex.ref)
            fsr.encodeHUDLock(commandBuffer: cb, prev: prevTex.texture, next: nextTex.texture, generated: genTex.texture)
        }
        cb.commit()
        cb.waitUntilCompleted()
        withExtendedLifetime(refs) {}
    }

    /// Converts a capture frame to BGRA8 with the GPU YCbCr shader (same matrix and range handling as the Renderer
    /// and the RIFE / MetalFX paths) and waits for it (well under 1 ms). Returns BGRA input unchanged and `nil` when the
    /// frame cannot be converted on the GPU, so the caller can fall back to its own conversion.
    private func gpuBGRA(_ pb: CVPixelBuffer, w: Int, h: Int) -> CVPixelBuffer? {
        if CVPixelBufferGetPixelFormatType(pb) == kCVPixelFormatType_32BGRA { return pb }
        guard let queue = commandQueue, let fsr = fsrEngine, let pool = ensureBGRAPool(w: w, h: h),
              let out = makeBuffer(pool), let outTex = bgraTexture(out), let cb = queue.makeCommandBuffer()
        else { return nil }
        var keepAlive: [CVMetalTexture] = [outTex.ref]
        var keepAliveBuffers: [CVPixelBuffer] = [pb]
        guard let converted = bindOrConvertBGRA(pb, into: outTex.texture, commandBuffer: cb, fsr: fsr, pool: pool,
                                                keepAlive: &keepAlive, keepAliveBuffers: &keepAliveBuffers),
              converted === outTex.texture
        else { return nil }
        cb.commit()
        cb.waitUntilCompleted()
        withExtendedLifetime((keepAlive, keepAliveBuffers)) {}
        return cb.status == .completed ? out : nil
    }

    private func flowTexture(_ pb: CVPixelBuffer) -> (texture: MTLTexture, ref: CVMetalTexture)? {
        guard let cache = textureCache else { return nil }
        var ref: CVMetalTexture?
        CVMetalTextureCacheCreateTextureFromImage(nil, cache, pb, nil, .rg16Float,
                                                  CVPixelBufferGetWidth(pb), CVPixelBufferGetHeight(pb), 0, &ref)
        guard let ref, let tex = CVMetalTextureGetTexture(ref) else { return nil }
        return (tex, ref)
    }

    /// Model loading can take longer than a frame; it blocks only this queue.
    private func start(key: String, _ cfg: VTFrameProcessorConfiguration, sourceAttrs: [String: Any], destAttrs: [String: Any],
                       w: Int, h: Int, outW: Int, outH: Int) -> Session? {
        let p = VTFrameProcessor()
        do {
            try p.startSession(configuration: cfg)
        } catch {
            stats.fail("Failed to start session: \(error.localizedDescription)")
            return nil
        }
        guard let sp = Self.pool(sourceAttrs, w: w, h: h), let dp = Self.pool(destAttrs, w: outW, h: outH) else {
            p.endSession()
            return nil
        }
        let formats = Self.acceptedFormats(from: sourceAttrs)
        stats.fail(nil)
        return Session(key: key, processor: p, sourcePool: sp, destinationPool: dp,
                       acceptedSourceFormats: formats, srcW: w, srcH: h, outW: outW, outH: outH)
    }

    private static func acceptedFormats(from attrs: [String: Any]) -> Set<OSType> {
        let raw = attrs[kCVPixelBufferPixelFormatTypeKey as String]
        if let list = raw as? [NSNumber] {
            return Set(list.map { OSType($0.uint32Value) })
        }
        if let one = raw as? NSNumber {
            return [OSType(one.uint32Value)]
        }
        return [kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange]
    }

    private static func pool(_ attrs: [String: Any], w: Int, h: Int) -> CVPixelBufferPool? {
        let defaults: [String: Any] = [
            kCVPixelBufferWidthKey as String: w,
            kCVPixelBufferHeightKey as String: h,
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
            kCVPixelBufferMetalCompatibilityKey as String: true,
        ]
        let merged = attrs.merging(defaults) { required, _ in required }
        var pool: CVPixelBufferPool?
        CVPixelBufferPoolCreate(nil, nil, merged as CFDictionary, &pool)
        return pool
    }

    // MARK: Helpers

    private func makeBuffer(_ pool: CVPixelBufferPool) -> CVPixelBuffer? {
        var pb: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pb)
        return pb
    }

    /// Zero-copy fast path when `buffer` already satisfies the session's pixel format, size, and IOSurface contract.
    private func conform(_ buffer: CVPixelBuffer, for session: Session,
                         using xfer: VTPixelTransferSession? = nil) -> CVPixelBuffer? {
        if CVPixelBufferGetIOSurface(buffer) != nil,
           CVPixelBufferGetWidth(buffer) == session.srcW,
           CVPixelBufferGetHeight(buffer) == session.srcH,
           session.acceptedSourceFormats.contains(CVPixelBufferGetPixelFormatType(buffer)) {
            return buffer
        }
        return conform(buffer, to: session.sourcePool, using: xfer ?? transfer)
    }

    private func conform(_ buffer: CVPixelBuffer, to pool: CVPixelBufferPool,
                         expectedFormat: OSType? = nil, expectedW: Int? = nil, expectedH: Int? = nil,
                         using xfer: VTPixelTransferSession? = nil) -> CVPixelBuffer? {
        if let expectedFormat, let expectedW, let expectedH,
           CVPixelBufferGetIOSurface(buffer) != nil,
           CVPixelBufferGetPixelFormatType(buffer) == expectedFormat,
           CVPixelBufferGetWidth(buffer) == expectedW,
           CVPixelBufferGetHeight(buffer) == expectedH {
            return buffer
        }
        guard let xfer = xfer ?? transfer, let out = makeBuffer(pool) else { return nil }
        CVBufferPropagateAttachments(buffer, out)
        return VTPixelTransferSessionTransferImage(xfer, from: buffer, to: out) == noErr ? out : nil
    }

    private func run(_ p: VTFrameProcessor, _ params: VTFrameProcessorParameters) -> Error? {
        let done = DispatchSemaphore(value: 0)
        var failure: Error?
        p.process(parameters: params) { _, error in
            failure = error
            done.signal()
        }
        done.wait()
        return failure
    }

    /// Uses `process(parameters:frameOutputHandler:)` when streaming multi-frame outputs to emit intermediate frames
    /// as soon as VideoToolbox finishes each one; falls back to batch completion otherwise.
    private func runVT(_ p: VTFrameProcessor, _ params: VTFrameProcessorParameters, outFrames: [OutFrame]) -> Error? {
        guard outFrames.count > 1, let streamCallback = onStreamedFrame else {
            return run(p, params)
        }
        let done = DispatchSemaphore(value: 0)
        var failure: Error?
        var emitted = 0
        p.__process(with: params) { _, _, isFinal, error in
            if let error {
                failure = error
            } else if emitted < outFrames.count {
                streamCallback(outFrames[emitted])
                emitted += 1
            }
            if isFinal || error != nil {
                done.signal()
            }
        }
        done.wait()
        return failure
    }

    private func cmTime(_ t: CFTimeInterval) -> CMTime { CMTime(seconds: t, preferredTimescale: 1_000_000_000) }

    /// Format-accurate 64-point subsampled luma stats (< 0.005 ms) supporting NV12, YUY2 (`yuvs`), UYVY (`2vuy`), and BGRA.
    static func lumaDiffStats(_ a: CVPixelBuffer, _ b: CVPixelBuffer, earlyExitSum: Int? = nil) -> (mad: Double, maxDiff: Int)? {
        let w = CVPixelBufferGetWidth(a), h = CVPixelBufferGetHeight(a)
        let fmt = CVPixelBufferGetPixelFormatType(a)
        guard w == CVPixelBufferGetWidth(b), h == CVPixelBufferGetHeight(b),
              fmt == CVPixelBufferGetPixelFormatType(b),
              w >= 32, h >= 32
        else { return nil }

        CVPixelBufferLockBaseAddress(a, .readOnly)
        CVPixelBufferLockBaseAddress(b, .readOnly)
        defer {
            CVPixelBufferUnlockBaseAddress(a, .readOnly)
            CVPixelBufferUnlockBaseAddress(b, .readOnly)
        }

        let planar = CVPixelBufferIsPlanar(a)
        guard let ptrA = (planar ? CVPixelBufferGetBaseAddressOfPlane(a, 0) : CVPixelBufferGetBaseAddress(a))?.assumingMemoryBound(to: UInt8.self),
              let ptrB = (planar ? CVPixelBufferGetBaseAddressOfPlane(b, 0) : CVPixelBufferGetBaseAddress(b))?.assumingMemoryBound(to: UInt8.self)
        else { return nil }
        let strideA = planar ? CVPixelBufferGetBytesPerRowOfPlane(a, 0) : CVPixelBufferGetBytesPerRow(a)
        let strideB = planar ? CVPixelBufferGetBytesPerRowOfPlane(b, 0) : CVPixelBufferGetBytesPerRow(b)

        let isBGRA = (fmt == kCVPixelFormatType_32BGRA)
        let isUYVY = (fmt == kCVPixelFormatType_422YpCbCr8) // 2vuy: [Cb, Y0, Cr, Y1] -> Y is at byte +1
        let isYUY2 = (fmt == kCVPixelFormatType_422YpCbCr8_yuvs) // yuvs: [Y0, Cb, Y1, Cr] -> Y is at byte 0
        guard planar || isBGRA || isUYVY || isYUY2 else { return nil }

        let bpp = planar ? 1 : (isBGRA ? 4 : 2)
        let yOffset = isUYVY ? 1 : 0

        var totalDiff = 0
        var maxDiff = 0
        for gy in 1...8 {
            let row = (h * gy) / 9
            let rowA = ptrA + row * strideA
            let rowB = ptrB + row * strideB
            for gx in 1...8 {
                let col = ((w * gx) / 9) * bpp
                let yA: Int
                let yB: Int
                if isBGRA {
                    // BT.709 integer luma from BGRA ([B, G, R, A])
                    yA = (19 * Int(rowA[col]) + 183 * Int(rowA[col + 1]) + 54 * Int(rowA[col + 2])) >> 8
                    yB = (19 * Int(rowB[col]) + 183 * Int(rowB[col + 1]) + 54 * Int(rowB[col + 2])) >> 8
                } else {
                    yA = Int(rowA[col + yOffset])
                    yB = Int(rowB[col + yOffset])
                }
                let d = abs(yA - yB)
                totalDiff += d
                if d > maxDiff { maxDiff = d }
                if let limit = earlyExitSum, totalDiff > limit {
                    return (Double(totalDiff) / 64.0, maxDiff)
                }
            }
        }
        return (Double(totalDiff) / 64.0, maxDiff)
    }

    static func meanLumaDiff(_ a: CVPixelBuffer, _ b: CVPixelBuffer, earlyExitSum: Int? = nil) -> Double? {
        lumaDiffStats(a, b, earlyExitSum: earlyExitSum)?.mad
    }

    /// Whether a repeated picture `elapsed` after the last frame let through is where the game's next frame is due.
    /// With no cadence learned yet, the signal is assumed to carry content at half its rate (30 fps over 60 Hz).
    /// After a real picture change the game must have missed a whole frame (1.25 cadences) before a repeat counts
    /// as a still picture: games with uneven 30 fps pacing hold single frames for 3 signal frames, and passing
    /// those repeats turned a 30 fps game into ~75 fps of duplicated 2x output. Once the picture is still, further
    /// repeats go through at the cadence itself, so a paused game or static menu keeps the game's rate.
    private func repeatIsDue(elapsed: CFTimeInterval, refT: CFTimeInterval) -> Bool {
        guard let cadence = contentCadence else { return consecutiveSkips >= 1 }
        let refIsStill = (lastContentTime ?? refT) < refT
        return elapsed >= cadence * (refIsStill ? 0.75 : 1.25)
    }

    /// Records the time between two different pictures; the median of recent intervals is the content cadence,
    /// so a single long or short pair (a game's own hitch) does not move it.
    private func recordContentInterval(_ interval: CFTimeInterval) {
        guard interval > 0.004, interval < Self.duplicateWindow + 0.02 else { return }
        contentIntervals.append(interval)
        if contentIntervals.count > 15 { contentIntervals.removeFirst() }
        guard contentIntervals.count >= 5 else { return }
        contentCadence = contentIntervals.sorted()[contentIntervals.count / 2]
    }

    /// Longest run of repeated frames dropped in a row: 3 covers content down to a quarter of the signal rate (15 fps at 60 Hz).
    static let maxDuplicateRun = 3
    /// Repeats are only dropped within this time of the last unique frame, so the next unique frame (at most
    /// 4 signal frames later, ~67 ms at 60 Hz) stays inside the 100 ms interpolation gap.
    static let duplicateWindow: CFTimeInterval = 0.06

    /// Ultra-fast 64-point luma comparison (< 0.005 ms) to detect repeated frames in 30 fps console games over 60 Hz HDMI.
    /// Tolerates real HDMI/USB capture quantization noise (MAD <= 1.8, max point diff <= 8) while preserving genuine motion.
    static func isNearlyIdentical(_ a: CVPixelBuffer, _ b: CVPixelBuffer) -> Bool {
        guard let stats = lumaDiffStats(a, b, earlyExitSum: 120) else { return false }
        return stats.mad <= 1.8 && stats.maxDiff <= 8
    }

    /// Fast 64-point subsampled MAD scene-cut detector (mean luma jump > 35 / 255).
    static func isSceneCut(_ a: CVPixelBuffer, _ b: CVPixelBuffer) -> Bool {
        guard let mad = meanLumaDiff(a, b) else { return false }
        return mad > 35.0
    }
}
