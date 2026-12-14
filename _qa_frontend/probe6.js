// Probe 6: lacak request/response API.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
  const page = await context.newPage();
  page.on('requestfailed', (r) => { if (r.url().includes('/api/')) console.log('[FAILED]', r.method(), r.url(), '::', r.failure() && r.failure().errorText); });
  page.on('response', (r) => { if (r.url().includes('/api/')) console.log('[RESP]', r.status(), r.request().method(), r.url()); });
  page.on('console', (m) => { const t = m.text(); if (t.includes('api') || m.type() === 'error') console.log('[console]', m.type(), t.slice(0, 220)); });

  const enableSemantics = async () => {
    await page.evaluate(() => {
      const ph = document.querySelector('flt-semantics-placeholder');
      if (ph) ph.click();
    });
    await page.waitForTimeout(1200);
  };

  await page.goto('http://127.0.0.1:8085/', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(7000);
  await enableSemantics();

  await page.locator('input[aria-label="Email"]').fill('mahasiswa@campus.test');
  await page.locator('input[aria-label="Kata Sandi"]').fill('password');
  await page.waitForTimeout(500);
  console.log('--- klik Masuk ---');
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(9000);
  await enableSemantics();
  console.log('BODY:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 400)));
  await page.screenshot({ path: 'shots/probe6.png' });
  await browser.close();
})();
