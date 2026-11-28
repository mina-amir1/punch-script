#!/usr/bin/env bash
# Exposes the running emulator's screen in the browser (noVNC over a Cloudflare quick tunnel)
# and keeps it open for $MINUTES. The VNC password comes from the VNC_PASSWORD repo secret.
set -uo pipefail
cd "$(dirname "$0")/.."
MIN="${MINUTES:-30}"; [[ "$MIN" =~ ^[0-9]+$ ]] || MIN=30
(( MIN < 1 )) && MIN=1; (( MIN > 300 )) && MIN=300

bash scripts/install-apks.sh

x11vnc -display :99 -rfbport 5900 -passwd "$VNC_PASSWORD" -forever -shared -noxdamage -bg -o /tmp/x11vnc.log
websockify --web /usr/share/novnc 6080 localhost:5900 >/tmp/websockify.log 2>&1 &
./cloudflared tunnel --no-autoupdate --url http://localhost:6080 >/tmp/cloudflared.log 2>&1 &

url=""
for _ in $(seq 1 60); do
  url=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' /tmp/cloudflared.log | head -1)
  [[ -n "$url" ]] && break; sleep 2
done
if [[ -z "$url" ]]; then echo "!! tunnel did not start"; cat /tmp/cloudflared.log; exit 1; fi

link="$url/vnc.html?autoconnect=1&resize=scale"
echo "=================================================================="
echo " LIVE EMULATOR: $link"
echo " Open it, enter your VNC_PASSWORD. Open for $MIN minutes."
echo " To stop early: cancel this workflow run."
echo "=================================================================="
{ echo "## Live emulator"; echo; echo "**Open:** $link"; echo; echo "Password: your \`VNC_PASSWORD\` secret. Open for $MIN minutes; cancel the run to stop early."; } >> "${GITHUB_STEP_SUMMARY:-/dev/null}"

end=$(( $(date +%s) + MIN*60 ))
while (( $(date +%s) < end )); do
  sleep 60
  echo "   still open: $(( (end - $(date +%s)) / 60 )) min left"
done
echo "==> Time is up, shutting down."
