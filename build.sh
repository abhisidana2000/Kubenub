#!/bin/sh
set -e
cd "$(dirname "$0")"
APP=Kubebar.app/Contents
mkdir -p "$APP/MacOS"
swiftc -O -swift-version 5 main.swift -o "$APP/MacOS/Kubebar"
cat > "$APP/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleName</key><string>Kubebar</string>
	<key>CFBundleIdentifier</key><string>local.kubebar</string>
	<key>CFBundleExecutable</key><string>Kubebar</string>
	<key>CFBundlePackageType</key><string>APPL</string>
	<key>CFBundleVersion</key><string>1</string>
	<key>LSUIElement</key><true/>
</dict>
</plist>
EOF
echo "Built Kubebar.app"
