import SwiftUI

/// What sits in the menu bar: a small glyph and the live count.
struct MenuBarLabel: View {
    let store: CounterStore

    var body: some View {
        Text("\(Image(systemName: "plusminus.circle.fill")) \(store.current.value.formatted())")
            .monospacedDigit()
    }
}

/// The menu that drops down from the menu bar item.
struct MenuBarContent: View {
    @Bindable var store: CounterStore

    var body: some View {
        Text("\(store.current.name): \(store.current.value.formatted())")

        Button("Count Up") { store.increment() }
        Button("Count Down") { store.decrement() }

        Divider()

        Section("Counters") {
            ForEach(store.counters) { counter in
                Toggle(
                    "\(counter.name) — \(counter.value.formatted())",
                    isOn: Binding(
                        get: { store.selectedID == counter.id },
                        set: { if $0 { store.select(counter.id) } }
                    )
                )
            }
            Button("New Counter") {
                store.editing = store.addCounter()
                PanelController.shared.show()
            }
        }

        Divider()

        Button("Show Tally Window") { PanelController.shared.show() }
        SettingsLink { Text("Settings…") }
            .keyboardShortcut(",")

        Divider()

        Button("Quit Tally") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
