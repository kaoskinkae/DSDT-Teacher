#!/bin/bash
set -e
cd "$(dirname "$0")"
d="../DSDT-Teacher.app/Contents"
mkdir -p "$d/MacOS" "$d/Resources"
cp App.icns Pulpo-blanco.svg "$d/Resources/"
cat > "$d/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>DSDT-Teacher</string>
<key>CFBundleIdentifier</key><string>com.kaoskinkae.DSDT-Teacher</string>
<key>CFBundleName</key><string>DSDT-Teacher</string>
<key>CFBundleIconFile</key><string>App</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1</string><key>CFBundleVersion</key><string>1</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
swiftc main.swift -o "$d/MacOS/DSDT-Teacher"
codesign --force --sign - "$d/.."
