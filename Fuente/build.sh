#!/bin/bash
set -e
cd "$(dirname "$0")"
d="../DSDT-Teacher.app/Contents"
mkdir -p "$d/MacOS" "$d/Resources"
cp Cueva.html App.icns Pulpo-blanco.svg "$d/Resources/"
cat > "$d/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>DSDT-Teacher</string>
<key>CFBundleIdentifier</key><string>com.kaoskinkae.DSDT-Teacher</string>
<key>CFBundleName</key><string>DSDT-Teacher</string>
<key>CFBundleIconFile</key><string>App</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.2</string><key>SUFeedURL</key><string>https://raw.githubusercontent.com/kaoskinkae/DSDT-Teacher/main/appcast.xml</string>
<key>SUPublicEDKey</key><string>/HYVzumCQP0ptbmZ9NmIg6mOuZwaPr3I9qIzdbm9E5s=</string>
<key>SUScheduledCheckInterval</key><integer>86400</integer>
<key>SUEnableAutomaticChecks</key><true/>
<key>CFBundleVersion</key><string>3</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
vendor="${SPARKLE_DIR:-../DSDT-Teacher.app/Contents/Frameworks}"
mkdir -p "$d/Frameworks"
if [[ -n "$SPARKLE_DIR" ]]; then ditto "$vendor/Sparkle.framework" "$d/Frameworks/Sparkle.framework"; fi
cp ../Sparkle-LICENSE.txt "$d/Resources/"
swiftc -F "$vendor" -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks main.swift -o "$d/MacOS/DSDT-Teacher"
codesign --force --sign - "$d/.."
