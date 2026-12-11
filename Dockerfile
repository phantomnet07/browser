FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:99
ENV RESOLUTION=1366x768x24

# Install dependencies, Xvfb, VNC, noVNC, Node.js, and wget
RUN apt-get update && apt-get install -y \
    wget gnupg2 curl unzip supervisor \
    xvfb x11vnc novnc websockify \
    fluxbox fonts-liberation libasound2 libatk-bridge2.0-0 \
    libatk1.0-0 libcups2 libdbus-1-3 libgbm1 libgtk-3-0 \
    libnspr4 libnss3 libxcomposite1 libxdamage1 libxrandr2 \
    xdg-utils ca-certificates \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Install Google Chrome Stable
RUN wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | apt-key add - \
    && echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" >> /etc/apt/sources.list.d/google.list \
    && apt-get update && apt-get install -y google-chrome-stable \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package.json server.js start.sh ./
RUN sed -i 's/\r$//' start.sh && chmod +x start.sh && npm install

# Create directory for persistent Chrome profile
RUN mkdir -p /data/chrome-profile

EXPOSE 10000
CMD ["./start.sh"]
