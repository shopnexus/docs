// Slide 11's evidence: for each AI feature, what the user gives (in) and what AI returns (out),
// shot at 3x from the app mockups. Also writes where the matching words sit (ai-marks.json).
import { writeFileSync } from 'node:fs';
import { chromium, CHROME } from './video/src/pw.mjs';
const M = 'file:///home/beanbocchi/shopnexus/clients/app-android/.superdesign/mockups/';

// The listing text: only what the photos show (the mockup's "phone case" is not in them).
const DESC = 'iPhone 11 màu trắng, mặt lưng kính, cụm 2 camera sau.';
const PAGES = [
  ['sell-live.html#filled', 4000, (desc) => {
    const ta = document.querySelector('textarea');
    ta.value = desc;
    for (const el of document.querySelectorAll('span,p,div')) {
      if (el.children.length === 0 && el.textContent.trim() === '77/1500') el.textContent = ta.value.length + '/1500';
    }
  }, [
    // the cover photo's camera bump, in page px
    ['ai-sell-in', { x: 16, y: 88, width: 274, height: 216 }, [{ box: { x: 23, y: 117, width: 38, height: 50 } }]],
    ['ai-sell-out', { x: 0, y: 330, width: 412, height: 296 }, [{ text: 'cụm 2 camera sau' }]],
  ]],
  ['search.html', 2000, null, [
    ['ai-search-in', { x: 16, y: 32, width: 380, height: 48 }, [{ text: 'dưới 3 triệu' }]],
    ['ai-search-out', { x: 0, y: 82, width: 412, height: 350 }, [{ text: 'Dưới 3 tr', el: 'button' }]],
  ]],
  ['chat-scam.html', 1500, null, [
    ['ai-scam-in', { x: 12, y: 531, width: 312, height: 124 }, [{ text: 'chuyển cọc 500k qua số tài khoản' }]],
  ]],
  ['chat-scam.html', 1500, () => {
    // square, undimmed edges: the slide frames the sheet itself
    const st = document.createElement('style');
    st.textContent = '#scam-sheet{border-radius:0!important}#scam-sheet::backdrop{background:none}';
    document.head.append(st);
    document.getElementById('scam-sheet').showModal(); document.activeElement.blur();
  }, [
    ['ai-scam-out', 'sheet', [{ text: 'Đòi chuyển cọc ngoài app' }]],
  ]],
];

// Rects (page px) of a phrase: a text node's range, a field's text through a mirror, or an element.
function find({ text, el, box }) {
  if (box) return [box];
  if (el) {
    const e = [...document.querySelectorAll(el)].find(n => n.textContent.includes(text));
    const r = e.getBoundingClientRect();
    return [{ x: r.x, y: r.y, width: r.width, height: r.height }];
  }
  const rects = (range) => [...range.getClientRects()].map(r => ({ x: r.x, y: r.y, width: r.width, height: r.height }));
  const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
  for (let n; (n = w.nextNode());) {
    const i = n.data.indexOf(text);
    if (i < 0 || !n.parentElement.getClientRects().length) continue;
    const r = document.createRange(); r.setStart(n, i); r.setEnd(n, i + text.length);
    return rects(r);
  }
  for (const f of document.querySelectorAll('input,textarea')) {
    const i = f.value.indexOf(text);
    if (i < 0 || !f.getClientRects().length) continue;
    const cs = getComputedStyle(f), b = f.getBoundingClientRect(), m = document.createElement('div');
    for (const p of ['font', 'letterSpacing', 'lineHeight', 'paddingTop', 'paddingRight', 'paddingBottom', 'paddingLeft',
      'borderTopWidth', 'borderLeftWidth', 'boxSizing', 'textIndent']) m.style[p] = cs[p];
    Object.assign(m.style, { position: 'fixed', left: b.x + 'px', top: b.y + 'px', width: b.width + 'px', visibility: 'hidden',
      whiteSpace: f.tagName === 'TEXTAREA' ? 'pre-wrap' : 'pre', overflowWrap: 'break-word', borderStyle: 'solid', borderColor: 'transparent' });
    const s = document.createElement('span'); s.textContent = text;
    m.append(f.value.slice(0, i), s, f.value.slice(i + text.length));
    document.body.append(m);
    const out = [...s.getClientRects()].map(r => ({ x: r.x, y: r.y, width: r.width, height: r.height }));
    m.remove();
    return out;
  }
  throw new Error('not found: ' + text);
}

const marks = {};
const b = await chromium.launch({ executablePath: CHROME });
for (const [page, wait, prep, shots] of PAGES) {
  const p = await b.newPage({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 3, colorScheme: 'light' });
  await p.goto(M + page);
  await p.evaluate(() => document.documentElement.removeAttribute('data-theme'));
  await p.waitForTimeout(wait);
  if (prep) { await p.evaluate(prep, DESC); await p.waitForTimeout(600); }
  for (const [out, clip0, want] of shots) {
    const clip = clip0 === 'sheet'
      ? await p.evaluate(() => {
        // the sheet down to its list, without the buttons
        const s = document.getElementById('scam-sheet').getBoundingClientRect(), u = document.querySelector('#scam-sheet ul').getBoundingClientRect();
        return { x: s.x, y: s.y, width: s.width, height: u.bottom - s.y + 12 };
      })
      : clip0;
    const found = [];
    // a lone space at a line end gives a sliver rect; drop it
    for (const w of want) found.push(...(await p.evaluate(find, w)).filter(r => r.width > 6));
    marks[out] = { w: clip.width, h: clip.height,
      marks: found.map(r => [r.x - clip.x, r.y - clip.y, r.width, r.height].map(v => Math.round(v * 10) / 10)) };
    await p.screenshot({ path: `evidence/${out}.png`, clip });
  }
  await p.close();
}
await b.close();
writeFileSync('evidence/ai-marks.json', JSON.stringify(marks, null, 1) + '\n');
console.log(marks);
