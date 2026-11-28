#!/usr/bin/env bash
# Installs apps and keeps the emulator open for $MINUTES.
set -uo pipefail
cd "$(dirname "$0")/.."
MIN="${MINUTES:-30}"; [[ "$MIN" =~ ^[0-9]+$ ]] || MIN=30
(( MIN < 1 )) && MIN=1; (( MIN > 300 )) && MIN=300

bash scripts/install-apks.sh

echo "The live emulator is open for $MIN minutes."

end=$(( $(date +%s) + MIN*60 ))
while (( $(date +%s) < end )); do
  sleep 60
  echo "   still open: $(( (end - $(date +%s)) / 60 )) min left"
done
echo "==> Time is up, shutting down."
