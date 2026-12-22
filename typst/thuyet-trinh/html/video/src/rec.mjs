// Recording toolkit: panes with a fake cursor, CDP screencast frames, event log.
import fs from 'node:fs';
import path from 'node:path';
import { chromium, CHROME } from './pw.mjs';
import { SITE } from './api.mjs';

const OVERLAY = `(() => {
  if (window.__demo) return;
  const css = \`
  #__cur{position:fixed;left:0;top:0;width:30px;height:30px;z-index:2147483647;pointer-events:none;
    transition:transform var(--d,700ms) cubic-bezier(.45,0,.2,1),opacity .35s;will-change:transform}
  #__cur svg{filter:drop-shadow(0 2px 3px rgba(0,0,0,.35))}
  .__rip{position:fixed;z-index:2147483646;pointer-events:none;border-radius:50%;
    border:3px solid #0B6B5D;background:rgba(11,107,93,.18);transform:translate(-50%,-50%) scale(.2);
    animation:__rip .65s ease-out forwards}
  @keyframes __rip{to{transform:translate(-50%,-50%) scale(1);opacity:0}}
  .__spot{position:fixed;z-index:2147483644;pointer-events:none;border-radius:16px;
    box-shadow:0 0 0 3px rgba(11,107,93,.9),0 0 0 200vmax rgba(16,32,28,.42);opacity:0;transition:opacity .45s ease}
  .__ring{position:fixed;z-index:2147483645;pointer-events:none;border-radius:14px;
    border:3px solid #0B6B5D;box-shadow:0 0 0 6px rgba(221,240,234,.85);opacity:0;transition:opacity .25s}\`;
  const boot = () => {
    if (document.getElementById('__cur')) return;
    const st = document.createElement('style'); st.textContent = css; document.documentElement.appendChild(st);
    const c = document.createElement('div'); c.id = '__cur';
    c.innerHTML = '<svg width="30" height="30" viewBox="0 0 24 24"><path d="M4 2.5l15 9.2-6.6 1.4 3.9 7.4-2.8 1.4-3.8-7.5L4.8 19z" fill="#fff" stroke="#10201c" stroke-width="1.4" stroke-linejoin="round"/></svg>';
    let p = {}; try { p = JSON.parse(sessionStorage.getItem('__cur') || '{}'); } catch {}
    const x = p.x ?? innerWidth * .55, y = p.y ?? innerHeight * .6;
    c.style.setProperty('--d', '0ms'); c.style.transform = 'translate(' + x + 'px,' + y + 'px)';
    c.style.opacity = p.hidden ? '0' : '1';
    document.documentElement.appendChild(c);
    window.__demo.pos = { x, y, hidden: !!p.hidden };
  };
  const save = () => { try { sessionStorage.setItem('__cur', JSON.stringify(window.__demo.pos)); } catch {} };
  window.__demo = {
    pos: { x: 0, y: 0 },
    move(x, y, ms) { boot(); const c = document.getElementById('__cur');
      c.style.setProperty('--d', ms + 'ms'); c.style.transform = 'translate(' + x + 'px,' + y + 'px)';
      this.pos.x = x; this.pos.y = y; save(); },
    show(on) { boot(); document.getElementById('__cur').style.opacity = on ? '1' : '0'; this.pos.hidden = !on; save(); },
    ripple(x, y) { const r = document.createElement('div'); r.className = '__rip';
      r.style.left = x + 'px'; r.style.top = y + 'px'; r.style.width = r.style.height = '64px';
      document.documentElement.appendChild(r); setTimeout(() => r.remove(), 800); },
    spot(b, pad) { this.unspot(); const r = document.createElement('div'); r.className = '__spot'; r.id = '__spot';
      Object.assign(r.style, { left: b.x - pad + 'px', top: b.y - pad + 'px', width: b.width + 2 * pad + 'px', height: b.height + 2 * pad + 'px' });
      document.documentElement.appendChild(r); requestAnimationFrame(() => requestAnimationFrame(() => r.style.opacity = '1')); },
    unspot() { const r = document.getElementById('__spot'); if (!r) return; r.id = ''; r.style.opacity = '0'; setTimeout(() => r.remove(), 500); },
    ring(b, ms) { const r = document.createElement('div'); r.className = '__ring';
      Object.assign(r.style, { left: b.x - 6 + 'px', top: b.y - 6 + 'px', width: b.width + 12 + 'px', height: b.height + 12 + 'px' });
      document.documentElement.appendChild(r); requestAnimationFrame(() => r.style.opacity = '1');
      setTimeout(() => { r.style.opacity = '0'; setTimeout(() => r.remove(), 300); }, ms); },
  };
  if (document.readyState === 'loading') addEventListener('DOMContentLoaded', boot); else boot();
})();`;

export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const jitter = (a, b) => a + Math.random() * (b - a);

let SESSION = null;
export class Session {
  constructor(dir) {
    SESSION = this;
    this.dir = dir; this.events = []; this.panes = {}; this.t0 = 0;
    fs.rmSync(dir, { recursive: true, force: true }); fs.mkdirSync(dir, { recursive: true });
  }
  async launch() { this.browser = await chromium.launch({ executablePath: CHROME, args: ['--hide-scrollbars', '--force-color-profile=srgb'] }); }
  now() { return Date.now() - this.t0; }
  log(type, data = {}) { const e = { t: this.now(), type, ...data }; this.events.push(e); console.log(JSON.stringify(e)); }
  step(n, title) { this.log('step', { n, title }); }
  cap(text) { this.log('cap', { text }); }

  async pane(name, { width, height, dpr = 1, cookies = [], storage, save } = {}) {
    const ctx = await this.browser.newContext({ viewport: { width, height }, deviceScaleFactor: dpr, userAgent: 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/153.0.0.0 Safari/537.36', locale: 'vi-VN', timezoneId: 'Asia/Ho_Chi_Minh', storageState: storage });
    if (cookies.length) await ctx.addCookies(cookies);
    await ctx.addInitScript(OVERLAY);
    const page = await ctx.newPage(); page.__pane = name;
    page.on('pageerror', (e) => console.log(name, 'pageerror', e.message));
    const fdir = path.join(this.dir, name); fs.mkdirSync(fdir, { recursive: true });
    const p = { name, ctx, page, fdir, frames: [], n: 0, width, height, dpr, save };
    this.panes[name] = p; return p;
  }

  async startCapture() {
    this.t0 = Date.now();
    for (const p of Object.values(this.panes)) await this.capture(p);
  }
  async capture(p) {
    const cdp = await p.ctx.newCDPSession(p.page); p.cdp = cdp;
    cdp.on('Page.screencastFrame', async (f) => {
      const t = this.now(); const file = `${String(p.n++).padStart(6, '0')}.jpg`;
      fs.writeFileSync(path.join(p.fdir, file), Buffer.from(f.data, 'base64'));
      p.frames.push({ t, file });
      cdp.send('Page.screencastFrameAck', { sessionId: f.sessionId }).catch(() => {});
    });
    await cdp.send('Page.startScreencast', { format: 'jpeg', quality: 90, everyNthFrame: 1, maxWidth: Math.round(p.width * p.dpr), maxHeight: Math.round(p.height * p.dpr) });
  }
  async finish() {
    const end = this.now();
    for (const p of Object.values(this.panes)) { try { await p.cdp.send('Page.stopScreencast'); } catch {} }
    const out = { end, events: this.events, panes: {} };
    for (const p of Object.values(this.panes)) out.panes[p.name] = { width: p.width, height: p.height, dpr: p.dpr, frames: p.frames };
    fs.writeFileSync(path.join(this.dir, 'timeline.json'), JSON.stringify(out));
    for (const p of Object.values(this.panes)) if (p.save) await saveTokens(p.ctx, p.save);
    await this.browser.close();
  }
}

// Camera ----------------------------------------------------------------------
// act: the pane being worked in (the other dims). zoom: the composer's camera moves onto a
// box of that pane (CSS px); spot dims the page around it, in the frames themselves.
let lastAct = null;
export function act(page) { if (SESSION && page.__pane !== lastAct) { lastAct = page.__pane; SESSION.log('act', { pane: lastAct }); } }
export async function zoom(page, loc, { pad = 28, spot = true, max = 1.9, hold = 0 } = {}) {
  act(page);
  await loc.waitFor({ state: 'visible', timeout: 20000 });
  await loc.evaluate((el) => { const r = el.getBoundingClientRect(); if (r.top < 70 || r.bottom > innerHeight - 10) el.scrollIntoView({ behavior: 'smooth', block: 'center' }); });
  await sleep(700);
  const b = await loc.boundingBox();
  if (spot) await page.evaluate(([b]) => window.__demo.spot(b, 10), [b]);
  SESSION.log('zoom', { pane: page.__pane, box: { x: b.x - pad, y: b.y - pad, w: b.width + 2 * pad, h: b.height + 2 * pad }, max });
  await sleep(hold);
  return b;
}
// The nearest ancestor of loc at least minH px tall, as a locator (for zoom boxes).
let tagN = 0;
export async function upTo(page, loc, minH) {
  const id = 'z' + tagN++;
  await loc.waitFor({ state: 'visible', timeout: 20000 });
  await loc.evaluate((el, [id, minH]) => { let a = el; while (a.parentElement && a.getBoundingClientRect().height < minH) a = a.parentElement; a.dataset.zoom = id; }, [id, minH]);
  return page.locator(`[data-zoom="${id}"]`);
}
export async function unzoom(page) {
  await page.evaluate(() => window.__demo.unspot()).catch(() => {});
  SESSION.log('unzoom', { pane: page.__pane });
}

// Cursor helpers ------------------------------------------------------------
export async function cursor(page, on) { await page.evaluate((v) => window.__demo?.show(v), on).catch(() => {}); }

export async function moveTo(page, loc, { ring = true } = {}) {
  act(page);
  await loc.waitFor({ state: 'visible', timeout: 20000 });
  // Fully visible in the viewport and inside every clipping (scrolling) ancestor?
  const vis = await loc.evaluate((el) => {
    const r = el.getBoundingClientRect();
    const page = r.top >= 70 && r.bottom <= innerHeight - 10 && r.left >= 0 && r.right <= innerWidth;
    let box = true;
    for (let a = el.parentElement; a && a !== document.body; a = a.parentElement) {
      const cs = getComputedStyle(a);
      if (/(auto|scroll|hidden|clip)/.test(cs.overflowX + cs.overflowY)) {
        const ar = a.getBoundingClientRect();
        if (r.left < ar.left - 1 || r.right > ar.right + 1 || r.top < ar.top - 1 || r.bottom > ar.bottom + 1) { box = false; break; }
      }
    }
    return { page, box };
  });
  if (!vis.page || !vis.box) {
    await loc.evaluate((el, center) => el.scrollIntoView({ behavior: 'smooth', block: center ? 'center' : 'nearest', inline: 'nearest' }), !vis.page);
    await sleep(900);
  }
  const b = await loc.boundingBox();
  const pos = await page.evaluate(() => window.__demo.pos);
  const x = b.x + b.width / 2, y = b.y + b.height / 2;
  const dist = Math.hypot(x - pos.x, y - pos.y);
  const ms = Math.round(Math.min(1000, Math.max(380, dist * 1.1)));
  await page.evaluate(([x, y, ms]) => { window.__demo.show(true); window.__demo.move(x, y, ms); }, [x, y, ms]);
  await sleep(ms + 80);
  if (ring) { await page.evaluate(([b]) => window.__demo.ring(b, 650), [b]); await sleep(420); }
  return { x, y, b };
}

// punch: the camera leans in on the target for a key click, then eases back.
export async function click(page, loc, opts = {}) {
  const { x, y, b } = await moveTo(page, loc, opts);
  if (opts.punch) {
    const w = Math.max(b.width + 120, 380), h = Math.max(b.height + 120, 250);
    SESSION.log('zoom', { pane: page.__pane, box: { x: x - w / 2, y: y - h / 2, w, h }, max: opts.punch === true ? 1.45 : opts.punch, dur: 0.55 });
    await sleep(650);
  }
  await page.evaluate(([x, y]) => window.__demo.ripple(x, y), [x, y]);
  await sleep(140);
  await loc.click({ timeout: 15000 });
  await sleep(opts.after ?? 600);
  if (opts.punch) SESSION.log('unzoom', { pane: page.__pane, dur: 0.7 });
}

export async function type(page, loc, text, { clear = false, delay = [55, 110] } = {}) {
  await click(page, loc, { after: 250 });
  if (clear) { await loc.press('Control+A'); await loc.press('Backspace'); await sleep(200); }
  for (const ch of text) { await page.keyboard.type(ch); await sleep(jitter(delay[0], delay[1]) + (ch === ' ' ? 40 : 0)); }
  await sleep(300);
}

export const btn = (page, re) => page.locator('a:visible, button:visible').filter({ hasText: re }).first();

export async function waitText(page, text, { timeout = 8000, reload = true } = {}) {
  try { await page.getByText(text).first().waitFor({ state: 'visible', timeout }); return true; }
  catch { if (!reload) return false; await page.reload({ waitUntil: 'networkidle' }); await page.getByText(text).first().waitFor({ state: 'visible', timeout: 15000 }); return 'reloaded'; }
}

export { SITE };

// The "dùng ổn không?" feedback card: close it like a person would.
export async function dismissPrompt(p) {
  const t = p.getByText(/dùng ổn không/);
  if (await t.isVisible().catch(() => false)) {
    const x = t.locator('xpath=ancestor::*[.//button][1]').locator('button').first();
    await click(p, x, { ring: false, after: 500 });
  }
}

// Write the site's (possibly rotated) session cookies back to a state file.
export async function saveTokens(ctx, { file, key }) {
  const c = Object.fromEntries((await ctx.cookies(SITE)).map((x) => [x.name, x.value]));
  if (!c.sn_rt) return;
  const st = JSON.parse(fs.readFileSync(file)); const t = key ? st[key] : st;
  t.access_token = c.sn_at || t.access_token; t.refresh_token = c.sn_rt;
  fs.writeFileSync(file, JSON.stringify(st, null, 1), { mode: 0o600 });
}
