// Eksplorasi: login lalu dump nama/role node semantics tiap layar.
const { chromium } = require('playwright');

function dumpRoles(page, tag) {
  return page.evaluate((t) => {
    const out = [];
    document.querySelectorAll('flt-semantics[role], [role]').forEach((el) => {
      const txt = (el.getAttribute('aria-label') || el.textContent || '').replace(/\s+/g, ' ').trim();
      if (txt) out.push(`${el.getAttribute('role')} :: ${txt.slice(0, 55)}`);
    });
    return out;
  }, tag);
}

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
  const page = await context.newPage();

  async function enableSemantics() {
    await page.evaluate(() => {
      const ph = document.querySelector('flt-semantics-placeholder');
      if (ph) ph.click();
    });
    await page.waitForTimeout(1500);
  }
  async function waitText(t, ms = 15000) {
    try {
      await page.waitForFunction((s) => document.body.textContent.includes(s), t, { timeout: ms });
      return true;
    } catch {
      return false;
    }
  }

  await page.goto('http://127.0.0.1:8085/', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(6000);
  await enableSemantics();

  console.log('--- LOGIN SCREEN ---');
  console.log((await dumpRoles(page, 'login')).join('\n'));

  await page.locator('input[aria-label="Email"]').fill('mahasiswa@campus.test');
  await page.locator('input[aria-label="Kata Sandi"]').fill('password');
  await page.waitForTimeout(300);
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  const ok = await waitText('Halo,');
  console.log('--- LOGIN OK? ---', ok);
  await page.waitForTimeout(2500);

  console.log('--- DASHBOARD (mahasiswa) ---');
  console.log((await dumpRoles(page, 'dash')).join('\n'));
  await page.screenshot({ path: 'shots/explore-dashboard.png' });

  await browser.close();
})();
