// Probe 3: dump semantics pada layar daftar laporan (mahasiswa).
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
    await page.waitForTimeout(1500);
  };

  const clickTab = async (name) => {
    for (let i = 0; i < 6; i++) {
      try {
        await page.getByRole('tab', { name, exact: true }).click({ timeout: 4000 });
        await page.waitForTimeout(2000);
        return true;
      } catch {
        await enableSemantics();
      }
    }
    return false;
  };

  await page.goto('http://127.0.0.1:8085/', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(7000);
  await enableSemantics();

  await page.locator('input[aria-label="Email"]').fill('mahasiswa@campus.test');
  await page.locator('input[aria-label="Kata Sandi"]').fill('password');
  await page.waitForTimeout(300);
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(4000);
  await enableSemantics();

  const ok = await clickTab('Laporan');
  console.log('tab Laporan clicked:', ok);
  await page.waitForTimeout(2500);

  const nodes = await page.evaluate(() => {
    const host = document.querySelector('flt-semantics-host');
    const all = [];
    if (host) {
      host.querySelectorAll('*').forEach((el) => {
        const role = el.getAttribute('role') || '';
        const aria = el.getAttribute('aria-label') || '';
        const txt = (el.textContent || '').replace(/\s+/g, ' ').trim();
        if (role || aria || txt) {
          all.push(`<${el.tagName.toLowerCase()}> role="${role}" aria="${aria.slice(0, 50)}" text="${txt.slice(0, 70)}"`);
        }
      });
    }
    return all;
  });
  console.log('--- NODES (laporan list) ---');
  console.log(nodes.join('\n'));

  const hostHtml = await page.evaluate(() => (document.querySelector('flt-semantics-host') || {}).innerHTML || '');
  console.log('=== HOST HTML (first 4000) ===');
  console.log(hostHtml.slice(0, 4000));

  await page.screenshot({ path: 'shots/probe3.png' });
  await browser.close();
})();
