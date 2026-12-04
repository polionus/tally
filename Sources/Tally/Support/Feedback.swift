import AppKit

/// Haptics on the trackpad and optional soft click sounds.
@MainActor
enum Feedback {
    static func tick(up: Bool) {
        haptic(.generic)
        sound(up ? "Tink" : "Pop")
    }

    static func blocked() {
        haptic(.generic)
    }

    static func goal() {
        haptic(.levelChange)
        sound("Glass", volume: 0.5)
    }

    private static func haptic(_ pattern: NSHapticFeedbackManager.FeedbackPattern) {
        guard Prefs.haptics else { return }
        NSHapticFeedbackManager.defaultPerformer.perform(pattern, performanceTime: .now)
    }

    private static var sounds: [String: NSSound] = [:]

    private static func sound(_ name: String, volume: Float = 0.3) {
        guard Prefs.sounds else { return }
        let sound: NSSound
        if let cached = sounds[name] {
            sound = cached
        } else if let loaded = NSSound(named: NSSound.Name(name)) {
            sounds[name] = loaded
            sound = loaded
        } else {
            return
        }
        sound.stop()
        sound.volume = volume
        sound.play()
    }
}
