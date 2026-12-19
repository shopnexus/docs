// Compose a recorded session into a 1920x1080 H.264 clip.
// node compose.mjs <config.json>
// config: { raw, out, layout: 'dual'|'single', labels: {pane: [role, name]}, demo, title?, steps?, total? , step0? }
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { chromium, CHROME } from './pw.mjs';

const cfg = JSON.parse(fs.readFileSync(process.argv[2]));
const tl = JSON.parse(fs.readFileSync(path.join(cfg.raw, 'timeline.json')));
// Fast-forward: 'ff' events (on/off) mark waits, such as an agent thinking; they play at SPEED x
// with a badge, and everything after them moves earlier.
const SPEED = cfg.ffSpeed || 4; const ffWin = [];
{
  const segs = []; let on = null;
  for (const e of tl.events.filter((x) => x.type === 'ff')) {
    if (e.on && on === null) on = e.t; else if (!e.on && on !== null) { segs.push([on, e.t]); on = null; }
  }
  if (on !== null) segs.push([on, tl.end]);
  const remap = (t) => segs.reduce((o, [a, b]) => (t > a ? o - (Math.min(t, b) - a) * (1 - 1 / SPEED) : o), t);
  for (const [a, b] of segs) ffWin.push([remap(a) / 1000, remap(b) / 1000]);
  tl.events.forEach((e) => { e.t = remap(e.t); });
  for (const p of Object.values(tl.panes)) p.frames.forEach((f) => { f.t = remap(f.t); });
  tl.end = remap(tl.end);
}
const work = path.join(cfg.raw, 'compose'); fs.rmSync(work, { recursive: true, force: true }); fs.mkdirSync(work, { recursive: true });
const FONTS = '/home/beanbocchi/shopnexus/docs/typst/common/fonts';
const FPS = 30;
const ff = (args) => execFileSync('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y', ...args], { stdio: 'inherit' });

// Layout ----------------------------------------------------------------------
const TOP = 60, BAND_Y = 912, BAND_H = 1080 - BAND_Y;
const names = Object.keys(tl.panes);
const boxes = {};
if (cfg.layout === 'dual') {
  boxes[names[0]] = { x: 20, y: TOP, w: 930, h: 840 };
  boxes[names[1]] = { x: 970, y: TOP, w: 930, h: 840 };
} else {
  const p = tl.panes[names[0]]; const w = Math.round(p.width * p.dpr) & ~1, h = Math.round(p.height * p.dpr) & ~1;
  boxes[names[0]] = { x: Math.round((1920 - w) / 2), y: TOP, w, h };
}

const font = (f, w) => `@font-face{font-family:BVP;src:url(data:font/ttf;base64,${fs.readFileSync(`${FONTS}/BeVietnamPro-${f}.ttf`).toString('base64')});font-weight:${w}}`;
const css = `${font('Regular', 400)}${font('Medium', 500)}${font('SemiBold', 600)}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:1920px;height:1080px;background:transparent;font-family:BVP;color:#14211e;-webkit-font-smoothing:antialiased}
:root{--teal:#0B6B5D;--mint:#DDF0EA;--paper:#F7F6F2;--ink:#14211e;--muted:#5d6b67}`;

const browser = await chromium.launch({ executablePath: CHROME });
const page = await browser.newPage({ viewport: { width: 1920, height: 1080 } });
async function render(html, file, clip) {
  await page.setContent(`<!doctype html><meta charset=utf-8><style>${css}</style>${html}`);
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({ path: file, omitBackground: true, clip });
}
const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');

// Background: paper, pane shadows, role labels.
const labelHtml = Object.entries(cfg.labels || {}).map(([pn, [role, name]]) => {
  const b = boxes[pn];
  return `<div style="position:absolute;left:${b.x + 4}px;top:14px;display:flex;align-items:center;gap:12px;font-size:22px">
    <span style="background:var(--teal);color:#fff;font-weight:600;padding:5px 16px;border-radius:999px">${esc(role)}</span>
    <span style="font-weight:500;color:var(--ink)">${esc(name)}</span></div>`;
}).join('');
const paneShadow = '';
await render(`<div style="position:absolute;inset:0;background:var(--paper)">${paneShadow}${labelHtml}</div>`, `${work}/bg.png`);

// Foreground: rounded corners, hairline and soft shadow around the panes.
const masks = Object.values(boxes).map((b) => `<div style="position:absolute;left:${b.x}px;top:${b.y}px;width:${b.w}px;height:${b.h}px;border-radius:18px;
  box-shadow:0 0 0 1px rgba(11,60,52,.14),0 0 0 10px var(--paper),0 16px 36px 8px rgba(11,60,52,.12)"></div>`).join('');
await render(`<div style="position:absolute;inset:0;overflow:hidden">${masks}</div>`, `${work}/fg.png`);
// Badge shown while a wait plays fast, top right of the first pane.
const fb = boxes[names[0]];
await render(`<div style="position:absolute;left:${fb.x + fb.w - 196}px;top:${fb.y + 18}px;display:flex;align-items:center;gap:10px;
  background:rgba(16,32,28,.82);color:#fff;font-size:24px;font-weight:600;padding:8px 18px 8px 14px;border-radius:999px">
  <svg width="30" height="20" viewBox="0 0 30 20"><path d="M1 1l13 9-13 9zM15 1l13 9-13 9z" fill="#9BE3CF"/></svg>Tua ×${SPEED}</div>`, `${work}/ff.png`);

// Bands: one per caption, with the current step.
const steps = cfg.steps; const total = cfg.total || steps?.length || 5;
let step = null; const caps = [];
for (const e of tl.events) {
  if (e.type === 'step') step = e;
  if (e.type === 'cap') caps.push({ t: e.t / 1000, text: e.text, step });
}
const endT = tl.end / 1000;
caps.forEach((c, i) => { c.until = i + 1 < caps.length ? caps[i + 1].t : endT; });
for (const [i, c] of caps.entries()) {
  const n = c.step?.n || 0;
  const prog = Array.from({ length: total }, (_, k) => `<span style="width:46px;height:8px;border-radius:4px;background:${k < n ? 'var(--teal)' : '#cfe3dc'}"></span>`).join('');
  const html = `<div style="position:absolute;left:0;top:${BAND_Y}px;width:1920px;height:${BAND_H}px;background:var(--paper);padding:20px 28px 0 24px">
    <div style="display:flex;align-items:center;gap:16px">
      <span style="display:inline-flex;align-items:center;gap:10px;background:var(--mint);color:var(--teal);font-weight:600;font-size:22px;padding:6px 18px 6px 8px;border-radius:999px">
        <span style="width:32px;height:32px;border-radius:50%;background:var(--teal);color:#fff;display:grid;place-items:center;font-size:19px">${n}</span>Bước ${n}/${total}</span>
      <span style="font-size:24px;font-weight:600;color:var(--teal)">${esc(c.step?.title || '')}</span>
      <span style="flex:1"></span>
      <span style="display:flex;gap:8px;align-items:center">${prog}</span>
      <span style="font-size:20px;color:var(--muted);margin-left:18px">${esc(cfg.demo)}</span>
    </div>
    <div style="margin-top:16px;font-size:36px;font-weight:500;line-height:1.3;color:var(--ink)">${esc(c.text)}</div></div>`;
  c.file = `${work}/band-${String(i).padStart(2, '0')}.png`;
  await render(html, c.file, { x: 0, y: BAND_Y, width: 1920, height: BAND_H });
}

// Title card.
if (cfg.title) {
  const list = (steps || []).map((s, k) => `<li style="display:flex;gap:18px;align-items:center;font-size:30px;font-weight:500">
    <span style="width:46px;height:46px;border-radius:50%;background:var(--mint);color:var(--teal);font-weight:600;display:grid;place-items:center;font-size:24px">${k + 1}</span>${esc(s)}</li>`).join('');
  await render(`<div style="position:absolute;inset:0;background:var(--paper);display:flex;flex-direction:column;justify-content:center;padding:0 200px">
    <div style="font-size:30px;font-weight:600;color:var(--teal);letter-spacing:.04em">${esc(cfg.title[0])}</div>
    <div style="font-size:84px;font-weight:600;line-height:1.15;margin-top:10px">${esc(cfg.title[1])}</div>
    <div style="width:120px;height:8px;border-radius:4px;background:var(--teal);margin:36px 0 44px"></div>
    <ol style="list-style:none;display:flex;flex-direction:column;gap:20px">${list}</ol>
    <div style="position:absolute;left:200px;bottom:70px;font-size:22px;color:var(--muted)">${esc(cfg.footnote || '')}</div></div>`, `${work}/title.png`);
}
await browser.close();

// Pane videos from screencast frames (variable timing -> CFR).
for (const pn of names) {
  const p = tl.panes[pn]; const fr = p.frames; const b = boxes[pn];
  let list = 'ffconcat version 1.0\n';
  fr.forEach((f, i) => {
    const t0 = i === 0 ? 0 : f.t; const t1 = i + 1 < fr.length ? fr[i + 1].t : tl.end;
    list += `file '${path.resolve(cfg.raw, pn, f.file)}'\nduration ${Math.max(0.001, (t1 - t0) / 1000).toFixed(3)}\n`;
  });
  list += `file '${path.resolve(cfg.raw, pn, fr.at(-1).file)}'\n`;
  fs.writeFileSync(`${work}/${pn}.txt`, list);
  ff(['-f', 'concat', '-safe', '0', '-i', `${work}/${pn}.txt`, '-vf', `scale=${b.w}:${b.h}:flags=lanczos,fps=${FPS},format=yuv420p`, '-t', endT.toFixed(3), '-c:v', 'libx264', '-crf', '12', '-preset', 'fast', `${work}/${pn}.mp4`]);
}

// Composite.
const inputs = ['-loop', '1', '-framerate', String(FPS), '-t', endT.toFixed(3), '-i', `${work}/bg.png`];
for (const pn of names) inputs.push('-i', `${work}/${pn}.mp4`);
inputs.push('-loop', '1', '-framerate', String(FPS), '-t', endT.toFixed(3), '-i', `${work}/fg.png`);
const bandBase = 2 + names.length;
for (const c of caps) inputs.push('-loop', '1', '-framerate', String(FPS), '-t', (c.until - c.t + 0.3).toFixed(3), '-i', c.file);
let fc = '', last = '0:v';
names.forEach((pn, i) => { const b = boxes[pn]; fc += `[${last}][${i + 1}:v]overlay=${b.x}:${b.y}:eof_action=repeat[v${i}];`; last = `v${i}`; });
fc += `[${last}][${1 + names.length}:v]overlay=0:0[vf];`; last = 'vf';
caps.forEach((c, i) => {
  fc += `[${bandBase + i}:v]format=rgba,fade=t=in:st=0:d=0.3:alpha=1,setpts=PTS-STARTPTS+${c.t.toFixed(3)}/TB[b${i}];`;
  fc += `[${last}][b${i}]overlay=0:${BAND_Y}:eof_action=pass[c${i}];`; last = `c${i}`;
});
if (ffWin.length) {
  inputs.push('-loop', '1', '-framerate', String(FPS), '-t', endT.toFixed(3), '-i', `${work}/ff.png`);
  const on = ffWin.map(([a, b]) => `between(t,${a.toFixed(3)},${b.toFixed(3)})`).join('+');
  fc += `[${last}][${bandBase + caps.length}:v]overlay=0:0:enable='${on}'[ffo];`; last = 'ffo';
}
fc += `[${last}]format=yuv420p[main]`;
ff([...inputs, '-filter_complex', fc, '-map', '[main]', '-r', String(FPS), '-c:v', 'libx264', '-crf', '14', '-preset', 'medium', `${work}/main.mp4`]);

// Title card + main (+ fade out) -> out.
const TITLE = 4.5, XF = 0.6;
if (cfg.title) {
  ff(['-loop', '1', '-framerate', String(FPS), '-t', String(TITLE), '-i', `${work}/title.png`, '-i', `${work}/main.mp4`, '-filter_complex',
    `[0:v]format=yuv420p,fps=${FPS},settb=1/${FPS},fade=t=in:st=0:d=0.5[t];[1:v]fps=${FPS},settb=1/${FPS}[m];[t][m]xfade=transition=fade:duration=${XF}:offset=${TITLE - XF},fade=t=out:st=${(TITLE - XF + endT - 0.8).toFixed(3)}:d=0.8,scale=out_range=limited,format=yuv420p[o]`,
    '-map', '[o]', '-r', String(FPS), '-c:v', 'libx264', '-crf', '18', '-preset', 'slow', '-profile:v', 'high', '-pix_fmt', 'yuv420p', '-color_range', 'tv', '-movflags', '+faststart', cfg.out]);
} else {
  fs.copyFileSync(`${work}/main.mp4`, cfg.out);
}
const offset = cfg.title ? TITLE - XF : 0;
const stamps = tl.events.filter((e) => e.type === 'step').map((e) => ({ n: e.n, title: e.title, at: +(e.t / 1000 + offset).toFixed(1) }));
fs.writeFileSync(cfg.out.replace(/\.mp4$/, '.steps.json'), JSON.stringify({ offset, stamps, caps: caps.map((c) => ({ at: +(c.t + offset).toFixed(1), text: c.text })) }, null, 1));
console.log('wrote', cfg.out, JSON.stringify(stamps));
