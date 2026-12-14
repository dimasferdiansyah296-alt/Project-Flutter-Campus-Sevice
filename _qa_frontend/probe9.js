// Probe 9: dump isi daftar laporan setelah API sehat.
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
  await email.click(); await email.pressSequentially('mahasiswa@campus.test', { delay: 18 });
  const pass = page.locator('input[aria-label="Kata Sandi"]').first();
  await pass.click(); await pass.pressSequentially('password', { delay: 18 });
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: 'Masuk', exact: true }).click();
  await page.waitForTimeout(6000);
  await enableSemantics();

  await page.getByRole('tab', { name: 'Laporan', exact: true }).click({ timeout: 8000 });
  await page.waitForTimeout(4000);

  console.log('BODY:', await page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(0, 900)));

  const tappable = await page.evaluate(() => {
    const out = [];
    document.querySelectorAll('[flt-tappable]').forEach((el) => {
      out.push(`tappable: role="${el.getAttribute('role')}" aria="${(el.getAttribute('aria-label')||'').slice(0,30)}" text="${(el.textContent||'').replace(/\s+/g,' ').trim().slice(0,90)}"`);
    });
    return out;
  });
  console.log('--- TAPPABLE ---');
  console.log(tappable.join('\n'));

  const roles = await page.evaluate(() => {
    const out = [];
    document.querySelectorAll('[role]').forEach((el) => {
      out.push(`role="${el.getAttribute('role')}" text="${(el.textContent||'').replace(/\s+/g,' ').trim().slice(0,80)}"`);
    });
    return out;
  });
  console.log('--- ROLES ---');
  console.log(roles.join('\n'));

  await page.screenshot({ path: 'shots/probe9.png' });
  await browser.close();
})();
