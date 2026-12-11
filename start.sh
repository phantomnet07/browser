#!/bin/bash
set -e

RESOLUTION="${RESOLUTION:-1366x768x24}"

# Clean up any stale X11 locks or sockets on restart
rm -rf /tmp/.X99-lock /tmp/.X11-unix/X99

# 1. Start Virtual Framebuffer (Display)
Xvfb :99 -screen 0 "$RESOLUTION" &
sleep 1

# 2. Start lightweight window manager (handles fullscreen & dialogs)
fluxbox &

# 3. Start x11vnc bound locally
x11vnc -display :99 -forever -nopw -localhost -rfbport 5900 &

# 4. Start noVNC web client on port 6080
websockify --web=/usr/share/novnc/ 6080 localhost:5900 &

# 5. Launch Google Chrome natively with persistent user-data-dir
google-chrome \
  --user-data-dir=/data/chrome-profile \
  --no-sandbox \
  --disable-dev-shm-usage \
  --disable-gpu \
  --window-size=1366,768 \
  --window-position=0,0 \
  --start-maximized \
  --no-first-run \
  --no-default-browser-check \
  "https://www.google.com" &

# 6. Start Express API & Proxy on Render's $PORT
exec node server.js
