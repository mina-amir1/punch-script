#!/usr/bin/env bash
# Boots the AVD in the background and waits until Android has finished booting.
set -euo pipefail
AVD_NAME="${AVD_NAME:-punch}"
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
ADB="$SDK/platform-tools/adb"
HEADLESS_FLAG=""
[[ "${HEADLESS:-0}" == "1" ]] && HEADLESS_FLAG="-no-window"

if "$ADB" devices | grep -q '^emulator-'; then
  echo "An emulator is already running:"; "$ADB" devices; exit 0
fi

echo "==> Starting emulator '$AVD_NAME' (log: /tmp/emulator-$AVD_NAME.log)"
nohup "$SDK/emulator/emulator" -avd "$AVD_NAME" -no-snapshot-save -no-boot-anim $HEADLESS_FLAG \
  > "/tmp/emulator-$AVD_NAME.log" 2>&1 &

"$ADB" wait-for-device
echo -n "==> Waiting for boot"
for _ in $(seq 1 180); do
  [[ "$("$ADB" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == "1" ]] && { echo " ready."; "$ADB" devices; exit 0; }
  echo -n "."; sleep 2
done
echo " timed out; see /tmp/emulator-$AVD_NAME.log" >&2; exit 1
