// Probe 4: login robust + dump semantics daftar laporan.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
  const page = await context.newPage();

  const enableSemantics = async () => {
    await page.evaluate(() => {
      const ph = document.querySelector('flt-semantics-placeholder');
      if (ph) ph.click();
    });
    await page.waitForTimeout(1200);
  };
  const loggedIn = () => page.evaluate(() => document.body.textContent.includes('Dashboard'));

  const loginMahasiswa = async () => {
    // Coba isi manual.
    try {
      await page.locator('input[aria-label="Email"]').fill('mahasiswa@campus.test');
      await page.locator('input[aria-label="Kata Sandi"]').fill('password');
      await page.waitForTimeout(500);
      await page.getByRole('button', { name: 'Masuk', exact: true }).click();
      await page.waitForTimeout(4000);
    } catch {}
    if (await loggedIn()) return 'fill';
    // Fallback: tombol "Isi" demo (mahasiswa = index 1).
    await enableSemantics();
    try {
      await page.getByRole('button', { name: 'Isi', exact: true }).nth(1).click({ timeout: 5000 });
      await page.waitForTimeout(1000);
      await page.getByRole('button', { name: 'Masuk', exact: true }).click();
      await page.waitForTimeout(4000);
    } catch (e) { console.log('isi-gagal', e.message); }
    return (await loggedIn()) ? 'isi' : 'gagal';
  };

  await page.goto('http://127.0.0.1:8085/', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(7000);
  await enableSemantics();
  console.log('login via:', await loginMahasiswa());

  await enableSemantics();
  const clickTab = async (name) => {
    for (let i = 0; i < 6; i++) {
      try { await page.getByRole('tab', { name, exact: true }).click({ timeout: 4000 }); await page.waitForTimeout(2200); return true; }
      catch { await enableSemantics(); }
    }
    return false;
  };
  console.log('tab Laporan:', await clickTab('Laporan'));

  const nodes = await page.evaluate(() => {
    const host = document.querySelector('flt-semantics-host');
    const all = [];
    if (host) host.querySelectorAll('[flt-tappable], [role="button"]').forEach((el) => {
      const txt = (el.textContent || '').replace(/\s+/g, ' ').trim();
      const aria = el.getAttribute('aria-label') || '';
      all.push(`role="${el.getAttribute('role')}" tappable="${el.hasAttribute('flt-tappable')}" aria="${aria.slice(0,40)}" text="${txt.slice(0,80)}"`);
    });
    return all;
  });
  console.log('--- TAPPABLE NODES ---');
  console.log(nodes.join('\n'));

  const bodyText = await page.evaluate(() => document.body.textContent.replace(/\s+/g, ' ').slice(0, 600));
  console.log('BODY:', bodyText);

  await page.screenshot({ path: 'shots/probe4.png' });
  await browser.close();
})();
