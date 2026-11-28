#!/usr/bin/env bash
set -euo pipefail
for sample in 1 2 3; do
  adb exec-out screencap -p > "artifacts/jisr-probe-$sample.png"
  adb shell uiautomator dump /sdcard/jisr-probe.xml
  adb pull /sdcard/jisr-probe.xml "artifacts/jisr-probe-$sample.xml"
  sleep 8
done
adb shell dumpsys activity activities | rg 'mResumedActivity|topResumedActivity' > artifacts/jisr-activity.txt || true
