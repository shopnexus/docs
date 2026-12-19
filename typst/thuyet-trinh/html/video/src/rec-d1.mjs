// Demo 1: COD deal, buyer (left) and seller (right) side by side.
import fs from 'node:fs';
import { Session, click, type, cursor, btn, waitText, sleep, SITE } from './rec.mjs';
import { cookiesFor, call } from './api.mjs';

const st = JSON.parse(fs.readFileSync(process.env.STATE || 'd1-state.json'));
const R = new Session(process.env.OUT || 'raw/d1');
await R.launch();
const W = 930, H = 840;
const B = await R.pane('buyer', { width: W, height: H, cookies: cookiesFor(st.buyer) });
const S = await R.pane('seller', { width: W, height: H, cookies: cookiesFor(st.seller) });
const b = B.page, s = S.page;
const bn = st.buyer.name, sn = st.seller.name;

async function dismissPrompt(p) {
  const t = p.getByText(/dùng ổn không/);
  if (await t.isVisible().catch(() => false)) {
    const x = t.locator('xpath=ancestor::*[.//button][1]').locator('button').first();
    await click(p, x, { ring: false, after: 500 });
  }
}

try {
  await b.goto(`${SITE}/listings/${st.listing.slug}`, { waitUntil: 'networkidle' });
  await s.goto(`${SITE}/messages`, { waitUntil: 'networkidle' });
  await cursor(s, false);
  await sleep(800);
  await R.startCapture();
  await sleep(1800);

  // 1 ── offer and accept in chat
  R.step(1, 'Trả giá, chốt giá trong trò chuyện');
  R.cap('Người mua mở tin đăng và trả giá ngay trong trò chuyện.');
  await sleep(1500);
  await click(b, btn(b, /^\s*Trả giá\s*$/), { after: 1400 });
  await click(b, btn(b, /300k/), { after: 900 });
  await click(b, btn(b, /Gửi giá/), { after: 2200 });
  await cursor(b, false);

  R.cap('Người bán nhận lời trả giá và đồng ý, giá được chốt.');
  await waitText(s, bn, { timeout: 6000 });
  await sleep(800);
  await click(s, s.locator('a:visible', { hasText: bn }).first(), { after: 1600 });
  await click(s, btn(s, /^\s*Đồng ý\s*$/), { after: 2400 });
  await cursor(s, false);

  // 2 ── COD request
  R.step(2, 'Người mua yêu cầu COD');
  R.cap('Người mua mở cuộc trò chuyện và chọn đặt giao COD.');
  await click(b, btn(b, /Mở trong Tin nhắn/), { after: 1800 });
  await waitText(b, 'Đặt giao COD', { timeout: 6000 });
  await click(b, btn(b, /Đặt giao COD/), { after: 1800 });
  R.cap('Người mua chọn địa chỉ nhận và gửi yêu cầu COD.');
  await sleep(1200);
  await click(b, btn(b, /Gửi yêu cầu COD/), { after: 2600 });
  await cursor(b, false);

  // 3 ── seller ships
  R.step(3, 'Người bán gửi hàng, tạo vận đơn');
  R.cap('Người bán mở đơn, nhập khối lượng gói hàng.');
  await waitText(s, 'Xem đơn', { timeout: 6000 });
  await click(s, btn(s, /Xem đơn/), { after: 1800 });
  await type(s, s.locator('input[name=weight]'), '1', { clear: true });
  await sleep(1000);
  R.cap('Hệ thống tạo vận đơn GHN trên tài khoản của người bán.');
  await click(s, btn(s, /^\s*Tạo đơn\s*$/), { after: 600 });
  await waitText(s, 'Mã vận đơn', { timeout: 15000, reload: false });
  await sleep(2000);
  await cursor(s, false);
  const code = (await s.getByText(/^GHN-\d+$/).first().innerText()).trim();
  R.log('waybill', { code });
  R.cap('Người mua thấy mã vận đơn và hành trình đơn hàng.');
  await waitText(b, code, { timeout: 1500 });
  await sleep(2200);

  // 4 ── carrier delivers, buyer confirms
  R.step(4, 'Hãng báo đã giao, người mua xác nhận');
  R.cap('Hãng vận chuyển báo trạng thái đơn (giả lập trên môi trường dev).');
  for (const step of ['picked', 'transporting', 'out_for_delivery', 'delivered']) {
    await call(st.seller.access_token, 'POST', `/v1/dev/shipments/${code}/status`, { step });
    R.log('carrier', { step });
    await sleep(700);
    await b.reload({ waitUntil: 'networkidle' });
    await sleep(1600);
  }
  await s.reload({ waitUntil: 'networkidle' });
  await waitText(b, 'Đã nhận hàng', { timeout: 5000 });
  await sleep(1000);
  R.cap('Người mua kiểm hàng, trả tiền cho shipper rồi bấm Đã nhận hàng.');
  await click(b, btn(b, /^\s*Đã nhận hàng\s*$/), { after: 1200 });
  await click(b, b.locator('[role=dialog] button:visible, dialog button:visible', { hasText: /Đã nhận hàng/ }).last(), { after: 2400 });
  await dismissPrompt(b);

  // 5 ── both review
  R.step(5, 'Hai bên đánh giá nhau');
  R.cap('Người mua chấm sao và nhận xét người bán.');
  await b.evaluate(() => scrollTo({ top: 0, behavior: 'smooth' }));
  await sleep(900);
  await click(b, b.locator('label:has(input[name=stars][value="5"])').first(), { after: 500 });
  await click(b, b.locator('label', { hasText: 'Đúng mô tả' }).first(), { after: 400 });
  await click(b, b.locator('label', { hasText: 'Gói kỹ' }).first(), { after: 400 });
  await type(b, b.locator('textarea[name=text]').first(), 'Tai nghe đúng mô tả, đóng gói cẩn thận.');
  await click(b, btn(b, /Gửi đánh giá/), { after: 2000 });
  await dismissPrompt(b);
  await cursor(b, false);

  R.cap('Người bán đánh giá lại người mua, đơn hàng hoàn tất.');
  await waitText(s, 'Gửi đánh giá', { timeout: 6000 });
  await s.evaluate(() => scrollTo({ top: 0, behavior: 'smooth' }));
  await sleep(700);
  await dismissPrompt(s);
  await click(s, s.locator('label:has(input[name=stars][value="5"])').first(), { after: 500 });
  const tag = s.locator('form:has(textarea[name=text]) label:has(input[name=tag])').first();
  await click(s, tag, { after: 400 });
  await type(s, s.locator('textarea[name=text]').first(), 'Người mua hẹn đúng giờ, nhận hàng nhanh.');
  await click(s, btn(s, /Gửi đánh giá/), { after: 2200 });
  await dismissPrompt(s);
  await cursor(s, false);
  await sleep(1200);
  await b.reload({ waitUntil: 'networkidle' });
  await sleep(3000);
  R.log('end');
} catch (e) {
  console.log('FAILED', e.message);
  await b.screenshot({ path: R.dir + '/fail-buyer.png' }).catch(() => {});
  await s.screenshot({ path: R.dir + '/fail-seller.png' }).catch(() => {});
  R.log('failed', { msg: e.message });
} finally {
  await R.finish();
}
