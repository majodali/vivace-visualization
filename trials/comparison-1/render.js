// node render.js picture.svg picture.png : draws an SVG file as a PNG, 1000 by 700.
const { chromium } = require('playwright'), fs = require('fs');
(async () => {
  const [svg, png] = process.argv.slice(2), browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1000, height: 700 }, deviceScaleFactor: 2 });
  await page.setContent('<body style="margin:0;background:white">' + fs.readFileSync(svg, 'utf8').replace(/<\?xml[^>]*>/, '') + '</body>');
  await page.screenshot({ path: png });
  await browser.close();
})().catch(e => { console.error(e.message); process.exit(1) });
