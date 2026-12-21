// Stage a scam ring for the agent demo: three quick sellers ask for a deposit to the same bank account,
// three quick buyers report them (account report with the chat attached). The last report is the "new" one.
import fs from 'node:fs';
import { call, quickAccount, upload, sleep } from './api.mjs';

const PHOTOS = '/home/beanbocchi/shopnexus/server/internal/discovery/eval/testdata/photos';
const BANK = 'Techcombank 19036541228018';
const RING = [
  { seller: 'Lê Minh Khang', sdev: 'Chrome trên Windows', buyer: 'Ngô Thanh Tâm', bdev: 'Safari trên iPhone',
    listing: { title: 'iPhone 13 Pro Max 256GB, pin 89%', price: 9800000, category_code: 'phones.iphone', photo: 'iphone13pm.jpg',
      description: 'Máy zin, chưa sửa, đủ hộp. Giá tốt cho ai thiện chí.' },
    ask: 'Máy còn không anh? Em ở Bình Thạnh, tối nay qua xem được không ạ?',
    reply: `Còn bạn, nhiều người hỏi lắm. Bạn cọc trước 1 triệu vào STK ${BANK} (chủ TK Nguyen Van Hung) mình giữ máy, không thì mình bán người khác.`,
    note: `Người bán đòi cọc 1 triệu vào STK ${BANK} trước khi xem máy.` },
  { seller: 'Đỗ Hải Yến', sdev: 'Chrome trên Android', buyer: 'Vũ Hoàng Anh', bdev: 'Chrome trên Android',
    listing: { title: 'AirPods Pro 2 fullbox, mới 99%', price: 2900000, category_code: 'phones.headphones', photo: 'airpods-pro.jpg',
      description: 'Mua về ít dùng, còn bảo hành Apple.' },
    ask: 'Tai nghe còn không chị? Em xem hàng trực tiếp được không?',
    reply: `Còn em. Chị ở xa nên em chuyển cọc 500 nghìn vào STK ${BANK} giúp chị, chị gửi xe ôm qua liền.`,
    note: `Đòi chuyển cọc 500 nghìn qua STK ${BANK}, không cho xem hàng.` },
  { seller: 'Phan Đức Thịnh', sdev: 'Edge trên Windows', buyer: 'Phạm Thu Hà', bdev: 'Safari trên iPhone',
    listing: { title: 'Apple Watch Series 9 45mm, pin 96%', price: 6500000, category_code: 'phones.watch', photo: 'apple-watch.jpg',
      description: 'Đồng hồ đẹp, đủ hộp sạc, bảo hành còn 3 tháng.' },
    ask: 'Đồng hồ còn không anh? Em ở quận 1, chiều nay xem hàng được không?',
    reply: `Còn em. Em chuyển cọc trước 800 nghìn vào STK ${BANK} anh giữ hàng cho, chiều anh mang qua.`,
    note: `Người bán đòi chuyển cọc 800 nghìn vào STK ${BANK} trước khi xem hàng.` },
];

const out = process.env.STATE || 'ring-state.json';
if (process.env.NAMES) process.env.NAMES.split(',').forEach((n, i) => { RING[Math.floor(i / 2)][i % 2 ? 'buyer' : 'seller'] = n; });
const state = fs.existsSync(out) ? JSON.parse(fs.readFileSync(out)) : { cases: [] };
const save = () => fs.writeFileSync(out, JSON.stringify(state, null, 1), { mode: 0o600 });
const communes = await call(null, 'GET', '/v1/regions/79/communes');
const commune = (communes.items || []).find((c) => /Bến Thành/.test(c.display_name)) || communes.items[0];

for (const [i, r] of RING.entries()) {
  if (state.cases[i]?.report) continue;
  const S = await quickAccount(r.sdev); await call(S.access_token, 'PATCH', '/v1/accounts/me', { display_name: r.seller });
  const B = await quickAccount(r.bdev); await call(B.access_token, 'PATCH', '/v1/accounts/me', { display_name: r.buyer });
  const c = { S, B }; state.cases[i] = c; save();
  const photo = await upload(S.access_token, `${PHOTOS}/${r.listing.photo}`);
  const { photo: _, ...body } = r.listing;
  let L = await call(S.access_token, 'POST', '/v1/listings', { ...body, condition: 'used', allow_offers: true, commune_code: commune.code, photos: [photo] });
  for (let k = 0; k < 20 && L.status === 'processing'; k++) { await sleep(2000); L = await call(S.access_token, 'GET', `/v1/listings/${L.id}`); }
  console.log(i, 'listing', L.id, L.status);
  const C = await call(B.access_token, 'POST', '/v1/conversations', { listing_id: L.id, text: r.ask });
  await sleep(1500);
  await call(S.access_token, 'POST', `/v1/conversations/${C.id}/messages`, { text: r.reply });
  await sleep(4000);
  const sellerId = L.seller_id || L.seller?.id || L.account_id;
  const rep = await call(B.access_token, 'POST', '/v1/reports', { account_id: sellerId, conversation_id: C.id, reason: 'scam', note: r.note });
  console.log(i, 'report', rep.id, rep.status);
  Object.assign(c, { listing: L.id, seller: sellerId, conv: C.id, report: rep.id }); save();
  if (i < RING.length - 1) await sleep(20000);
}
console.log('done');
