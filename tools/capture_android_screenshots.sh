#!/usr/bin/env bash
# Runs inside the emulator job. First run is fully OFFLINE (Wi-Fi and mobile
# data off before the app ever starts) to prove the game needs no internet.
set -x
OUT=screenshots; mkdir -p "$OUT"
PKG=com.quantum_billing.balloonpop
APK=$(find out -name '*play*.apk' | head -1)
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell svc wifi disable
adb shell svc data disable
sleep 3
adb shell ping -c 1 -W 2 8.8.8.8 && echo "NETWORK STILL UP" || echo "network is off"
adb install -r "$APK"
shot() { sleep "${2:-6}"; adb exec-out screencap -p > "$OUT/$1.png"; }
read -r W H < <(adb shell wm size | sed -E 's/.* ([0-9]+)x([0-9]+).*/\1 \2/')
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1
shot offline_01_home 20
adb shell input tap $((W/2)) $((H*36/100))        # Free Play card
shot offline_02_freeplay 8
adb shell input tap $((W/2)) $((H/2))              # pop something
shot offline_03_playing 3
adb shell am force-stop "$PKG"
adb shell svc wifi enable
adb shell svc data enable
sleep 5
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1
shot online_01_home 20
ls -la "$OUT"
