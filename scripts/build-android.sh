#!/usr/bin/env bash
set -euo pipefail

tools="${ANDROID_HOME:?Set ANDROID_HOME to your Android SDK}/build-tools/35.0.0"
sdk="$ANDROID_HOME/platforms/android-35/android.jar"
mkdir -p build
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

javac --release 8 -classpath "$sdk" -d "$work" android/MainActivity.java
"$tools/d8" --min-api 26 --lib "$sdk" --output "$work" "$work/dev/example/smoke/MainActivity.class"
"$tools/aapt2" link -I "$sdk" --manifest android/AndroidManifest.xml -o "$work/base.apk"
(cd "$work" && zip -q base.apk classes.dex)
"$tools/zipalign" 4 "$work/base.apk" "$work/aligned.apk"

# Generate a throwaway signing identity for this build only.
keytool -genkeypair -keystore "$work/debug.jks" -alias smoke -storepass android \
  -keypass android -keyalg RSA -validity 30 -dname CN=Smoke
"$tools/apksigner" sign --ks "$work/debug.jks" --ks-pass pass:android \
  --out build/Smoke.apk "$work/aligned.apk"
"$tools/apksigner" verify build/Smoke.apk
