import { chromium } from 'playwright';
import { mkdirSync } from 'fs';

const BASE = 'http://localhost:8080';

const SCREENS = [
  { name: 'login',               route: '/#/login' },
  { name: 'signup',              route: '/#/signup' },
  { name: 'forgot_password',     route: '/#/forgot-password' },
  { name: 'enter_otp',           route: '/#/enter-otp' },
  { name: 'create_new_password', route: '/#/create-new-password' },
  { name: 'home',                route: '/#/home' },
  { name: 'notification',        route: '/#/notification' },
  { name: 'shoot_location',      route: '/#/shoot-location' },
];

const VIEWPORTS = [
  { label: 'desktop', width: 1280, height: 800 },
  { label: 'mobile',  width: 390,  height: 844 },
];

const OUT = 'screenshots';
mkdirSync(OUT, { recursive: true });

const browser = await chromium.launch({ headless: true });

for (const vp of VIEWPORTS) {
  const ctx = await browser.newContext({
    viewport: { width: vp.width, height: vp.height },
    deviceScaleFactor: vp.label === 'mobile' ? 2 : 1,
  });
  const page = await ctx.newPage();

  for (const screen of SCREENS) {
    await page.goto(`${BASE}${screen.route}`, { waitUntil: 'networkidle', timeout: 20000 });
    // Give Flutter a moment to render
    await page.waitForTimeout(1500);
    const file = `${OUT}/${vp.label}_${screen.name}.png`;
    await page.screenshot({ path: file, fullPage: false });
    console.log(`Saved: ${file}`);
  }

  await ctx.close();
}

await browser.close();
console.log('Done.');
