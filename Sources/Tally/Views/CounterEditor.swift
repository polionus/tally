import SwiftUI

/// Sheet for renaming, recoloring and tuning a counter.
struct CounterEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Counter
    @State private var goalText: String
    @FocusState private var nameFocused: Bool
    let onSave: (Counter) -> Void

    init(counter: Counter, onSave: @escaping (Counter) -> Void) {
        _draft = State(initialValue: counter)
        _goalText = State(initialValue: counter.goal.map(String.init) ?? "")
        self.onSave = onSave
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Circle()
                    .fill(draft.color.color)
                    .frame(width: 12, height: 12)
                    .shadow(color: draft.color.color, radius: 5)
                Text("Edit Counter")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }

            field("Name") {
                TextField("Name", text: $draft.name)
                    .textFieldStyle(.roundedBorder)
                    .focused($nameFocused)
            }

            field("Color") {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(24), spacing: 8), count: 5), alignment: .leading, spacing: 8) {
                    ForEach(CounterColor.allCases) { option in
                        Button { draft.color = option } label: {
                            Circle()
                                .fill(option.color)
                                .frame(width: 22, height: 22)
                                .overlay {
                                    Circle()
                                        .strokeBorder(.white, lineWidth: draft.color == option ? 2 : 0)
                                        .padding(-3)
                                }
                                .padding(3)
                        }
                        .buttonStyle(.plain)
                        .help(option.name)
                    }
                }
            }

            HStack(alignment: .top, spacing: 14) {
                field("Count") {
                    TextField("0", value: $draft.value, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .monospacedDigit()
                }
                field("Step") {
                    Stepper(value: $draft.step, in: 1...10_000) {
                        Text(draft.step.formatted())
                            .monospacedDigit()
                            .frame(minWidth: 28, alignment: .leading)
                    }
                }
            }

            field("Goal (optional)") {
                TextField("None", text: $goalText)
                    .textFieldStyle(.roundedBorder)
                    .monospacedDigit()
            }

            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Save") { save() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .tint(draft.color.color)
            }
        }
        .padding(20)
        .frame(width: 290)
        .onAppear { nameFocused = true }
    }

    private func field<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .textCase(.uppercase)
                .tracking(0.8)
                .foregroundStyle(.secondary)
            content()
        }
    }

    private func save() {
        var counter = draft
        let trimmed = counter.name.trimmingCharacters(in: .whitespacesAndNewlines)
        counter.name = trimmed.isEmpty ? "Counter" : trimmed
        let digits = goalText.filter(\.isNumber)
        if let goal = Int(digits), goal > 0 {
            counter.goal = goal
        } else {
            counter.goal = nil
        }
        onSave(counter)
        dismiss()
    }
}
