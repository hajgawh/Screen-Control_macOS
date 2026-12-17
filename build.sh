#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
version=$(cat VERSION)
app=build/ScreenControl.app
icons=build/AppIcon.iconset
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$icons"
for n in 16 32 128 256 512; do
    sips -z "$n" "$n" Support/AppIcon.png --out "$icons/icon_${n}x${n}.png" >/dev/null
    sips -z "$((2*n))" "$((2*n))" Support/AppIcon.png --out "$icons/icon_${n}x${n}@2x.png" >/dev/null
done
iconutil -c icns "$icons" -o "$app/Contents/Resources/AppIcon.icns"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.hajgawh.ScreenControl</string>
<key>CFBundleName</key><string>ScreenControl</string>
<key>CFBundleExecutable</key><string>screen</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>3</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>CFBundleLocalizations</key><array><string>en</string><string>zh-Hans</string></array>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
swiftc -O -swift-version 5 -target arm64-apple-macosx13.0 Sources/*.swift -o build/screen-new
mv build/screen-new "$app/Contents/MacOS/screen"
cp LICENSE NOTICE.md PRIVACY.md SECURITY.md "$app/Contents/Resources/"
codesign --force --sign - "$app"
ln -sf ScreenControl.app/Contents/MacOS/screen build/screen
