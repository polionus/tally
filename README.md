<p align="center">
  <img src="docs/icon.png" width="128" alt="Tally icon">
</p>

<h1 align="center">Tally</h1>

<p align="center">
  A small, pretty counter for your Mac.<br>
  Pop it up while you work, click to count, and get back to what you were doing.
</p>

<p align="center">
  <a href="https://github.com/thearminashrafi/tally/releases/latest"><b>Download</b></a> ·
  <a href="#keyboard-shortcuts">Shortcuts</a> ·
  <a href="#build-from-source">Build from source</a>
</p>

<p align="center">
  <img src="docs/screenshot.png" alt="Three Tally windows: Coffees, Push-ups with a goal, Pages read" width="860">
</p>

## Features

- **Floating glass window** that stays above your other apps (pin it or unpin it) and follows you across Spaces and full-screen apps.
- **Click anywhere on the number** to count. There are also big + and − buttons.
- **Several counters**, each with its own name, color, step size and optional **goal** with a progress bar.
- **Global shortcuts** let you count from any app without switching windows.
- **Live count in the menu bar**, plus a menu for counting and switching counters.
- Small details: animated digits, a glow on every count, trackpad haptics, optional click sounds, a shake when you hit zero, and a celebration when you reach a goal.
- Adjustable window opacity, an option to hide the Dock icon, and an option to open at login.
- Your counts are saved automatically. Tally needs no account or network, and it collects no tracking data.

## Install

1. Download **Tally.zip** from the [latest release](https://github.com/thearminashrafi/tally/releases/latest) and unzip it.
2. Drag **Tally.app** into your **Applications** folder.
3. The first time, **right-click Tally → Open → Open**. Tally is open source and not notarized by Apple, so macOS asks once.
   If macOS still blocks it, run:
   ```sh
   xattr -dr com.apple.quarantine /Applications/Tally.app
   ```

Requires macOS 14 Sonoma or later. Runs natively on Apple silicon and Intel.

## Keyboard shortcuts

**Anywhere** (you can turn these off in Settings):

| Shortcut | Action |
| --- | --- |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>=</kbd> | Count up |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>−</kbd> | Count down |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>]</kbd> / <kbd>[</kbd> | Next / previous counter |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>T</kbd> | Show / hide the Tally window |

**When the Tally window is focused:**

| Key | Action |
| --- | --- |
| <kbd>Space</kbd> <kbd>↑</kbd> <kbd>+</kbd> <kbd>Return</kbd> | Count up |
| <kbd>↓</kbd> <kbd>−</kbd> <kbd>Delete</kbd> | Count down |
| <kbd>←</kbd> <kbd>→</kbd> | Switch counter |
| <kbd>Esc</kbd> or <kbd>⌘</kbd><kbd>W</kbd> | Hide the window |
| <kbd>⌘</kbd><kbd>N</kbd> | New counter |
| <kbd>⌘</kbd><kbd>E</kbd> | Edit counter (name, color, step, goal) |
| <kbd>⌘</kbd><kbd>R</kbd> | Reset counter |
| <kbd>⌘</kbd><kbd>,</kbd> | Settings |

## Build from source

You need the Xcode command line tools (`xcode-select --install`) or Xcode 15+.

```sh
git clone https://github.com/thearminashrafi/tally.git
cd tally
make install      # builds Tally.app and copies it to /Applications
```

Other targets:

```sh
make app          # build/Tally.app and build/Tally.zip
make run          # build and open
make dev          # swift run, for quick iteration
make snapshot     # re-render docs/screenshot.png from the real UI
make icon         # redraw the icon (needs: pip install pillow)
```

You can also open `Package.swift` in Xcode.

## Project layout

```
Sources/Tally/
  App/        App entry point, menu commands, app delegate
  Model/      Counter, CounterStore (state + persistence), Prefs
  Views/      Main window, counter switcher, editor, settings, menu bar
  Support/    Floating panel, global hotkeys, haptics/sounds, glass background
App/          Info.plist and AppIcon.icns used to assemble the .app
scripts/      build-app.sh (bundling + ad-hoc signing), make_icon.py
```

It is a plain Swift package. SwiftUI handles the UI, and a small `NSPanel` provides the floating window. The project has no third-party dependencies.

## Releasing

Push a tag like `v1.1.0`. GitHub Actions then builds a universal `Tally.zip` and attaches it to a new release.

## Contributing

Issues and pull requests are welcome. Ideas: per-counter history, CSV export, widgets, custom global shortcuts.

## License

[MIT](LICENSE)
