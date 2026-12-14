// Ambil ulang screenshot layar Kelola (Fasilitas & Kategori) untuk admin.
const { chromium } = require('playwright');
const path = require('path');

const OUT = path.join(__dirname, 'shots');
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

async function waitTabLabel(page, label, timeout = 25000) {
  try {
    await page.waitForFunction(
      (l) => {
        const host = document.querySelector('flt-semantics-host');
        if (!host) return false;
        return [...host.querySelectorAll('flt-semantics[role="tab"]')].some(
          (el) => el.getAttribute('aria-label') === l,
        );
      },
      label,
      { timeout },
    );
    return true;
  } catch {
    return false;
  }
}

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: VP, deviceScaleFactor: 2 });
  const page = await context.newPage();

  await page.goto('http://127.0.0.1:8085/', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(7000);
  await enableSemantics(page);

  const email = page.locator('input[aria-label="Email"]').first();
  await email.click();
  await email.pressSequentially('admin@campus.test', { delay: 18 });
  const pass = page.locator('input[aria-label="Kata Sandi"]').first();
  await pass.click();
  await pass.pressSequentially('password', { delay: 18 });
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(8000);
  await enableSemantics(page);

  await page.getByRole('tab', { name: 'Kelola', exact: true }).click({ timeout: 10000 });
  await waitTabLabel(page, 'Kategori');
  await page.waitForTimeout(3000);
  await page.screenshot({ path: path.join(OUT, '13-kelola-fasilitas.png') });
  console.log('SHOT 13-kelola-fasilitas');

  await page.getByRole('tab', { name: 'Kategori', exact: true }).click({ timeout: 10000 });
  await page.waitForFunction(() => document.body.innerText.includes('Tambah Kategori'), { timeout: 20000 });
  await page.waitForTimeout(1500);
  await page.screenshot({ path: path.join(OUT, '14-kelola-kategori.png') });
  console.log('SHOT 14-kelola-kategori');

  await browser.close();
  console.log('DONE recapture kelola.');
})();
