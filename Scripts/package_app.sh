#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_DIR="$DIST_DIR/KeyCap.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
EXECUTABLE="$MACOS_DIR/KeyCap"
ZIP_PATH="$DIST_DIR/KeyCap.zip"
CHECKSUM_PATH="$DIST_DIR/SHA256SUMS"
KEYCAP_VERSION="${KEYCAP_VERSION:-0.1.0}"
KEYCAP_BUILD_NUMBER="${KEYCAP_BUILD_NUMBER:-1}"
BUNDLE_IDENTIFIER="${BUNDLE_IDENTIFIER:-dev.local.keycap}"

validate_release_metadata() {
  [[ "$KEYCAP_VERSION" =~ ^[0-9]+(\.[0-9]+){2}([-+][A-Za-z0-9.-]+)?$ ]] || {
    printf 'package_app: invalid KEYCAP_VERSION: %s\n' "$KEYCAP_VERSION" >&2
    exit 1
  }
  [[ "$KEYCAP_BUILD_NUMBER" =~ ^[0-9]+$ ]] || {
    printf 'package_app: invalid KEYCAP_BUILD_NUMBER: %s\n' "$KEYCAP_BUILD_NUMBER" >&2
    exit 1
  }
  [[ "$BUNDLE_IDENTIFIER" =~ ^[A-Za-z0-9][A-Za-z0-9.-]*[A-Za-z0-9]$ ]] || {
    printf 'package_app: invalid BUNDLE_IDENTIFIER: %s\n' "$BUNDLE_IDENTIFIER" >&2
    exit 1
  }
}

cd "$ROOT_DIR"
validate_release_metadata
rm -rf "$APP_DIR" "$ZIP_PATH" "$CHECKSUM_PATH"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

swift build -c release --product KeyCap
cp ".build/release/KeyCap" "$EXECUTABLE"

cat > "$CONTENTS_DIR/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>KeyCap</string>
  <key>CFBundleIdentifier</key>
  <string>__BUNDLE_IDENTIFIER__</string>
  <key>CFBundleName</key>
  <string>KeyCap</string>
  <key>CFBundleDisplayName</key>
  <string>KeyCap</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>__KEYCAP_VERSION__</string>
  <key>CFBundleVersion</key>
  <string>__KEYCAP_BUILD_NUMBER__</string>
  <key>LSMinimumSystemVersion</key>
  <string>14.0</string>
  <key>LSUIElement</key>
  <true/>
  <key>NSInputMonitoringUsageDescription</key>
  <string>KeyCap listens for key-down events only to play local keyboard sounds and does not store typed characters.</string>
  <key>NSHumanReadableCopyright</key>
  <string>Local testing build.</string>
</dict>
</plist>
PLIST

/usr/bin/sed -i '' \
  -e "s/__BUNDLE_IDENTIFIER__/$BUNDLE_IDENTIFIER/g" \
  -e "s/__KEYCAP_VERSION__/$KEYCAP_VERSION/g" \
  -e "s/__KEYCAP_BUILD_NUMBER__/$KEYCAP_BUILD_NUMBER/g" \
  "$CONTENTS_DIR/Info.plist"

codesign --force --deep --sign - "$APP_DIR" >/dev/null
ditto -c -k --keepParent "$APP_DIR" "$ZIP_PATH"
(cd "$DIST_DIR" && shasum -a 256 KeyCap.zip > SHA256SUMS)

echo "app=$APP_DIR"
echo "zip=$ZIP_PATH"
echo "checksum=$CHECKSUM_PATH"
