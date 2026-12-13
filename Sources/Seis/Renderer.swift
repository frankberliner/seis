import AppKit
import Metal
import MetalFX
import QuartzCore
import CoreVideo
import CoreGraphics

private let shaderSource = """
#include <metal_stdlib>
using namespace metal;

struct VOut { float4 pos [[position]]; float2 uv; };

vertex VOut fullscreen(uint vid [[vertex_id]]) {
    float2 p = float2((vid << 1) & 2, vid & 2);
    VOut o;
    o.pos = float4(p * 2.0 - 1.0, 0.0, 1.0);
    o.uv = float2(p.x, 1.0 - p.y);
    return o;
}

struct YUVParams { float4 r; float4 g; float4 b; float4 o; };

// Drawing a 1080p frame into a smaller window with one bilinear tap per screen pixel skips source pixels, which
// shows up as shimmering grain on foliage and fine texture. When a screen pixel covers more than one source texel,
// four bilinear taps spread over its footprint are averaged instead (a cheap box filter, still a single pass).
// YCbCr -> RGB is affine, so averaging the raw samples before conversion gives the same result.
struct Footprint { float2 dx; float2 dy; bool minified; };

static Footprint footprint(float2 uv, float2 texSize) {
    float2 du = dfdx(uv), dv = dfdy(uv);
    Footprint f;
    f.dx = du * 0.25;
    f.dy = dv * 0.25;
    f.minified = max(length(du * texSize), length(dv * texSize)) > 1.05;
    return f;
}

static float4 boxSample(texture2d<float> t, float2 uv, Footprint f) {
    constexpr sampler s(filter::linear, address::clamp_to_edge);
    if (!f.minified) return t.sample(s, uv);
    return 0.25 * (t.sample(s, uv - f.dx - f.dy) + t.sample(s, uv + f.dx - f.dy)
                 + t.sample(s, uv - f.dx + f.dy) + t.sample(s, uv + f.dx + f.dy));
}

static float3 yuvSample(float2 uv, texture2d<float> yTex, texture2d<float> cTex, constant YUVParams& p) {
    Footprint f = footprint(uv, float2(yTex.get_width(), yTex.get_height()));
    float y = (boxSample(yTex, uv, f).r - p.o.x) * p.o.y;
    float2 c = boxSample(cTex, uv, f).rg - 0.50196;
    float3 v = float3(y, c);
    return saturate(float3(dot(p.r.xyz, v), dot(p.g.xyz, v), dot(p.b.xyz, v)));
}

// 4:2:2 packed (YUY2/UYVY) through a gbgr422/bgrg422 texture: the sampler returns G = Y, B = Cb, R = Cr per pixel.
static float3 yuy2Sample(float2 uv, texture2d<float> tex, constant YUVParams& p) {
    Footprint f = footprint(uv, float2(tex.get_width(), tex.get_height()));
    float3 t = boxSample(tex, uv, f).rgb;
    float3 v = float3((t.g - p.o.x) * p.o.y, t.b - 0.50196, t.r - 0.50196);
    return saturate(float3(dot(p.r.xyz, v), dot(p.g.xyz, v), dot(p.b.xyz, v)));
}

static float4 copySample(float2 uv, texture2d<float> t) {
    return boxSample(t, uv, footprint(uv, float2(t.get_width(), t.get_height())));
}

fragment float4 yuvToRGB(VOut in [[stage_in]],
                         texture2d<float> yTex [[texture(0)]],
                         texture2d<float> cTex [[texture(1)]],
                         constant YUVParams& p [[buffer(0)]]) {
    return float4(yuvSample(in.uv, yTex, cTex, p), 1.0);
}

fragment float4 yuy2ToRGB(VOut in [[stage_in]],
                          texture2d<float> tex [[texture(0)]],
                          constant YUVParams& p [[buffer(0)]]) {
    return float4(yuy2Sample(in.uv, tex, p), 1.0);
}

fragment float4 copyTexture(VOut in [[stage_in]], texture2d<float> t [[texture(0)]]) {
    return copySample(in.uv, t);
}

// Photo-editor color grade, fused into the final presentation pass (a: exposure, brightness, contrast, highlights;
// b: shadows, saturation, vibrance, warmth; c: tint, gamma). All zero = identity.
struct ColorGrade { float4 a; float4 b; float4 c; };

static float3 grade(float3 c, constant ColorGrade& g) {
    const float3 W = float3(0.2126, 0.7152, 0.0722);
    // Exposure and white balance act on linear light, like a camera.
    float3 lin = pow(saturate(c), 2.2) * exp2(g.a.x);
    float warm = g.b.w, tint = g.c.x;
    lin *= float3(1.0 + 0.20 * warm + 0.08 * tint, 1.0 - 0.14 * tint, 1.0 - 0.20 * warm + 0.08 * tint);
    c = pow(saturate(lin), 1.0 / 2.2);
    // Highlights / shadows: luma-masked lifts that leave the other end of the range alone.
    float l = dot(c, W);
    c += g.a.w * 0.30 * smoothstep(0.45, 1.0, l) + g.b.x * 0.30 * (1.0 - smoothstep(0.0, 0.55, l));
    // Contrast around mid grey, brightness as black-level offset, gamma as a midtone curve.
    c = (c - 0.5) * exp2(g.a.z) + 0.5 + g.a.y * 0.25;
    c = pow(saturate(c), exp2(-g.c.y));
    // Saturation, plus vibrance that favours muted colours.
    l = dot(c, W);
    float chroma = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
    float s = (1.0 + g.b.y) * (1.0 + g.b.z * (1.0 - chroma));
    return saturate(mix(float3(l), c, s));
}

fragment float4 yuvToRGBGraded(VOut in [[stage_in]],
                               texture2d<float> yTex [[texture(0)]],
                               texture2d<float> cTex [[texture(1)]],
                               constant YUVParams& p [[buffer(0)]],
                               constant ColorGrade& g [[buffer(1)]]) {
    return float4(grade(yuvSample(in.uv, yTex, cTex, p), g), 1.0);
}

fragment float4 yuy2ToRGBGraded(VOut in [[stage_in]],
                                texture2d<float> tex [[texture(0)]],
                                constant YUVParams& p [[buffer(0)]],
                                constant ColorGrade& g [[buffer(1)]]) {
    return float4(grade(yuy2Sample(in.uv, tex, p), g), 1.0);
}

fragment float4 copyTextureGraded(VOut in [[stage_in]], texture2d<float> t [[texture(0)]],
                                  constant ColorGrade& g [[buffer(1)]]) {
    return float4(grade(copySample(in.uv, t).rgb, g), 1.0);
}
"""

private struct YUVParams {
    var r: SIMD4<Float>, g: SIMD4<Float>, b: SIMD4<Float>, o: SIMD4<Float>
}

/// Presents frames with Direct-to-Display hygiene, converting YUV to RGB and optionally upscaling with:
/// MetalFX Spatial, MetalFX Temporal, Qualcomm SGSR v1, NVIDIA NIS, AMD FSR 1 (EASU+RCAS),
/// AMD FSR 3 (Temporal), AMD FSR 4.1.2 INT8 (fsr4-native-macos), or NVIDIA DLSS SR (Netal).
final class Renderer: NSObject, CAMetalDisplayLinkDelegate {
    let device: MTLDevice
    let layer = CAMetalLayer()
    private let commandQueue: MTLCommandQueue
    private let yuvPipeline: MTLRenderPipelineState
    private let yuy2Pipeline: MTLRenderPipelineState
    private let copyPipeline: MTLRenderPipelineState
    private let yuvGradedPipeline: MTLRenderPipelineState
    private let yuy2GradedPipeline: MTLRenderPipelineState
    private let copyGradedPipeline: MTLRenderPipelineState
    private let fsrEngine: FSRMetalEngine
    private let runtimes: ExternalRuntimes?
    private var textureCache: CVMetalTextureCache?
    private var link: CAMetalDisplayLink?  // guarded by renderLock
    private let renderLock = NSLock()
    private let stats: Stats

    // Dedicated immediate render & windowed low-latency timer queues so nextDrawable() never stalls Processor.
    private let immediateQueue = DispatchQueue(label: "seis.render.immediate", qos: .userInteractive)
    private let pacingTimerQueue = DispatchQueue(label: "seis.render.timer", qos: .userInteractive)

    // Lock ordering rule: always acquire `renderLock` before `lock`, never `lock` before `renderLock`.
    private let lock = NSLock()
    private var pacer = FramePacer()
    /// Newest `contentTime` accepted by `enqueue`; guarded by `lock`. Frames must never move backwards in time.
    private var newestEnqueuedContent: CFTimeInterval?
    private var upscale = UpscaleMode.off
    private var targetSize = TargetSize.auto
    private var motionSource = SRMotionSource.zeroMotion
    private var antiAliasing = false
    private var sharpness: Float = 0.75
    private var colorGrade: ColorGradeParams?  // nil = neutral, use ungraded pipelines
    private var resetTemporal = true
    private var current: OutFrame?
    private var needsRedraw = false

    // Immediate queue state (guarded by `lock`).
    private var pendingImmediate: (frame: OutFrame, holdMs: Double, isRedraw: Bool)?
    private var immediateBusy = false
    private var scheduledTimers: [DispatchSourceTimer] = []
    private var timerGeneration: UInt64 = 0

    // Display geometry & dynamic pacing telemetry (guarded by `lock` unless noted).
    private var smoothedDisplayLead: CFTimeInterval = 1.0 / 60.0
    private var preferredOutputFPS: Float = 0
    private var appliedPreferredFPS: Float = 0
    private var nativePixelSize: (w: Int, h: Int)?
    private var screenPointSize: CGSize?
    private var lastGeometry: (srcW: Int, srcH: Int, fit: PixelRect)?

    // Presentation mode flags (guarded by `renderLock`).
    private var wantsPaced = false
    private var attached = false
    private var vsyncEnabled = true
    private var isFullscreen = false
    private var windowObservers: [NSObjectProtocol] = []

    // Upscaler resources, guarded by `renderLock`.
    private var spatialScaler: MTLFXSpatialScaler?
    private var spatialKey = ""
    private var temporalScaler: MTLFXTemporalScaler?
    private var temporalKey = ""
    private var workKey = ""
    private var workInput: MTLTexture?
    private var workPrevInput: MTLTexture?
    private var workAA: MTLTexture?
    private var workScratch: MTLTexture?
    private var workOutput: MTLTexture?
    private var workDepth: MTLTexture?
    private var workDepthStencil: MTLTexture?
    private var workMotion: MTLTexture?
    private var workZeroMotion: MTLTexture?
    private var workReactive: MTLTexture?
    private var depthInitialized = false
    private var depthIsPseudo = false
    private var depthStencilInitialized = false
    private var prevInputValid = false
    private var fsr4WasWarm = false
    private var recordedGeometryKey = ""
    private var cacheFlushCounter = 0

    private(set) var displayHz = 60

    init?(stats: Stats, runtimes: ExternalRuntimes? = nil) {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue(),
              let library = try? device.makeLibrary(source: shaderSource, options: nil),
              let fsr = FSRMetalEngine(device: device)
        else { return nil }
        func pipeline(_ fragment: String) -> MTLRenderPipelineState? {
            let d = MTLRenderPipelineDescriptor()
            d.vertexFunction = library.makeFunction(name: "fullscreen")
            d.fragmentFunction = library.makeFunction(name: fragment)
            d.colorAttachments[0].pixelFormat = .bgra8Unorm
            return try? device.makeRenderPipelineState(descriptor: d)
        }
        guard let yuv = pipeline("yuvToRGB"), let yuy2 = pipeline("yuy2ToRGB"), let copy = pipeline("copyTexture"),
              let yuvG = pipeline("yuvToRGBGraded"), let yuy2G = pipeline("yuy2ToRGBGraded"),
              let copyG = pipeline("copyTextureGraded") else { return nil }
        self.device = device
        self.commandQueue = queue
        self.yuvPipeline = yuv
        self.yuy2Pipeline = yuy2
        self.copyPipeline = copy
        self.yuvGradedPipeline = yuvG
        self.yuy2GradedPipeline = yuy2G
        self.copyGradedPipeline = copyG
        self.fsrEngine = fsr
        self.runtimes = runtimes
        self.stats = stats
        super.init()
        CVMetalTextureCacheCreate(nil, nil, device, nil, &textureCache)
        layer.device = device
        layer.pixelFormat = .bgra8Unorm
        // Consoles encode SDR for an sRGB / gamma 2.2 display. Tagging the layer BT.709 made ColorSync decode it
        // with the camera curve (~1.96), so the picture no longer matched the console plugged straight into the
        // monitor. sRGB shares BT.709 primaries, so only the tone curve changes.
        layer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
        layer.backgroundColor = NSColor.black.cgColor
        // Apple Silicon Direct-to-Display contract: opaque layer + framebufferOnly + double buffering.
        layer.isOpaque = true
        layer.framebufferOnly = true
        layer.maximumDrawableCount = 2
        // Default VSync ON prevents mid-scanout tearing (especially with FSR 4.1.2 / 60-into-150 Hz).
        layer.displaySyncEnabled = true

        let nc = NotificationCenter.default
        windowObservers.append(nc.addObserver(forName: NSWindow.didEnterFullScreenNotification, object: nil, queue: nil) { [weak self] _ in
            self?.setFullScreen(true)
        })
        windowObservers.append(nc.addObserver(forName: NSWindow.didExitFullScreenNotification, object: nil, queue: nil) { [weak self] _ in
            self?.setFullScreen(false)
        })
    }

    deinit {
        for obs in windowObservers { NotificationCenter.default.removeObserver(obs) }
        cancelScheduledTimers()
    }

    func setUpscale(_ mode: UpscaleMode) {
        lock.lock()
        if upscale != mode {
            upscale = mode
            resetTemporal = true
        }
        needsRedraw = true
        let prewarm = pendingFSR4PrewarmLocked()
        lock.unlock()
        if let p = prewarm {
            runtimes?.prewarmFSR4Async(renderW: p.inW, renderH: p.inH, displayW: p.outW, displayH: p.outH)
        }
        requestRedrawIfImmediate()
    }

    func setTargetSize(_ size: TargetSize) {
        lock.lock()
        if targetSize != size {
            targetSize = size
            resetTemporal = true
        }
        needsRedraw = true
        let prewarm = pendingFSR4PrewarmLocked()
        lock.unlock()
        if let p = prewarm {
            runtimes?.prewarmFSR4Async(renderW: p.inW, renderH: p.inH, displayW: p.outW, displayH: p.outH)
        }
        requestRedrawIfImmediate()
    }

    /// Computes FSR 4 prewarm dimensions from the last observed source/fit geometry (caller holds `lock`).
    private func pendingFSR4PrewarmLocked() -> (inW: Int, inH: Int, outW: Int, outH: Int)? {
        guard upscale == .fsr4, let g = lastGeometry else { return nil }
        let srDim = resolvedSRSize(targetSize: targetSize, srcW: g.srcW, srcH: g.srcH,
                                   fit: g.fit, nativePixels: nativePixelSize)
        guard srDim.w > g.srcW || srDim.h > g.srcH else { return nil }
        return (g.srcW, g.srcH, srDim.w, srDim.h)
    }

    func setMotionSource(_ source: SRMotionSource) {
        lock.lock()
        if motionSource != source {
            motionSource = source
            resetTemporal = true
        }
        needsRedraw = true
        lock.unlock()
        requestRedrawIfImmediate()
    }

    func setAntiAliasing(_ enabled: Bool) {
        lock.lock()
        antiAliasing = enabled
        needsRedraw = true
        lock.unlock()
        requestRedrawIfImmediate()
    }

    func setSharpness(_ value: Float) {
        lock.lock()
        sharpness = min(max(value, 0), 1)
        needsRedraw = true
        lock.unlock()
        requestRedrawIfImmediate()
    }

    /// Color grade fused into the final presentation pass; neutral settings cost nothing.
    func setImageAdjustments(_ adjustments: ImageAdjustments) {
        lock.lock()
        colorGrade = adjustments.isActive ? adjustments.shaderParams : nil
        needsRedraw = true
        lock.unlock()
        requestRedrawIfImmediate()
    }

    /// Toggles VSync (`displaySyncEnabled`) and switches windowed FG between DisplayLink and low-latency timer pacing.
    func setVSync(_ enabled: Bool) {
        renderLock.lock()
        vsyncEnabled = enabled
        updatePresentationPathLocked()
        renderLock.unlock()
    }

    /// Updates LSFG-style pacing queue depth target (`0` ultra-low, `1` balanced, `2` smooth).
    func setQueueTarget(_ target: QueueTarget) {
        lock.lock()
        pacer.queueTarget = target
        lock.unlock()
    }

    func setFullScreen(_ full: Bool) {
        renderLock.lock()
        if isFullscreen != full {
            isFullscreen = full
            updatePresentationPathLocked()
        }
        renderLock.unlock()
    }

    /// Three presentation paths:
    /// 1. Immediate (FG off): submits to dedicated `.userInteractive` queue (drop-if-busy so `nextDrawable()` never stalls capture/process).
    /// 2. Windowed Low-Latency Timer Pacing (FG on + windowed + VSync off): bypasses 4-refresh (26.6 ms) windowed `CAMetalDisplayLink`
    ///    by presenting frame 0 immediately and scheduling subsequent FG frames on a high-precision timer.
    /// 3. `CAMetalDisplayLink` (FG on + fullscreen or VSync on): paces directly against `update.targetPresentationTimestamp`
    ///    with VRR-matched `preferredFrameRateRange`.
    func enqueue(_ frames: [OutFrame]) {
        guard !frames.isEmpty else { return }

        // Slow async frame generation (e.g. RIFE at full-resolution flow) can finish a batch after the Processor
        // already emitted a newer frame on its synchronous path. Showing that batch would jump back in time, so
        // drop every frame that is not newer than what was already accepted. A jump of more than 2 s backwards
        // is a source clock reset, not a late batch, and restarts the sequence.
        lock.lock()
        var frames = frames
        if let newest = newestEnqueuedContent, let first = frames.first, first.contentTime < newest - 2.0 {
            newestEnqueuedContent = nil
        }
        if let newest = newestEnqueuedContent {
            frames.removeAll { $0.contentTime <= newest }
        }
        if let latest = frames.map(\.contentTime).max() {
            newestEnqueuedContent = latest
        }
        lock.unlock()
        guard !frames.isEmpty else { return }

        renderLock.lock()
        let hasLink = (link != nil)
        let useWindowedTimer = wantsPaced && !isFullscreen && !vsyncEnabled && !hasLink
        let hz = max(displayHz, 1)
        renderLock.unlock()

        if !hasLink {
            if useWindowedTimer && frames.count > 1 {
                scheduleWindowedBatch(frames)
            } else if let last = frames.last {
                cancelScheduledTimers()
                submitImmediate(last, holdMs: 0)
            }
            return
        }

        // Keep both push() and popWithHold() in the exact same CACurrentMediaTime() clock domain so
        // fluctuating compositor display lead (16–24 ms windowed) never causes phantom frame drops.
        lock.lock()
        let headroom = (pacer.queueTarget == .low) ? (0.10 / Double(hz)) : (0.25 / Double(hz))
        let now = CACurrentMediaTime() + headroom
        pacer.push(frames, now: now)
        lock.unlock()
    }

    /// Re-presents the latest frame on the immediate queue when no DisplayLink is active (e.g. static ScreenCaptureKit
    /// windows while the user tweaks color grading, sharpness, upscale mode, or resizes the Seis window).
    private func requestRedrawIfImmediate() {
        renderLock.lock()
        let isImmediate = (link == nil)
        renderLock.unlock()
        guard isImmediate else { return }

        lock.lock()
        guard let frame = current, pendingImmediate == nil else {
            lock.unlock()
            return
        }
        pendingImmediate = (frame, 0, true)
        let start = !immediateBusy
        immediateBusy = true
        lock.unlock()
        if start {
            immediateQueue.async { [weak self] in self?.drainImmediate() }
        }
    }

    private func submitImmediate(_ frame: OutFrame, holdMs: Double, isRedraw: Bool = false) {
        lock.lock()
        if let existing = pendingImmediate, !existing.isRedraw, !isRedraw { stats.drop() }
        pendingImmediate = (frame, holdMs, isRedraw)
        let start = !immediateBusy
        immediateBusy = true
        lock.unlock()
        if start {
            immediateQueue.async { [weak self] in self?.drainImmediate() }
        }
    }

    private func drainImmediate() {
        while true {
            lock.lock()
            guard let item = pendingImmediate else {
                immediateBusy = false
                lock.unlock()
                return
            }
            pendingImmediate = nil
            lock.unlock()

            renderLock.lock()
            // A layer driven by CAMetalDisplayLink must never see nextDrawable().
            if link == nil {
                renderNowLocked(item.frame, holdMs: item.holdMs, isRedraw: item.isRedraw)
            }
            renderLock.unlock()
        }
    }

    /// Presents the first frame of a windowed low-latency FG batch immediately (0 ms hold) and schedules
    /// the remaining frames at their `contentTime` offsets using `.userInteractive` timers.
    private func scheduleWindowedBatch(_ frames: [OutFrame]) {
        let gen = cancelScheduledTimers()
        let first = frames[0]
        submitImmediate(first, holdMs: 0)

        var newTimers: [DispatchSourceTimer] = []
        let baseT = first.contentTime
        for i in 1..<frames.count {
            let f = frames[i]
            let dt = min(max(f.contentTime - baseT, 0.001), 0.040)
            let timer = DispatchSource.makeTimerSource(flags: .strict, queue: pacingTimerQueue)
            timer.schedule(deadline: .now() + dt, leeway: .microseconds(250))
            let holdMs = dt * 1000
            timer.setEventHandler { [weak self, weak timer] in
                timer?.cancel()
                guard let self else { return }
                self.lock.lock()
                let valid = (self.timerGeneration == gen)
                self.lock.unlock()
                if valid {
                    self.submitImmediate(f, holdMs: holdMs)
                }
            }
            timer.resume()
            newTimers.append(timer)
        }

        lock.lock()
        if timerGeneration == gen {
            scheduledTimers = newTimers
            lock.unlock()
        } else {
            lock.unlock()
            for t in newTimers { t.cancel() }
        }
    }

    @discardableResult
    private func cancelScheduledTimers() -> UInt64 {
        lock.lock()
        timerGeneration &+= 1
        let gen = timerGeneration
        let old = scheduledTimers
        scheduledTimers.removeAll()
        lock.unlock()
        for t in old { t.cancel() }
        return gen
    }

    private func renderNowLocked(_ frame: OutFrame, holdMs: Double, isRedraw: Bool = false) {
        lock.lock()
        let mode = upscale
        let targetSz = targetSize
        let mvSrc = motionSource
        let aa = antiAliasing
        let sharp = sharpness
        let reset = resetTemporal
        resetTemporal = false
        needsRedraw = false
        current = frame
        let nativeSize = nativePixelSize
        lock.unlock()
        guard let drawable = layer.nextDrawable() else { return }
        if !isRedraw {
            trackPresentation(of: frame, on: drawable)
        }
        if let drawn = render(frame, to: drawable, mode: mode, targetSize: targetSz,
                              motionSource: mvSrc, antiAliasing: aa, sharpness: sharp,
                              reset: reset, fgActive: wantsPaced, nativePixels: nativeSize),
           !isRedraw {
            stats.presented(w: drawn.w, h: drawn.h, delayMs: holdMs)
        }
    }

    /// Measures against the moment the frame actually reached the screen, not the requested time.
    private func trackPresentation(of frame: OutFrame, on drawable: CAMetalDrawable) {
        let captured = frame.captureTime, tick = CACurrentMediaTime(), stats = self.stats
        drawable.addPresentedHandler { d in
            if d.presentedTime > 0 {
                stats.onScreen(latencyMs: (d.presentedTime - captured) * 1000, leadMs: (d.presentedTime - tick) * 1000)
            }
        }
    }

    func clear() {
        renderLock.lock()
        cancelScheduledTimers()
        lock.lock()
        pacer.reset()
        newestEnqueuedContent = nil
        current = nil
        pendingImmediate = nil
        resetTemporal = true
        needsRedraw = true
        appliedPreferredFPS = 0
        preferredOutputFPS = 0
        lastGeometry = nil
        lock.unlock()
        // Release intermediate GPU work textures and scalers so stopped sessions hold zero extra VRAM.
        spatialScaler = nil
        spatialKey = ""
        temporalScaler = nil
        temporalKey = ""
        workKey = ""
        workInput = nil
        workPrevInput = nil
        workAA = nil
        workScratch = nil
        workOutput = nil
        workDepth = nil
        workDepthStencil = nil
        workMotion = nil
        workZeroMotion = nil
        workReactive = nil
        depthInitialized = false
        depthIsPseudo = false
        depthStencilInitialized = false
        prevInputValid = false
        fsr4WasWarm = false
        recordedGeometryKey = ""
        fsrEngine.releaseScratch()
        if let cache = textureCache {
            CVMetalTextureCacheFlush(cache, 0)
        }
        renderLock.unlock()
        runtimes?.invalidateAll(device: device)
    }

    func resized() {
        let bounds = layer.bounds.size
        var inferredFull: Bool?
        lock.lock()
        resetTemporal = true
        needsRedraw = true
        if let sp = screenPointSize, sp.width > 0, sp.height > 0, bounds.width > 0, bounds.height > 0 {
            inferredFull = abs(bounds.width - sp.width) <= 2 && abs(bounds.height - sp.height) <= 2
        }
        lock.unlock()

        if let inferredFull {
            setFullScreen(inferredFull)
        }
        requestRedrawIfImmediate()
    }

    func attach(to screen: NSScreen?) {
        let hz = screen?.maximumFramesPerSecond ?? 60
        let native = Self.nativePixels(of: screen)
        let sp = screen?.frame.size
        let bounds = layer.bounds.size

        renderLock.lock()
        displayHz = hz
        attached = true
        if let sp, sp.width > 0, sp.height > 0, bounds.width > 0, bounds.height > 0 {
            isFullscreen = abs(bounds.width - sp.width) <= 2 && abs(bounds.height - sp.height) <= 2
        }
        lock.lock()
        nativePixelSize = native
        screenPointSize = sp
        smoothedDisplayLead = 1.0 / Double(max(hz, 1))
        let pref = preferredOutputFPS
        lock.unlock()
        updatePresentationPathLocked()
        link?.preferredFrameRateRange = currentFrameRateRange(preferredOutput: pref)
        renderLock.unlock()
    }

    func detach() {
        renderLock.lock()
        attached = false
        updatePresentationPathLocked()
        renderLock.unlock()
    }

    /// Paced (display link or windowed low-latency timer) presentation for frame generation; immediate otherwise.
    func setPaced(_ paced: Bool) {
        renderLock.lock()
        wantsPaced = paced
        updatePresentationPathLocked()
        renderLock.unlock()
    }

    private func updatePresentationPathLocked() {
        // Use CAMetalDisplayLink when FG is active and either fullscreen (Direct-to-Display) or VSync is ON.
        // When windowed + FG + VSync OFF, bypass 4-refresh windowed DisplayLink with immediate + timer pacing.
        let useDisplayLink = wantsPaced && attached && (isFullscreen || vsyncEnabled)
        let wantSync = useDisplayLink ? true : vsyncEnabled
        layer.displaySyncEnabled = wantSync

        if useDisplayLink {
            if link == nil {
                cancelScheduledTimers()
                lock.lock()
                let pref = preferredOutputFPS
                lock.unlock()
                let l = CAMetalDisplayLink(metalLayer: layer)
                l.delegate = self
                l.preferredFrameLatency = 1
                l.preferredFrameRateRange = currentFrameRateRange(preferredOutput: pref)
                link = l
                let thread = Thread {
                    l.add(to: .current, forMode: .default)
                    RunLoop.current.run()
                }
                thread.name = "seis.display"
                thread.qualityOfService = .userInteractive
                thread.start()
            }
        } else if link != nil {
            link?.invalidate()
            link = nil
            lock.lock()
            pacer.reset()
            appliedPreferredFPS = 0
            lock.unlock()
        }
    }

    private func currentFrameRateRange(preferredOutput: Float) -> CAFrameRateRange {
        // Always tick CAMetalDisplayLink at full display refresh rate (e.g. 150 Hz = 6.67 ms slots).
        // Requesting a lower preferred rate (like 60 Hz on a 150 Hz panel) causes macOS to divide
        // DisplayLink down to 75 Hz (13.3 ms) / 50 Hz (20 ms), causing severe FG pacing jitter.
        let hz = Float(max(displayHz, 1))
        return CAFrameRateRange(minimum: min(60, hz), maximum: hz, preferred: hz)
    }

    func metalDisplayLink(_ link: CAMetalDisplayLink, needsUpdate update: CAMetalDisplayLink.Update) {
        let now = CACurrentMediaTime()
        let halfVsync = 0.5 / Double(max(displayHz, 1))

        lock.lock()
        let next = pacer.popWithHold(dueBy: now + halfVsync, now: now)
        if let next {
            current = next.frame
            if next.skipped > 0 { stats.lateDrop(next.skipped) }
        }
        let frame = (next != nil || needsRedraw) ? current : nil
        needsRedraw = false
        let mode = upscale
        let targetSz = targetSize
        let mvSrc = motionSource
        let aa = antiAliasing
        let sharp = sharpness
        let reset = resetTemporal
        if frame != nil { resetTemporal = false }
        let holdMs = (next?.holdSec ?? pacer.bufferDelay) * 1000
        let nativeSize = nativePixelSize
        lock.unlock()

        guard let frame else { return }
        let drawable = update.drawable
        if next != nil { trackPresentation(of: frame, on: drawable) }
        renderLock.lock()
        let fgActive = wantsPaced
        let drawn = render(frame, to: drawable, mode: mode, targetSize: targetSz,
                           motionSource: mvSrc, antiAliasing: aa, sharpness: sharp,
                           reset: reset, fgActive: fgActive, nativePixels: nativeSize)
        renderLock.unlock()
        if next != nil, let drawn {
            stats.presented(w: drawn.w, h: drawn.h, delayMs: holdMs)
        }
    }

    // MARK: Drawing

    private func render(_ frame: OutFrame, to drawable: CAMetalDrawable, mode: UpscaleMode,
                        targetSize: TargetSize, motionSource: SRMotionSource, antiAliasing: Bool,
                        sharpness: Float, reset: Bool, fgActive: Bool,
                        nativePixels: (w: Int, h: Int)?) -> PixelRect? {
        let pb = frame.buffer
        // Periodically flush texture cache to prevent stale IOSurface entries accumulating.
        cacheFlushCounter += 1
        if cacheFlushCounter >= 60, let cache = textureCache {
            cacheFlushCounter = 0
            CVMetalTextureCacheFlush(cache, 0)
        }

        guard let src = sourceTextures(pb), let cb = commandQueue.makeCommandBuffer() else { return nil }
        let srcW = CVPixelBufferGetWidth(pb), srcH = CVPixelBufferGetHeight(pb)
        let target = drawable.texture
        let fit = aspectFit(srcW: srcW, srcH: srcH, dstW: target.width, dstH: target.height)
        let srDim = resolvedSRSize(targetSize: targetSize, srcW: srcW, srcH: srcH, fit: fit, nativePixels: nativePixels)
        let convert: MTLRenderPipelineState = src.isBGRA ? copyPipeline : (src.textures.count == 1 ? yuy2Pipeline : yuvPipeline)
        let convertParams: YUVParams? = src.isBGRA ? nil : Self.yuvParams(pb)
        lock.lock()
        let grade = colorGrade
        lock.unlock()
        // Final pass pipelines: the grade rides along in the last draw, so it adds no pass, texture or latency.
        let present: MTLRenderPipelineState = grade == nil ? copyPipeline : copyGradedPipeline
        let presentConvert: MTLRenderPipelineState = grade == nil ? convert
            : (src.isBGRA ? copyGradedPipeline : (src.textures.count == 1 ? yuy2GradedPipeline : yuvGradedPipeline))

        var keepAlive = src.refs
        let retainedMotion = frame.motion
        let wantsSR = mode != .off && mode != .appleAI && (srDim.w > srcW || srDim.h > srcH)
        let wantsPipeline = wantsSR || antiAliasing

        // Prevent FG + Temporal SR strobing: when FG is active with a temporal/neural SR, use a single
        // consistent spatial SR across ALL frames (both real and generated) instead of alternating per frame.
        let effectiveMode: UpscaleMode = {
            if (fgActive || frame.generated) && mode.usesMotionInput {
                switch mode {
                case .fsr3, .fsr4: return .fsr1
                case .dlss, .metalFXTemporal: return .metalFX
                default: return mode
                }
            }
            return mode
        }()

        let effectiveReset = reset || frame.isSceneCut
        let outW = wantsSR ? srDim.w : srcW
        let outH = wantsSR ? srDim.h : srcH
        let fillsTarget = (fit.x == 0 && fit.y == 0 && fit.w == target.width && fit.h == target.height)
        let needMetalFXRCAS = wantsSR && effectiveMode == .metalFX && sharpness > 0.01

        // Record latest source/fit geometry so mode/targetSize switches can prewarm FSR 4 off the render thread.
        let geoKey = "\(srcW)x\(srcH):\(fit.w)x\(fit.h)"
        if recordedGeometryKey != geoKey {
            recordedGeometryKey = geoKey
            lock.lock()
            lastGeometry = (srcW, srcH, fit)
            lock.unlock()
        }

        if wantsPipeline, ensureWorkTextures(inW: srcW, inH: srcH, outW: outW, outH: outH,
                                             needDepthStencil: effectiveMode == .dlss,
                                             needScratch: needMetalFXRCAS),
           let rawInput = workInput, let aaTex = workAA, let output = workOutput, let depth = workDepth,
           let denseMotion = workMotion, let zeroMotion = workZeroMotion {
            // 1. Convert capture frame into input BGRA texture (fullscreen triangle overwrites all pixels -> .dontCare).
            draw(cb, into: rawInput, viewport: PixelRect(x: 0, y: 0, w: srcW, h: srcH),
                 pipeline: convert, textures: src.textures, params: convertParams, clear: false)

            // 1b. Optional pre-SR FXAA at source resolution so capture jaggies aren't enlarged.
            let input: MTLTexture
            if antiAliasing {
                fsrEngine.encodeFXAA(commandBuffer: cb, source: rawInput, output: aaTex)
                input = aaTex
            } else {
                input = rawInput
            }

            // 2. Prepare dense motion, reactive mask & depth textures inside the SAME command buffer.
            var motionTex = zeroMotion
            var hasLiveMotion = false
            var reactiveTex: MTLTexture? = nil
            if wantsSR && effectiveMode.usesMotionInput {
                if !depthInitialized {
                    fsrEngine.encodeFillDepth(commandBuffer: cb, depth: depth, value: 1.0)
                    fsrEngine.encodeZeroMotion(commandBuffer: cb, motion: zeroMotion)
                    depthInitialized = true
                    depthIsPseudo = false
                }
                if effectiveMode == .dlss, !depthStencilInitialized, let ds = workDepthStencil {
                    clearDepthStencil(cb, texture: ds)
                    depthStencilInitialized = true
                }
                if motionSource == .opticalFlow, let mf = frame.motion, let blockMV = motionTexture(mf.backward) {
                    keepAlive.append(blockMV.ref)
                    let fwdBlock = mf.forward.flatMap { motionTexture($0) }
                    if let fwdBlock { keepAlive.append(fwdBlock.ref) }
                    let prevForFlow = (prevInputValid && !effectiveReset) ? workPrevInput : nil
                    fsrEngine.encodeExpandMotion(commandBuffer: cb,
                                                 blocks: blockMV.texture,
                                                 denseMotion: denseMotion,
                                                 coverage: mf.coverage,
                                                 vectorScale: mf.vectorScale,
                                                 lumaGuide: input,
                                                 dstFrame: prevForFlow,
                                                 oppositeBlocks: fwdBlock?.texture,
                                                 hudLock: true,
                                                 slotIndex: 0)
                    motionTex = denseMotion
                    hasLiveMotion = true
                }

                // Write motion-magnitude reversed-Z pseudo-depth into `workDepth` for FSR 4 / MetalFX Temporal when motion is active.
                let usePseudoDepth = hasLiveMotion && (effectiveMode == .fsr4 || effectiveMode == .metalFXTemporal)
                if !usePseudoDepth && depthIsPseudo {
                    fsrEngine.encodeFillDepth(commandBuffer: cb, depth: depth, value: 1.0)
                    depthIsPseudo = false
                }

                if let prevIn = workPrevInput, let reactive = workReactive {
                    let hasPrev = prevInputValid && !effectiveReset
                    let wantsReactive = (effectiveMode == .metalFXTemporal || effectiveMode == .dlss)
                        || (hasPrev && (effectiveMode == .fsr3 || effectiveMode == .fsr4))
                        || usePseudoDepth
                    if wantsReactive {
                        fsrEngine.encodeBuildReactiveMask(
                            commandBuffer: cb,
                            prev: hasPrev ? prevIn : input,
                            cur: input,
                            motion: hasLiveMotion ? motionTex : zeroMotion,
                            reactiveOut: reactive,
                            pseudoDepthOut: usePseudoDepth ? depth : nil
                        )
                        if usePseudoDepth { depthIsPseudo = true }
                        reactiveTex = reactive
                    }
                }
            }

            if effectiveReset {
                fsrEngine.resetHistory()
                prevInputValid = false
                fsr4WasWarm = false
            }

            // 3. Dispatch selected upscaler (or present AA output directly if SR off).
            var produced = false
            if wantsSR {
                switch effectiveMode {
                case .metalFX:
                    if let scaler = getSpatialScaler(inW: srcW, inH: srcH, outW: outW, outH: outH) {
                        let applyRCAS = needMetalFXRCAS && workScratch != nil
                        scaler.colorTexture = input
                        scaler.outputTexture = applyRCAS ? workScratch! : output
                        scaler.inputContentWidth = srcW
                        scaler.inputContentHeight = srcH
                        scaler.encode(commandBuffer: cb)
                        if applyRCAS, let scratch = workScratch {
                            fsrEngine.encodeRCAS(commandBuffer: cb, source: scratch, output: output, sharpness: sharpness)
                        }
                        produced = true
                    }

                case .metalFXTemporal:
                    if let scaler = getTemporalScaler(inW: srcW, inH: srcH, outW: outW, outH: outH) {
                        encodeMetalFXTemporal(scaler, cb: cb, input: input, depth: depth, motion: motionTex,
                                              reactiveMask: reactiveTex, output: output,
                                              srcW: srcW, srcH: srcH, reset: effectiveReset)
                        produced = true
                    }

                case .sgsr:
                    fsrEngine.encodeSGSR(commandBuffer: cb, source: input, output: output, sharpness: sharpness)
                    produced = true

                case .nis:
                    fsrEngine.encodeNIS(commandBuffer: cb, source: input, output: output, sharpness: sharpness)
                    produced = true

                case .fsr1:
                    fsrEngine.encodeFSR1(commandBuffer: cb, source: input, output: output, sharpness: sharpness)
                    produced = true

                case .fsr3:
                    fsrEngine.encodeFSR3Temporal(commandBuffer: cb, source: input, motion: motionTex,
                                                 output: output, sharpness: sharpness, reset: effectiveReset,
                                                 reactiveMask: (prevInputValid && !effectiveReset) ? reactiveTex : nil,
                                                 zeroMotion: !hasLiveMotion)
                    produced = true

                case .fsr4:
                    if let runtimes, runtimes.availability.fsr4Ready {
                        if runtimes.isFSR4Warmed(renderW: srcW, renderH: srcH, displayW: outW, displayH: outH) {
                            let fsr4Reset = effectiveReset || !fsr4WasWarm
                            if runtimes.encodeFSR4(device: device, commandBuffer: cb,
                                                   color: input, depth: depth, motion: motionTex,
                                                   output: output, reset: fsr4Reset, sharpness: sharpness) {
                                fsr4WasWarm = true
                                produced = true
                            }
                        } else {
                            // Compile FSR 4.1.2 off the render thread; present seamlessly with FSR 3 Temporal until ready.
                            fsr4WasWarm = false
                            runtimes.prewarmFSR4Async(renderW: srcW, renderH: srcH, displayW: outW, displayH: outH)
                        }
                    }
                    if !produced {
                        fsrEngine.encodeFSR3Temporal(commandBuffer: cb, source: input, motion: motionTex,
                                                     output: output, sharpness: sharpness, reset: effectiveReset,
                                                     reactiveMask: (prevInputValid && !effectiveReset) ? reactiveTex : nil,
                                                     zeroMotion: !hasLiveMotion)
                        produced = true
                    }

                case .dlss:
                    // Netal DLSS 4 live contract requires .depth32Float_stencil8 (fmt 260) with .bgra8Unorm color/output.
                    let dlssDepth = workDepthStencil ?? depth
                    if let runtimes, runtimes.encodeNetalDLSS(device: device, commandBuffer: cb,
                                                              color: input, depth: dlssDepth, motion: motionTex,
                                                              output: output, reset: effectiveReset) {
                        produced = true
                    } else if let scaler = getTemporalScaler(inW: srcW, inH: srcH, outW: outW, outH: outH) {
                        encodeMetalFXTemporal(scaler, cb: cb, input: input, depth: depth, motion: motionTex,
                                              reactiveMask: reactiveTex, output: output,
                                              srcW: srcW, srcH: srcH, reset: effectiveReset)
                        produced = true
                    } else if let scaler = getSpatialScaler(inW: srcW, inH: srcH, outW: outW, outH: outH) {
                        scaler.colorTexture = input
                        scaler.outputTexture = output
                        scaler.inputContentWidth = srcW
                        scaler.inputContentHeight = srcH
                        scaler.encode(commandBuffer: cb)
                        produced = true
                    }

                case .off, .appleAI:
                    break
                }
            }

            // Snapshot current input for next frame's 2D reactive/disocclusion mask.
            if wantsSR && effectiveMode.usesMotionInput, let prevIn = workPrevInput, let blit = cb.makeBlitCommandEncoder() {
                blit.copy(from: input, to: prevIn)
                blit.endEncoding()
                prevInputValid = true
            }

            if produced {
                draw(cb, into: target, viewport: fit, pipeline: present, textures: [output], params: nil, grade: grade, clear: !fillsTarget)
            } else {
                draw(cb, into: target, viewport: fit, pipeline: present, textures: [input], params: nil, grade: grade, clear: !fillsTarget)
            }
        } else {
            draw(cb, into: target, viewport: fit, pipeline: presentConvert, textures: src.textures, params: convertParams,
                 grade: grade, clear: !fillsTarget)
        }

        let stats = self.stats
        cb.addCompletedHandler { cb in
            _ = keepAlive
            _ = retainedMotion
            stats.gpuTime((cb.gpuEndTime - cb.gpuStartTime) * 1000)
        }
        cb.present(drawable)
        cb.commit()
        return PixelRect(x: fit.x, y: fit.y, w: wantsSR ? outW : fit.w, h: wantsSR ? outH : fit.h)
    }

    /// Clamps `TargetSize.auto` to native physical display pixels so HiDPI scaled backing buffers (e.g. 5K on a 1440p/4K panel)
    /// do not silently inflate GPU upscaling work.
    private func resolvedSRSize(targetSize: TargetSize, srcW: Int, srcH: Int, fit: PixelRect,
                                nativePixels: (w: Int, h: Int)?) -> (w: Int, h: Int) {
        guard targetSize == .auto, let nativePixels, fit.w > 0, fit.h > 0,
              (fit.w > nativePixels.w || fit.h > nativePixels.h) else {
            return targetSize.resolvedSize(srcW: srcW, srcH: srcH, fit: fit)
        }
        let clampedFit = aspectFit(srcW: srcW, srcH: srcH, dstW: min(fit.w, nativePixels.w), dstH: min(fit.h, nativePixels.h))
        return (max(clampedFit.w, srcW), max(clampedFit.h, srcH))
    }

    private func encodeMetalFXTemporal(_ scaler: MTLFXTemporalScaler, cb: MTLCommandBuffer,
                                       input: MTLTexture, depth: MTLTexture, motion: MTLTexture,
                                       reactiveMask: MTLTexture?, output: MTLTexture,
                                       srcW: Int, srcH: Int, reset: Bool) {
        scaler.colorTexture = input
        scaler.depthTexture = depth
        scaler.motionTexture = motion
        scaler.reactiveMaskTexture = reactiveMask
        scaler.outputTexture = output
        scaler.inputContentWidth = srcW
        scaler.inputContentHeight = srcH
        scaler.jitterOffsetX = 0
        scaler.jitterOffsetY = 0
        scaler.motionVectorScaleX = 1.0
        scaler.motionVectorScaleY = 1.0
        scaler.isDepthReversed = true
        scaler.reset = reset
        scaler.encode(commandBuffer: cb)
    }

    private func clearDepthStencil(_ cb: MTLCommandBuffer, texture: MTLTexture) {
        let pass = MTLRenderPassDescriptor()
        pass.depthAttachment.texture = texture
        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.clearDepth = 1.0
        pass.depthAttachment.storeAction = .store
        pass.stencilAttachment.texture = texture
        pass.stencilAttachment.loadAction = .clear
        pass.stencilAttachment.clearStencil = 0
        pass.stencilAttachment.storeAction = .store
        if let enc = cb.makeRenderCommandEncoder(descriptor: pass) {
            enc.endEncoding()
        }
    }

    private func draw(_ cb: MTLCommandBuffer, into texture: MTLTexture, viewport: PixelRect, pipeline: MTLRenderPipelineState,
                      textures: [MTLTexture], params: YUVParams?,
                      grade: ColorGradeParams? = nil, clear: Bool = true) {
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = texture
        pass.colorAttachments[0].loadAction = clear ? .clear : .dontCare
        if clear {
            pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        }
        pass.colorAttachments[0].storeAction = .store
        guard let enc = cb.makeRenderCommandEncoder(descriptor: pass) else { return }
        enc.setRenderPipelineState(pipeline)
        enc.setViewport(MTLViewport(originX: Double(viewport.x), originY: Double(viewport.y),
                                    width: Double(viewport.w), height: Double(viewport.h), znear: 0, zfar: 1))
        for (i, t) in textures.enumerated() { enc.setFragmentTexture(t, index: i) }
        if var params { enc.setFragmentBytes(&params, length: MemoryLayout<YUVParams>.stride, index: 0) }
        if var grade { enc.setFragmentBytes(&grade, length: MemoryLayout<ColorGradeParams>.stride, index: 1) }
        enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        enc.endEncoding()
    }

    private func ensureWorkTextures(inW: Int, inH: Int, outW: Int, outH: Int,
                                    needDepthStencil: Bool = false, needScratch: Bool = false) -> Bool {
        let key = "\(inW)x\(inH)>\(outW)x\(outH)"
        if key == workKey, workInput != nil, workPrevInput != nil, workAA != nil, workOutput != nil,
           workDepth != nil, workMotion != nil, workZeroMotion != nil, workReactive != nil {
            if needDepthStencil && workDepthStencil == nil {
                let dsDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .depth32Float_stencil8, width: inW, height: inH, mipmapped: false)
                dsDesc.usage = [.renderTarget, .shaderRead]
                dsDesc.storageMode = .private
                workDepthStencil = device.makeTexture(descriptor: dsDesc)
                depthStencilInitialized = false
            }
            if needScratch && workScratch == nil {
                let scDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: outW, height: outH, mipmapped: false)
                scDesc.usage = [.shaderRead, .shaderWrite, .renderTarget]
                scDesc.storageMode = .private
                workScratch = device.makeTexture(descriptor: scDesc)
            }
            return (!needDepthStencil || workDepthStencil != nil) && (!needScratch || workScratch != nil)
        }
        workKey = key
        depthInitialized = false
        depthIsPseudo = false
        depthStencilInitialized = false
        prevInputValid = false
        fsr4WasWarm = false

        let inDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: inW, height: inH, mipmapped: false)
        inDesc.usage = [.renderTarget, .shaderRead]
        inDesc.storageMode = .private

        let prevDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: inW, height: inH, mipmapped: false)
        prevDesc.usage = [.shaderRead]
        prevDesc.storageMode = .private

        let aaDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: inW, height: inH, mipmapped: false)
        aaDesc.usage = [.shaderRead, .shaderWrite]
        aaDesc.storageMode = .private

        let outDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: outW, height: outH, mipmapped: false)
        outDesc.usage = [.shaderRead, .shaderWrite, .renderTarget]
        outDesc.storageMode = .private

        let depthDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r32Float, width: inW, height: inH, mipmapped: false)
        depthDesc.usage = [.shaderRead, .shaderWrite]
        depthDesc.storageMode = .private

        let mvDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rg16Float, width: inW, height: inH, mipmapped: false)
        mvDesc.usage = [.shaderRead, .shaderWrite]
        mvDesc.storageMode = .private

        let reactDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r8Unorm, width: inW, height: inH, mipmapped: false)
        reactDesc.usage = [.shaderRead, .shaderWrite]
        reactDesc.storageMode = .private

        workInput = device.makeTexture(descriptor: inDesc)
        workPrevInput = device.makeTexture(descriptor: prevDesc)
        workAA = device.makeTexture(descriptor: aaDesc)
        workOutput = device.makeTexture(descriptor: outDesc)
        workDepth = device.makeTexture(descriptor: depthDesc)
        workMotion = device.makeTexture(descriptor: mvDesc)
        workZeroMotion = device.makeTexture(descriptor: mvDesc)
        workReactive = device.makeTexture(descriptor: reactDesc)
        if needScratch {
            workScratch = device.makeTexture(descriptor: outDesc)
        } else {
            workScratch = nil
        }
        if needDepthStencil {
            let dsDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .depth32Float_stencil8, width: inW, height: inH, mipmapped: false)
            dsDesc.usage = [.renderTarget, .shaderRead]
            dsDesc.storageMode = .private
            workDepthStencil = device.makeTexture(descriptor: dsDesc)
        } else {
            workDepthStencil = nil
        }
        return workInput != nil && workPrevInput != nil && workAA != nil && workOutput != nil
            && workDepth != nil && workMotion != nil && workZeroMotion != nil && workReactive != nil
            && (!needDepthStencil || workDepthStencil != nil)
            && (!needScratch || workScratch != nil)
    }

    private func getSpatialScaler(inW: Int, inH: Int, outW: Int, outH: Int) -> MTLFXSpatialScaler? {
        let key = "\(inW)x\(inH)>\(outW)x\(outH)"
        if key == spatialKey { return spatialScaler }
        spatialKey = key
        spatialScaler = nil
        let d = MTLFXSpatialScalerDescriptor()
        d.inputWidth = inW
        d.inputHeight = inH
        d.outputWidth = outW
        d.outputHeight = outH
        d.colorTextureFormat = .bgra8Unorm
        d.outputTextureFormat = .bgra8Unorm
        d.colorProcessingMode = .perceptual
        spatialScaler = d.makeSpatialScaler(device: device)
        return spatialScaler
    }

    private func getTemporalScaler(inW: Int, inH: Int, outW: Int, outH: Int) -> MTLFXTemporalScaler? {
        let key = "\(inW)x\(inH)>\(outW)x\(outH)"
        if key == temporalKey { return temporalScaler }
        temporalKey = key
        temporalScaler = nil
        let d = MTLFXTemporalScalerDescriptor()
        d.inputWidth = inW
        d.inputHeight = inH
        d.outputWidth = outW
        d.outputHeight = outH
        d.colorTextureFormat = .bgra8Unorm
        d.depthTextureFormat = .r32Float
        d.motionTextureFormat = .rg16Float
        d.outputTextureFormat = .bgra8Unorm
        d.isReactiveMaskTextureEnabled = true
        d.reactiveMaskTextureFormat = .r8Unorm
        d.isAutoExposureEnabled = false
        temporalScaler = d.makeTemporalScaler(device: device)
        return temporalScaler
    }

    private static func nativePixels(of screen: NSScreen?) -> (w: Int, h: Int)? {
        guard let screen else { return nil }
        if let num = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber {
            let displayID = CGDirectDisplayID(num.uint32Value)
            if let mode = CGDisplayCopyDisplayMode(displayID), mode.pixelWidth > 0, mode.pixelHeight > 0 {
                return (mode.pixelWidth, mode.pixelHeight)
            }
        }
        let scale = screen.backingScaleFactor
        let w = Int((screen.frame.width * scale).rounded())
        let h = Int((screen.frame.height * scale).rounded())
        return (w > 0 && h > 0) ? (w, h) : nil
    }

    /// Supports BGRA (GPU-generated frames), packed 4:2:2 (YUY2/UYVY), or bi-planar NV12/P010.
    private func sourceTextures(_ pb: CVPixelBuffer) -> (textures: [MTLTexture], refs: [CVMetalTexture], isBGRA: Bool)? {
        guard let cache = textureCache else { return nil }
        let format = CVPixelBufferGetPixelFormatType(pb)
        func texture(_ plane: Int, _ pixelFormat: MTLPixelFormat, _ w: Int, _ h: Int) -> CVMetalTexture? {
            var t: CVMetalTexture?
            CVMetalTextureCacheCreateTextureFromImage(nil, cache, pb, nil, pixelFormat, w, h, plane, &t)
            return t
        }
        if format == kCVPixelFormatType_32BGRA {
            guard let ref = texture(0, .bgra8Unorm, CVPixelBufferGetWidth(pb), CVPixelBufferGetHeight(pb)),
                  let tex = CVMetalTextureGetTexture(ref) else { return nil }
            return ([tex], [ref], true)
        }
        if format == kCVPixelFormatType_64RGBAHalf {
            guard let ref = texture(0, .rgba16Float, CVPixelBufferGetWidth(pb), CVPixelBufferGetHeight(pb)),
                  let tex = CVMetalTextureGetTexture(ref) else { return nil }
            return ([tex], [ref], true)
        }
        let refs: [CVMetalTexture?]
        switch format {
        case kCVPixelFormatType_422YpCbCr8_yuvs:
            refs = [texture(0, .gbgr422, CVPixelBufferGetWidth(pb), CVPixelBufferGetHeight(pb))]
        case kCVPixelFormatType_422YpCbCr8:
            refs = [texture(0, .bgrg422, CVPixelBufferGetWidth(pb), CVPixelBufferGetHeight(pb))]
        default:
            guard CVPixelBufferGetPlaneCount(pb) == 2 else { return nil }
            let tenBit = format == kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange || format == kCVPixelFormatType_420YpCbCr10BiPlanarFullRange
            refs = [
                texture(0, tenBit ? .r16Unorm : .r8Unorm, CVPixelBufferGetWidthOfPlane(pb, 0), CVPixelBufferGetHeightOfPlane(pb, 0)),
                texture(1, tenBit ? .rg16Unorm : .rg8Unorm, CVPixelBufferGetWidthOfPlane(pb, 1), CVPixelBufferGetHeightOfPlane(pb, 1)),
            ]
        }
        let kept = refs.compactMap { $0 }
        let textures = kept.compactMap(CVMetalTextureGetTexture)
        guard textures.count == refs.count else { return nil }
        return (textures, kept, false)
    }

    private func motionTexture(_ pb: CVPixelBuffer) -> (texture: MTLTexture, ref: CVMetalTexture)? {
        guard let cache = textureCache else { return nil }
        var ref: CVMetalTexture?
        CVMetalTextureCacheCreateTextureFromImage(nil, cache, pb, nil, .rg16Float,
                                                  CVPixelBufferGetWidth(pb), CVPixelBufferGetHeight(pb), 0, &ref)
        guard let ref, let tex = CVMetalTextureGetTexture(ref) else { return nil }
        return (tex, ref)
    }

    private static func yuvParams(_ pb: CVPixelBuffer) -> YUVParams {
        let full = SignalRange.shared.isFull(pb)
        let matrix = CVBufferCopyAttachment(pb, kCVImageBufferYCbCrMatrixKey, nil) as? String
        let bt601 = matrix == (kCVImageBufferYCbCrMatrix_ITU_R_601_4 as String)
        let (crR, cbG, crG, cbB): (Float, Float, Float, Float) = switch (bt601, full) {
        case (false, false): (1.7927, -0.2132, -0.5329, 2.1124)
        case (true, false): (1.5960, -0.3918, -0.8130, 2.0172)
        case (false, true): (1.5748, -0.1873, -0.4681, 1.8556)
        case (true, true): (1.4020, -0.3441, -0.7141, 1.7720)
        }
        return YUVParams(r: [1, 0, crR, 0], g: [1, cbG, crG, 0], b: [1, cbB, 0, 0],
                         o: full ? [0, 1, 0, 0] : [16.0 / 255.0, 255.0 / 219.0, 0, 0])
    }
}
