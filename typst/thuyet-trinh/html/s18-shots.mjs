// Slide 18's evidence: the top of the live guest Home on a phone, down to the
// "Tạo tài khoản test" card, and where its button sits (s18-marks.json, % of the shot).
import { writeFileSync } from 'node:fs';
import { chromium, CHROME } from './video/src/pw.mjs';

const OUT = new URL('./evidence/', import.meta.url).pathname;
const W = 412, H = 240; // the slide's box is 412:240
const b = await chromium.launch({ executablePath: CHROME });
const ctx = await b.newContext({ viewport: { width: W, height: 915 }, deviceScaleFactor: 2.5, isMobile: true, hasTouch: true, locale: 'vi-VN' });
const p = await ctx.newPage();
await p.goto('https://shopnexus.id.vn/', { waitUntil: 'networkidle' });
await p.waitForTimeout(2500);
// the shot ends just under the card, so the category row shows above it
const { mark, top } = await p.evaluate(([w, h]) => {
  const btn = [...document.querySelectorAll('button')].find(e => /Tạo tài khoản test/.test(e.textContent) && e.getBoundingClientRect().width > 0);
  const r = btn.getBoundingClientRect(), card = btn.closest('section').getBoundingClientRect();
  const top = Math.max(0, card.bottom + 14 - h), pc = (v, of) => +(v / of * 100).toFixed(2);
  return { top, mark: { x: pc(r.x, w), y: pc(r.y - top, h), w: pc(r.width, w), h: pc(r.height, h) } };
}, [W, H]);
await p.screenshot({ path: OUT + 's18-phone.png', clip: { x: 0, y: top, width: W, height: H } });
await b.close();
writeFileSync(OUT + 's18-marks.json', JSON.stringify({ 's18-phone': mark }, null, 2) + '\n');
console.log(mark);
