// Skrip probe: memeriksa struktur DOM aplikasi Flutter web.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({
    viewport: { width: 412, height: 915 },
    deviceScaleFactor: 2,
  });
  const page = await context.newPage();
  page.on('console', (m) => console.log('[console]', m.type(), m.text()));
  page.on('pageerror', (e) => console.log('[pageerror]', e.message));

  await page.goto('http://127.0.0.1:8085/', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(9000);

  const bodyHtml = await page.evaluate(() => document.body.innerHTML);
  console.log('=== BODY LENGTH ===', bodyHtml.length);
  console.log('=== BODY (first 2500) ===');
  console.log(bodyHtml.slice(0, 2500));

  const hasPlaceholder = await page.locator('flt-semantics-placeholder').count();
  console.log('=== flt-semantics-placeholder count ===', hasPlaceholder);
  if (hasPlaceholder > 0) {
    try {
      await page.locator('flt-semantics-placeholder').first().click({ timeout: 5000 });
      console.log('clicked placeholder');
    } catch (e) {
      console.log('click failed:', e.message);
      await page.mouse.click(5, 5);
      console.log('clicked at 5,5');
    }
    await page.waitForTimeout(2500);
    const html2 = await page.evaluate(() => document.body.innerHTML);
    console.log('=== AFTER SEMANTICS (first 4000) ===');
    console.log(html2.slice(0, 4000));
    const inputs = await page.locator('input, textarea').count();
    console.log('=== input/textarea count ===', inputs);
    const labels = await page.evaluate(() =>
      Array.from(document.querySelectorAll('[aria-label]')).map((el) => el.getAttribute('aria-label')).slice(0, 60)
    );
    console.log('=== aria-labels ===', JSON.stringify(labels));
  }

  await page.screenshot({ path: 'shots/probe.png' });
  console.log('probe screenshot saved');
  await browser.close();
})();
