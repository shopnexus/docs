// Slide 18's evidence: the live guest Home on a computer and on a phone, and
// where "Tạo tài khoản test" sits in each shot (s18-marks.json, as % of the shot).
import { writeFileSync } from 'node:fs';
import { chromium, CHROME } from './video/src/pw.mjs';

const OUT = new URL('./evidence/', import.meta.url).pathname;
const SHOTS = [
  ['s18-web', { viewport: { width: 1280, height: 800 }, deviceScaleFactor: 2 }],
  ['s18-phone', { viewport: { width: 412, height: 915 }, deviceScaleFactor: 2.5, isMobile: true, hasTouch: true }],
];
const b = await chromium.launch({ executablePath: CHROME });
const marks = {};
for (const [name, opt] of SHOTS) {
  const ctx = await b.newContext({ ...opt, locale: 'vi-VN' });
  const p = await ctx.newPage();
  await p.goto('https://shopnexus.id.vn/', { waitUntil: 'networkidle' });
  await p.waitForTimeout(2500);
  const { width, height } = opt.viewport;
  marks[name] = await p.evaluate(([w, h]) => {
    const btn = [...document.querySelectorAll('button')].find(e => /Tạo tài khoản test/.test(e.textContent) && e.getBoundingClientRect().width > 0);
    const r = btn.getBoundingClientRect(), pc = (v, of) => +(v / of * 100).toFixed(2);
    return { x: pc(r.x, w), y: pc(r.y, h), w: pc(r.width, w), h: pc(r.height, h) };
  }, [width, height]);
  await p.screenshot({ path: OUT + name + '.png' });
  await ctx.close();
}
await b.close();
writeFileSync(OUT + 's18-marks.json', JSON.stringify(marks, null, 2) + '\n');
console.log(marks);
