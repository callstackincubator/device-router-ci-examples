#!/usr/bin/env bash
set -euo pipefail

app=build/Smoke.app
rm -rf "$app" build/Smoke.app.zip
mkdir -p "$app"
cp ios/Info.plist "$app/"
plutil -lint "$app/Info.plist"
xcrun --sdk iphonesimulator swiftc -parse-as-library -target arm64-apple-ios16.0-simulator \
  -sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" ios/Smoke.swift -o "$app/Smoke"
codesign --force --sign - "$app"
codesign --verify "$app"
(cd build && zip -qr Smoke.app.zip Smoke.app)
