#!/bin/bash
set -e

RESOLUTION="${RESOLUTION:-1024x768x24}"

rm -rf /tmp/.X99-lock /tmp/.X11-unix/X99

# 1. Virtual display
Xvfb :99 -screen 0 "$RESOLUTION" &
sleep 1

# 2. Lightweight window manager
fluxbox &

# 3. VNC + noVNC bridge
x11vnc -display :99 -forever -nopw -localhost -rfbport 5900 &
websockify --web=/usr/share/novnc/ 6080 localhost:5900 &

# 4. Launch Chromium with memory-friendly flags
chromium-browser \
  --user-data-dir=/data/chrome-profile \
  --no-sandbox \
  --disable-dev-shm-usage \
  --disable-gpu \
  --disable-software-rasterizer \
  --js-flags="--max-old-space-size=256" \
  --window-size=1024,768 \
  --window-position=0,0 \
  --no-first-run \
  --no-default-browser-check \
  "https://www.google.com" &

# 5. Start Express API & proxy
exec node server.js
