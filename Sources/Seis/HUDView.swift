import SwiftUI

enum HUDStyle: String {
    case simple, detailed
}

/// What the on-screen overlay shows: nothing, just fps + latency, or the full MangoHud-style readout.
enum HUDMode: String, CaseIterable, Identifiable {
    case off, simple, detailed
    var id: String { rawValue }
    var title: String {
        switch self {
        case .off: "Off"
        case .simple: "Simple"
        case .detailed: "Detailed"
        }
    }
}

extension AppModel {
    var hudMode: HUDMode {
        get { !showHUD ? .off : (hudStyle == .simple ? .simple : .detailed) }
        set {
            switch newValue {
            case .off: showHUD = false
            case .simple: showHUD = true; hudStyle = .simple
            case .detailed: showHUD = true; hudStyle = .detailed
            }
        }
    }
}

/// Gamescope / MangoHud look: colored labels, big white values, no panel, frametime graph underneath.
struct HUD: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let s = model.snapshot
        Group {
            if model.hudStyle == .simple { simple(s) } else { detailed(s) }
        }
        .shadow(color: .black.opacity(0.9), radius: 2, x: 0, y: 1)
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .fixedSize()
    }

    // MARK: Simple: fps + app latency + total E2E

    private func simple(_ s: StatsSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(String(format: "%.0f", s.outputFPS)).font(.system(size: 34, weight: .bold, design: .monospaced))
                Text("FPS").font(.system(size: 15, weight: .bold, design: .monospaced)).foregroundStyle(.green)
            }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(String(format: "%.1f", s.appLatencyMs)).font(.system(size: 22, weight: .bold, design: .monospaced))
                Text("MS APP").font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundStyle(appLatencyTint(s.appLatencyMs))
            }
            Text(String(format: "E2E %.1f ms", s.latencyMs))
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(latencyTint(s.latencyMs).opacity(0.9))
        }
        .foregroundStyle(.white)
    }

    // MARK: Detailed

    private func detailed(_ s: StatsSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            row("FPS", .green, String(format: "%.0f", s.outputFPS), extra: String(format: "← %.0f", s.sourceFPS))
            // The game's own frame rate (picture changes on the signal) and generated frames delivered.
            // Fixed-width (padded) text: a HUD whose size changes every update keeps re-running window layout.
            row("GAME", .green, String(format: "%.0f", s.contentFPS),
                extra: String(format: "+%3.0f gen", min(s.generatedFPS, 999)))
            row("DROPS", .orange, "\(s.lateDropsPerSec + s.busyDropsPerSec)", unit: "/s",
                extra: String(format: "late %3d busy %3d", min(s.lateDropsPerSec, 999), min(s.busyDropsPerSec, 999)),
                valueTint: s.lateDropsPerSec > 0 ? .orange : .white)
            row("APP", .mint, String(format: "%.1f", s.appLatencyMs), unit: "ms", valueTint: appLatencyTint(s.appLatencyMs))
            row("E2E", .cyan, String(format: "%.1f", s.latencyMs), unit: "ms", extra: model.isWindowSource ? "incl. capture" : "incl. card", valueTint: latencyTint(s.latencyMs))
            row("CAPTURE", .blue, String(format: "%.1f", s.captureMs), unit: "ms")
            row("PROCESS", .purple, String(format: "%.1f", s.processingMs), unit: "ms")
            if s.fgMs > 0 { row("FG", .pink, String(format: "%.1f", s.fgMs), unit: "ms") }
            if s.srMs > 0 { row("AI SR", .orange, String(format: "%.1f", s.srMs), unit: "ms") }
            if s.nrMs > 0 { row("DLSS 5", .mint, String(format: "%.1f", s.nrMs), unit: "ms") }
            row("GPU", .red, String(format: "%.2f", s.gpuMs), unit: "ms")
            row("PACER", .teal, String(format: "%.1f", s.pacingDelayMs), unit: "ms")
            row("DISPLAY", .yellow, String(format: "%.1f", s.displayMs), unit: "ms", extra: "\(s.displayHz) Hz")
            row("RES", .indigo, "\(s.output.w)×\(s.output.h)", extra: "← \(s.input.w)×\(s.input.h)")

            Text("Frametime")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(.red)
                .padding(.top, 6)
            HStack {
                Text(String(format: "%5.1f", min(s.frametimeMs, 999.9))).font(.system(size: 18, weight: .bold, design: .monospaced))
                Text("ms").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundStyle(.secondary)
                Spacer(minLength: 12)
                Text(String(format: "min: %5.1fms, max: %5.1fms", min(s.frametimeMin, 999.9), min(s.frametimeMax, 999.9)))
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
            }
            .foregroundStyle(.white)
            FrametimeGraph(values: s.frametimes)
                .frame(width: 280, height: 34)
            Text("Hide HUD in fullscreen for Direct-to-Display (⇧⌘H)")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.6))
                .padding(.top, 2)
        }
    }

    private func row(_ label: String, _ color: Color, _ value: String, unit: String = "",
                     extra: String = "", valueTint: Color = .white) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(color)
                .frame(width: 88, alignment: .leading)
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .monospaced))
                .foregroundStyle(valueTint)
                .frame(minWidth: 68, alignment: .trailing)
            Text(unit)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 20, alignment: .leading)
            Text(extra)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.8))
                .lineLimit(1)
                .frame(width: 128, alignment: .trailing)
        }
    }
}

private struct FrametimeGraph: View {
    let values: [Double]

    var body: some View {
        Canvas { ctx, size in
            guard values.count > 1 else { return }
            // Fixed floor so a steady stream reads as a flat line; grows only when frames get long.
            let top = max(33.4, (values.max() ?? 0) * 1.15)
            var path = Path()
            for (i, v) in values.enumerated() {
                let x = size.width * CGFloat(i) / CGFloat(max(values.count - 1, 1))
                let y = size.height * (1 - CGFloat(min(v, top) / top))
                i == 0 ? path.move(to: CGPoint(x: x, y: y)) : path.addLine(to: CGPoint(x: x, y: y))
            }
            ctx.stroke(path, with: .color(.green), lineWidth: 1.5)
        }
    }
}
