#!/usr/bin/env bash
# Runs inside the emulator job: installs the APK and captures a few screens.
set -x
OUT=screenshots; mkdir -p "$OUT"
PKG=com.quantum_billing.balloonpop
APK=$(find out -name '*.apk' | head -1)
adb install -r "$APK"
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1
shot() { sleep "${2:-6}"; adb exec-out screencap -p > "$OUT/$1.png"; }
read -r W H < <(adb shell wm size | sed -E 's/.* ([0-9]+)x([0-9]+).*/\1 \2/')
shot 01_home 25
adb shell input swipe $((W/2)) $((H*7/10)) $((W/2)) $((H*3/10)) 300
shot 02_home_scrolled 4
# Landscape views (most children play on their side).
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1
shot 03_landscape 6
adb shell settings put system user_rotation 0
ls -la "$OUT"
