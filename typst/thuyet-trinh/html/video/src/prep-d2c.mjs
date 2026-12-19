// Part C prep, off camera: a quick seller (GHN linked, pickup, MacBook listing) in d2-state.json.
import fs from 'node:fs';
import { quickAccount, call, upload, sleep } from './api.mjs';
const P = '/home/beanbocchi/shopnexus/server/internal/discovery/eval/testdata/photos/';
const S = await quickAccount('Chrome trên Linux'); const s = S.access_token;
const st = { seller: S }; const save = () => fs.writeFileSync('d2-state.json', JSON.stringify(st, null, 1), { mode: 0o600 });
save();
await call(s, 'PATCH', '/v1/accounts/me', { display_name: 'Phạm Gia Huy' });
S.me = await call(s, 'GET', '/v1/accounts/me'); S.name = S.me.display_name;
S.phone = S.me.identities.find((i) => i.kind === 'phone').value.replace('+84', '0');
const sa = await call(s, 'POST', '/v1/addresses', { name: S.name, phone: S.phone, street: '128 Nguyễn Thị Minh Khai', commune_code: '26743', kind: 'home', is_default: true });
await call(s, 'PUT', '/v1/carrier-accounts/ghn', { token: 'ghn-demo-token-' + Math.random().toString(16).slice(2, 8), shop_id: String(4000000 + Math.floor(Math.random() * 999999)) });
await call(s, 'PUT', '/v1/me/shipping-settings', { pickup: { address_id: sa.id, phone: S.phone } });
const photos = [await upload(s, P + 'macbook-air-m1.jpg')];
const l = await call(s, 'POST', '/v1/listings', { title: 'MacBook Air 13 inch Xám không gian', price: 13500000, category_code: 'laptop.macbook', condition: 'used', allow_offers: true, commune_code: '26743', photos,
  description: 'MacBook Air 13 inch màu xám không gian, máy chạy ổn định, kèm sạc.' });
st.listing = { id: l.id, slug: l.slug }; save();
for (let i = 0; i < 30; i++) { const g = await call(s, 'GET', '/v1/listings/' + l.id); if (g.status !== 'processing') { console.log('listing', g.status, g.slug); st.listing.slug = g.slug; break; } await sleep(2000); }
save(); console.log('seller', S.name, S.account.id);
