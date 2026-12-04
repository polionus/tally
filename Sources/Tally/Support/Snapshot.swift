import AppKit
import SwiftUI

/// Renders the real `TallyView` to a PNG with sample data:
/// `Tally.app/Contents/MacOS/Tally --snapshot out.png`
/// Used to generate the screenshot in the README.
@MainActor
enum Snapshot {
    static func render(to url: URL) {
        let view = HStack(spacing: 36) {
            panel(Counter(name: "Coffees", value: 3, color: .tangerine))
            panel(Counter(name: "Push-ups", value: 72, goal: 100, color: .iris))
            panel(Counter(name: "Pages read", value: 1_284, step: 10, color: .mint))
        }
        .padding(48)
        .environment(\.snapshotMode, true)

        let renderer = ImageRenderer(content: view)
        renderer.scale = 2

        guard let cgImage = renderer.cgImage else {
            FileHandle.standardError.write(Data("Snapshot failed: no image\n".utf8))
            return
        }
        let rep = NSBitmapImageRep(cgImage: cgImage)
        guard let png = rep.representation(using: .png, properties: [:]) else { return }
        do {
            try png.write(to: url)
            print("Wrote \(url.path)")
        } catch {
            FileHandle.standardError.write(Data("Snapshot failed: \(error)\n".utf8))
        }
    }

    private static func panel(_ counter: Counter) -> some View {
        TallyView(store: CounterStore(sample: [counter]))
            .frame(width: 270, height: 340)
            .shadow(color: .black.opacity(0.35), radius: 24, y: 14)
    }
}
