import Foundation

/// Photo-editor style color controls applied inside the final presentation pass (no extra GPU pass or texture).
/// Every value is 0 when neutral; a neutral set makes the renderer use the plain, ungraded pipelines.
struct ImageAdjustments: Codable, Equatable {
    var enabled = true
    var exposure: Double = 0      // EV stops, -2...2
    var brightness: Double = 0    // -1...1 (midtone curve)
    var contrast: Double = 0      // -1...1
    var highlights: Double = 0    // -1...1
    var shadows: Double = 0       // -1...1
    var saturation: Double = 0    // -1...1
    var vibrance: Double = 0      // -1...1
    var warmth: Double = 0        // -1...1 (blue ↔ amber)
    var tint: Double = 0          // -1...1 (green ↔ magenta)
    var gamma: Double = 0         // -1...1

    static let neutral = ImageAdjustments()

    /// True when grading would change pixels; otherwise the renderer skips it entirely.
    var isActive: Bool {
        enabled && [exposure, brightness, contrast, highlights, shadows,
                     saturation, vibrance, warmth, tint, gamma].contains { abs($0) > 0.0005 }
    }

    var isNeutral: Bool {
        var copy = self
        copy.enabled = true
        return copy == .neutral
    }

    var shaderParams: ColorGradeParams {
        ColorGradeParams(
            a: SIMD4(Float(exposure), Float(brightness), Float(contrast), Float(highlights)),
            b: SIMD4(Float(shadows), Float(saturation), Float(vibrance), Float(warmth)),
            c: SIMD4(Float(tint), Float(gamma), 0, 0))
    }
}

/// Mirrors `struct ColorGrade` in the renderer's Metal source.
struct ColorGradeParams {
    var a: SIMD4<Float>  // exposure, brightness, contrast, highlights
    var b: SIMD4<Float>  // shadows, saturation, vibrance, warmth
    var c: SIMD4<Float>  // tint, gamma, -, -
}
