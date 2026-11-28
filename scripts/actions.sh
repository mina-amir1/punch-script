#!/usr/bin/env bash
set -euo pipefail
sleep 30
adb shell am force-stop ess.android
adb shell am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p ess.android
for sample in 1 2 3; do
  sleep 15
  adb exec-out screencap -p > "artifacts/jisr-probe-$sample.png"
  adb shell uiautomator dump /sdcard/jisr-probe.xml
  adb pull /sdcard/jisr-probe.xml "artifacts/jisr-probe-$sample.xml"
done
adb shell dumpsys activity activities | rg 'mResumedActivity|topResumedActivity' > artifacts/jisr-activity.txt || true
