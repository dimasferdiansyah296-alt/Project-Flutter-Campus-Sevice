// Probe 8: log semua request setelah login.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
  const page = await context.newPage();
  page.on('request', (r) => { if (!r.url().includes('8085')) console.log('[REQ]', r.method(), r.url()); });
  page.on('response', (r) => { if (!r.url().includes('8085')) console.log('[RESP]', r.status(), r.request().method(), r.url()); });
  page.on('requestfailed', (r) => { if (!r.url().includes('8085')) console.log('[FAILED]', r.method(), r.url(), r.failure() && r.failure().errorText); });
  page.on('console', (m) => console.log('[console]', m.type(), m.text().slice(0, 250)));
  page.on('pageerror', (e) => console.log('[pageerror]', (e.stack || e.message).slice(0, 500)));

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

  const email = page.locator('input[aria-label="Email"]');
  const pass = page.locator('input[aria-label="Kata Sandi"]');
  await email.click(); await email.pressSequentially('mahasiswa@campus.test', { delay: 20 });
  await pass.click(); await pass.pressSequentially('password', { delay: 20 });
  await page.waitForTimeout(500);
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(10000);
  await enableSemantics();
  console.log('BODY:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 500)));
  await browser.close();
})();
