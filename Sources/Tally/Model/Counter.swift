import SwiftUI

/// A single thing being counted.
struct Counter: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var value: Int
    var step: Int
    var goal: Int?
    var color: CounterColor
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        value: Int = 0,
        step: Int = 1,
        goal: Int? = nil,
        color: CounterColor = .iris,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.value = value
        self.step = step
        self.goal = goal
        self.color = color
        self.updatedAt = updatedAt
    }

    // Tolerant decoding so that adding fields later never wipes anyone's counts.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Counter"
        value = try c.decodeIfPresent(Int.self, forKey: .value) ?? 0
        step = max(1, try c.decodeIfPresent(Int.self, forKey: .step) ?? 1)
        goal = try c.decodeIfPresent(Int.self, forKey: .goal)
        color = (try? c.decodeIfPresent(CounterColor.self, forKey: .color)) ?? .iris
        updatedAt = try c.decodeIfPresent(Date.self, forKey: .updatedAt) ?? .now
    }
}

/// The palette each counter can wear.
enum CounterColor: String, Codable, CaseIterable, Identifiable {
    case coral, tangerine, sunflower, mint, lagoon, sky, iris, orchid, rose, graphite

    var id: String { rawValue }
    var name: String { rawValue.capitalized }

    var color: Color {
        switch self {
        case .coral: Color(hex: 0xFF6B5E)
        case .tangerine: Color(hex: 0xFF9F43)
        case .sunflower: Color(hex: 0xF7C948)
        case .mint: Color(hex: 0x2ED3A0)
        case .lagoon: Color(hex: 0x1FB6C9)
        case .sky: Color(hex: 0x4C8DFF)
        case .iris: Color(hex: 0x7B61FF)
        case .orchid: Color(hex: 0xC86BFA)
        case .rose: Color(hex: 0xFF5C93)
        case .graphite: Color(hex: 0x8A94A6)
        }
    }

    /// Foreground to use on top of a solid fill of this color.
    var onColor: Color {
        switch self {
        case .sunflower, .mint: Color.black.opacity(0.78)
        default: .white
        }
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
