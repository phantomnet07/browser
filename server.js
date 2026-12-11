const express = require('express');
const { createProxyMiddleware } = require('http-proxy-middleware');
const { exec } = require('child_process');
const fs = require('fs');

const app = express();
const PORT = process.env.PORT || 10000;
const AUTH_PASS = process.env.BROWSER_PASSWORD || 'admin123';
const PROFILE_DIR = '/data/chrome-profile';

app.use(express.json());

// Basic Auth Middleware so only you can access your browser
app.use((req, res, next) => {
  const auth = req.headers.authorization;
  if (!auth || !auth.startsWith('Basic ')) {
    res.set('WWW-Authenticate', 'Basic realm="Cloud Chrome"');
    return res.status(401).send('Authentication required.');
  }

  const encoded = auth.slice(6).trim();
  const decoded = Buffer.from(encoded, 'base64').toString('utf8');
  const colonIndex = decoded.indexOf(':');
  const pass = colonIndex >= 0 ? decoded.slice(colonIndex + 1) : '';

  if (pass === AUTH_PASS) {
    return next();
  }

  res.set('WWW-Authenticate', 'Basic realm="Cloud Chrome"');
  return res.status(401).send('Invalid password.');
});

// API: Check storage & browser health
app.get('/api/status', (req, res) => {
  const profileExists = fs.existsSync(PROFILE_DIR);
  res.json({
    status: 'running',
    browser: 'Google Chrome Native',
    persistentStoragePath: PROFILE_DIR,
    storageMounted: profileExists
  });
});

// API: Open a URL remotely in a new tab
app.post('/api/open', (req, res) => {
  const { url } = req.body || {};
  if (!url || !/^https?:\/\//i.test(url)) {
    return res.status(400).json({ error: 'Valid http/https URL required' });
  }

  const safeUrl = url.replace(/"/g, '%22');
  exec(
    `DISPLAY=:99 google-chrome --user-data-dir=${PROFILE_DIR} --no-sandbox --disable-dev-shm-usage "${safeUrl}" &`
  );
  res.json({ message: `Opened ${url}` });
});

// Root route redirects straight to the full-screen interactive browser view
app.get('/', (req, res) => {
  res.redirect('/vnc.html?autoconnect=true&resize=remote');
});

// Proxy everything else (noVNC web client + WebSockets) to internal port 6080
const vncProxy = createProxyMiddleware({
  target: 'http://127.0.0.1:6080',
  ws: true,
  changeOrigin: true
});

app.use('/', vncProxy);

const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`Cloud Chrome running on port ${PORT}`);
});

server.on('upgrade', vncProxy.upgrade);
