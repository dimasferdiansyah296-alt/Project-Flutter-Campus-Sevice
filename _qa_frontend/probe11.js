// Probe 11: struktur semantics pada daftar laporan + layar detail.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
  const page = await context.newPage();

  const enableSemantics = async () => {
    for (let i = 0; i < 30; i++) {
      const ready = await page.evaluate(() => {
        const host = document.querySelector('flt-semantics-host');
        if (!host) return false;
        return host.querySelectorAll('input, [role], [flt-tappable]').length > 0;
      });
      if (ready) return true;
      await page.evaluate(() => { const ph = document.querySelector('flt-semantics-placeholder'); if (ph) ph.click(); });
      await page.waitForTimeout(600);
    }
    return false;
  };

  await page.goto('http://127.0.0.1:8085/', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(7000);
  await enableSemantics();

  const email = page.locator('input[aria-label="Email"]').first();
  await email.click(); await email.pressSequentially('mahasiswa@campus.test', { delay: 18 });
  const pass = page.locator('input[aria-label="Kata Sandi"]').first();
  await pass.click(); await pass.pressSequentially('password', { delay: 18 });
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(8000);
  await enableSemantics();

  await page.getByRole('tab', { name: 'Laporan', exact: true }).click({ timeout: 8000 });
  await page.waitForTimeout(7000);

  console.log('=== LAPORAN innerText ===');
  console.log(await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 700)));

  console.log('=== tappable nodes ===');
  const tap = await page.evaluate(() => {
    const host = document.querySelector('flt-semantics-host');
    if (!host) return [];
    return [...host.querySelectorAll('flt-semantics[flt-tappable]')].map((el) => ({
      role: el.getAttribute('role'),
      label: el.getAttribute('aria-label'),
      text: (el.innerText || '').replace(/\s+/g, ' ').slice(0, 120),
    }));
  });
  console.log(JSON.stringify(tap, null, 1));

  console.log('=== klik kartu pertama (berdasarkan teks) ===');
  const res = await page.evaluate(() => {
    const host = document.querySelector('flt-semantics-host');
    const nodes = [...host.querySelectorAll('flt-semantics[flt-tappable]')];
    const target = nodes.find((el) => (el.innerText || '').length > 25);
    if (!target) return 'none';
    return { label: target.getAttribute('aria-label'), text: (target.innerText || '').replace(/\s+/g, ' ').slice(0, 200) };
  });
  console.log(JSON.stringify(res));

  // Coba klik via Playwright locator dengan filter teks laporan.
  const btn = page.locator('flt-semantics[flt-tappable]').filter({ hasText: 'Lampu' }).first();
  console.log('count Lampu:', await btn.count());
  try {
    await btn.click({ timeout: 5000 });
    await page.waitForTimeout(4000);
    console.log('=== DETAIL innerText ===');
    console.log(await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 800)));
    await page.screenshot({ path: 'shots/probe11-detail.png' });
  } catch (e) {
    console.log('klik gagal:', e.message);
    await page.screenshot({ path: 'shots/probe11-fail.png' });
  }
  await browser.close();
})();
