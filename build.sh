#!/bin/sh
set -e
cd "$(dirname "$0")"
APP=Kubenub.app/Contents
mkdir -p "$APP/MacOS"
swiftc -O -swift-version 5 main.swift -o "$APP/MacOS/Kubenub"
cat > "$APP/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleName</key><string>Kubenub</string>
	<key>CFBundleIdentifier</key><string>local.kubenub</string>
	<key>CFBundleExecutable</key><string>Kubenub</string>
	<key>CFBundlePackageType</key><string>APPL</string>
	<key>CFBundleVersion</key><string>1</string>
	<key>LSUIElement</key><true/>
</dict>
</plist>
EOF
echo "Built Kubenub.app"
