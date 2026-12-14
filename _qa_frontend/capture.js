// Capture screenshot seluruh layar frontend Campus Service (metode QA Skill: Playwright).
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const OUT = path.join(__dirname, 'shots');
fs.mkdirSync(OUT, { recursive: true });

const BASE = 'http://127.0.0.1:8085/';
const VP = { width: 412, height: 915 };
const SHOTS = [];

// --------------------------------------------------------------- Helpers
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

async function shot(page, name, label) {
  await page.waitForTimeout(800);
  await page.screenshot({ path: path.join(OUT, `${name}.png`) });
  SHOTS.push({ name, label });
  console.log('SHOT', name, '-', label);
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

// Indeks tab berdasarkan label yang mengandung `name` (label bisa berisi badge, mis. "2 Notifikasi").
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

// Klik tab berdasarkan indeks DOM (label bisa mengandung badge sehingga tak cocok exact).
async function clickTabIndex(page, name) {
  const idx = await tabIndex(page, name);
  if (idx < 0) return false;
  try {
    await page.locator('flt-semantics[role="tab"]').nth(idx).click({ timeout: 5000 });
    return true;
  } catch {
    return false;
  }
}

async function clickTab(page, name) {
  for (let i = 0; i < 8; i++) {
    if (await clickTabIndex(page, name)) {
      await page.waitForTimeout(3800);
      return true;
    }
    await enableSemantics(page);
    await page.waitForTimeout(800);
  }
  return false;
}

// Klik tab sambil memverifikasi penanda layar tujuan muncul.
async function gotoTab(page, name, marker) {
  for (let i = 0; i < 8; i++) {
    await clickTabIndex(page, name);
    await page.waitForTimeout(3500);
    if (!marker) return true;
    const ok = await page
      .evaluate((m) => document.body.innerText.includes(m), marker)
      .catch(() => false);
    if (ok) return true;
    await enableSemantics(page);
    await page.waitForTimeout(800);
  }
  console.log('!! tab', name, 'gagal mencapai penanda', marker);
  return false;
}

async function clickText(page, name, { exact = true } = {}) {
  for (let i = 0; i < 6; i++) {
    try {
      await page.getByRole('button', { name, exact }).first().click({ timeout: 4000 });
      await page.waitForTimeout(1400);
      return true;
    } catch {
      try {
        await page.locator('flt-semantics[flt-tappable]').filter({ hasText: name }).first().click({ timeout: 3500 });
        await page.waitForTimeout(1400);
        return true;
      } catch {
        await enableSemantics(page);
      }
    }
  }
  return false;
}

// Buka kartu laporan pertama yang mengandung kata kunci.
async function openLaporan(page, keyword) {
  const card = () =>
    page.locator('flt-semantics[flt-tappable]').filter({ hasText: keyword }).first();
  for (let i = 0; i < 8; i++) {
    try {
      await card().waitFor({ state: 'visible', timeout: 12000 });
    } catch {}
    const n = await card().count().catch(() => 0);
    if (n > 0) {
      try {
        await card().click({ timeout: 6000 });
        await page.waitForFunction(
          () => document.body.innerText.includes('Riwayat Status'),
          { timeout: 20000 },
        );
        return true;
      } catch {
        const ok = await page.evaluate(() => document.body.innerText.includes('Riwayat Status'));
        if (ok) return true;
        await goBack(page);
        await page.waitForTimeout(1500);
      }
    }
    await enableSemantics(page);
    await page.waitForTimeout(1200);
  }
  return false;
}

async function goBack(page) {
  for (let i = 0; i < 4; i++) {
    try {
      await page.getByRole('button', { name: /^(Back|Kembali|Buka menu navigasi)$/ }).first().click({ timeout: 2500 });
      await page.waitForTimeout(1600);
      return true;
    } catch {
      try {
        await page.goBack();
        await page.waitForTimeout(1600);
        return true;
      } catch {}
    }
  }
  return false;
}

async function newPage(browser) {
  const context = await browser.newContext({ viewport: VP, deviceScaleFactor: 2 });
  const page = await context.newPage();
  return { context, page };
}

// --------------------------------------------------------------- Skenario
(async () => {
  const browser = await chromium.launch();

  // Sesi 1: Splash, Registrasi, lalu Mahasiswa.
  {
    const { context, page } = await newPage(browser);
    await page.goto(BASE, { waitUntil: 'domcontentloaded', timeout: 60000 });

    // Tangkap splash: frame tepat sebelum layar login muncul.
    let splashIdx = -1;
    for (let i = 0; i < 40; i++) {
      await page.screenshot({ path: path.join(OUT, `_splash-${i}.png`) });
      const t = await page.evaluate(() => document.body.innerText).catch(() => '');
      if (t.includes('Selamat Datang')) { splashIdx = i - 1; break; }
      await page.waitForTimeout(150);
    }
    if (splashIdx < 0) splashIdx = 0;
    const src = path.join(OUT, `_splash-${splashIdx}.png`);
    if (fs.existsSync(src)) {
      fs.copyFileSync(src, path.join(OUT, '00-splash.png'));
      SHOTS.push({ name: '00-splash', label: 'Splash Screen (Layar Pembuka)' });
      console.log('SHOT 00-splash - Splash Screen (frame', splashIdx, ')');
    }

    await page.waitForTimeout(2500);
    await enableSemantics(page);
    await shot(page, '01-halaman-login', 'Halaman Login');

    // Registrasi.
    await clickText(page, 'Daftar Mahasiswa');
    await page.waitForTimeout(1500);
    await shot(page, '02-halaman-registrasi', 'Halaman Registrasi Mahasiswa');
    await goBack(page);

    // Login mahasiswa.
    await enableSemantics(page);
    await login(page, 'mahasiswa@campus.test');
    await waitText(page, 'Dashboard');
    await shot(page, '03-dashboard-mahasiswa', 'Dashboard Mahasiswa');

    await gotoTab(page, 'Laporan', 'Laporan Saya');
    await shot(page, '04-daftar-laporan-mahasiswa', 'Daftar Laporan (Laporan Saya)');

    if (await openLaporan(page, 'Lampu')) {
      await shot(page, '05-detail-laporan', 'Detail Laporan');
      await goBack(page);
    } else {
      console.log('!! detail laporan mahasiswa gagal');
    }

    if (await clickText(page, 'Buat Laporan')) {
      await page.waitForTimeout(2000);
      await shot(page, '06-form-buat-laporan', 'Form Buat Laporan');
      await goBack(page);
    }

    await gotoTab(page, 'Riwayat', 'Riwayat Pengaduan');
    await shot(page, '07-riwayat-pengaduan', 'Riwayat Pengaduan');

    await gotoTab(page, 'Notifikasi', 'Tandai semua dibaca');
    await shot(page, '08-notifikasi', 'Notifikasi');

    await gotoTab(page, 'Profil', 'Ubah Profil');
    await shot(page, '09-profil', 'Profil Pengguna');

    await context.close();
  }

  // Sesi 2: Admin.
  {
    const { context, page } = await newPage(browser);
    await page.goto(BASE, { waitUntil: 'load', timeout: 60000 });
    await page.waitForTimeout(6500);
    await enableSemantics(page);
    await login(page, 'admin@campus.test');
    await waitText(page, 'Dashboard');
    await shot(page, '10-dashboard-admin', 'Dashboard Admin');

    await gotoTab(page, 'Laporan', 'Semua Laporan');
    await shot(page, '11-semua-laporan-admin', 'Daftar Semua Laporan (Admin)');

    await gotoTab(page, 'Kelola', 'Kelola Data');
    await shot(page, '13-kelola-fasilitas', 'Kelola Data Fasilitas');
    if (await gotoTab(page, 'Kategori', 'Tambah Kategori')) {
      await shot(page, '14-kelola-kategori', 'Kelola Data Kategori Kerusakan');
    } else {
      console.log('!! tab kategori gagal');
    }

    await gotoTab(page, 'Notifikasi', 'Belum ada notifikasi');
    await shot(page, '15-notifikasi-admin', 'Notifikasi (Admin)');

    await gotoTab(page, 'Profil', 'Ubah Profil');
    await shot(page, '16-profil-admin', 'Profil Admin');

    // Terakhir: detail laporan & sheet verifikasi (modal dibiarkan terbuka).
    await gotoTab(page, 'Laporan', 'Semua Laporan');
    if (await openLaporan(page, 'Lampu')) {
      await shot(page, '12-detail-laporan-admin', 'Detail Laporan (Admin)');
      // Buka sheet verifikasi: utamakan tombol FilledButton di bawah.
      let opened = false;
      for (let i = 0; i < 5 && !opened; i++) {
        try {
          await page
            .locator('flt-semantics[flt-tappable]')
            .filter({ hasText: 'Verifikasi / Ubah Status' })
            .first()
            .click({ timeout: 5000 });
          opened = true;
        } catch {
          try {
            await page
              .locator('flt-semantics[flt-tappable]')
              .filter({ hasText: 'Verifikasi' })
              .first()
              .click({ timeout: 5000 });
            opened = true;
          } catch {
            await enableSemantics(page);
            await page.waitForTimeout(1000);
          }
        }
      }
      if (opened) {
        try {
          await page.waitForFunction(
            () => document.body.innerText.includes('Status Baru'),
            { timeout: 12000 },
          );
        } catch {}
        await page.waitForTimeout(1200);
        await page.screenshot({ path: path.join(OUT, '17-verifikasi-status.png') });
        SHOTS.push({ name: '17-verifikasi-status', label: 'Verifikasi & Ubah Status Laporan' });
        console.log('SHOT 17-verifikasi-status - Verifikasi & Ubah Status Laporan');
      } else {
        console.log('!! sheet verifikasi gagal dibuka');
      }
    } else {
      console.log('!! detail laporan admin gagal');
    }

    await context.close();
  }

  await browser.close();
  SHOTS.sort((a, b) => a.name.localeCompare(b.name));
  fs.writeFileSync(path.join(OUT, 'index.json'), JSON.stringify(SHOTS, null, 2));
  console.log('DONE. Total', SHOTS.length, 'screenshot.');
})();
