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

ARCH_FLAGS=(--arch arm64 --arch x86_64)
if [[ "${UNIVERSAL:-1}" == "0" ]]; then
  ARCH_FLAGS=()
fi

echo "→ Building $APP_NAME $VERSION"
swift build -c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"}
BIN_DIR="$(swift build -c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"} --show-bin-path)"

echo "→ Assembling $APP"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/$APP_NAME" "$APP/Contents/MacOS/$APP_NAME"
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
