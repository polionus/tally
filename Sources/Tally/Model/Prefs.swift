import Foundation

/// User preferences, backed by `UserDefaults` (and `@AppStorage` in views).
enum Prefs {
    enum Key {
        static let alwaysOnTop = "alwaysOnTop"
        static let opacity = "windowOpacity"
        static let showMenuBar = "showMenuBarIcon"
        static let hideDockIcon = "hideDockIcon"
        static let allowNegative = "allowNegative"
        static let sounds = "soundsEnabled"
        static let haptics = "hapticsEnabled"
        static let globalHotkeys = "globalHotkeysEnabled"
    }

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [
            Key.alwaysOnTop: true,
            Key.opacity: 1.0,
            Key.showMenuBar: true,
            Key.hideDockIcon: false,
            Key.allowNegative: false,
            Key.sounds: false,
            Key.haptics: true,
            Key.globalHotkeys: true,
        ])
    }

    private static var d: UserDefaults { .standard }

    static var alwaysOnTop: Bool { d.bool(forKey: Key.alwaysOnTop) }
    static var opacity: Double { d.double(forKey: Key.opacity) }
    static var hideDockIcon: Bool { d.bool(forKey: Key.hideDockIcon) }
    static var allowNegative: Bool { d.bool(forKey: Key.allowNegative) }
    static var sounds: Bool { d.bool(forKey: Key.sounds) }
    static var haptics: Bool { d.bool(forKey: Key.haptics) }
    static var globalHotkeys: Bool { d.bool(forKey: Key.globalHotkeys) }
}
