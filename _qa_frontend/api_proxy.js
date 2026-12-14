// Proxy round-robin ke beberapa proses PHP agar bisa menangani request konkuren.
const http = require('http');

const TARGETS = [
  { host: '127.0.0.1', port: 8001 },
  { host: '127.0.0.1', port: 8002 },
  { host: '127.0.0.1', port: 8003 },
  { host: '127.0.0.1', port: 8004 },
  { host: '127.0.0.1', port: 8005 },
  { host: '127.0.0.1', port: 8006 },
];

let idx = 0;

const server = http.createServer((req, res) => {
  const t = TARGETS[idx++ % TARGETS.length];
  const opts = {
    host: t.host,
    port: t.port,
    method: req.method,
    path: req.url,
    headers: { ...req.headers, host: `${t.host}:${t.port}` },
  };
  const proxied = http.request(opts, (pres) => {
    res.writeHead(pres.statusCode, pres.headers);
    pres.pipe(res);
  });
  proxied.on('error', (err) => {
    res.writeHead(502, { 'Content-Type': 'text/plain' });
    res.end('proxy error: ' + err.message);
  });
  req.pipe(proxied);
});

server.listen(8000, '127.0.0.1', () => {
  console.log('API proxy aktif di http://127.0.0.1:8000 ->', TARGETS.map((t) => t.port).join(','));
});
