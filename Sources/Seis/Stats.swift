import Foundation
import QuartzCore

struct StatsSnapshot {
    var sourceFPS = 0.0
    var outputFPS = 0.0
    var displayHz = 0
    /// Capture timestamp → photons-ready on screen (from the drawable's presentedTime).
    var latencyMs = 0.0
    /// Capture timestamp → frame in our hands: the card plus USB transfer.
    var captureMs = 0.0
    /// Display link callback → on screen: compositor and display lead.
    var displayMs = 0.0
    var pacingDelayMs = 0.0
    var fgMs = 0.0
    var srMs = 0.0
    var nrMs = 0.0
    var gpuMs = 0.0
    var dropped = 0
    /// Distinct game frames per second (signal frames that changed the picture; repeats removed).
    var contentFPS = 0.0
    /// Generated frames handed to the pacer per second, and how many of all frames it then skipped as late.
    var generatedFPS = 0.0
    var lateDropsPerSec = 0
    /// Signal frames replaced while the processor was still busy with the previous one, per second.
    var busyDropsPerSec = 0
    /// Our own work per source frame (FG + AI SR + DLSS 5 NR + render GPU), the number to compare with other tools' "processing time".
    var processingMs: Double { fgMs + srMs + nrMs + gpuMs }
    /// Post-capture application latency (processing + pacer buffer + display lead).
    var appLatencyMs: Double { processingMs + pacingDelayMs + displayMs }
    var input = (w: 0, h: 0)
    var output = (w: 0, h: 0)
    var error: String?
    /// Output frame interval: average over the last poll, and its extremes (ms).
    var frametimeMs: Double { outputFPS > 0 ? 1000 / outputFPS : 0 }
    var frametimeMin = 0.0
    var frametimeMax = 0.0
    /// Most recent presented-frame intervals (ms), oldest first, for the HUD graph.
    var frametimes: [Double] = []
}

/// Thread-safe counters written from capture, processing and render threads; read twice a second by the UI.
final class Stats {
    private let lock = NSLock()
    private var sourceTimestamps: [CFTimeInterval] = []
    private var outputTimestamps: [CFTimeInterval] = []
    private var contentTimestamps: [CFTimeInterval] = []
    private var generatedTimestamps: [CFTimeInterval] = []
    private var lateDropTimestamps: [CFTimeInterval] = []
    private var busyDropTimestamps: [CFTimeInterval] = []
    private var dropped = 0
    private var latency = Average(), capture = Average(), display = Average(), fg = Average(), sr = Average(), nr = Average(), gpu = Average()
    private var input = (w: 0, h: 0), output = (w: 0, h: 0)
    private var pacingDelay = 0.0
    private var error: String?
    private var lastPresent = 0.0
    private var frameTimes: [Double] = []
    private var windowMin = Double.infinity, windowMax = 0.0
    private static let historyCount = 120
    private static let fpsWindowSec: CFTimeInterval = 1.0

    private struct Average {
        var sum = 0.0, n = 0
        mutating func add(_ v: Double) { sum += v; n += 1 }
        var value: Double { n == 0 ? 0 : sum / Double(n) }
    }

    private func with(_ body: () -> Void) { lock.lock(); body(); lock.unlock() }

    func source(w: Int, h: Int, lagMs: Double) {
        with {
            sourceTimestamps.append(CACurrentMediaTime())
            input = (w, h)
            capture.add(lagMs)
        }
    }
    func drop(_ n: Int = 1) { with { dropped += n } }
    /// A signal frame that carries a new game frame (passed repeated-frame removal).
    func content() { with { contentTimestamps.append(CACurrentMediaTime()) } }
    func generated(_ n: Int) {
        guard n > 0 else { return }
        with { generatedTimestamps.append(contentsOf: repeatElement(CACurrentMediaTime(), count: n)) }
    }
    /// Frames the pacer skipped because a newer one was already due (counted in `dropped` too).
    func lateDrop(_ n: Int) {
        with {
            dropped += n
            lateDropTimestamps.append(contentsOf: repeatElement(CACurrentMediaTime(), count: n))
        }
    }
    /// A waiting signal frame replaced while the processor was busy (counted in `dropped` too).
    func busyDrop() {
        with {
            dropped += 1
            busyDropTimestamps.append(CACurrentMediaTime())
        }
    }
    func fgTime(_ ms: Double) { with { fg.add(ms) } }
    func srTime(_ ms: Double) { with { sr.add(ms) } }
    func nrTime(_ ms: Double) { with { nr.add(ms) } }
    func gpuTime(_ ms: Double) { with { gpu.add(ms) } }
    func presented(w: Int, h: Int, delayMs: Double) {
        with {
            let now = CACurrentMediaTime()
            outputTimestamps.append(now)
            output = (w, h); pacingDelay = delayMs
            // Ignore the gap across a stop/start so the graph does not spike.
            if lastPresent > 0, now - lastPresent < 0.5 {
                let ms = (now - lastPresent) * 1000
                frameTimes.append(ms)
                if frameTimes.count > Self.historyCount { frameTimes.removeFirst(frameTimes.count - Self.historyCount) }
                windowMin = min(windowMin, ms); windowMax = max(windowMax, ms)
            }
            lastPresent = now
        }
    }
    func onScreen(latencyMs: Double, leadMs: Double) { with { latency.add(latencyMs); display.add(leadMs) } }
    func fail(_ message: String?) { with { error = message } }
    func resetDrops() {
        with {
            dropped = 0
            sourceTimestamps.removeAll(); outputTimestamps.removeAll()
            contentTimestamps.removeAll(); generatedTimestamps.removeAll()
            lateDropTimestamps.removeAll(); busyDropTimestamps.removeAll()
        }
    }

    /// Events in the last `fpsWindowSec`.
    private static func windowCount(_ timestamps: inout [CFTimeInterval], now: CFTimeInterval) -> Int {
        let cutoff = now - fpsWindowSec
        if let firstValid = timestamps.firstIndex(where: { $0 >= cutoff }) {
            if firstValid > 0 { timestamps.removeFirst(firstValid) }
        } else {
            timestamps.removeAll()
        }
        return timestamps.count
    }

    private static func slidingFPS(_ timestamps: inout [CFTimeInterval], now: CFTimeInterval) -> Double {
        let cutoff = now - fpsWindowSec
        if let firstValid = timestamps.firstIndex(where: { $0 >= cutoff }) {
            if firstValid > 0 { timestamps.removeFirst(firstValid) }
        } else {
            timestamps.removeAll()
        }
        guard timestamps.count >= 2 else { return 0 }
        let span = max(timestamps.last! - timestamps.first!, 0.001)
        return Double(timestamps.count - 1) / span
    }

    func snapshot() -> StatsSnapshot {
        lock.lock(); defer { lock.unlock() }
        let now = CACurrentMediaTime()
        var s = StatsSnapshot()
        s.sourceFPS = Self.slidingFPS(&sourceTimestamps, now: now)
        s.outputFPS = Self.slidingFPS(&outputTimestamps, now: now)
        s.contentFPS = Self.slidingFPS(&contentTimestamps, now: now)
        s.generatedFPS = Double(Self.windowCount(&generatedTimestamps, now: now)) / Self.fpsWindowSec
        s.lateDropsPerSec = Self.windowCount(&lateDropTimestamps, now: now)
        s.busyDropsPerSec = Self.windowCount(&busyDropTimestamps, now: now)
        s.latencyMs = latency.value
        s.captureMs = capture.value
        s.displayMs = display.value
        s.pacingDelayMs = pacingDelay
        s.fgMs = fg.value
        s.srMs = sr.value
        s.nrMs = nr.value
        s.gpuMs = gpu.value
        s.dropped = dropped
        s.input = input
        s.output = output
        s.error = error
        s.frametimes = frameTimes
        s.frametimeMin = windowMin.isFinite ? windowMin : 0
        s.frametimeMax = windowMax
        windowMin = .infinity; windowMax = 0
        latency = Average(); capture = Average(); display = Average(); fg = Average(); sr = Average(); nr = Average(); gpu = Average()
        return s
    }
}
