import SwiftUI

/// Capture format as three short lists (resolution, fps, color format) instead of one long combined list.
extension AppModel {
    var resolutionOptions: [FormatOption] {
        var seen = Set<String>()
        return formats.filter { seen.insert("\($0.width)x\($0.height)").inserted }
    }

    var fpsOptions: [Int] {
        guard let f = format else { return [] }
        var seen = Set<Int>()
        return formats.filter { $0.width == f.width && $0.height == f.height && seen.insert($0.fps).inserted }.map(\.fps)
    }

    var codecOptions: [FormatOption] {
        guard let f = format else { return [] }
        return formats.filter { $0.width == f.width && $0.height == f.height && $0.fps == f.fps }
    }

    func selectResolution(width: Int, height: Int) {
        guard let cur = format else { return }
        let same = formats.filter { $0.width == width && $0.height == height }
        // Keep fps and color format when the new resolution has them; otherwise the closest fps, best format.
        let pick = same.first { $0.fps == cur.fps && $0.codec == cur.codec }
            ?? same.filter { $0.fps == cur.fps }.first
            ?? same.min { (abs($0.fps - cur.fps), -$0.rank) < (abs($1.fps - cur.fps), -$1.rank) }
        if let pick { formatID = pick.id }
    }

    func selectFPS(_ fps: Int) {
        guard let cur = format else { return }
        let same = formats.filter { $0.width == cur.width && $0.height == cur.height && $0.fps == fps }
        if let pick = same.first(where: { $0.codec == cur.codec }) ?? same.first { formatID = pick.id }
    }
}

struct FormatPickers: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let resolution = Binding<String>(
            get: { model.format.map { "\($0.width)x\($0.height)" } ?? "" },
            set: { value in
                if let o = model.resolutionOptions.first(where: { "\($0.width)x\($0.height)" == value }) {
                    model.selectResolution(width: o.width, height: o.height)
                }
            })
        let fps = Binding<Int>(get: { model.format?.fps ?? 0 }, set: { model.selectFPS($0) })
        let codec = Binding<String>(get: { model.formatID }, set: { model.formatID = $0 })

        Picker("Resolution", selection: resolution) {
            if model.formats.isEmpty { Text("—").tag("") }
            ForEach(model.resolutionOptions) { Text($0.resolutionLabel).tag("\($0.width)x\($0.height)") }
        }
        Picker("FPS", selection: fps) {
            if model.formats.isEmpty { Text("—").tag(0) }
            ForEach(model.fpsOptions, id: \.self) { Text("\($0) fps").tag($0) }
        }
        if !model.isWindowSource {
            Picker("Color Format", selection: codec) {
                if model.formats.isEmpty { Text("—").tag("") }
                ForEach(model.codecOptions) { Text($0.codecLabel).tag($0.id) }
            }
        }
    }
}

// Short names so pickers fit in the narrow side panel; the full names stay in tooltips.
extension FGEngine {
    var shortTitle: String {
        switch self {
        case .nvidiaVFG: "NVIDIA VFG"
        case .rife: "RIFE 4.25"
        case .appleAI: "Apple AI"
        case .videoToolbox: "Apple VT"
        case .metalFX: "MetalFX"
        case .fsr3Flow: "FSR 3 Flow"
        }
    }
}

extension UpscaleMode {
    /// Selectable upscaling engines (excluding `.off`, which is controlled by the Upscale toggle).
    static var engines: [UpscaleMode] { allCases.filter { $0 != .off } }

    var shortTitle: String {
        switch self {
        case .off: "Off"
        case .metalFX: "MetalFX Spatial"
        case .metalFXTemporal: "MetalFX Temporal"
        case .sgsr: "SGSR v1"
        case .nis: "NVIDIA NIS"
        case .fsr1: "FSR 1"
        case .fsr3: "FSR 3"
        case .fsr4: "FSR 4.1.2"
        case .dlss: "DLSS 4 · K"
        case .appleAI: "Apple AI"
        }
    }
}
