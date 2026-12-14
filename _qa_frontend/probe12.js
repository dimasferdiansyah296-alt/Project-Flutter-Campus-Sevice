// Probe 12: struktur semantics layar admin (Kelola) + detail + sheet verifikasi.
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

  const dumpNodes = async (tag) => {
    const tap = await page.evaluate(() => {
      const host = document.querySelector('flt-semantics-host');
      if (!host) return [];
      return [...host.querySelectorAll('flt-semantics[flt-tappable]')].map((el) => ({
        role: el.getAttribute('role'),
        label: el.getAttribute('aria-label'),
        text: (el.innerText || '').replace(/\s+/g, ' ').slice(0, 90),
      }));
    });
    console.log(`=== ${tag} tappable ===`);
    console.log(JSON.stringify(tap));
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

  console.log('--- tab Kelola ---');
  await page.getByRole('tab', { name: 'Kelola', exact: true }).click({ timeout: 8000 });
  await page.waitForTimeout(7000);
  console.log('KELOLA innerText:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 400)));
  await dumpNodes('KELOLA');
  await page.screenshot({ path: 'shots/probe12-kelola.png' });

  // Coba klik tab Kategori (berbagai cara).
  for (const sel of ['role=tab[name="Kategori"]', 'text=Kategori', 'flt-semantics[flt-tappable] >> text=Kategori']) {
    try {
      await page.locator(sel).first().click({ timeout: 4000 });
      await page.waitForTimeout(4000);
      console.log('KLIK Kategori via', sel, 'OK ->', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 200)));
      await page.screenshot({ path: 'shots/probe12-kategori.png' });
      break;
    } catch (e) { console.log('via', sel, 'gagal:', e.message.split('\n')[0]); }
  }

  // Detail laporan + sheet verifikasi.
  console.log('--- tab Laporan admin ---');
  await page.getByRole('tab', { name: 'Laporan', exact: true }).click({ timeout: 8000 });
  await page.waitForTimeout(7000);
  const card = page.locator('flt-semantics[flt-tappable]').filter({ hasText: 'Lampu' }).first();
  console.log('count Lampu:', await card.count());
  try {
    await card.click({ timeout: 6000 });
    await page.waitForFunction(() => document.body.innerText.includes('Riwayat Status'), { timeout: 20000 });
    console.log('DETAIL ADMIN OK:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 600)));
    await dumpNodes('DETAIL ADMIN');
    await page.screenshot({ path: 'shots/probe12-detail.png' });
    // Cari tombol Verifikasi.
    const v = page.locator('flt-semantics[flt-tappable]').filter({ hasText: 'Verifikasi' });
    console.log('count Verifikasi:', await v.count());
    await v.first().click({ timeout: 6000 });
    await page.waitForTimeout(3000);
    console.log('SHEET innerText:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 500)));
    await page.screenshot({ path: 'shots/probe12-sheet.png' });
  } catch (e) {
    console.log('detail admin gagal:', e.message.split('\n')[0]);
    await page.screenshot({ path: 'shots/probe12-fail.png' });
  }

  await browser.close();
})();
