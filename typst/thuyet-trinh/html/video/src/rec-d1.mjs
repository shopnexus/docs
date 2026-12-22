// Demo 1: COD deal with a binding offer, buyer (left) and seller (right) side by side.
import fs from 'node:fs';
import { Session, click, type, cursor, btn, waitText, sleep, zoom, unzoom, act, upTo, dismissPrompt, SITE } from './rec.mjs';
import { cookiesFor, call } from './api.mjs';

const st = JSON.parse(fs.readFileSync(process.env.STATE || 'd1-state.json'));
const R = new Session(process.env.OUT || 'raw/d1');
await R.launch();
const W = 930, H = 840, dpr = 2;
const B = await R.pane('buyer', { width: W, height: H, dpr, cookies: cookiesFor(st.buyer) });
const S = await R.pane('seller', { width: W, height: H, dpr, cookies: cookiesFor(st.seller) });
const b = B.page, s = S.page;
const bn = st.buyer.name;
// The nearest ancestor of a text that also holds a button with that label.
const box = (p, text, button) => p.getByText(text).first().locator(`xpath=ancestor::*[.//button[contains(normalize-space(.), "${button}")]][1]`);

try {
  await b.goto(`${SITE}/listings/${st.listing.slug}`, { waitUntil: 'networkidle' });
  await s.goto(`${SITE}/messages`, { waitUntil: 'networkidle' });
  await cursor(s, false);
  await sleep(800);
  await R.startCapture();
  await sleep(1600);

  // 1 ── the offer carries the address
  R.step(1, 'Người mua trả giá, chọn nơi giao COD');
  R.cap('Người mua mở tin đăng và trả giá ngay trong khung trò chuyện.');
  act(b);
  await sleep(1200);
  await click(b, btn(b, /^\s*Trả giá\s*$/), { after: 1200 });
  await click(b, btn(b, /300k/), { after: 900 });
  await cursor(b, false);
  R.cap('Lời trả giá kèm sẵn địa chỉ giao COD: người bán đồng ý là thành đơn.');
  await zoom(b, box(b, 'Giá bạn trả', 'Gửi giá'), { pad: 18, max: 1.7 });
  await sleep(3400);
  await unzoom(b);
  await sleep(500);
  await click(b, btn(b, /Gửi giá/), { after: 1600, punch: true });
  await cursor(b, false);

  // 2 ── seller accepts: that is the order
  R.step(2, 'Người bán đồng ý, giá thành đơn COD');
  R.cap('Người bán nhận lời trả giá, thấy luôn khu vực giao hàng.');
  await waitText(s, bn, { timeout: 6000 });
  await sleep(600);
  await click(s, s.locator('a:visible', { hasText: bn }).first(), { after: 1400 });
  await cursor(s, false);
  await zoom(s, box(s, 'Giao COD đến', 'Đồng ý'), { pad: 16, max: 1.7 });
  await sleep(3000);
  await unzoom(s);
  await sleep(400);
  R.cap('Bấm Đồng ý là có đơn COD, người bán vào thẳng trang tạo vận đơn.');
  await click(s, btn(s, /^\s*Đồng ý\s*$/), { after: 1400, punch: true });
  await sleep(1000);
  await cursor(s, false);
  R.cap('Người mua mở Tin nhắn: giá đã chốt, đơn chờ người bán gửi hàng.');
  await waitText(b, 'Đồng ý giá', { timeout: 4000 });
  await click(b, btn(b, /Mở trong Tin nhắn/), { after: 1800 });
  await cursor(b, false);
  await zoom(b, await upTo(b, btn(b, /Xem đơn/), 110), { pad: 14, max: 1.7 });
  await sleep(2800);
  await unzoom(b);
  await sleep(300);

  // 3 ── seller ships
  R.step(3, 'Người bán tạo vận đơn GHN');
  R.cap('Người bán nhập khối lượng gói hàng, chọn dịch vụ của GHN.');
  await type(s, s.locator('input[name=weight]'), '1', { clear: true });
  await sleep(900);
  R.cap('Hệ thống tạo vận đơn GHN trên tài khoản của người bán.');
  await click(s, btn(s, /^\s*Tạo đơn\s*$/), { after: 600, punch: true });
  await waitText(s, 'Mã vận đơn', { timeout: 15000, reload: false });
  await sleep(1200);
  await cursor(s, false);
  const code = (await s.getByText(/^GHN-\d+$/).first().innerText()).trim();
  R.log('waybill', { code });
  await zoom(s, box(s, 'Mã vận đơn', 'Sao chép'), { pad: 16, max: 1.7 });
  await sleep(2600);
  await unzoom(s);
  R.cap('Người mua mở đơn, thấy mã vận đơn và hành trình đơn hàng.');
  await click(b, btn(b, /Xem đơn/), { after: 1800 });
  await waitText(b, code, { timeout: 4000 });
  await cursor(b, false);
  await sleep(1800);

  // 4 ── carrier delivers, buyer confirms
  R.step(4, 'Hãng báo đã giao, người mua xác nhận');
  R.cap('Hãng vận chuyển báo trạng thái đơn (giả lập trên môi trường dev).');
  act(b);
  for (const step of ['picked', 'transporting', 'out_for_delivery', 'delivered']) {
    await call(st.seller.access_token, 'POST', `/v1/dev/shipments/${code}/status`, { step });
    R.log('carrier', { step });
    await sleep(700);
    await b.reload({ waitUntil: 'networkidle' });
    await sleep(1500);
  }
  await s.reload({ waitUntil: 'networkidle' });
  await waitText(b, 'Đã nhận hàng', { timeout: 5000 });
  await sleep(600);
  R.cap('Người mua kiểm hàng, trả tiền cho shipper rồi bấm Đã nhận hàng.');
  await zoom(b, await upTo(b, btn(b, /^\s*Đã nhận hàng\s*$/), 90), { pad: 14, max: 1.6 });
  await sleep(1800);
  await click(b, btn(b, /^\s*Đã nhận hàng\s*$/), { after: 900 });
  await unzoom(b);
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

  R.cap('Người bán đánh giá lại người mua. Đánh giá chỉ hiện khi cả hai cùng gửi.');
  await waitText(s, 'Gửi đánh giá', { timeout: 6000 });
  await s.evaluate(() => scrollTo({ top: 0, behavior: 'smooth' }));
  await sleep(700);
  await dismissPrompt(s);
  await click(s, s.locator('label:has(input[name=stars][value="5"])').first(), { after: 500 });
  await click(s, s.locator('form:has(textarea[name=text]) label:has(input[name=tag])').first(), { after: 400 });
  await type(s, s.locator('textarea[name=text]').first(), 'Người mua hẹn đúng giờ, nhận hàng nhanh.');
  await click(s, btn(s, /Gửi đánh giá/), { after: 2200 });
  await dismissPrompt(s);
  await cursor(s, false);
  await sleep(1000);
  await b.reload({ waitUntil: 'networkidle' });
  act(b);
  await sleep(3200);
  R.log('end');
} catch (e) {
  console.log('FAILED', e.message);
  await b.screenshot({ path: R.dir + '/fail-buyer.png' }).catch(() => {});
  await s.screenshot({ path: R.dir + '/fail-seller.png' }).catch(() => {});
  R.log('failed', { msg: e.message });
} finally {
  await R.finish();
}
