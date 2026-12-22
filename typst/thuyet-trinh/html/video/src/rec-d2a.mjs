// Demo 2, part A: the seller posts from a photo; AI fills the listing, the price guide
// shows listings like it. The posted listing is the one part C chats about (d2-state.json).
import fs from 'node:fs';
import { Session, click, type, cursor, btn, sleep, zoom, unzoom, act, upTo, SITE, dismissPrompt } from './rec.mjs';
import { cookiesFor } from './api.mjs';

const P = '/home/beanbocchi/shopnexus/server/internal/discovery/eval/testdata/photos/';
const st = JSON.parse(fs.readFileSync('d2-state.json'));
const R = new Session(process.env.OUT || 'raw/d2a');
await R.launch();
const S = await R.pane('seller', { width: 1500, height: 672, dpr: 1.25, cookies: cookiesFor(st.seller), save: { file: 'd2-state.json', key: 'seller' } });
const s = S.page;

// A mouse drag of loc by dx px, the drawn cursor riding along.
async function drag(page, loc, dx) {
  const b = await loc.boundingBox();
  const x0 = b.x + b.width * 0.75, y = b.y + b.height * 0.35;
  await page.evaluate(([x, y]) => { window.__demo.show(true); window.__demo.move(x, y, 650); }, [x0, y]);
  await sleep(750);
  await page.mouse.move(x0, y);
  await page.mouse.down();
  for (let i = 1; i <= 28; i++) {
    const x = x0 + (dx * i) / 28;
    await page.mouse.move(x, y);
    await page.evaluate(([x, y]) => window.__demo.move(x, y, 0), [x, y]);
    await sleep(18);
  }
  await page.mouse.up();
}

try {
  await s.goto(`${SITE}/sell`, { waitUntil: 'networkidle' });
  await sleep(600);
  await R.startCapture();
  await sleep(1500);
  R.step(1, 'Đăng tin bằng ảnh, AI điền tin');
  R.cap('Người bán chỉ cần thêm ảnh món đồ muốn bán.');
  act(s);
  await sleep(1000);
  const fc = s.waitForEvent('filechooser');
  await click(s, s.locator('main label:has(input[type=file][multiple][data-photo-input])'), { after: 200 });
  await (await fc).setFiles(P + 'q-sofa-grey.jpg');
  await s.locator('[data-photo] img').first().waitFor({ state: 'visible', timeout: 20000 });
  await zoom(s, s.locator('main section:has([data-photos])').first(), { pad: 12, max: 1.6 });
  await sleep(1800);
  await unzoom(s);

  R.cap('Bấm AI điền giúp, ghi thêm điều ảnh không cho thấy.');
  await click(s, btn(s, /AI điền giúp/), { after: 700, punch: true });
  const note = s.locator('dialog[data-read-note] [data-note-text]');
  await type(s, note, 'Mua năm 2023, dùng ít, nệm còn êm, không rách.', { delay: [45, 90] });
  await sleep(500);
  await click(s, s.locator('dialog[data-read-note] [data-note-fill]'), { after: 300, punch: true });

  R.cap('AI đọc ảnh và ghi chú, viết tiêu đề, danh mục, tình trạng, mô tả. Các ô khóa lại cho đến khi điền xong.');
  const t0 = Date.now();
  await zoom(s, s.locator('main section[aria-labelledby=sell-item]'), { pad: 10, max: 1.5, spot: true });
  await cursor(s, false);
  await s.getByText('AI đã điền xong').first().waitFor({ timeout: 90000 }).catch(() => {});
  R.log('ai-filled', {
    ms: Date.now() - t0,
    title: await s.locator('input[name=title]').inputValue(),
    condition: await s.locator('[data-condition]:checked').getAttribute('value').catch(() => null),
    description: await s.locator('textarea[name=description]').inputValue(),
  });
  await sleep(3200);
  await unzoom(s);
  await sleep(600);

  R.cap('Nhập giá: hệ thống so với các tin giống món này và gợi ý khoảng giá.');
  const price = s.locator('main input[name=price]');
  await type(s, price, '2800000', { clear: true });
  await cursor(s, false);
  const guide = s.locator('[data-guide]');
  await guide.waitFor({ state: 'visible', timeout: 20000 }).catch(() => R.log('no-guide'));
  await sleep(900);
  const priceBox = await upTo(s, s.locator('[data-guide-similar]'), 420);
  await zoom(s, priceBox, { pad: 10, max: 1.45 });
  await sleep(2600);
  R.cap('Kéo để xem các tin tương tự; bấm vào một tin sẽ mở ở tab mới.');
  const row = s.locator('[data-guide-similar]');
  if (await row.isVisible().catch(() => false)) {
    await drag(s, row, -520);
    await sleep(1600);
    await drag(s, row, 520);
    await sleep(1200);
  }
  await cursor(s, false);
  await unzoom(s);
  await sleep(800);

  R.cap('Xem trước thẻ tin như người mua sẽ thấy, rồi xác nhận đăng.');
  await click(s, s.locator('main button:visible', { hasText: /^\s*Đăng tin\s*$/ }).first(), { after: 1800 });
  const confirm = s.locator('dialog:visible button:visible, [role=dialog]:visible button:visible').filter({ hasText: /^\s*Đăng tin\s*$/ }).last();
  await s.evaluate(() => document.querySelector('dialog[open] .overflow-y-auto, [role=dialog] .overflow-y-auto')?.scrollBy({ top: 260, behavior: 'smooth' }));
  await sleep(1800);
  await click(s, confirm, { after: 500, punch: true });
  await s.waitForURL(/listings/, { timeout: 30000 }).catch(() => {});
  R.log('posted', { url: s.url() });
  // Posting lands on "Tin của bạn"; the newest listing's link holds the slug part C needs.
  const href = await s.locator('main a[href*="/listings/"]').first().getAttribute('href').catch(() => null);
  if (href) {
    const cur = JSON.parse(fs.readFileSync('d2-state.json'));
    cur.listing = { slug: href.split('?')[0].split('/').pop(), title: (await s.locator('[data-sell] [data-title]').inputValue().catch(() => '')) };
    fs.writeFileSync('d2-state.json', JSON.stringify(cur, null, 1), { mode: 0o600 });
  }
  await sleep(1500);
  await dismissPrompt(s);
  await cursor(s, false);
  await sleep(2500);
  R.log('end');
} catch (e) {
  console.log('FAILED', e.message);
  await s.screenshot({ path: R.dir + '/fail.png' }).catch(() => {});
  R.log('failed', { msg: e.message });
} finally {
  await R.finish();
}
