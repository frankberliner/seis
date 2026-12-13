import SwiftUI

@main
struct SeisApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate
    @State private var model = AppModel()
    @State private var showSettings = false

    var body: some Scene {
        Window("Seis", id: "main") {
            ContentView(showSettings: $showSettings)
                .environment(model)
                .frame(minWidth: 700, minHeight: 480)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button(showSettings ? "Hide Settings Panel" : "Settings Panel") { showSettings.toggle() }
                    .keyboardShortcut(",")
            }
            CommandMenu("Stream") {
                Button(model.running ? "Stop" : "Start") { model.toggle() }
                    .keyboardShortcut("r")
                Button(model.showHUD ? "Hide HUD" : "Show HUD") { model.showHUD.toggle() }
                    .keyboardShortcut("h", modifiers: [.command, .shift])
                Toggle("VSync (Tear Prevention)", isOn: $model.vsyncEnabled)
                Divider()
                Picker("Frame Generation", selection: $model.fgMode) {
                    ForEach(FGMode.allCases) { Text($0.title).tag($0) }
                }
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}
