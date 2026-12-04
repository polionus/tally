import SwiftUI
import Observation

/// Holds every counter, which one is selected, and the little UI signals
/// (bump, shake, goal) that drive animations.
@MainActor
@Observable
final class CounterStore {
    static let shared = CounterStore()

    /// Something that needs a confirmation before it happens.
    enum PendingAction: Identifiable, Hashable {
        case reset(UUID)
        case delete(UUID)
        var id: Self { self }
    }

    private(set) var counters: [Counter] {
        didSet { persist() }
    }

    var selectedID: UUID {
        didSet {
            if persists { UserDefaults.standard.set(selectedID.uuidString, forKey: Keys.selected) }
        }
    }

    // UI signals
    var pendingAction: PendingAction?
    var editing: Counter?
    private(set) var bumpTrigger = 0
    private(set) var shakeTrigger = 0
    private(set) var goalTrigger = 0

    private let persists: Bool

    private enum Keys {
        static let counters = "tally.counters.v1"
        static let selected = "tally.selectedID"
    }

    init() {
        persists = true
        let defaults = UserDefaults.standard
        var loaded: [Counter] = []
        if let data = defaults.data(forKey: Keys.counters),
           let decoded = try? JSONDecoder().decode([Counter].self, from: data) {
            loaded = decoded
        }
        if loaded.isEmpty { loaded = [Counter(name: "Counter", color: .iris)] }
        counters = loaded
        if let raw = defaults.string(forKey: Keys.selected),
           let id = UUID(uuidString: raw),
           loaded.contains(where: { $0.id == id }) {
            selectedID = id
        } else {
            selectedID = loaded[0].id
        }
    }

    /// An in-memory store (used for snapshots and previews).
    init(sample: [Counter], selected: Int = 0) {
        persists = false
        counters = sample
        selectedID = sample[selected].id
    }

    // MARK: Reading

    var selectedIndex: Int {
        counters.firstIndex { $0.id == selectedID } ?? 0
    }

    var current: Counter { counters[selectedIndex] }

    // MARK: Counting

    func increment() { apply(delta: current.step) }
    func decrement() { apply(delta: -current.step) }

    private func apply(delta: Int) {
        let i = selectedIndex
        var c = counters[i]
        let (sum, overflow) = c.value.addingReportingOverflow(delta)
        guard !overflow else { shakeTrigger += 1; return }
        var newValue = sum

        if !Prefs.allowNegative && newValue < 0 {
            if c.value == 0 {
                shakeTrigger += 1
                Feedback.blocked()
                return
            }
            newValue = 0
        }

        let reachedGoal = c.goal.map { c.value < $0 && newValue >= $0 } ?? false
        c.value = newValue
        c.updatedAt = .now
        counters[i] = c
        bumpTrigger += 1

        if reachedGoal {
            goalTrigger += 1
            Feedback.goal()
        } else {
            Feedback.tick(up: delta >= 0)
        }
    }

    func reset(_ id: UUID) {
        update(id) { $0.value = 0 }
        bumpTrigger += 1
    }

    // MARK: Managing counters

    func update(_ id: UUID, _ change: (inout Counter) -> Void) {
        guard let i = counters.firstIndex(where: { $0.id == id }) else { return }
        var c = counters[i]
        change(&c)
        c.step = max(1, c.step)
        c.updatedAt = .now
        counters[i] = c
    }

    func save(_ counter: Counter) {
        update(counter.id) { $0 = counter }
    }

    @discardableResult
    func addCounter() -> Counter {
        let used = Set(counters.map(\.color))
        let color = CounterColor.allCases.first { !used.contains($0) }
            ?? CounterColor.allCases.randomElement() ?? .iris
        let counter = Counter(name: "Counter \(counters.count + 1)", color: color)
        counters.append(counter)
        selectedID = counter.id
        return counter
    }

    func delete(_ id: UUID) {
        guard let i = counters.firstIndex(where: { $0.id == id }) else { return }
        var list = counters
        list.remove(at: i)
        if list.isEmpty { list = [Counter(name: "Counter", color: .iris)] }
        counters = list
        if !counters.contains(where: { $0.id == selectedID }) {
            selectedID = counters[min(i, counters.count - 1)].id
        }
    }

    func move(from source: IndexSet, to destination: Int) {
        counters.move(fromOffsets: source, toOffset: destination)
    }

    func select(_ id: UUID) { selectedID = id }

    func selectNext() { step(by: 1) }
    func selectPrevious() { step(by: -1) }

    private func step(by offset: Int) {
        guard counters.count > 1 else { return }
        let n = counters.count
        selectedID = counters[(selectedIndex + offset + n) % n].id
    }

    // MARK: Persistence

    private func persist() {
        guard persists, let data = try? JSONEncoder().encode(counters) else { return }
        UserDefaults.standard.set(data, forKey: Keys.counters)
    }
}
