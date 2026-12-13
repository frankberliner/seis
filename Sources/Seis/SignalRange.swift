import CoreVideo
import Foundation

/// How incoming YCbCr code values map to black and white.
enum InputRange: String, CaseIterable, Identifiable {
    case auto, limited, full
    var id: Self { self }
    var title: String {
        switch self {
        case .auto: "Auto"
        case .limited: "Limited (16–235)"
        case .full: "Full (0–255)"
        }
    }
}

/// Decides whether the capture signal is limited (16–235) or full (0–255) range.
///
/// UVC capture cards tag every buffer as video range (`420v`/`yuvs`) whatever the HDMI source actually sends,
/// so trusting the tag either crushes blacks and clips whites (full signal decoded as limited) or washes the
/// picture out (the reverse). Auto reads the real luma code values instead: a limited signal never goes below
/// 16, so a frame with a measurable share of very dark samples latches full range for the rest of the session.
final class SignalRange: @unchecked Sendable {
    static let shared = SignalRange()

    struct Status: Equatable {
        var mode: InputRange = .auto
        var detectedFull = false
        var sampled = false
        var minY = 255
        var maxY = 0
        var resolvedFull: Bool { mode == .full || (mode == .auto && detectedFull) }
    }

    private let lock = NSLock()
    private var state = Status()
    private var frameCounter: UInt64 = 0

    /// Luma at or below this (8-bit) only occurs in full-range signals; a limited source sits at 16 with ±2 noise.
    private static let fullRangeThreshold = 10
    private static let gridW = 160, gridH = 90

    func setMode(_ mode: InputRange) {
        lock.lock()
        state.mode = mode
        lock.unlock()
    }

    /// Forgets what was measured, e.g. when capture restarts on another device or format.
    func reset() {
        lock.lock()
        state.detectedFull = false
        state.sampled = false
        state.minY = 255
        state.maxY = 0
        frameCounter = 0
        lock.unlock()
    }

    var status: Status {
        lock.lock()
        defer { lock.unlock() }
        return state
    }

    /// Full-range decode for this buffer: an explicit full-range pixel format always wins, otherwise the mode decides.
    func isFull(_ pb: CVPixelBuffer) -> Bool {
        let fmt = CVPixelBufferGetPixelFormatType(pb)
        if fmt == kCVPixelFormatType_420YpCbCr8BiPlanarFullRange || fmt == kCVPixelFormatType_420YpCbCr10BiPlanarFullRange {
            return true
        }
        lock.lock()
        defer { lock.unlock() }
        return state.resolvedFull
    }

    /// Samples a 160×90 luma grid of every 8th frame (about 15k reads, a few microseconds) on the capture thread.
    func observe(_ pb: CVPixelBuffer) {
        lock.lock()
        let skip = (frameCounter & 7) != 0
        frameCounter &+= 1
        lock.unlock()
        guard !skip, let (low, minY, maxY) = Self.sampleLuma(pb) else { return }
        lock.lock()
        state.sampled = true
        state.minY = min(state.minY, minY)
        state.maxY = max(state.maxY, maxY)
        // At least 0.2% of samples (~29 points) below the limited-range floor: this is a full-range signal.
        if low * 500 >= Self.gridW * Self.gridH { state.detectedFull = true }
        lock.unlock()
    }

    /// Returns (samples at or below the threshold, min, max) of 8-bit luma, or nil for formats without a luma plane.
    private static func sampleLuma(_ pb: CVPixelBuffer) -> (Int, Int, Int)? {
        let fmt = CVPixelBufferGetPixelFormatType(pb)
        let w = CVPixelBufferGetWidth(pb), h = CVPixelBufferGetHeight(pb)
        guard w >= gridW, h >= gridH else { return nil }

        // Byte stride between samples and the luma byte offset (and width) within a pixel.
        let packed = fmt == kCVPixelFormatType_422YpCbCr8_yuvs || fmt == kCVPixelFormatType_422YpCbCr8
        let tenBit = fmt == kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange
        guard packed || tenBit || fmt == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange else { return nil }

        guard CVPixelBufferLockBaseAddress(pb, .readOnly) == kCVReturnSuccess else { return nil }
        defer { CVPixelBufferUnlockBaseAddress(pb, .readOnly) }
        let base = packed ? CVPixelBufferGetBaseAddress(pb) : CVPixelBufferGetBaseAddressOfPlane(pb, 0)
        guard let base else { return nil }
        let bytes = base.assumingMemoryBound(to: UInt8.self)
        let rowBytes = packed ? CVPixelBufferGetBytesPerRow(pb) : CVPixelBufferGetBytesPerRowOfPlane(pb, 0)
        // yuvs = Y0 Cb Y1 Cr, 2vuy = Cb Y0 Cr Y1; P010 keeps the value in the high byte of each little-endian UInt16.
        let pixelBytes = packed || tenBit ? 2 : 1
        let lumaOffset = fmt == kCVPixelFormatType_422YpCbCr8 || tenBit ? 1 : 0

        var low = 0, lo = 255, hi = 0
        for gy in 0..<gridH {
            let row = bytes + (gy * h / gridH) * rowBytes
            for gx in 0..<gridW {
                let y = Int(row[(gx * w / gridW) * pixelBytes + lumaOffset])
                if y <= fullRangeThreshold { low += 1 }
                lo = min(lo, y)
                hi = max(hi, y)
            }
        }
        return (low, lo, hi)
    }
}
