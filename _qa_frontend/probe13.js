// Probe 13: diagnosis tombol tab "Kategori" pada layar Kelola (admin).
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
  await email.click(); await email.pressSequentially('admin@campus.test', { delay: 18 });
  const pass = page.locator('input[aria-label="Kata Sandi"]').first();
  await pass.click(); await pass.pressSequentially('password', { delay: 18 });
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(8000);
  await enableSemantics();

  await page.getByRole('tab', { name: 'Kelola', exact: true }).click({ timeout: 8000 });
  await page.waitForTimeout(7000);

  const allTabs = await page.evaluate(() => {
    const host = document.querySelector('flt-semantics-host');
    return [...host.querySelectorAll('flt-semantics[role="tab"]')].map((el) => el.getAttribute('aria-label'));
  });
  console.log('TABS:', JSON.stringify(allTabs));

  try {
    const loc = page.getByRole('tab', { name: 'Kategori', exact: true });
    console.log('getByRole count:', await loc.count());
    await loc.click({ timeout: 8000 });
    console.log('KLIK getByRole OK');
  } catch (e) {
    console.log('getByRole GAGAL:', e.message.split('\n').slice(0, 4).join(' | '));
    try {
      await page.locator('role=tab[name="Kategori"]').first().click({ timeout: 8000 });
      console.log('KLIK role=tab locator OK');
    } catch (e2) {
      console.log('role=tab locator GAGAL:', e2.message.split('\n')[0]);
    }
  }
  await page.waitForTimeout(4000);
  console.log('HASIL:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 250)));
  await page.screenshot({ path: 'shots/probe13-kategori.png' });
  await browser.close();
})();
