#!/usr/bin/env bash
# Runs inside the GitHub Actions emulator job: installs apps, launches them,
# runs optional automation (scripts/actions.sh), and saves screenshots/recording to artifacts/.
set -uo pipefail
cd "$(dirname "$0")/.."
OUT=artifacts; mkdir -p "$OUT" apks/downloaded

echo "==> Device"; adb devices; adb shell getprop ro.build.version.release
# Fixed GPS position through the emulator's own GPS hardware (no mock-location app or developer option).
if [[ -n "${LATITUDE:-}" && -n "${LONGITUDE:-}" ]]; then
  echo "==> Location: $LATITUDE, $LONGITUDE"
  adb shell cmd location set-location-enabled true || true
  adb emu geo fix "$LONGITUDE" "$LATITUDE"          # note: longitude first
  ( while true; do adb emu geo fix "$LONGITUDE" "$LATITUDE" >/dev/null 2>&1; sleep 5; done ) & geo_pid=$!
  trap 'kill $geo_pid 2>/dev/null' EXIT
  sleep 3
  adb shell dumpsys location | grep -iE "last location|gps provider" -A1 | head -20 > "$OUT/location.txt" || true
  cat "$OUT/location.txt"
fi

before=$(adb shell pm list packages -3 | tr -d '\r' | sort)

# Download APKs passed as workflow input
i=0
for u in ${APK_URLS:-}; do
  i=$((i+1)); echo "==> Downloading $u"
  curl -fsSL "$u" -o "apks/downloaded/app$i.apk" || echo "!! download failed: $u"
done

# Install: single APKs in apks/ (and apks/downloaded/), split APKs as one folder per app
shopt -s nullglob
for f in apks/*.apk apks/downloaded/*.apk; do
  echo "==> install $f"; adb install -r -g "$f" || echo "!! install failed: $f"
done
for d in apks/*/; do
  [[ "$d" == "apks/downloaded/" ]] && continue
  parts=("$d"*.apk); [[ ${#parts[@]} -eq 0 ]] && continue
  echo "==> install-multiple $d"; adb install-multiple -r -g "${parts[@]}" || echo "!! install failed: $d"
done

after=$(adb shell pm list packages -3 | tr -d '\r' | sort)
new=$(comm -13 <(echo "$before") <(echo "$after") | sed 's/^package://')
echo "$after" > "$OUT/installed-packages.txt"

# Optional screen recording in the background
REC="${RECORD_SECONDS:-30}"; REC=$(( REC > 180 ? 180 : REC ))
if (( REC > 0 )); then adb shell screenrecord --time-limit "$REC" /sdcard/run.mp4 & rec_pid=$!; fi

# Launch each newly installed app and screenshot it
for p in $new; do
  echo "==> launch $p"
  adb shell monkey -p "$p" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 || echo "!! no launcher activity: $p"
  sleep 8
  adb exec-out screencap -p > "$OUT/screen-$p.png"
done

# Your automation goes here (adb input tap/swipe/text, am start, etc.)
if [[ -f scripts/actions.sh ]]; then echo "==> scripts/actions.sh"; bash scripts/actions.sh || echo "!! actions.sh failed"; fi

adb exec-out screencap -p > "$OUT/screen-final.png"
if [[ -n "${LATITUDE:-}" ]]; then
  echo "==> Location state after apps ran"
  adb shell dumpsys location | grep -iE "last location" | sort -u | tee -a "$OUT/location.txt"
fi
if (( REC > 0 )); then wait "$rec_pid" 2>/dev/null; sleep 2; adb pull /sdcard/run.mp4 "$OUT/run.mp4" || true; fi
adb logcat -d > "$OUT/logcat.txt" 2>/dev/null || true
echo "==> Done. New apps: ${new:-none}"
