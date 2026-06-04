// Drive Flutter app to check env data cards on parcel detail
import { chromium } from 'playwright';

const CDP_PORT = 59866;

async function sleep(ms) { return new Promise(r => setTimeout(r, ms)); }

async function main() {
  const browser = await chromium.connectOverCDP(`http://127.0.0.1:${CDP_PORT}`);
  const ctx = browser.contexts()[0];
  let page = ctx.pages()[0];

  // Collect all console output
  const logs = [];
  page.on('console', msg => {
    const t = msg.text();
    logs.push(`[${msg.type()}] ${t}`);
  });

  console.log('Current URL:', page.url());

  // Navigate to home page if not there
  if (!page.url().includes('home')) {
    await page.evaluate(() => { window.history.pushState(null, '', '/#/home'); window.location.reload(); });
    await sleep(3000);
  }

  // Take screenshot of home screen
  await page.screenshot({ path: 'check_01_home.png' });
  console.log('Home screenshot taken');

  // Get viewport dimensions
  const viewport = await page.evaluate(() => ({ w: window.innerWidth, h: window.innerHeight }));
  console.log('Viewport:', JSON.stringify(viewport));

  // The "Test parcelles" card appears at approximately x=120, y=465 based on the screenshot
  // Flutter renders at the canvas level, so we click on the pixel coordinates
  // From the screenshot: parcel card is at roughly center-left of the screen
  // The screenshot showed the card at ~x=120, y=465 in the 940x1219 screenshot
  // Actual screen: we need to scale to actual viewport

  // First, try clicking at the parcel card location (approximately)
  const clickX = Math.round(viewport.w * 0.13); // ~120/940 * viewport.w
  const clickY = Math.round(viewport.h * 0.38); // ~465/1219 * viewport.h

  console.log(`Clicking parcel card at (${clickX}, ${clickY})`);
  await page.mouse.click(clickX, clickY);
  await sleep(3000);

  await page.screenshot({ path: 'check_02_after_click.png' });
  console.log('After click screenshot taken, URL:', page.url());

  // Wait for env data to potentially load
  await sleep(5000);
  await page.screenshot({ path: 'check_03_env_data.png' });

  // Scroll down to see env data section
  await page.mouse.wheel(0, 500);
  await sleep(1000);
  await page.screenshot({ path: 'check_04_scrolled.png' });

  // Print relevant console logs
  const serviceLog = logs.filter(l =>
    l.includes('ClimateService') || l.includes('SoilService') ||
    l.includes('TopoService') || l.includes('EnvService') ||
    l.includes('[log]')
  );
  console.log('\n=== Service Logs ===');
  serviceLog.slice(-30).forEach(l => console.log(l));

  await browser.close();
}

main().catch(e => { console.error('Error:', e.message); process.exit(1); });
