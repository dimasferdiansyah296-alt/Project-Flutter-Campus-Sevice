// Verifikasi fitur "Hapus Laporan" oleh admin pada laporan milik mahasiswa.
const { chromium } = require('playwright');
const path = require('path');

const BASE = 'http://127.0.0.1:8085/';
const VP = { width: 412, height: 915 };
const OUT = path.join(__dirname, 'shots');
const MARK = 'UJI HAPUS admin';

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

async function waitText(page, t, ms = 15000) {
  try {
    await page.waitForFunction((s) => document.body.innerText.includes(s), t, { timeout: ms });
    return true;
  } catch {
    return false;
  }
}

async function fill(page, label, value) {
  const el = page.locator(`input[aria-label="${label}"]`).first();
  await el.waitFor({ state: 'visible', timeout: 20000 });
  await el.click({ timeout: 8000 });
  await el.pressSequentially(value, { delay: 18 });
}

async function login(page, email) {
  await fill(page, 'Email', email);
  await fill(page, 'Kata Sandi', 'password');
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: 'Masuk', exact: true }).click({ timeout: 8000 });
  await page.waitForTimeout(4500);
}

async function tabIndex(page, name) {
  return page
    .evaluate((n) => {
      const host = document.querySelector('flt-semantics-host');
      if (!host) return -1;
      const tabs = [...host.querySelectorAll('flt-semantics[role="tab"]')];
      return tabs.findIndex((el) => (el.getAttribute('aria-label') || '').includes(n));
    }, name)
    .catch(() => -1);
}

async function gotoTab(page, name, marker) {
  for (let i = 0; i < 8; i++) {
    const idx = await tabIndex(page, name);
    if (idx >= 0) {
      try {
        await page.locator('flt-semantics[role="tab"]').nth(idx).click({ timeout: 5000 });
      } catch {}
    }
    await page.waitForTimeout(3500);
    if (!marker) return true;
    const ok = await page.evaluate((m) => document.body.innerText.includes(m), marker).catch(() => false);
    if (ok) return true;
    await enableSemantics(page);
    await page.waitForTimeout(800);
  }
  return false;
}

async function openLaporan(page, keyword) {
  const card = () => page.locator('flt-semantics[flt-tappable]').filter({ hasText: keyword }).first();
  for (let i = 0; i < 8; i++) {
    try {
      await card().waitFor({ state: 'visible', timeout: 12000 });
    } catch {}
    if ((await card().count().catch(() => 0)) > 0) {
      try {
        await card().click({ timeout: 6000 });
        await page.waitForFunction(() => document.body.innerText.includes('Riwayat Status'), { timeout: 20000 });
        return true;
      } catch {
        if (await page.evaluate(() => document.body.innerText.includes('Riwayat Status'))) return true;
        await page.goBack();
        await page.waitForTimeout(1500);
      }
    }
    await enableSemantics(page);
    await page.waitForTimeout(1200);
  }
  return false;
}

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: VP, deviceScaleFactor: 2 });
  const page = await context.newPage();

  const deletes = [];
  page.on('response', (res) => {
    const u = res.url();
    if (u.includes('/api/laporan/') && res.request().method() === 'DELETE') {
      deletes.push({ url: u, status: res.status() });
    }
  });

  await page.goto(BASE, { waitUntil: 'domcontentloaded', timeout: 60000 });
  await waitText(page, 'Masuk', 30000);
  await enableSemantics(page);
  await login(page, 'admin@campus.test');
  await enableSemantics(page);

  // Buka tab Laporan (admin -> "Semua Laporan")
  await gotoTab(page, 'Laporan', 'Semua Laporan');
  await enableSemantics(page);
  await page.waitForTimeout(1500);

  const opened = await openLaporan(page, MARK);
  await enableSemantics(page);
  await page.waitForTimeout(2500);
  await page.screenshot({ path: path.join(OUT, 'verify-hapus-1-detail.png') });
  console.log('detail dibuka:', opened);
  console.log('ada tombol "Hapus Laporan":', await page.getByRole('button', { name: 'Hapus Laporan' }).count());

  // Klik "Hapus Laporan"
  try {
    await page.getByRole('button', { name: 'Hapus Laporan' }).first().click({ timeout: 8000 });
  } catch (e) {
    console.log('GAGAL klik Hapus Laporan:', e.message);
  }
  await page.waitForTimeout(1500);
  await page.screenshot({ path: path.join(OUT, 'verify-hapus-2-konfirmasi.png') });

  // Dialog konfirmasi -> klik "Hapus"
  try {
    await page.getByRole('button', { name: 'Hapus', exact: true }).first().click({ timeout: 8000 });
  } catch (e) {
    console.log('GAGAL klik konfirmasi Hapus:', e.message);
  }
  await page.waitForTimeout(4000);
  await page.screenshot({ path: path.join(OUT, 'verify-hapus-3-hasil.png') });

  console.log('respons DELETE:', JSON.stringify(deletes));
  console.log('masih ada teks "' + MARK + '":', await page.evaluate((m) => document.body.innerText.includes(m), MARK));

  await context.close();
  await browser.close();
})();
