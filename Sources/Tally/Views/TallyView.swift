import SwiftUI

/// The floating counter window.
struct TallyView: View {
    @Bindable var store: CounterStore

    @AppStorage(Prefs.Key.alwaysOnTop) private var alwaysOnTop = true
    @Environment(\.snapshotMode) private var snapshotMode
    @FocusState private var focused: Bool
    @State private var showSwitcher = false
    @State private var hovering = false

    static let cornerRadius: CGFloat = 22

    private var counter: Counter { store.current }
    private var accent: Color { counter.color.color }

    var body: some View {
        VStack(spacing: 0) {
            header
            CountDisplay(store: store)
            controls
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 16)
        .frame(minWidth: 220, maxWidth: .infinity, minHeight: 250, maxHeight: .infinity)
        .background { Backdrop(accent: accent, pulse: store.bumpTrigger) }
        .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)
                .strokeBorder(.white.opacity(0.12), lineWidth: 1)
        }
        .animation(.smooth(duration: 0.4), value: counter.color)
        .environment(\.colorScheme, .dark)
        .focusable()
        .focusEffectDisabled()
        .focused($focused)
        .onAppear { focused = true }
        .onKeyPress(phases: .down, action: handleKey)
        .onHover { hovering = $0 }
        .onChange(of: alwaysOnTop) { PanelController.shared.applyPreferences() }
        .sheet(item: $store.editing) { counter in
            CounterEditor(counter: counter) { store.save($0) }
        }
        .confirmationDialog(
            dialogTitle,
            isPresented: Binding(
                get: { store.pendingAction != nil },
                set: { if !$0 { store.pendingAction = nil } }
            ),
            presenting: store.pendingAction
        ) { action in
            switch action {
            case .reset(let id):
                Button("Reset to 0", role: .destructive) { store.reset(id) }
            case .delete(let id):
                Button("Delete", role: .destructive) { store.delete(id) }
            }
            Button("Cancel", role: .cancel) {}
        } message: { action in
            switch action {
            case .reset: Text("The count goes back to zero.")
            case .delete: Text("This counter and its count will be removed.")
            }
        }
    }

    private var dialogTitle: String {
        func name(_ id: UUID) -> String {
            store.counters.first { $0.id == id }?.name ?? "counter"
        }
        switch store.pendingAction {
        case .reset(let id): return "Reset “\(name(id))”?"
        case .delete(let id): return "Delete “\(name(id))”?"
        case nil: return ""
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 6) {
            Button { showSwitcher.toggle() } label: {
                HStack(spacing: 7) {
                    Circle()
                        .fill(accent)
                        .frame(width: 8, height: 8)
                        .shadow(color: accent, radius: 4)
                    Text(counter.name)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .lineLimit(1)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 9, weight: .bold))
                        .opacity(0.55)
                }
                .padding(.leading, 10)
                .padding(.trailing, 9)
                .padding(.vertical, 6)
                .background(.white.opacity(0.09), in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help("Switch counter (← →)")
            .popover(isPresented: $showSwitcher, arrowEdge: .bottom) {
                CounterSwitcher(store: store) { showSwitcher = false }
            }

            Spacer(minLength: 4)

            HeaderIcon(
                systemName: alwaysOnTop ? "pin.fill" : "pin",
                isOn: alwaysOnTop,
                help: alwaysOnTop ? "Floating above other windows" : "Keep on top"
            ) {
                alwaysOnTop.toggle()
            }

            moreMenu

            HeaderIcon(systemName: "xmark", help: "Hide (Esc)") {
                PanelController.shared.hide()
            }
            .opacity(hovering || snapshotMode ? 1 : 0)
            .animation(.easeOut(duration: 0.15), value: hovering)
        }
        .foregroundStyle(.white)
    }

    @ViewBuilder
    private var moreMenu: some View {
        if snapshotMode {
            // AppKit-backed menus can't be drawn by ImageRenderer.
            HeaderIcon(systemName: "ellipsis", help: "More") {}
        } else {
            liveMoreMenu
        }
    }

    private var liveMoreMenu: some View {
        Menu {
            Button("Edit Counter…") { store.editing = counter }
            Menu("Step") {
                ForEach([1, 2, 5, 10, 25, 100], id: \.self) { step in
                    Toggle(
                        "\(step)",
                        isOn: Binding(
                            get: { counter.step == step },
                            set: { _ in store.update(counter.id) { $0.step = step } }
                        )
                    )
                }
            }
            Divider()
            Button("New Counter") {
                let new = store.addCounter()
                store.editing = new
            }
            Button("Reset…") { store.pendingAction = .reset(counter.id) }
            Button("Delete…") { store.pendingAction = .delete(counter.id) }
            Divider()
            SettingsLink { Text("Settings…") }
            Button("Hide Window") { PanelController.shared.hide() }
            Button("Quit Tally") { NSApp.terminate(nil) }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 13, weight: .bold))
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .frame(width: 26, height: 26)
        .background(.white.opacity(0.09), in: Circle())
        .help("More")
    }

    // MARK: Controls

    private var controls: some View {
        HStack(spacing: 10) {
            Button(action: store.decrement) {
                Image(systemName: "minus")
                    .font(.system(size: 18, weight: .bold))
                    .frame(width: 54, height: 54)
            }
            .buttonStyle(PressableStyle(fill: .white.opacity(0.11), foreground: .white))
            .help("Count down (↓ or −)")

            Button(action: store.increment) {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
            }
            .buttonStyle(PressableStyle(fill: accent, foreground: counter.color.onColor, glow: accent))
            .help("Count up (Space, ↑ or +)")
        }
    }

    // MARK: Keyboard

    private func handleKey(_ press: KeyPress) -> KeyPress.Result {
        guard store.editing == nil, store.pendingAction == nil, !showSwitcher else { return .ignored }

        if press.modifiers.contains(.command) {
            if press.key == KeyEquivalent("w") {
                PanelController.shared.hide()
                return .handled
            }
            return .ignored
        }
        if press.modifiers.contains(.control) || press.modifiers.contains(.option) {
            return .ignored
        }

        switch press.key {
        case .space, .upArrow, .return, KeyEquivalent("="), KeyEquivalent("+"):
            store.increment()
        case .downArrow, .delete, .deleteForward, KeyEquivalent("-"), KeyEquivalent("_"):
            store.decrement()
        case .leftArrow:
            store.selectPrevious()
        case .rightArrow:
            store.selectNext()
        case .escape:
            PanelController.shared.hide()
        default:
            return .ignored
        }
        return .handled
    }
}

// MARK: - Pieces

/// The big number, plus goal progress or step underneath.
struct CountDisplay: View {
    let store: CounterStore

    var body: some View {
        let counter = store.current
        let accent = counter.color.color
        let text = counter.value.formatted()

        VStack(spacing: 8) {
            GeometryReader { geo in
                let size = fittedFontSize(for: text, in: geo.size)
                Text(text)
                    .font(.system(size: size, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
                    .contentTransition(.numericText(value: Double(counter.value)))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.82)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .shadow(color: accent.opacity(0.55), radius: 22)
                    .keyframeAnimator(initialValue: 1.0, trigger: store.bumpTrigger) { content, scale in
                        content.scaleEffect(scale)
                    } keyframes: { _ in
                        KeyframeTrack {
                            CubicKeyframe(1.07, duration: 0.07)
                            SpringKeyframe(1.0, duration: 0.4, spring: .bouncy)
                        }
                    }
                    .keyframeAnimator(initialValue: 0.0, trigger: store.shakeTrigger) { content, x in
                        content.offset(x: x)
                    } keyframes: { _ in
                        KeyframeTrack {
                            LinearKeyframe(-9, duration: 0.05)
                            LinearKeyframe(8, duration: 0.08)
                            LinearKeyframe(-5, duration: 0.07)
                            LinearKeyframe(3, duration: 0.06)
                            LinearKeyframe(0, duration: 0.05)
                        }
                    }
                    .animation(.snappy(duration: 0.28), value: counter.value)
                    .frame(width: geo.size.width, height: geo.size.height)
            }

            Group {
                if let goal = counter.goal, goal > 0 {
                    GoalProgress(value: counter.value, goal: goal, accent: accent, trigger: store.goalTrigger)
                } else {
                    Text(counter.step == 1 ? "tap to count" : "step \(counter.step)")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .textCase(.uppercase)
                        .tracking(1.2)
                        .foregroundStyle(.white.opacity(0.4))
                }
            }
            .frame(height: 28)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { store.increment() }
    }

    private func fittedFontSize(for text: String, in size: CGSize) -> CGFloat {
        // Rounded semibold digits are roughly 0.62em wide; separators are narrower.
        let digits = CGFloat(text.filter(\.isNumber).count)
        let others = CGFloat(text.count) - digits
        let ems = max(1, digits * 0.62 + others * 0.32)
        let byWidth = (size.width * 0.92) / ems
        let byHeight = size.height * 0.9
        return max(24, min(byWidth, byHeight, 200))
    }
}

struct GoalProgress: View {
    let value: Int
    let goal: Int
    let accent: Color
    let trigger: Int

    private var progress: Double { min(max(Double(value) / Double(goal), 0), 1) }
    private var done: Bool { value >= goal }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.12))
                    Capsule()
                        .fill(accent.gradient)
                        .frame(width: max(6, geo.size.width * progress))
                        .shadow(color: accent.opacity(0.7), radius: done ? 6 : 0)
                }
            }
            .frame(height: 5)

            HStack(spacing: 4) {
                if done {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(accent)
                        .symbolEffect(.bounce, value: trigger)
                }
                Text(done ? "Goal reached" : "\(value.formatted()) of \(goal.formatted())")
                    .monospacedDigit()
            }
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .foregroundStyle(.white.opacity(0.65))
        }
        .frame(maxWidth: 190)
        .animation(.smooth, value: progress)
    }
}

/// Glass, a wash of the counter's color, and a glow that pulses on each count.
struct Backdrop: View {
    let accent: Color
    let pulse: Int
    @Environment(\.snapshotMode) private var snapshotMode

    var body: some View {
        ZStack {
            if snapshotMode {
                Color(hex: 0x15151B)
            } else {
                GlassBackground(cornerRadius: TallyView.cornerRadius)
            }
            LinearGradient(
                colors: [accent.opacity(0.5), accent.opacity(0.14), .black.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [accent.opacity(0.5), .clear],
                center: UnitPoint(x: 0.5, y: 0.45),
                startRadius: 0,
                endRadius: 210
            )
            .keyframeAnimator(initialValue: 0.55, trigger: pulse) { content, opacity in
                content.opacity(opacity)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(1.0, duration: 0.08)
                    CubicKeyframe(0.55, duration: 0.6)
                }
            }
            if !snapshotMode {
                WindowDragArea()
            }
        }
        .ignoresSafeArea()
    }
}

struct HeaderIcon: View {
    let systemName: String
    var isOn: Bool = false
    let help: String
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 11, weight: .bold))
                .rotationEffect(.degrees(systemName.hasPrefix("pin") ? 45 : 0))
                .frame(width: 26, height: 26)
                .background(.white.opacity(isOn ? 0.2 : (hovering ? 0.14 : 0.09)), in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .help(help)
    }
}

struct PressableStyle: ButtonStyle {
    var fill: Color
    var foreground: Color
    var glow: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 17, style: .continuous)
        configuration.label
            .foregroundStyle(foreground)
            .background {
                shape
                    .fill(fill)
                    .overlay {
                        shape.fill(
                            LinearGradient(
                                colors: [.white.opacity(0.22), .clear],
                                startPoint: .top, endPoint: .center
                            )
                        )
                    }
                    .shadow(color: (glow ?? .clear).opacity(0.55), radius: configuration.isPressed ? 4 : 12, y: 4)
            }
            .overlay { shape.strokeBorder(.white.opacity(0.14), lineWidth: 1) }
            .contentShape(shape)
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .brightness(configuration.isPressed ? -0.06 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
