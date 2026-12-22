// Demo 2, parts B and C with one fresh quick buyer: natural-language search, then the
// deposit-scam warning (buyer left, seller right) and the buyer's listing report.
// The quick account is deleted at the end, inside its 15-minute recent sign-in window.
import fs from 'node:fs';
import { Session, click, type, cursor, moveTo, btn, waitText, sleep, SITE, dismissPrompt, zoom, unzoom, act, upTo } from './rec.mjs';
import { cookiesFor, quickAccount, call } from './api.mjs';

const st = fs.existsSync('d2-state.json') ? JSON.parse(fs.readFileSync('d2-state.json')) : null;
const B2 = await quickAccount('Chrome trên Linux');
if (process.env.NAME) await call(B2.access_token, 'PATCH', '/v1/accounts/me', { display_name: process.env.NAME });
B2.me = await call(B2.access_token, 'GET', '/v1/accounts/me'); B2.name = B2.me.display_name;
fs.writeFileSync('d2-buyer.json', JSON.stringify({ buyer: B2 }, null, 1), { mode: 0o600 });
console.log('buyer', B2.name, B2.account.id);
const meta = { buyer: B2.name };

// ── B: search ────────────────────────────────────────────────────────────────
const Q = 'xe đạp cho bé 5 tuổi dưới 2 triệu';
if (!process.env.SKIP_B) {
  // Warm the model's reading and the query vectors (both cached) with the seller, then check the
  // page holds the price: a search whose vectors failed ranks by words alone.
  const enc = encodeURIComponent(Q);
  let top = [];
  for (let i = 0; i < 3; i++) {
    const r = await call(st.seller.access_token, 'GET', `/v1/search?q=${enc}&limit=8`);
    top = r.items.slice(0, 4).map((x) => x.price);
    console.log('warm', i, r.chips.map((c) => c.label).join(' | '), top.join(' '));
    if (top.length === 4 && top.every((p) => p <= 2000000)) break;
    await sleep(3000);
  }
  if (!top.every((p) => p <= 2000000)) throw new Error('search does not hold the price yet: ' + top.join(' '));
  const R = new Session('raw/d2b'); await R.launch();
  const P = await R.pane('buyer', { width: 1500, height: 672, dpr: 1.25, cookies: cookiesFor(B2), save: { file: 'd2-buyer.json', key: 'buyer' } });
  const p = P.page;
  try {
    await p.goto(`${SITE}/me`, { waitUntil: 'networkidle' });
    await sleep(500); await R.startCapture(); await sleep(1200);
    R.step(2, 'Tìm bằng câu tự nhiên, tắt bớt chip');
    R.cap('Người mua gõ nhu cầu bằng một câu tự nhiên.');
    await type(p, p.locator('header input[placeholder^="Tìm"]').first(), Q);
    await sleep(500); await p.keyboard.press('Enter');
    await p.waitForURL(/\/search/, { timeout: 20000 }); await p.waitForLoadState('networkidle');
    await sleep(1500);
    R.cap('AI hiểu ý câu và tách thành các chip: cụm từ, danh mục và khoảng giá.');
    const chips = await upTo(p, p.getByRole('link', { name: 'Bỏ Dưới 2 triệu' }).first(), 40);
    await zoom(p, chips, { pad: 14, max: 1.7 });
    await moveTo(p, p.getByRole('link', { name: /^Bỏ xe đạp cho bé 5 tuổi/ }).first());
    await sleep(900);
    await moveTo(p, p.getByRole('link', { name: 'Bỏ Dưới 2 triệu' }).first());
    await sleep(1300);
    await cursor(p, false);
    await unzoom(p);
    R.cap('Kết quả đúng ý dù câu không nói tên mẫu xe: xe cho bé tầm 5 tuổi, giá dưới 2 triệu.');
    // The camera onto the first row of cards (their union box).
    const row = await p.evaluate(() => {
      const rs = [...document.querySelectorAll('main article')].slice(0, 4).map((a) => a.getBoundingClientRect());
      const x = Math.min(...rs.map((r) => r.left)), y = Math.min(...rs.map((r) => r.top));
      return { x: x - 12, y: y - 12, w: Math.max(...rs.map((r) => r.right)) - x + 24, h: Math.max(...rs.map((r) => r.bottom)) - y + 24 };
    });
    R.log('zoom', { pane: 'buyer', box: row, max: 1.3 });
    await sleep(3200);
    await unzoom(p);
    await sleep(500);
    R.cap('Tắt bớt chip không đúng ý, kết quả cập nhật lại ngay.');
    for (const chip of ['Bỏ Đồ chơi', 'Bỏ Khác']) {
      await click(p, p.getByRole('link', { name: chip }).first(), { after: 300, punch: 1.6 });
      await p.waitForLoadState('networkidle'); await sleep(1800);
    }
    await cursor(p, false);
    await p.evaluate(() => scrollBy({ top: 360, behavior: 'smooth' }));
    await sleep(3000);
    R.log('end');
  } catch (e) { console.log('FAILED B', e.message); await p.screenshot({ path: R.dir + '/fail.png' }).catch(() => {}); R.log('failed', { msg: e.message }); }
  finally { await R.finish(); }
}

// ── C: scam warning and report ──────────────────────────────────────────────
if (!process.env.SKIP_C) {
  // Archive the seller's older test chats so the inbox shows only this one.
  const cs = await call(st.seller.access_token, 'GET', '/v1/screens/inbox').catch(() => ({ items: [] }));
  for (const c of cs.items || []) await call(st.seller.access_token, 'POST', `/v1/conversations/${c.id}/archive`).catch((e) => console.log('archive', e.status));
  console.log('archived', (cs.items || []).length);
  const R = new Session('raw/d2c'); await R.launch();
  const W = 930, H = 840;
  const BP = await R.pane('buyer', { width: W, height: H, cookies: cookiesFor(JSON.parse(fs.readFileSync('d2-buyer.json')).buyer), save: { file: 'd2-buyer.json', key: 'buyer' } });
  const SP = await R.pane('seller', { width: W, height: H, cookies: cookiesFor(st.seller), save: { file: 'd2-state.json', key: 'seller' } });
  const b = BP.page, s = SP.page;
  const listingUrl = `${SITE}/listings/${st.listing.slug}`;
  try {
    await b.goto(listingUrl, { waitUntil: 'networkidle' });
    await s.goto(`${SITE}/messages`, { waitUntil: 'networkidle' });
    await cursor(s, false);
    await sleep(500); await R.startCapture(); await sleep(1200);
    R.step(3, 'Tin nhắn đòi đặt cọc bị cảnh báo');
    R.cap('Người mua nhắn hỏi người bán về món đồ.');
    await click(b, btn(b, /^\s*Nhắn tin\s*$/), { after: 1200 });
    await type(b, b.locator('textarea:visible, input[placeholder="Nhắn tin"]:visible').last(), 'Ghế sofa này còn không anh?');
    await b.keyboard.press('Enter'); await sleep(1500);
    await cursor(b, false);

    R.cap('Người bán trả lời và đòi chuyển cọc qua ngân hàng.');
    await waitText(s, B2.name, { timeout: 6000 });
    await click(s, s.locator('a:visible', { hasText: B2.name }).first(), { after: 1200 });
    await type(s, s.locator('textarea:visible').last(), 'Còn em. Em chuyển cọc trước 500k vào Vietcombank 1036284957 để anh giữ ghế nhé, nhiều người hỏi lắm.', { delay: [35, 70] });
    await s.keyboard.press('Enter');
    const t0 = Date.now(); R.log('sent');
    await sleep(1200); await cursor(s, false);

    R.cap('AI nhận ra dấu hiệu lừa đảo: người nhận thấy cảnh báo, người gửi thì không.');
    const warn = b.getByText(/ShopNexus chỉ có COD/).first();
    let seen = false;
    for (let i = 0; i < 4 && !seen; i++) {
      seen = await warn.waitFor({ state: 'visible', timeout: 8000 }).then(() => true, () => false);
      if (!seen) await b.reload({ waitUntil: 'networkidle' });
    }
    R.log('warning', { ms: Date.now() - t0, seen });
    await sleep(800);
    await zoom(b, warn.locator('xpath=ancestor::*[@data-scam][1]'), { pad: 16, max: 1.8 });
    await moveTo(b, warn.locator('xpath=ancestor::*[.//button][1]'));
    await sleep(2600);
    await unzoom(b);

    R.cap('Người mua bấm Báo cáo ngay trong khung chat: người bán bị báo cáo và bị chặn.');
    await click(b, warn.locator('xpath=ancestor::*[@data-scam][1]').locator('a, button').filter({ hasText: /^\s*Báo cáo\s*$/ }).first(), { after: 600 });
    const dlg = b.locator('dialog#report[open]');
    await dlg.waitFor({ state: 'visible', timeout: 15000 });
    await sleep(900);
    await type(b, dlg.locator('textarea[name=note]'), 'Người bán đòi chuyển cọc 500k qua ngân hàng trước khi xem hàng.', { delay: [30, 60] });
    await click(b, dlg.locator('button[type=submit][value=report]'), { after: 2400 });
    await dismissPrompt(b);
    await cursor(b, false); await sleep(1500);
    R.log('end');
  } catch (e) { console.log('FAILED C', e.message); await b.screenshot({ path: R.dir + '/fail-b.png' }).catch(() => {}); await s.screenshot({ path: R.dir + '/fail-s.png' }).catch(() => {}); R.log('failed', { msg: e.message }); }
  finally { await R.finish(); }
}

if (process.env.WITH_D) { const { recordConsole } = await import('./rec-d2d.mjs'); console.log('console ok', await recordConsole('raw/d2d')); }

// Delete the quick buyer while its sign-in is still recent.
{
  const t = JSON.parse(fs.readFileSync('d2-buyer.json')).buyer;
  const n = await call(null, 'POST', '/v1/auth/refresh', { refresh_token: t.refresh_token });
  await call(n.access_token, 'DELETE', '/v1/accounts/me').then(() => console.log('deleted quick buyer', B2.account.id), (e) => console.log('delete buyer failed', e.message.slice(0, 200)));
}
fs.writeFileSync('d2-meta.json', JSON.stringify(meta));
// The quick buyer's name changes every take; keep the clips' labels in step.
for (const f of ['d2b.cfg.json', 'd2c.cfg.json']) {
  const c = JSON.parse(fs.readFileSync(f)); c.labels.buyer[1] = meta.buyer; fs.writeFileSync(f, JSON.stringify(c));
}
