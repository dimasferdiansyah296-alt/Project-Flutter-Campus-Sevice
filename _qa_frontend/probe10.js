// Probe 10: log respons API + struktur semantics pada layar laporan.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
  const page = await context.newPage();
  page.on('response', async (r) => {
    const u = r.url();
    if (u.includes('/api/')) {
      let body = '';
      try { body = (await r.text()).slice(0, 160); } catch {}
      console.log('[RESP]', r.status(), r.request().method(), u, '::', body.replace(/\s+/g, ' '));
    }
  });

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
  console.log('--- klik Masuk ---');
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(7000);
  await enableSemantics();
  console.log('DASHBOARD:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 300)));

  console.log('--- klik tab Laporan ---');
  await page.getByRole('tab', { name: 'Laporan', exact: true }).click({ timeout: 8000 });
  await page.waitForTimeout(6000);

  console.log('LAPORAN:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 500)));
  const hostHtml = await page.evaluate(() => (document.querySelector('flt-semantics-host') || {}).innerHTML || '');
  console.log('HOSTLEN:', hostHtml.length);
  console.log('HOST:', hostHtml.replace(/style="[^"]*"/g, '').slice(0, 2500));

  await page.screenshot({ path: 'shots/probe10.png' });
  await browser.close();
})();
