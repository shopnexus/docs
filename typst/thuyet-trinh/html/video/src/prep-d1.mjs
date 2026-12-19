// Demo 1 prep, off camera: fresh seller (GHN linked, pickup, listing) and buyer (address).
import fs from 'node:fs';
import { quickAccount, call, upload, sleep } from './api.mjs';
const P = '/home/beanbocchi/shopnexus/server/internal/discovery/eval/testdata/photos/';
const F = process.env.STATE || 'd1-state.json';
const st = { seller: await quickAccount('Chrome trên Linux'), buyer: await quickAccount('Chrome trên Linux') };
const save = () => fs.writeFileSync(F, JSON.stringify(st, null, 1), { mode: 0o600 });
save();
const S = st.seller, B = st.buyer, s = S.access_token, b = B.access_token;
if (S.account.display_name === B.account.display_name) await call(b, 'PATCH', '/v1/accounts/me', { display_name: 'Trần Bảo Ngọc' });
for (const a of [S, B]) { a.me = await call(a.access_token, 'GET', '/v1/accounts/me'); a.name = a.me.display_name; a.phone = a.me.identities.find((i) => i.kind === 'phone').value.replace('+84', '0'); }
save();
console.log('existing addresses', (await call(s, 'GET', '/v1/addresses')).items?.length, (await call(b, 'GET', '/v1/addresses')).items?.length);
const sa = await call(s, 'POST', '/v1/addresses', { name: S.name, phone: S.phone, street: '128 Nguyễn Thị Minh Khai', commune_code: '26743', kind: 'home', is_default: true });
await call(s, 'PUT', '/v1/carrier-accounts/ghn', { token: 'ghn-demo-token-' + Math.random().toString(16).slice(2, 8), shop_id: String(4000000 + Math.floor(Math.random() * 999999)) });
await call(s, 'PUT', '/v1/me/shipping-settings', { pickup: { address_id: sa.id, phone: S.phone } });
const photos = [await upload(s, P + 'q-sony-xm4.jpg'), await upload(s, P + 'sony-xm4.jpg')];
const l = await call(s, 'POST', '/v1/listings', { title: 'Tai nghe Sony WH-1000XM4 đen, chống ồn tốt', price: 3200000, category_code: 'phones.headphones', condition: 'used', allow_offers: true, commune_code: '26743', photos });
st.listing = { id: l.id, slug: l.slug }; save();
for (let i = 0; i < 30; i++) { const g = await call(s, 'GET', '/v1/listings/' + l.id); if (g.status !== 'processing') { console.log('listing', g.status, g.slug); st.listing.slug = g.slug; break; } await sleep(2000); }
const ba = await call(b, 'POST', '/v1/addresses', { name: B.name, phone: B.phone, street: '45 Lê Văn Sỹ', commune_code: '26878', kind: 'home', is_default: true });
st.buyerAddress = ba.id; st.sellerAddress = sa.id; save();
console.log('buyer', B.name, 'seller', S.name, 'accounts', S.account.id, B.account.id);
