// Demo 2, part A: seller posts from a photo, AI fills the listing.
import fs from 'node:fs';
import { Session, click, type, cursor, moveTo, btn, sleep, SITE, dismissPrompt } from './rec.mjs';
import { cookiesFor } from './api.mjs';

const P = '/home/beanbocchi/shopnexus/server/internal/discovery/eval/testdata/photos/';
const st = JSON.parse(fs.readFileSync('d2-state.json'));
const R = new Session(process.env.OUT || 'raw/d2a');
await R.launch();
const S = await R.pane('seller', { width: 1500, height: 672, dpr: 1.25, cookies: cookiesFor(st.seller) });
const s = S.page;
try {
  await s.goto(`${SITE}/sell`, { waitUntil: 'networkidle' });
  await sleep(600);
  await R.startCapture();
  await sleep(1500);
  R.step(1, 'Đăng tin bằng ảnh, AI điền tin');
  R.cap('Người bán chỉ cần thêm ảnh món đồ muốn bán.');
  await sleep(1200);
  const fc = s.waitForEvent('filechooser');
  await click(s, s.locator('main label:has(input[type=file][multiple][data-photo-input])'), { after: 200 });
  await (await fc).setFiles(P + 'macbook-air-m1.jpg');
  await sleep(2500);
  R.cap('Bấm AI điền giúp: mô hình đọc ảnh và điền tiêu đề, danh mục, tình trạng, mô tả.');
  await click(s, btn(s, /AI điền giúp/), { after: 300 });
  const t0 = Date.now();
  await s.getByText('AI đã điền xong').first().waitFor({ timeout: 60000 }).catch(() => {});
  R.log('ai-filled', { ms: Date.now() - t0, title: await s.locator('input[name=title]').inputValue() });
  await sleep(2000);
  await cursor(s, false);
  await s.evaluate(() => scrollBy({ top: 330, behavior: 'smooth' }));
  await sleep(3200);
  R.cap('Người bán xem lại, nhập giá rồi đăng tin.');
  const price = s.locator('main input[name=price]');
  await type(s, price, '13500000', { clear: true });
  await sleep(1200);
  await click(s, s.locator('main button:visible', { hasText: /^\s*Đăng tin\s*$/ }).first(), { after: 1800 });
  R.cap('Xem trước thẻ tin như người mua sẽ thấy, rồi xác nhận đăng.');
  const confirm = s.locator('dialog:visible button:visible, [role=dialog]:visible button:visible').filter({ hasText: /^\s*Đăng tin\s*$/ }).last();
  await s.evaluate(() => document.querySelector('dialog[open] .overflow-y-auto, [role=dialog] .overflow-y-auto')?.scrollBy({ top: 260, behavior: 'smooth' }));
  await sleep(1800);
  await click(s, confirm, { after: 500 });
  await s.waitForURL(/listings/, { timeout: 30000 }).catch(() => {});
  R.log('posted', { url: s.url() });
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
