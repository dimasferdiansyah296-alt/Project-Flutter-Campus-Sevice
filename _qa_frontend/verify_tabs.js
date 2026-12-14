// Verifikasi label tab & isi layar tiap tab (mahasiswa & admin).
const { chromium } = require('playwright');

const VP = { width: 412, height: 915 };

async function enableSemantics(page) {
  for (let i = 0; i < 30; i++) {
    const ready = await page.evaluate(() => {
      const host = document.querySelector('flt-semantics-host');
      if (!host) return false;
      return host.querySelectorAll('input, [role], [flt-tappable]').length > 0;
    });
    if (ready) return true;
    await page.evaluate(() => {
      const ph = document.querySelector('flt-semantics-placeholder');
      if (ph) ph.click();
    });
    await page.waitForTimeout(600);
  }
  return false;
}

async function tabLabels(page) {
  return page.evaluate(() => {
    const host = document.querySelector('flt-semantics-host');
    if (!host) return [];
    return [...host.querySelectorAll('flt-semantics[role="tab"]')].map((el) => el.getAttribute('aria-label'));
  });
}

async function run(browser, email) {
  const context = await browser.newContext({ viewport: VP, deviceScaleFactor: 2 });
  const page = await context.newPage();
  await page.goto('http://127.0.0.1:8085/', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(7000);
  await enableSemantics(page);

  const e = page.locator('input[aria-label="Email"]').first();
  await e.click(); await e.pressSequentially(email, { delay: 18 });
  const pw = page.locator('input[aria-label="Kata Sandi"]').first();
  await pw.click(); await pw.pressSequentially('password', { delay: 18 });
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(8000);
  await enableSemantics(page);

  console.log(`\n################ SESSION ${email} ################`);
  console.log('LABELS:', JSON.stringify(await tabLabels(page)));

  const order = ['Dashboard', 'Laporan', 'Riwayat', 'Notifikasi', 'Profil', 'Kelola'];
  for (const name of order) {
    const labels = await tabLabels(page);
    const match = labels.find((l) => l && l.includes(name));
    if (!match) { console.log(`- ${name}: tab tidak ada`); continue; }
    try {
      await page.getByRole('tab', { name: match, exact: true }).click({ timeout: 6000 });
      await page.waitForTimeout(4500);
      const txt = await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 150));
      console.log(`- ${name} (label="${match}"): ${txt}`);
    } catch (err) {
      console.log(`- ${name} (label="${match}"): GAGAL ${err.message.split('\n')[0]}`);
    }
  }
  await context.close();
}

(async () => {
  const browser = await chromium.launch();
  await run(browser, 'mahasiswa@campus.test');
  await run(browser, 'admin@campus.test');
  await browser.close();
})();
