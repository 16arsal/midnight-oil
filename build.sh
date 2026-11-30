#!/bin/bash
# Builds "Midnight Oil.app" next to this script. Needs Xcode command line tools.
set -euo pipefail
cd "$(dirname "$0")"
APP="Midnight Oil.app"
rm -rf "$APP" .build/AppIcon.iconset
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" .build
swiftc -O -o "$APP/Contents/MacOS/MidnightOil" main.swift
cp Info.plist "$APP/Contents/Info.plist"
cp fonts/Inter.ttf fonts/OFL.txt "$APP/Contents/Resources/"
# The app icon is drawn by the app itself (Render.iconset in main.swift), so there are no image files to keep.
"$APP/Contents/MacOS/MidnightOil" --iconset .build/AppIcon.iconset
iconutil -c icns .build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP" >/dev/null 2>&1
echo "Built $APP ($(du -sh "$APP" | cut -f1))"
