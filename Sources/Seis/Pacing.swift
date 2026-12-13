import CoreVideo
import QuartzCore

/// LSFG-style pacing queue depth target controlling latency vs smoothness trade-off.
enum QueueTarget: Int, CaseIterable, Identifiable {
    case low = 0
    case balanced = 1
    case smooth = 2

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .low: "Ultra Low (0)"
        case .balanced: "Balanced (1)"
        case .smooth: "Smooth (2)"
        }
    }

    var detail: String {
        switch self {
        case .low: "Lowest latency (≤6 ms buffer) · for steady 60/120 fps console sources"
        case .balanced: "Balanced latency and smoothness (≤1.15 frame buffer) · recommended for most sources"
        case .smooth: "Maximum smoothness (≤1.75 frame buffer) · for variable or 3×/4× FG streams"
        }
    }
}

/// A frame ready to show. `contentTime` is the moment it depicts; `captureTime` is when its newest source frame was captured.
/// `motion`, when present, carries hardware block motion vectors (`VTMotionEstimationSession`) expanded on GPU
/// for temporal upscalers (MetalFX Temporal, FSR 3, FSR 4.1.2, Netal DLSS).
struct OutFrame {
    let buffer: CVPixelBuffer
    let contentTime: CFTimeInterval
    let captureTime: CFTimeInterval
    let generated: Bool
    var motion: MotionField? = nil
    var isSceneCut: Bool = false
}

/// Shows frames at their content time plus an adaptive spike-resistant delay, so generated frames land evenly
/// between real ones without ratcheting into 40–80 ms lag spikes on transient capture/GPU hiccups.
struct FramePacer {
    private(set) var frames: [OutFrame] = []
    private var enqueuedAt: [CFTimeInterval] = []
    private(set) var delay: CFTimeInterval = 0
    /// Pacing hold delay excluding baseline capture/processing clock offset (for accurate app-latency telemetry).
    private(set) var bufferDelay: CFTimeInterval = 0
    var queueTarget: QueueTarget = .balanced {
        didSet {
            let cap = maxBufferDelay
            if bufferDelay > cap {
                bufferDelay = cap
                delay = baseOffset + bufferDelay
            }
        }
    }

    /// Estimated interval between consecutive source frames (defaults to 60 fps).
    private(set) var sourceInterval: CFTimeInterval = FramePacer.defaultSourceInterval
    private var lastRealContentTime: CFTimeInterval?
    /// Sliding minimum of `now - newest.contentTime` (bridges UVC PTS→arrival clock offset without ratcheting on spikes).
    private var arrivalWindow: [CFTimeInterval] = []
    private var baseOffset: CFTimeInterval = 0
    /// Sliding window of excess pacing lag (batch span + jitter above `baseOffset`) for p90 spike filtering.
    private var excessWindow: [CFTimeInterval] = []
    private var initialized = false

    static let capacity = 48
    static let defaultSourceInterval: CFTimeInterval = 1.0 / 60.0
    /// Balanced default cap (`1.15 × 16.67 ms ≈ 19.2 ms`); never allows 85 ms lag accumulation.
    static let maxDelay: CFTimeInterval = 1.15 * defaultSourceInterval

    private static let windowSize = 16
    private static let maxUpwardStep: CFTimeInterval = 0.004 // clamp single-frame upward spike to +4 ms
    private static let maxValidClockOffset: CFTimeInterval = 0.120

    /// Maximum allowed pacing buffer above the stream's baseline PTS-to-ready offset.
    /// `push()` always preserves at least the current batch's `newestContent - oldestContent` span so
    /// generated frames are never dropped at Queue Target 0.
    var maxBufferDelay: CFTimeInterval {
        switch queueTarget {
        case .low:
            return min(0.006, max(0.002, 0.35 * sourceInterval))
        case .balanced:
            return 1.15 * sourceInterval
        case .smooth:
            return 1.75 * sourceInterval
        }
    }

    mutating func push(_ new: [OutFrame], now: CFTimeInterval) {
        guard !new.isEmpty else { return }

        // Track real source frame cadence so balanced/smooth caps adapt to 30/60/120 fps automatically.
        if let real = new.last(where: { !$0.generated }) ?? new.last {
            if let prev = lastRealContentTime {
                let dt = real.contentTime - prev
                if dt >= 1.0 / 240.0 && dt <= 1.0 / 15.0 {
                    sourceInterval += (dt - sourceInterval) * 0.2
                }
            }
            lastRealContentTime = real.contentTime
        }

        let newestContent = new.map(\.contentTime).max()!
        let oldestContent = new.map(\.contentTime).min()!
        let arrivalLag = max(0, now - newestContent)

        // Update baseline stream clock offset (PTS→ready) only for sane live capture lags.
        // The 75th percentile follows the batches that ran the FG model, which bind the schedule; batches that are
        // ready early (a still picture skips the model and is ready ~15-20 ms sooner) just wait. A minimum, or a
        // median once half the batches are stills, follows the early ones and makes every generated frame of a model
        // batch due before it exists, so the pacer skipped it as late (2x: 60 -> ~40 fps, 4x: 120 -> ~95 fps).
        if arrivalLag < Self.maxValidClockOffset {
            arrivalWindow.append(arrivalLag)
            if arrivalWindow.count > Self.windowSize { arrivalWindow.removeFirst() }
            let sortedLag = arrivalWindow.sorted()
            baseOffset = sortedLag[min(sortedLag.count - 1, sortedLag.count * 3 / 4)]
        }

        let batchSpan = max(0, newestContent - oldestContent)
        // Never cap below `batchSpan`, otherwise generated frames arrive already past due and collide with
        // the real frame on the same DisplayLink tick (dropping generated frames and halving output FPS!).
        let cap = max(batchSpan, maxBufferDelay)
        let rawExcess = max(batchSpan, (now - oldestContent) - baseOffset)
        let clampedExcess = min(rawExcess, cap)

        excessWindow.append(clampedExcess)
        if excessWindow.count > Self.windowSize { excessWindow.removeFirst() }

        if !initialized {
            bufferDelay = clampedExcess
            initialized = true
        } else {
            // Track normal FG/capture jitter immediately up to `cap` so generated frames are never
            // born past-due and dropped, while clamping isolated huge spikes to `maxUpwardStep`
            // above the sliding p90 baseline.
            let sorted = excessWindow.sorted()
            let p90Idx = min(sorted.count - 1, max(0, Int(Double(sorted.count - 1) * 0.88)))
            let p90 = sorted[p90Idx]
            let isSpike = clampedExcess > p90 + Self.maxUpwardStep
            let target = min(max(batchSpan, isSpike ? (p90 + Self.maxUpwardStep) : clampedExcess), cap)
            if target > bufferDelay {
                bufferDelay = min(cap, max(batchSpan, target))
            } else {
                bufferDelay = max(batchSpan, bufferDelay + (target - bufferDelay) * 0.15)
            }
        }

        delay = baseOffset + bufferDelay

        frames.append(contentsOf: new)
        enqueuedAt.append(contentsOf: repeatElement(now, count: new.count))
        if frames.count > Self.capacity {
            let overflow = frames.count - Self.capacity
            frames.removeFirst(overflow)
            enqueuedAt.removeFirst(overflow)
        }
    }

    /// The newest frame due by `target`; older due frames are dropped and counted in `skipped`.
    mutating func pop(dueBy target: CFTimeInterval) -> (frame: OutFrame, skipped: Int)? {
        var pick: OutFrame?
        var count = 0
        while let f = frames.first, f.contentTime + delay <= target {
            pick = f
            frames.removeFirst()
            if !enqueuedAt.isEmpty { enqueuedAt.removeFirst() }
            count += 1
        }
        return pick.map { ($0, count - 1) }
    }

    /// Like `pop(dueBy:)` but also returns the actual time the popped frame waited in the pacer queue.
    mutating func popWithHold(dueBy target: CFTimeInterval, now: CFTimeInterval) -> (frame: OutFrame, skipped: Int, holdSec: CFTimeInterval)? {
        var pick: OutFrame?
        var pickEnqueued: CFTimeInterval = now
        var count = 0
        while let f = frames.first, f.contentTime + delay <= target {
            pick = f
            frames.removeFirst()
            pickEnqueued = enqueuedAt.isEmpty ? now : enqueuedAt.removeFirst()
            count += 1
        }
        return pick.map { ($0, count - 1, max(0, now - pickEnqueued)) }
    }

    mutating func reset() {
        frames.removeAll()
        enqueuedAt.removeAll()
        arrivalWindow.removeAll()
        excessWindow.removeAll()
        lastRealContentTime = nil
        baseOffset = 0
        bufferDelay = 0
        delay = 0
        sourceInterval = Self.defaultSourceInterval
        initialized = false
    }
}

struct PixelRect: Equatable {
    var x: Int, y: Int, w: Int, h: Int
}

/// Largest rect with the source aspect ratio that fits in `dst`, centered.
func aspectFit(srcW: Int, srcH: Int, dstW: Int, dstH: Int) -> PixelRect {
    guard srcW > 0, srcH > 0, dstW > 0, dstH > 0 else { return PixelRect(x: 0, y: 0, w: dstW, h: dstH) }
    let scale = min(Double(dstW) / Double(srcW), Double(dstH) / Double(srcH))
    let w = min(dstW, Int((Double(srcW) * scale).rounded()))
    let h = min(dstH, Int((Double(srcH) * scale).rounded()))
    return PixelRect(x: (dstW - w) / 2, y: (dstH - h) / 2, w: w, h: h)
}
