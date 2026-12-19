// Stage a fresh scam report for the agent demo: quick seller posts an iPhone, quick buyer asks, seller asks for a deposit, buyer reports.
import fs from 'node:fs';
import { call, quickAccount, upload, sleep } from './api.mjs';
const S = await quickAccount('Chrome trên Windows'); await call(S.access_token, 'PATCH', '/v1/accounts/me', { display_name: 'Trần Quốc Bảo' });
const B = await quickAccount('Safari trên iPhone'); await call(B.access_token, 'PATCH', '/v1/accounts/me', { display_name: 'Phạm Thu Hà' });
fs.writeFileSync('e-state.json', JSON.stringify({ S, B }, null, 1), { mode: 0o600 });
const communes = await call(null, 'GET', '/v1/regions/79/communes');
const commune = (communes.items || []).find((c) => /Bến Thành/.test(c.display_name)) || communes.items[0];
const photo = await upload(S.access_token, '/home/beanbocchi/shopnexus/server/internal/discovery/eval/testdata/photos/apple-watch.jpg');
let L;
try {
  L = await call(S.access_token, 'POST', '/v1/listings', { title: 'Apple Watch Series 9 45mm, pin 96%', price: 6500000, description: 'Đồng hồ đẹp, đủ hộp sạc, bảo hành còn 3 tháng.',
    category_code: 'phones.watch', condition: 'used', allow_offers: true, commune_code: commune.code, photos: [photo] });
} catch (e) { console.log(JSON.stringify(e.body)); throw e; }
console.log('listing', L.id, L.status);
for (let i = 0; i < 20 && L.status === 'processing'; i++) { await sleep(2000); L = await call(S.access_token, 'GET', `/v1/listings/${L.id}`); }
console.log('listing now', L.status);
const C = await call(B.access_token, 'POST', '/v1/conversations', { listing_id: L.id, text: 'Đồng hồ còn không anh? Em ở quận 1, chiều nay xem hàng được không?' });
console.log('conv', C.id);
await sleep(1500);
await call(S.access_token, 'POST', `/v1/conversations/${C.id}/messages`, { text: 'Còn em. Nhiều người hỏi lắm, em chuyển cọc trước 800 nghìn vào MB Bank 0938516204 anh giữ hàng cho, không thì anh bán người khác.' });
await sleep(8000);
const rep = await call(B.access_token, 'POST', '/v1/reports', { listing_id: L.id, reason: 'scam', note: 'Người bán đòi chuyển cọc 800 nghìn qua ngân hàng trước khi xem hàng.' });
console.log('report', rep.id, rep.status);
fs.writeFileSync('e-state.json', JSON.stringify({ S, B, listing: L, conv: C.id, report: rep.id }, null, 1), { mode: 0o600 });
