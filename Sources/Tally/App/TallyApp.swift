import SwiftUI

@main
struct TallyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @AppStorage(Prefs.Key.showMenuBar) private var showMenuBar = true

    private let store = CounterStore.shared

    init() {
        Prefs.registerDefaults()
    }

    var body: some Scene {
        MenuBarExtra(isInserted: $showMenuBar) {
            MenuBarContent(store: store)
        } label: {
            MenuBarLabel(store: store)
        }

        Settings {
            SettingsView()
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Counter") {
                    store.editing = store.addCounter()
                    PanelController.shared.show()
                }
                .keyboardShortcut("n")
            }
            CommandMenu("Counter") {
                Button("Count Up") { store.increment() }
                    .keyboardShortcut(.upArrow, modifiers: .command)
                Button("Count Down") { store.decrement() }
                    .keyboardShortcut(.downArrow, modifiers: .command)
                Divider()
                Button("Next Counter") { store.selectNext() }
                    .keyboardShortcut("]")
                Button("Previous Counter") { store.selectPrevious() }
                    .keyboardShortcut("[")
                Divider()
                Button("Edit Counter…") {
                    PanelController.shared.show()
                    store.editing = store.current
                }
                .keyboardShortcut("e")
                Button("Reset Counter…") {
                    PanelController.shared.show()
                    store.pendingAction = .reset(store.current.id)
                }
                .keyboardShortcut("r")
                Button("Delete Counter…") {
                    PanelController.shared.show()
                    store.pendingAction = .delete(store.current.id)
                }
                .keyboardShortcut(.delete, modifiers: .command)
                Divider()
                Button("Show / Hide Window") { PanelController.shared.toggle() }
                    .keyboardShortcut("0")
            }
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        if let index = CommandLine.arguments.firstIndex(of: "--snapshot") {
            let path = CommandLine.arguments.indices.contains(index + 1)
                ? CommandLine.arguments[index + 1]
                : "tally-snapshot.png"
            Snapshot.render(to: URL(fileURLWithPath: path))
            exit(0)
        }

        Self.applyDockPolicy()
        HotKeyCenter.shared.apply()
        PanelController.shared.show()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        PanelController.shared.show()
        return false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    static func applyDockPolicy() {
        NSApp.setActivationPolicy(Prefs.hideDockIcon ? .accessory : .regular)
        NSApp.activate()
    }
}
