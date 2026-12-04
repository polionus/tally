import SwiftUI

/// Popover listing every counter.
struct CounterSwitcher: View {
    @Bindable var store: CounterStore
    var dismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Counters")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .textCase(.uppercase)
                .tracking(1)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)
                .padding(.top, 6)
                .padding(.bottom, 4)

            ScrollView {
                VStack(spacing: 2) {
                    ForEach(store.counters) { counter in
                        row(counter)
                    }
                }
            }
            .frame(maxHeight: 280)
            .fixedSize(horizontal: false, vertical: true)

            Divider().padding(.vertical, 4)

            Button {
                let new = store.addCounter()
                dismiss()
                openEditor(new)
            } label: {
                Label("New Counter", systemImage: "plus")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
            }
            .buttonStyle(RowButtonStyle())
        }
        .padding(6)
        .frame(width: 250)
    }

    private func row(_ counter: Counter) -> some View {
        let selected = counter.id == store.selectedID
        return Button {
            store.select(counter.id)
            dismiss()
        } label: {
            HStack(spacing: 10) {
                Circle()
                    .fill(counter.color.color)
                    .frame(width: 10, height: 10)
                Text(counter.name)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Text(counter.value.formatted())
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .opacity(selected ? 1 : 0)
            }
            .font(.system(size: 13, weight: selected ? .semibold : .regular, design: .rounded))
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
        }
        .buttonStyle(RowButtonStyle(highlighted: selected))
        .contextMenu {
            Button("Edit…") {
                dismiss()
                openEditor(counter)
            }
            Button("Reset…") {
                dismiss()
                store.select(counter.id)
                store.pendingAction = .reset(counter.id)
            }
            Divider()
            Button("Delete…") {
                dismiss()
                store.pendingAction = .delete(counter.id)
            }
        }
    }

    private func openEditor(_ counter: Counter) {
        // Let the popover finish closing before the sheet appears.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            store.editing = counter
        }
    }
}

struct RowButtonStyle: ButtonStyle {
    var highlighted = false

    func makeBody(configuration: Configuration) -> some View {
        RowBody(configuration: configuration, highlighted: highlighted)
    }

    private struct RowBody: View {
        let configuration: Configuration
        let highlighted: Bool
        @State private var hovering = false

        var body: some View {
            configuration.label
                .contentShape(Rectangle())
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(Color.primary.opacity(configuration.isPressed ? 0.16 : (hovering ? 0.09 : (highlighted ? 0.06 : 0))))
                )
                .onHover { hovering = $0 }
        }
    }
}
