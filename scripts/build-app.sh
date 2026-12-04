#!/usr/bin/env bash
# Builds Tally.app (universal: Apple silicon + Intel) into ./build
#
#   ./scripts/build-app.sh            build/Tally.app + build/Tally.zip
#   ./scripts/build-app.sh --install  ...and copy it to /Applications
#
# Needs the Xcode command line tools (xcode-select --install) or Xcode.
set -euo pipefail

cd "$(dirname "$0")/.."

APP_NAME="Tally"
BUILD_DIR="build"
APP="$BUILD_DIR/$APP_NAME.app"
VERSION="${VERSION:-$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' App/Info.plist)}"
VERSION="${VERSION#v}"

# One build per architecture, merged with lipo. (`swift build --arch a --arch b`
# needs full Xcode; this also works with just the command line tools.)
ARCHS=(arm64 x86_64)
if [[ "${UNIVERSAL:-1}" == "0" ]]; then
  ARCHS=("$(uname -m)")
fi

echo "→ Building $APP_NAME $VERSION (${ARCHS[*]})"
BINARIES=()
for arch in "${ARCHS[@]}"; do
  swift build -c release --triple "$arch-apple-macosx14.0"
  BINARIES+=("$(swift build -c release --triple "$arch-apple-macosx14.0" --show-bin-path)/$APP_NAME")
done

echo "→ Assembling $APP"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
lipo -create "${BINARIES[@]}" -output "$APP/Contents/MacOS/$APP_NAME"
cp App/Info.plist "$APP/Contents/Info.plist"
cp App/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

echo "→ Signing (ad-hoc)"
codesign --force --deep --sign - "$APP"

echo "→ Zipping"
rm -f "$BUILD_DIR/$APP_NAME.zip"
ditto -c -k --keepParent "$APP" "$BUILD_DIR/$APP_NAME.zip"

if [[ "${1:-}" == "--install" ]]; then
  echo "→ Installing to /Applications"
  rm -rf "/Applications/$APP_NAME.app"
  cp -R "$APP" /Applications/
  echo "Done. Open it from /Applications or Spotlight."
else
  echo "Done: $APP"
fi
