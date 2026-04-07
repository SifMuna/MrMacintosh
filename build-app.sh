#!/usr/bin/env bash
set -euo pipefail

APP_NAME="MrMacintosh"
BUNDLE_ID="com.local.mrmacintosh"
VERSION="1.0"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$SCRIPT_DIR/$APP_NAME.app/Contents"

echo "Building release binary..."
swift build -c release --package-path "$SCRIPT_DIR"

echo "Assembling app bundle..."
rm -rf "$SCRIPT_DIR/$APP_NAME.app"
mkdir -p "$APP_DIR/MacOS" "$APP_DIR/Resources"

cp "$SCRIPT_DIR/.build/release/$APP_NAME" "$APP_DIR/MacOS/$APP_NAME"

cat > "$APP_DIR/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleVersion</key>
    <string>$VERSION</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo "Code signing..."
codesign --sign - --force --deep "$SCRIPT_DIR/$APP_NAME.app"

echo "Done: $SCRIPT_DIR/$APP_NAME.app"
echo ""
echo "To install: cp -r $APP_NAME.app /Applications/"
echo "To add to Login Items: System Settings → General → Login Items"
