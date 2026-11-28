#!/usr/bin/env bash
# Installs APKs from apks/ (single files, or one subfolder per split-APK app) and from $APK_URLS.
set -uo pipefail
cd "$(dirname "$0")/.."
mkdir -p apks/downloaded
i=0
for u in ${APK_URLS:-}; do
  i=$((i+1)); echo "==> Downloading $u"
  curl -fsSL "$u" -o "apks/downloaded/app$i.apk" || echo "!! download failed: $u"
done
shopt -s nullglob
for f in apks/*.apk apks/downloaded/*.apk; do
  echo "==> install $f"; adb install -r -g "$f" || echo "!! install failed: $f"
done
for d in apks/*/; do
  [[ "$d" == "apks/downloaded/" ]] && continue
  parts=("$d"*.apk); [[ ${#parts[@]} -eq 0 ]] && continue
  echo "==> install-multiple $d"; adb install-multiple -r -g "${parts[@]}" || echo "!! install failed: $d"
done
