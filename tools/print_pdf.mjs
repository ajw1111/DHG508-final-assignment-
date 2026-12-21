// Print an HTML file to A4 PDF with the page box the CSS asks for.
//   node tools/print_pdf.mjs input.html output.pdf
import { chromium } from '@playwright/test';

const [, , input, output] = process.argv;
const browser = await chromium.launch();
const page = await browser.newPage();
await page.goto('file://' + input, { waitUntil: 'load' });
await page.waitForTimeout(300);
await page.pdf({
  path: output,
  format: 'A4',
  printBackground: true,
  preferCSSPageSize: true,
  margin: { top: '0', right: '0', bottom: '0', left: '0' },
});
await browser.close();
