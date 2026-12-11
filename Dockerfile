FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:99
ENV RESOLUTION=1024x768x24

# Install lightweight X11/VNC stack, Node.js, and Chromium
RUN apt-get update && apt-get install -y \
    ca-certificates curl gnupg \
    xvfb x11vnc novnc websockify \
    fluxbox fonts-liberation \
    libasound2 libatk-bridge2.0-0 libatk1.0-0 libcups2 \
    libdbus-1-3 libgbm1 libgtk-3-0 libnspr4 libnss3 \
    libxcomposite1 libxdamage1 libxrandr2 xdg-utils \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs chromium-browser \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package.json server.js start.sh ./
RUN sed -i 's/\r$//' start.sh && chmod +x start.sh && npm install

RUN mkdir -p /data/chrome-profile

EXPOSE 10000
CMD ["./start.sh"]
