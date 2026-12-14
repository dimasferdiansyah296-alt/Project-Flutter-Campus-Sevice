// Probe 5: cek error console & isi body pada tab Laporan.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
  const page = await context.newPage();
  page.on('console', (m) => console.log('[console]', m.type(), m.text().slice(0, 200)));
  page.on('pageerror', (e) => console.log('[pageerror]', e.message.slice(0, 300)));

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
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(6000);
  await enableSemantics();

  console.log('DASHBOARD BODY:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 400)));

  await page.getByRole('tab', { name: 'Laporan', exact: true }).click({ timeout: 6000 });
  await page.waitForTimeout(8000);

  const txt = await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' '));
  console.log('LAPORAN LENGTH:', txt.length);
  console.log('LAPORAN BODY:', txt.slice(0, 800));
  console.log('HAS LAMPU:', txt.includes('Lampu'));
  console.log('HAS AC:', txt.includes('AC tidak'));

  await page.screenshot({ path: 'shots/probe5.png' });
  await browser.close();
})();
