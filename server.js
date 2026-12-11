const express = require('express');
const { createProxyMiddleware } = require('http-proxy-middleware');
const { exec } = require('child_process');
const fs = require('fs');

const app = express();
const PORT = process.env.PORT || 10000;
const PROFILE_DIR = '/data/chrome-profile';

app.use(express.json());

// API: Check storage & browser health
app.get('/api/status', (req, res) => {
  const profileExists = fs.existsSync(PROFILE_DIR);
  res.json({
    status: 'running',
    browser: 'Chromium (Lightweight)',
    persistentStoragePath: PROFILE_DIR,
    storageMounted: profileExists
  });
});

// API: Open a URL remotely
app.post('/api/open', (req, res) => {
  const { url } = req.body || {};
  if (!url || !/^https?:\/\//i.test(url)) {
    return res.status(400).json({ error: 'Valid http/https URL required' });
  }

  const safeUrl = url.replace(/"/g, '%22');
  exec(
    `DISPLAY=:99 chromium-browser --user-data-dir=${PROFILE_DIR} --no-sandbox --disable-dev-shm-usage "${safeUrl}" &`
  );
  res.json({ message: `Opened ${url}` });
});

// Root route redirects straight to interactive noVNC view
app.get('/', (req, res) => {
  res.redirect('/vnc.html?autoconnect=true&resize=remote');
});

// Proxy noVNC + WebSockets from internal port 6080
const vncProxy = createProxyMiddleware({
  target: 'http://127.0.0.1:6080',
  ws: true,
  changeOrigin: true
});

app.use('/', vncProxy);

const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`Cloud Browser running on port ${PORT}`);
});

server.on('upgrade', vncProxy.upgrade);
