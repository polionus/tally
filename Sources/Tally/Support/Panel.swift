import AppKit
import SwiftUI

/// A borderless, rounded, floating window that can still take keyboard focus.
final class FloatingPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        title = "Tally"
        isFloatingPanel = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        isMovableByWindowBackground = true
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        animationBehavior = .utilityWindow
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        minSize = NSSize(width: 220, height: 250)
        maxSize = NSSize(width: 900, height: 900)
        appearance = NSAppearance(named: .darkAqua)
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    // Closing only hides; counts live on in the store and the menu bar.
    override func performClose(_ sender: Any?) { orderOut(sender) }
    override func close() { orderOut(nil) }
}

/// Owns the one Tally window.
@MainActor
final class PanelController {
    static let shared = PanelController()

    private var panel: FloatingPanel?
    private let autosaveName = "TallyMainPanel"

    var isVisible: Bool { panel?.isVisible ?? false }

    func show() {
        let panel = self.panel ?? makePanel()
        applyPreferences()
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
        panel.invalidateShadow()
    }

    func hide() {
        panel?.orderOut(nil)
    }

    func toggle() {
        if let panel, panel.isVisible, panel.isKeyWindow {
            hide()
        } else {
            show()
        }
    }

    func applyPreferences() {
        guard let panel else { return }
        panel.level = Prefs.alwaysOnTop ? .floating : .normal
        panel.alphaValue = CGFloat(min(max(Prefs.opacity, 0.3), 1))
    }

    private func makePanel() -> FloatingPanel {
        let size = NSSize(width: 290, height: 360)
        let panel = FloatingPanel(contentRect: NSRect(origin: .zero, size: size))

        let hosting = NSHostingView(rootView: TallyView(store: .shared))
        hosting.sizingOptions = []
        panel.contentView = hosting

        let hasSavedFrame = UserDefaults.standard.string(forKey: "NSWindow Frame \(autosaveName)") != nil
        panel.setFrameAutosaveName(autosaveName)
        if !hasSavedFrame, let screen = NSScreen.main {
            // First launch: tuck it into the top-right corner.
            let visible = screen.visibleFrame
            panel.setFrameOrigin(NSPoint(
                x: visible.maxX - size.width - 24,
                y: visible.maxY - size.height - 24
            ))
        }

        self.panel = panel
        return panel
    }
}
