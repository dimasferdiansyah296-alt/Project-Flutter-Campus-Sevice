// Probe 7: isi form dengan pengetikan karakter demi karakter.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
  const page = await context.newPage();
  page.on('response', (r) => { if (r.url().includes('/api/')) console.log('[RESP]', r.status(), r.request().method(), r.url()); });
  page.on('requestfailed', (r) => { if (r.url().includes('/api/')) console.log('[FAILED]', r.method(), r.url()); });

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
  await email.click();
  await email.pressSequentially('mahasiswa@campus.test', { delay: 25 });
  await pass.click();
  await pass.pressSequentially('password', { delay: 25 });
  await page.waitForTimeout(700);
  console.log('EMAIL VAL:', await email.inputValue());
  console.log('PASS VAL:', await pass.inputValue());
  console.log('--- klik Masuk ---');
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(8000);
  await enableSemantics();
  console.log('BODY:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 400)));
  await page.screenshot({ path: 'shots/probe7.png' });
  await browser.close();
})();
