// Uji concurrency backend.
const N = 7;
(async () => {
  const login = await fetch('http://127.0.0.1:8000/api/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'mahasiswa@campus.test', password: 'password' }),
  });
  const { token } = await login.json();
  const paths = ['/api/dashboard', '/api/kategori?all=1', '/api/fasilitas?all=1', '/api/laporan?page=1&per_page=10', '/api/laporan?page=1&per_page=50', '/api/notifikasi?page=1', '/api/me'];
  const t0 = Date.now();
  const results = await Promise.allSettled(paths.map(async (p) => {
    const s = Date.now();
    const r = await fetch('http://127.0.0.1:8000' + p, { headers: { Authorization: 'Bearer ' + token } });
    await r.text();
    return `${p} -> ${r.status} in ${Date.now() - s}ms`;
  }));
  results.forEach((r) => console.log(r.status === 'fulfilled' ? r.value : 'REJECTED ' + r.reason));
  console.log('TOTAL', Date.now() - t0, 'ms');
})();
