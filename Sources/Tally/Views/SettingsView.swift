import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @AppStorage(Prefs.Key.alwaysOnTop) private var alwaysOnTop = true
    @AppStorage(Prefs.Key.opacity) private var opacity = 1.0
    @AppStorage(Prefs.Key.showMenuBar) private var showMenuBar = true
    @AppStorage(Prefs.Key.hideDockIcon) private var hideDockIcon = false
    @AppStorage(Prefs.Key.allowNegative) private var allowNegative = false
    @AppStorage(Prefs.Key.sounds) private var sounds = false
    @AppStorage(Prefs.Key.haptics) private var haptics = true
    @AppStorage(Prefs.Key.globalHotkeys) private var globalHotkeys = true

    @State private var openAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    var body: some View {
        Form {
            Section("Window") {
                Toggle("Keep window on top of other apps", isOn: $alwaysOnTop)
                LabeledContent("Window opacity") {
                    Slider(value: $opacity, in: 0.4...1)
                        .frame(maxWidth: 180)
                }
                Toggle("Show count in the menu bar", isOn: $showMenuBar)
                    .disabled(hideDockIcon)
                Toggle("Hide Dock icon", isOn: $hideDockIcon)
                Toggle("Open at login", isOn: $openAtLogin)
                if let loginError {
                    Text(loginError)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            Section("Counting") {
                Toggle("Allow negative numbers", isOn: $allowNegative)
                Toggle("Click sounds", isOn: $sounds)
                Toggle("Trackpad haptics", isOn: $haptics)
            }

            Section {
                Toggle("Global shortcuts", isOn: $globalHotkeys)
                ForEach(HotKeyCenter.shortcuts) { shortcut in
                    LabeledContent(shortcut.title) { KeyCaps(shortcut.symbols) }
                        .opacity(globalHotkeys ? 1 : 0.45)
                }
            } header: {
                Text("Shortcuts")
            } footer: {
                Text("Global shortcuts work from any app. When the Tally window is focused you can also press Space, ↑ or + to count up, ↓ or − to count down, ← → to switch counters, and Esc to hide.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Section {
                LabeledContent("Version", value: version)
                Link("Source code on GitHub", destination: URL(string: "https://github.com/thearminashrafi/tally")!)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460, height: 640)
        .onAppear { NSApp.activate() }
        .onChange(of: alwaysOnTop) { PanelController.shared.applyPreferences() }
        .onChange(of: opacity) { PanelController.shared.applyPreferences() }
        .onChange(of: globalHotkeys) { HotKeyCenter.shared.apply() }
        .onChange(of: hideDockIcon) { _, hide in
            if hide { showMenuBar = true }
            AppDelegate.applyDockPolicy()
        }
        .onChange(of: openAtLogin) { _, enabled in
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
                loginError = nil
            } catch {
                loginError = "Couldn't update login item: \(error.localizedDescription)"
            }
        }
    }
}

struct KeyCaps: View {
    let symbols: String
    init(_ symbols: String) { self.symbols = symbols }

    var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(symbols.enumerated()), id: \.offset) { _, char in
                Text(String(char))
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .frame(minWidth: 18, minHeight: 18)
                    .padding(.horizontal, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color.primary.opacity(0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.15), lineWidth: 0.5)
                    )
            }
        }
    }
}
