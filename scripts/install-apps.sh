#!/usr/bin/env bash
# Installs every APK in ./apks (or the paths given as arguments) onto the running emulator.
# Split APK bundles: put each app's .apk files in its own subfolder of ./apks.
set -euo pipefail
cd "$(dirname "$0")/.."
ADB="${ANDROID_HOME:-$HOME/Library/Android/sdk}/platform-tools/adb"

"$ADB" get-state >/dev/null 2>&1 || { echo "No device/emulator connected. Run ./scripts/start-emulator.sh" >&2; exit 1; }

shopt -s nullglob
targets=("$@"); [[ ${#targets[@]} -eq 0 ]] && targets=(apks/*)
[[ ${#targets[@]} -eq 0 ]] && { echo "Nothing to install: add APKs to ./apks"; exit 0; }

for t in "${targets[@]}"; do
  if [[ -d "$t" ]]; then
    parts=("$t"/*.apk); [[ ${#parts[@]} -eq 0 ]] && continue
    echo "==> install-multiple $t"; "$ADB" install-multiple -r "${parts[@]}"
  elif [[ "$t" == *.apk ]]; then
    echo "==> install $t"; "$ADB" install -r "$t"
  fi
done
echo "==> Installed third-party packages:"; "$ADB" shell pm list packages -3
