#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_DIR="$DIST_DIR/DDalGGak.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
EXECUTABLE="$MACOS_DIR/DDalGGak"
CHECKSUM_PATH="$DIST_DIR/SHA256SUMS"
DDALGGAK_VERSION="${DDALGGAK_VERSION:-0.1.0}"
DDALGGAK_BUILD_NUMBER="${DDALGGAK_BUILD_NUMBER:-1}"
BUNDLE_IDENTIFIER="${BUNDLE_IDENTIFIER:-dev.local.ddalggak}"
ZIP_NAME="DDalGGak-${DDALGGAK_VERSION}-macos-arm64.zip"
ZIP_PATH="$DIST_DIR/$ZIP_NAME"

validate_release_metadata() {
  [[ "$DDALGGAK_VERSION" =~ ^[0-9]+(\.[0-9]+){2}([-+][A-Za-z0-9.-]+)?$ ]] || {
    printf 'package_app: invalid DDALGGAK_VERSION: %s\n' "$DDALGGAK_VERSION" >&2
    exit 1
  }
  [[ "$DDALGGAK_BUILD_NUMBER" =~ ^[0-9]+$ ]] || {
    printf 'package_app: invalid DDALGGAK_BUILD_NUMBER: %s\n' "$DDALGGAK_BUILD_NUMBER" >&2
    exit 1
  }
  [[ "$BUNDLE_IDENTIFIER" =~ ^[A-Za-z0-9][A-Za-z0-9.-]*[A-Za-z0-9]$ ]] || {
    printf 'package_app: invalid BUNDLE_IDENTIFIER: %s\n' "$BUNDLE_IDENTIFIER" >&2
    exit 1
  }
}

cd "$ROOT_DIR"
validate_release_metadata
rm -rf "$APP_DIR" "$DIST_DIR"/DDalGGak-*-macos-arm64.zip "$CHECKSUM_PATH"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

swift build -c release --product DDalGGak
cp ".build/release/DDalGGak" "$EXECUTABLE"

cp "$ROOT_DIR/Assets/DDalGGakIcon.icns" "$RESOURCES_DIR/DDalGGakIcon.icns"
# Single source of truth for the switch recordings (also the SwiftPM resource used by `swift run`).
cp -R "$ROOT_DIR/Sources/DDalGGakMac/Resources/Sounds" "$RESOURCES_DIR/Sounds"

cat > "$CONTENTS_DIR/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>DDalGGak</string>
  <key>CFBundleIdentifier</key>
  <string>__BUNDLE_IDENTIFIER__</string>
  <key>CFBundleName</key>
  <string>DDalGGak</string>
  <key>CFBundleDisplayName</key>
  <string>DDalGGak</string>
  <key>CFBundleIconFile</key>
  <string>DDalGGakIcon</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>__DDALGGAK_VERSION__</string>
  <key>CFBundleVersion</key>
  <string>__DDALGGAK_BUILD_NUMBER__</string>
  <key>LSMinimumSystemVersion</key>
  <string>14.0</string>
  <key>LSUIElement</key>
  <true/>
  <key>LSApplicationCategoryType</key>
  <string>public.app-category.utilities</string>
  <key>NSInputMonitoringUsageDescription</key>
  <string>DDalGGak listens for key-down events only to play local keyboard sounds and does not store typed characters.</string>
  <key>NSHumanReadableCopyright</key>
  <string>© 2026 DDalGGak. All rights reserved.</string>
</dict>
</plist>
PLIST

/usr/bin/sed -i '' \
  -e "s/__BUNDLE_IDENTIFIER__/$BUNDLE_IDENTIFIER/g" \
  -e "s/__DDALGGAK_VERSION__/$DDALGGAK_VERSION/g" \
  -e "s/__DDALGGAK_BUILD_NUMBER__/$DDALGGAK_BUILD_NUMBER/g" \
  "$CONTENTS_DIR/Info.plist"

codesign --force --deep --sign - "$APP_DIR" >/dev/null
ditto -c -k --keepParent "$APP_DIR" "$ZIP_PATH"
(cd "$DIST_DIR" && shasum -a 256 "$ZIP_NAME" > SHA256SUMS)

echo "app=$APP_DIR"
echo "zip=$ZIP_PATH"
echo "checksum=$CHECKSUM_PATH"
