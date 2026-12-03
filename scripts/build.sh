#!/bin/sh
# Usage: scripts/build.sh [output-directory]   (default: ./build)
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/build}"
APP="$OUT/QuickOCR.app"
A="$APP/Contents"
rm -rf "$APP"
mkdir -p "$A/MacOS" "$A/Resources"
swiftc -O "$ROOT/src/main.swift" -o "$A/MacOS/QuickOCR"
ICON=""
if [ -f "$ROOT/QuickOCR.icns" ]; then
  cp "$ROOT/QuickOCR.icns" "$A/Resources/"
  ICON="<key>CFBundleIconFile</key><string>QuickOCR</string>"
fi
cat > "$A/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.quickocr</string>
<key>CFBundleName</key><string>QuickOCR</string>
<key>CFBundleExecutable</key><string>QuickOCR</string>
<key>CFBundlePackageType</key><string>APPL</string>
$ICON
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force -o runtime -s - "$APP"
echo "Built $APP"
