// Probe 2: mengaktifkan semantics lewat dispatch event langsung.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });
  const page = await context.newPage();
  await page.goto('http://127.0.0.1:8085/', { waitUntil: 'load', timeout: 60000 });
  await page.waitForTimeout(8000);

  const enabled = await page.evaluate(() => {
    const ph = document.querySelector('flt-semantics-placeholder');
    if (!ph) return 'no-placeholder';
    ph.click();
    return 'clicked';
  });
  console.log('placeholder action:', enabled);
  await page.waitForTimeout(3000);

  const info = await page.evaluate(() => {
    const host = document.querySelector('flt-semantics-host');
    const labels = Array.from(document.querySelectorAll('[aria-label]')).map((el) => el.getAttribute('aria-label'));
    const roles = Array.from(document.querySelectorAll('[role]')).map((el) => el.getAttribute('role') + ' :: ' + (el.getAttribute('aria-label') || el.textContent || '').slice(0, 40));
    return {
      hostHtmlLen: host ? host.innerHTML.length : -1,
      labels: labels.slice(0, 80),
      roles: roles.slice(0, 80),
      inputs: document.querySelectorAll('input,textarea').length,
      editable: document.querySelectorAll('[contenteditable="true"]').length,
    };
  });
  console.log('hostHtmlLen:', info.hostHtmlLen);
  console.log('inputs:', info.inputs, 'editable:', info.editable);
  console.log('labels:', JSON.stringify(info.labels));
  console.log('roles:', JSON.stringify(info.roles, null, 1));

  const hostHtml = await page.evaluate(() => (document.querySelector('flt-semantics-host') || {}).innerHTML || '');
  console.log('=== HOST HTML (first 3000) ===');
  console.log(hostHtml.slice(0, 3000));

  await page.screenshot({ path: 'shots/probe2.png' });
  await browser.close();
})();
