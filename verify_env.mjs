// Playwright-based verification of TerraSync env data cards
import { chromium } from 'playwright';

const CDP_PORT = 59866;

async function main() {
  console.log('[verify] Connecting to existing Chrome via CDP...');

  // Connect to the existing Chrome browser
  const browser = await chromium.connectOverCDP(`http://127.0.0.1:${CDP_PORT}`);
  const contexts = browser.contexts();
  console.log(`[verify] Contexts: ${contexts.length}`);

  const ctx = contexts[0];
  const pages = ctx.pages();
  console.log(`[verify] Pages: ${pages.length}`);

  let page = pages[0];
  if (!page) {
    console.error('[verify] No page found!');
    process.exit(1);
  }

  const url = page.url();
  console.log(`[verify] Current URL: ${url}`);

  // Take screenshot of current state
  await page.screenshot({ path: 'verify_01_current.png', fullPage: false });
  console.log('[verify] Screenshot: verify_01_current.png');

  // Wait for app to be fully rendered
  await page.waitForTimeout(2000);
  await page.screenshot({ path: 'verify_02_ready.png' });

  // Collect console logs during the test
  const consoleLogs = [];
  page.on('console', msg => {
    const text = msg.text();
    if (text.includes('ClimateService') || text.includes('SoilService') ||
        text.includes('TopoService') || text.includes('EnvService') ||
        text.includes('Supabase') || text.includes('Error') || text.includes('error')) {
      consoleLogs.push(`[${msg.type()}] ${text}`);
      console.log(`  CONSOLE: [${msg.type()}] ${text}`);
    }
  });

  // Check if we're on home screen
  if (url.includes('#/home') || url.includes('home')) {
    console.log('[verify] On home screen - looking for + button or navigation to parcels...');
    await page.screenshot({ path: 'verify_03_home.png' });

    // Try to find and click the new parcel button (FAB or bottom nav)
    // Flutter renders as canvas, so we need to find clickable elements
    const allElements = await page.evaluate(() => {
      const els = document.querySelectorAll('*');
      const relevant = [];
      for (const el of els) {
        if (el.getAttribute('flt-semantics-role') || el.getAttribute('aria-label') || el.getAttribute('role')) {
          relevant.push({
            tag: el.tagName,
            role: el.getAttribute('flt-semantics-role') || el.getAttribute('role'),
            label: el.getAttribute('aria-label') || el.textContent?.trim().substring(0, 50),
            rect: el.getBoundingClientRect ? JSON.stringify(el.getBoundingClientRect()) : 'n/a'
          });
        }
      }
      return relevant.slice(0, 50);
    });
    console.log('[verify] Semantic elements found:', JSON.stringify(allElements, null, 2));
  }

  // Navigate directly to the app URL with new parcel route
  console.log('[verify] Navigating to new parcel route...');
  await page.goto(`http://localhost:51405/#/new-parcel`, { waitUntil: 'networkidle' });
  await page.waitForTimeout(3000);
  await page.screenshot({ path: 'verify_04_new_parcel.png' });
  console.log('[verify] Screenshot: verify_04_new_parcel.png');

  // Get current URL
  const url2 = page.url();
  console.log(`[verify] URL after nav: ${url2}`);

  // Get all semantic elements
  const elems = await page.evaluate(() => {
    const els = document.querySelectorAll('[flt-semantics-identifier], [aria-label], [role]');
    return Array.from(els).slice(0, 30).map(el => ({
      tag: el.tagName,
      role: el.getAttribute('role'),
      label: el.getAttribute('aria-label'),
      text: el.textContent?.trim().substring(0, 60)
    }));
  });
  console.log('[verify] Elements:', JSON.stringify(elems, null, 2));

  // Since Flutter web uses a canvas, try clicking on the map area to place a pin
  // Then fill in parcel name and submit
  const viewport = page.viewportSize();
  console.log('[verify] Viewport:', JSON.stringify(viewport));

  // Take screenshot
  await page.screenshot({ path: 'verify_05_final.png', fullPage: true });

  console.log('\n[verify] Console logs captured:');
  consoleLogs.forEach(l => console.log(' ', l));

  await browser.close();
  console.log('[verify] Done');
}

main().catch(e => {
  console.error('[verify] Error:', e.message);
  process.exit(1);
});
