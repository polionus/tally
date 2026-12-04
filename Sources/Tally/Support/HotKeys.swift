import AppKit
import Carbon.HIToolbox

/// System-wide keyboard shortcuts, so you can count without leaving
/// whatever you're working in. Uses Carbon's RegisterEventHotKey, which
/// needs no Accessibility permission.
@MainActor
final class HotKeyCenter {
    static let shared = HotKeyCenter()

    struct Shortcut: Identifiable {
        let id: String
        let title: String
        let symbols: String
        let keyCode: Int
        let action: @MainActor () -> Void
    }

    /// ⌃⌥ + key
    static let modifierSymbols = "⌃⌥"
    private static let modifiers = UInt32(controlKey | optionKey)

    static let shortcuts: [Shortcut] = [
        Shortcut(id: "up", title: "Count up", symbols: "⌃⌥=", keyCode: kVK_ANSI_Equal) {
            CounterStore.shared.increment()
        },
        Shortcut(id: "down", title: "Count down", symbols: "⌃⌥−", keyCode: kVK_ANSI_Minus) {
            CounterStore.shared.decrement()
        },
        Shortcut(id: "next", title: "Next counter", symbols: "⌃⌥]", keyCode: kVK_ANSI_RightBracket) {
            CounterStore.shared.selectNext()
        },
        Shortcut(id: "prev", title: "Previous counter", symbols: "⌃⌥[", keyCode: kVK_ANSI_LeftBracket) {
            CounterStore.shared.selectPrevious()
        },
        Shortcut(id: "toggle", title: "Show / hide Tally", symbols: "⌃⌥T", keyCode: kVK_ANSI_T) {
            PanelController.shared.toggle()
        },
    ]

    private var refs: [EventHotKeyRef] = []
    private var actions: [UInt32: @MainActor () -> Void] = [:]
    private var handlerInstalled = false

    /// (Re)registers all shortcuts according to the user's preference.
    func apply() {
        unregisterAll()
        guard Prefs.globalHotkeys else { return }
        installHandlerIfNeeded()
        for (index, shortcut) in Self.shortcuts.enumerated() {
            let id = UInt32(index + 1)
            var ref: EventHotKeyRef?
            let hotKeyID = EventHotKeyID(signature: OSType(0x544C_4C59) /* 'TLLY' */, id: id)
            let status = RegisterEventHotKey(
                UInt32(shortcut.keyCode), Self.modifiers, hotKeyID,
                GetApplicationEventTarget(), 0, &ref
            )
            if status == noErr, let ref {
                refs.append(ref)
                actions[id] = shortcut.action
            }
        }
    }

    func unregisterAll() {
        for ref in refs { UnregisterEventHotKey(ref) }
        refs.removeAll()
        actions.removeAll()
    }

    fileprivate func fire(_ id: UInt32) {
        actions[id]?()
    }

    private func installHandlerIfNeeded() {
        guard !handlerInstalled else { return }
        var spec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, _ -> OSStatus in
                guard let event else { return OSStatus(eventNotHandledErr) }
                var hotKeyID = EventHotKeyID()
                let err = GetEventParameter(
                    event,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                )
                guard err == noErr else { return err }
                let id = hotKeyID.id
                Task { @MainActor in HotKeyCenter.shared.fire(id) }
                return noErr
            },
            1, &spec, nil, nil
        )
        handlerInstalled = (status == noErr)
    }
}
