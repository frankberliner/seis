import SwiftUI

/// Preferences window (⌘,): every detailed knob. The main window keeps only the essentials.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @AppStorage("settingsTab") private var tab: SettingsTab = .engine

    var body: some View {
        VStack(spacing: 0) {
            SettingsTabBar(selection: $tab)
            Divider()
            Group {
                switch tab {
                case .engine: engineForm
                case .image: ImageAdjustmentsView()
                }
            }
            .frame(minWidth: 0, maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    /// Live readout of the measured luma code values, so a range mismatch is visible instead of guessed.
    private var signalRangeNote: String {
        let s = model.signalStatus
        let decoding = s.resolvedFull ? "decoding as full range" : "decoding as limited range"
        guard model.running, s.sampled else {
            return "Capture cards tag every frame as limited range; Auto measures the real black level and switches to full range when the signal goes below 16."
        }
        return "Measured luma \(s.minY)–\(s.maxY) · \(decoding). Limited sources stay within 16–235; values well below 16 mean a full-range (PC RGB) signal."
    }

    private var engineForm: some View {
        @Bindable var model = model
        let r = model.runtimeAvailability
        return Form {
            Section("Source") {
                SourcePicker()
                if let error = model.windowListError {
                    Note(error, warning: true)
                    Button("Open Screen Recording Settings…") { model.openScreenRecordingSettings() }
                } else if !model.screenRecordingAuthorized {
                    Note("Grant Screen Recording access to capture a Mac display or application window.")
                }
                FormatPickers()
                if model.isWindowSource {
                    Toggle("Show Cursor", isOn: $model.showScreenCursor)
                    if model.isCapturingOwnDisplay {
                        Note("This is the same display Seis is on. Seis hides its own window to prevent feedback — move Seis to another monitor or choose a specific window.", warning: true)
                    } else if model.selectedWindow?.kind == .display {
                        Note("Captures the whole display through ScreenCaptureKit, leaving Seis's own windows out. Pick 1080p or 720p above to run fast AI Frame Generation + Upscaling on Retina screens. Apps keep playing their own audio.")
                    } else {
                        Note("Captures the window through ScreenCaptureKit without drop shadows, even while covered by other windows. Pick 1080p or 720p above for lower latency on Retina windows. A minimized window stops updating, and apps keep playing their own audio.")
                    }
                    Note("ScreenCaptureKit only delivers frames when content changes, so source FPS follows the app's own frame rate up to the chosen cap.")
                } else {
                    Picker("Signal Range", selection: $model.inputRange) {
                        ForEach(InputRange.allCases) { Text($0.title).tag($0) }
                    }
                    Note(signalRangeNote)
                    Picker("Audio", selection: $model.audioID) {
                        Text("No audio").tag("")
                        ForEach(model.audioDevices, id: \.uniqueID) { Text($0.localizedName).tag($0.uniqueID) }
                    }
                    if !model.audioID.isEmpty {
                        LabeledContent("Volume") {
                            Slider(value: $model.volume, in: 0...1)
                        }
                    }
                    Toggle("CoreMediaIO Capture (Experimental)", isOn: $model.useCoreMediaIO)
                    Note("Reads raw frames directly from the CMIOStream queue instead of AVCaptureSession (~0.5 ms lower software latency; automatically falls back to AVCapture on error).")
                    if model.useCoreMediaIO, let fallback = model.cmioFallbackReason {
                        Note("Fell back to AVCapture: \(fallback)", warning: true)
                    }
                }
                Toggle("Duplicate Frame Removal (60→30)", isOn: $model.dedup30fps)
                Note("Drops repeated frames from 30 fps games captured at 60 Hz — cuts GPU load in half for upscalers and gives Frame Generation clean 30 fps pairs.")
            }

            Section("Upscale") {
                Toggle("Enabled", isOn: $model.upscaleEnabled)
                if model.upscaleEnabled {
                    Picker("Engine", selection: $model.upscale) {
                        ForEach(UpscaleMode.engines) { Text($0.shortTitle).tag($0) }
                    }
                    Note(model.upscale.detail)
                    if let reason = model.upscaleDisabledReason(model.upscale) { Note(reason, warning: true) }
                    if model.upscale != .appleAI {
                        Picker("Target", selection: $model.targetSize) {
                            ForEach(TargetSize.allCases) { Text($0.title).tag($0) }
                        }
                    }
                    if model.upscale.supportsSharpness {
                        SliderRow("Sharpness", value: $model.sharpness, range: 0...1)
                    }
                    if model.upscale.usesMotionInput {
                        Picker("Motion", selection: $model.srMotionSource) {
                            ForEach(SRMotionSource.allCases) { Text($0.title).tag($0) }
                        }
                        Note(model.srMotionSource.detail)
                    }
                    Toggle("Pre-upscale Anti-Aliasing (FXAA)", isOn: $model.antiAliasing)
                } else {
                    Note("Off — native pass-through with zero upscaling cost. Frame Generation still works independently.")
                }
            }

            Section("Frame Generation") {
                Picker("Mode", selection: $model.fgMode) {
                    ForEach(FGMode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .disabled(!model.fgAvailable)
                Picker("Engine", selection: $model.fgEngine) {
                    ForEach(FGEngine.allCases) { engine in
                        Text(model.fgEngineLabel(engine)).tag(engine)
                    }
                }
                Note(model.fgEngine.detail)
                if showsMotionQuality {
                    Picker("Quality", selection: $model.motionQuality) {
                        ForEach(MotionQuality.allCases) { Text($0.title).tag($0) }
                    }
                }
                if model.fgMode != .off {
                    Picker("Queue Target", selection: $model.queueTargetRaw) {
                        Text("Ultra Low (0)").tag(0)
                        Text("Balanced (1)").tag(1)
                        Text("Smooth (2)").tag(2)
                    }
                    Note(queueTargetDetail)
                    if model.fgEngine != .videoToolbox && model.fgEngine != .appleAI && model.fgEngine != .nvidiaVFG {
                        Toggle("HUD Protection", isOn: $model.autoHUDLock)
                    }
                }
                if let warning = model.fgWarning { Note(warning, warning: true) }
            }

            Section("DLSS 5 Neural Rendering") {
                Toggle("Enabled", isOn: $model.dlss5Enabled)
                    .disabled(!r.dlss5Ready)
                if r.dlss5Ready {
                    Picker("Network Resolution", selection: $model.dlss5NetworkSize) {
                        ForEach(DLSS5NetworkSize.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("Mode", selection: $model.dlss5Mode) {
                        ForEach(DLSS5Mode.allCases) { Text($0.title).tag($0) }
                    }
                    SliderRow("Intensity", value: $model.dlss5Intensity, range: 0.2...1.5)
                    if model.dlss5Enabled {
                        Note(model.dlss5State == .ready && model.snapshot.nrMs > 0
                             ? String(format: "Active · %.1f ms/frame", model.snapshot.nrMs)
                             : model.dlss5State.label)
                    }
                    Note("Neural lighting and material reconstruction (~10–25 fps). Pair with Frame Generation for smoothness.")
                } else {
                    Note("External mlxdlss + NR.dlss package not found.", warning: true)
                }
            }

            Section {
                RuntimeRow(title: "FSR 4.1.2",
                           subtitle: r.fsr4Ready
                               ? "FSR 4.1.2 INT8 ready"
                               : "Requires fsr4-native-macos",
                           ready: r.fsr4Ready) { model.pickRuntime(for: .fsr4) }
                RuntimeRow(title: "DLSS SR (Netal)",
                           subtitle: r.netalReady ? "Netal SR ready" : "Requires Netal / nvngx_dlss.dll",
                           ready: r.netalReady) { model.pickRuntime(for: .netal) }
                RuntimeRow(title: "DLSS 5 NR",
                           subtitle: r.dlss5Ready ? "mlxdlss + NR.dlss ready" : "Requires DLSSMac / mlxdlss",
                           ready: r.dlss5Ready) { model.pickRuntime(for: .dlss5) }
                RuntimeRow(title: "NVIDIA VFG",
                           subtitle: r.vfgReady ? "dlssg-weights-fp16 ready" : "Missing dlssg weights",
                           ready: r.vfgReady) { model.rescanRuntimes() }
                RuntimeRow(title: "RIFE 4.25 AI",
                           subtitle: r.rifeReady ? "rife425-fp16 ready" : "Missing rife425 weights",
                           ready: r.rifeReady) { model.rescanRuntimes() }
            } header: {
                HStack {
                    Text("External Engines")
                    Spacer()
                    Button("Refresh") { model.rescanRuntimes() }
                        .controlSize(.small)
                }
            } footer: {
                Text("Installed dylibs and models are scanned automatically.")
            }

            Section("Display & Presentation") {
                Toggle("VSync (Tear Prevention)", isOn: $model.vsyncEnabled)
                Note(model.vsyncEnabled
                     ? "On: prevents tearing (especially with FSR 4.1.2)."
                     : "Off: lowest raw latency; tearing may occur on fixed-refresh displays.")
                Picker("HUD", selection: Binding(get: { model.hudMode }, set: { model.hudMode = $0 })) {
                    ForEach(HUDMode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                Note("Hide the HUD in fullscreen for zero-overlay Direct-to-Display lowest latency (⇧⌘H).")
            }
        }
        .formStyle(.grouped)
    }

    private var queueTargetDetail: String {
        switch model.queueTargetRaw {
        case 0: "0: Lowest latency (immediate presentation; more sensitive frame pacing)."
        case 2: "2: Smoothest frame pacing (wider pacer buffer)."
        default: "1: Low latency with balanced frame pacing (recommended)."
        }
    }

    private var showsMotionQuality: Bool {
        (model.fgMode != .off && model.fgEngine != .videoToolbox) ||
        (model.effectiveUpscale.usesMotionInput && model.srMotionSource == .opticalFlow)
    }
}

private enum SettingsTab: String, CaseIterable, Identifiable {
    case engine, image
    var id: Self { self }
    var title: String {
        switch self {
        case .engine: "Engine"
        case .image: "Image"
        }
    }
    var icon: String {
        switch self {
        case .engine: "cpu"
        case .image: "camera.filters"
        }
    }
}

/// Inspector-style icon tabs spanning the full panel width (titles live in tooltips).
private struct SettingsTabBar: View {
    @Binding var selection: SettingsTab

    var body: some View {
        HStack(spacing: 4) {
            ForEach(SettingsTab.allCases) { tab in
                let selected = tab == selection
                Button {
                    selection = tab
                } label: {
                    Image(systemName: tab.icon)
                        .font(.system(size: 15, weight: .medium))
                        .symbolVariant(selected ? .fill : .none)
                        .foregroundStyle(selected ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                        .frame(maxWidth: .infinity, minHeight: 30)
                        .background(selected ? AnyShapeStyle(.tint.opacity(0.16)) : AnyShapeStyle(.clear),
                                    in: .rect(cornerRadius: 8))
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .help(tab.title)
                .accessibilityLabel(tab.title)
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 8)
    }
}

/// Photo-editor style live color controls. Applied in the final presentation pass, so they add no frame of latency.
private struct ImageAdjustmentsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let adj = $model.imageAdjustments
        Form {
            Section {
                Toggle(isOn: adj.enabled) {
                    Label("Enabled", systemImage: "wand.and.sparkles")
                }
                Note("Fused into the final display pass — no extra GPU pass, no added latency. Double-click a value to reset it.")
            }

            Section("Light") {
                AdjustRow("Exposure", icon: "plusminus.circle", value: adj.exposure, range: -2...2, unit: .ev)
                AdjustRow("Brightness", icon: "sun.max", value: adj.brightness)
                AdjustRow("Contrast", icon: "circle.lefthalf.filled", value: adj.contrast)
                AdjustRow("Highlights", icon: "circle.tophalf.filled", value: adj.highlights)
                AdjustRow("Shadows", icon: "circle.bottomhalf.filled", value: adj.shadows)
                AdjustRow("Gamma", icon: "chart.line.uptrend.xyaxis", value: adj.gamma)
            }
            .disabled(!model.imageAdjustments.enabled)

            Section("Color") {
                AdjustRow("Saturation", icon: "drop.halffull", value: adj.saturation)
                AdjustRow("Vibrance", icon: "sparkles", value: adj.vibrance)
                AdjustRow("Warmth", icon: "thermometer.medium", value: adj.warmth)
                AdjustRow("Tint", icon: "eyedropper.halffull", value: adj.tint)
            }
            .disabled(!model.imageAdjustments.enabled)

            Section {
                Button {
                    model.imageAdjustments = .neutral
                } label: {
                    Label("Reset All", systemImage: "arrow.counterclockwise")
                }
                .disabled(model.imageAdjustments.isNeutral)
            }
        }
        .formStyle(.grouped)
    }
}

private struct AdjustRow: View {
    enum Unit { case percent, ev }

    let title: String
    let icon: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let unit: Unit

    init(_ title: String, icon: String, value: Binding<Double>, range: ClosedRange<Double> = -1...1, unit: Unit = .percent) {
        self.title = title
        self.icon = icon
        self._value = value
        self.range = range
        self.unit = unit
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Label(title, systemImage: icon)
                Spacer()
                Text(formatted)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(value == 0 ? AnyShapeStyle(.tertiary) : AnyShapeStyle(.secondary))
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) { value = 0 }
                    .help("Double-click to reset")
            }
            // Snaps to exactly 0 near the centre so neutral is easy to hit.
            Slider(value: Binding(get: { value },
                                  set: { value = abs($0) < (range.upperBound - range.lowerBound) * 0.015 ? 0 : $0 }),
                   in: range)
                .controlSize(.small)
        }
    }

    private var formatted: String {
        switch unit {
        case .ev: String(format: "%+.2f EV", value)
        case .percent: value == 0 ? "0" : String(format: "%+.0f", value * 100)
        }
    }
}

private struct RuntimeRow: View {
    let title: String
    let subtitle: String
    let ready: Bool
    let onPick: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(ready ? Color.green : Color.orange.opacity(0.8))
                .frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 4)
            Button("Select…", action: onPick)
                .controlSize(.small)
        }
    }
}
