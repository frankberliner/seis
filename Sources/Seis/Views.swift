import SwiftUI
import AppKit

/// Player-style window: the picture fills everything, controls float on a glass bar and fade out while streaming.
struct ContentView: View {
    @Environment(AppModel.self) private var model
    @Binding var showSettings: Bool
    @State private var barVisible = true
    @State private var hideTask: Task<Void, Never>?

    var body: some View {
        ZStack(alignment: .bottom) {
            Stage()

            // Remove ControlBar and its glassEffect backdrop layer completely when hidden so
            // fullscreen presentation has zero SwiftUI overlay views above CAMetalLayer
            // (enabling Apple Silicon Direct-to-Display).
            if barVisible || showSettings {
                VStack(spacing: 10) {
                    ForEach(notices, id: \.self) { text in
                        Label(text, systemImage: "exclamationmark.triangle.fill")
                            .font(.callout)
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .glassEffect(.regular.tint(.orange.opacity(0.35)), in: .capsule)
                    }
                    ControlBar(showSettings: $showSettings)
                }
                .padding(.bottom, 22)
                .padding(.horizontal, 20)
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: barVisible || showSettings)
        .background(Color.black)
        .ignoresSafeArea()
        .inspector(isPresented: $showSettings) {
            SettingsView()
                .inspectorColumnWidth(min: Self.panelMinWidth, ideal: 340, max: 440)
        }
        .onChange(of: showSettings) { _, shown in
            if shown { makeRoomForPanel() }
        }
        .onContinuousHover { phase in
            if case .active = phase { wake() }
        }
        .onChange(of: model.running) { _, _ in wake() }
        .onAppear { wake() }
    }

    /// Real problems only; engine descriptions live in tooltips and Settings.
    private var notices: [String] {
        var list: [String] = []
        if let message = model.message ?? model.snapshot.error { list.append(message) }
        if let reason = model.upscaleDisabledReason(model.effectiveUpscale) { list.append(reason) }
        if let warning = model.fgWarning { list.append(warning) }
        return list
    }

    private static let panelMinWidth: CGFloat = 300

    /// A narrow window would squeeze the settings panel below its minimum and clip it, so widen the window
    /// (within the screen) instead. Fullscreen windows are left alone.
    private func makeRoomForPanel() {
        guard let window = NSApp.keyWindow ?? NSApp.mainWindow, !window.styleMask.contains(.fullScreen),
              let visible = window.screen?.visibleFrame else { return }
        let needed = 700 + Self.panelMinWidth + 40
        var frame = window.frame
        guard frame.width < needed else { return }
        frame.size.width = min(needed, visible.width)
        if frame.maxX > visible.maxX { frame.origin.x = max(visible.minX, visible.maxX - frame.width) }
        window.setFrame(frame, display: true, animate: true)
    }

    private func wake() {
        barVisible = true
        hideTask?.cancel()
        guard model.running else { return }
        hideTask = Task {
            try? await Task.sleep(for: .seconds(3.5))
            if !Task.isCancelled { barVisible = false }
        }
    }
}

// MARK: - Control bar

private struct ControlBar: View {
    @Environment(AppModel.self) private var model
    @Binding var showSettings: Bool

    var body: some View {
        // Falls back to icon-only labels when the window is narrow (e.g. with the settings panel open).
        ViewThatFits(in: .horizontal) {
            bar(compact: false)
            bar(compact: true)
        }
    }

    private func bar(compact: Bool) -> some View {
        @Bindable var model = model
        return HStack(spacing: 16) {
            StartButton(compact: compact)

            Menu {
                SourcePicker()
                FormatPickers()
                if !model.isWindowSource {
                    Picker("Audio", selection: $model.audioID) {
                        Text("No audio").tag("")
                        ForEach(model.audioDevices, id: \.uniqueID) { Text($0.localizedName).tag($0.uniqueID) }
                    }
                }
            } label: {
                if compact {
                    Image(systemName: model.sourceIcon)
                } else {
                    Label(sourceBarLabel, systemImage: model.sourceIcon)
                        .lineLimit(1)
                }
            }
            .help("Source: capture card, display, window, resolution, fps")

            Menu {
                Toggle("Upscale Enabled", isOn: $model.upscaleEnabled)
                Divider()
                ForEach(UpscaleMode.engines) { engine in
                    Toggle(engine.shortTitle, isOn: Binding(
                        get: { model.upscaleEnabled && model.upscale == engine },
                        set: { if $0 { model.upscale = engine; model.upscaleEnabled = true } }
                    ))
                }
            } label: {
                if compact {
                    Image(systemName: "arrow.up.backward.and.arrow.down.forward")
                        .opacity(model.upscaleEnabled ? 1 : 0.45)
                } else {
                    Label(model.upscaleEnabled ? model.upscale.shortTitle : "Upscale Off",
                          systemImage: "arrow.up.backward.and.arrow.down.forward")
                        .lineLimit(1)
                        .opacity(model.upscaleEnabled ? 1 : 0.55)
                }
            }
            .help(model.upscaleEnabled ? "Upscale: \(model.upscale.title)" : "Upscale: Off (native pass-through)")

            HStack(spacing: 10) {
                Menu {
                    ForEach(FGEngine.allCases) { engine in
                        Toggle(model.fgEngineLabel(engine), isOn: Binding(
                            get: { model.fgEngine == engine },
                            set: { if $0 { model.fgEngine = engine } }
                        ))
                        .disabled(!model.fgEngineAvailable(engine))
                    }
                } label: {
                    if compact {
                        Image(systemName: "film.stack")
                    } else {
                        Label(model.fgEngine.shortTitle, systemImage: "film.stack")
                            .lineLimit(1)
                    }
                }
                .help("Frame Generation Engine: \(model.fgEngine.title)")

                Picker("Frame Generation", selection: $model.fgMode) {
                    ForEach(FGMode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                .disabled(!model.fgAvailable)
                .help("Frame Generation: \(model.fgEngine.title)")
            }

            Divider().frame(height: 22)

            Menu {
                Picker("HUD", selection: Binding(get: { model.hudMode }, set: { model.hudMode = $0 })) {
                    ForEach(HUDMode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.inline)
            } label: {
                Image(systemName: model.showHUD ? "gauge.with.dots.needle.67percent" : "gauge.with.dots.needle.0percent")
            }
            .help("Performance HUD (⇧⌘H)")
            Button { model.toggleFullScreen() } label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
            }
            .help("Fullscreen (⌃⌘F)")
            Button { showSettings.toggle() } label: {
                Image(systemName: "sidebar.right")
                    .symbolVariant(showSettings ? .fill : .none)
            }
            .help("Settings panel (⌘,)")
        }
        .menuStyle(.borderlessButton)
        .buttonStyle(.borderless)
        .controlSize(.extraLarge)
        .font(.system(size: 15))
        .padding(.horizontal, 22)
        .padding(.vertical, 14)
        .glassEffect(.regular, in: .capsule)
        .fixedSize()
    }

    private var sourceBarLabel: String {
        if model.isWindowSource, let live = model.liveWindowSize, let fps = model.format?.fps {
            let dim = live.w * 9 == live.h * 16 ? "\(live.h)p" : "\(live.w)×\(live.h)"
            return "\(dim) · \(fps) fps"
        }
        return model.format?.shortLabel ?? model.sourceName ?? "No source"
    }
}

/// Capture devices, displays, and windows of other applications in one list.
struct SourcePicker: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let displays = model.windows.filter { $0.kind == .display }
        let appWindows = model.windows.filter { $0.kind == .window }

        Picker("Video", selection: $model.videoID) {
            if model.videoDevices.isEmpty && model.windows.isEmpty { Text("No source").tag("") }
            if !model.videoDevices.isEmpty {
                Section("Capture Devices") {
                    ForEach(model.videoDevices, id: \.uniqueID) { Text($0.localizedName).tag($0.uniqueID) }
                }
            }
            if !displays.isEmpty {
                Section("Displays") {
                    ForEach(displays) { d in
                        Label("\(d.label)  ·  \(d.width)×\(d.height) · \(d.refreshHz) Hz", systemImage: "display")
                            .lineLimit(1)
                            .tag(d.id)
                    }
                }
            }
            if !appWindows.isEmpty {
                Section("Windows") {
                    ForEach(appWindows) { w in
                        Label {
                            Text("\(w.label)  ·  \(w.width)×\(w.height)").lineLimit(1)
                        } icon: {
                            if let icon = model.windowIcons[w.processID] {
                                Image(nsImage: icon)
                            } else {
                                Image(systemName: "macwindow")
                            }
                        }
                        .tag(w.id)
                    }
                }
            }
            // Keeps the selection valid while a window that has since closed is still selected.
            if model.isWindowSource && model.selectedWindow == nil { Text("Unavailable").tag(model.videoID) }
        }
        if !model.screenRecordingAuthorized {
            if model.windowListError != nil {
                Button("Open Screen Recording Settings…") { model.openScreenRecordingSettings() }
                Button("Retry Displays & Windows") { model.refreshWindows() }
            } else {
                Button("Allow Screen & Window Capture…") { model.refreshWindows() }
            }
        } else {
            Button("Refresh Displays & Windows") { model.refreshWindows() }
        }
    }
}

private struct StartButton: View {
    @Environment(AppModel.self) private var model
    var compact = false

    var body: some View {
        let disabled = !model.hasSource || model.starting
        // Solid fill instead of a tinted bordered style: on the glass bar the system style washed red out to pink.
        Button { model.toggle() } label: {
            Group {
                if compact {
                    Image(systemName: model.running ? "stop.fill" : "play.fill")
                } else {
                    Label(model.running ? "Stop" : "Start", systemImage: model.running ? "stop.fill" : "play.fill")
                        .frame(minWidth: 70)
                }
            }
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .padding(.horizontal, compact ? 12 : 16)
            .padding(.vertical, 8)
            .background(model.running ? Color(red: 0.92, green: 0.2, blue: 0.2) : Color.accentColor, in: Capsule())
            .opacity(disabled ? 0.45 : 1)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .help("Start / Stop (⌘R)")
    }
}

extension AppModel {
    /// A real problem with the current frame-generation setup, or nil.
    var fgWarning: String? {
        guard fgMode != .off else { return nil }
        let r = runtimeAvailability
        if !fgAvailable {
            return "Apple VT is not supported at this resolution (max 1920×1080). Choose another engine."
        }
        switch fgEngine {
        case .nvidiaVFG where !r.vfgReady: return "NVIDIA VFG weights not found."
        case .rife where !r.rifeReady: return "RIFE 4.25 weights not found."
        case .videoToolbox:
            if fgMode == .x4, let dims = effectiveSourceDims, let f = format, dims.w * dims.h > 1280 * 720, f.fps > 30 {
                return "4× cannot keep up with 60 fps at this resolution; 2× or 720p is recommended."
            }
            return nil
        default: return nil
        }
    }
}

// MARK: - Stage

private struct Stage: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack(alignment: .topLeading) {
            PreviewSurface(renderer: model.renderer)
            if !model.running { EmptyStage() }
            if model.running && model.showHUD {
                HUD().padding(.top, 44).padding(.leading, 16).transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: model.showHUD)
    }
}

private struct EmptyStage: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: !model.hasSource ? "display.and.arrow.down" : model.isWindowSource ? model.sourceIcon : "play.rectangle")
                .font(.system(size: 48, weight: .thin))
                .foregroundStyle(.tertiary)
            Text(model.hasSource ? "Ready" : "No source selected")
                .font(.title2.weight(.semibold))
            Text(model.sourceName.map { "\($0) · \(model.format?.label ?? "")" }
                 ?? "Connect a capture card via USB, or capture a Mac display or application window.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if !model.hasSource && !model.screenRecordingAuthorized {
                if model.windowListError != nil {
                    Button("Open Screen Recording Settings…") { model.openScreenRecordingSettings() }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.regular)
                        .padding(.top, 4)
                } else {
                    Button("Allow Screen & Window Capture…") { model.refreshWindows() }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.regular)
                        .padding(.top, 4)
                }
            }
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
}

func latencyTint(_ ms: Double) -> Color {
    ms < 34 ? .green : ms < 60 ? .yellow : .orange
}

func appLatencyTint(_ ms: Double) -> Color {
    ms < 12 ? .green : ms < 25 ? .yellow : .orange
}

// MARK: - Small components

struct Note: View {
    let text: String
    var warning = false
    init(_ text: String, warning: Bool = false) { self.text = text; self.warning = warning }
    var body: some View {
        Label { Text(text) } icon: { Image(systemName: warning ? "exclamationmark.triangle.fill" : "info.circle") }
            .font(.caption)
            .foregroundStyle(warning ? AnyShapeStyle(.orange) : AnyShapeStyle(.secondary))
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>

    init(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) {
        self.title = title
        self._value = value
        self.range = range
    }

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 8) {
                Slider(value: $value, in: range)
                Text(String(format: "%.0f%%", value * 100))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .frame(width: 38, alignment: .trailing)
            }
        }
    }
}

// MARK: - Metal surface

private struct PreviewSurface: NSViewRepresentable {
    let renderer: Renderer
    func makeNSView(context: Context) -> PreviewNSView { PreviewNSView(renderer: renderer) }
    func updateNSView(_ view: PreviewNSView, context: Context) {}
}

final class PreviewNSView: NSView {
    private let renderer: Renderer

    /// Required alongside opaque CAMetalLayer for Apple Silicon Direct-to-Display scanout.
    override var isOpaque: Bool { true }

    init(renderer: Renderer) {
        self.renderer = renderer
        super.init(frame: .zero)
        wantsLayer = true
    }

    required init?(coder: NSCoder) { fatalError() }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func makeBackingLayer() -> CALayer { renderer.layer }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        NotificationCenter.default.removeObserver(self, name: NSWindow.didChangeScreenNotification, object: nil)
        if let window {
            window.isOpaque = true
            window.backgroundColor = .black
            renderer.attach(to: window.screen)
            NotificationCenter.default.addObserver(self, selector: #selector(screenChanged), name: NSWindow.didChangeScreenNotification, object: window)
        } else {
            renderer.detach()
        }
    }

    @objc private func screenChanged() { renderer.attach(to: window?.screen) }

    override func layout() {
        super.layout()
        let scale = window?.backingScaleFactor ?? 2
        renderer.layer.contentsScale = scale
        renderer.layer.drawableSize = CGSize(width: max(bounds.width * scale, 1), height: max(bounds.height * scale, 1))
        renderer.resized()
    }
}
