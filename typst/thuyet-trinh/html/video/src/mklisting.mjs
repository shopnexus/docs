// mklisting.mjs <state>: a fresh listing for the state's seller (dry runs reuse the pair).
import fs from 'node:fs';
import { call, upload, sleep } from './api.mjs';
const F = process.argv[2]; const st = JSON.parse(fs.readFileSync(F));
const P = '/home/beanbocchi/shopnexus/server/internal/discovery/eval/testdata/photos/';
const s = st.seller.access_token;
const photos = [await upload(s, P + 'q-sony-xm4.jpg'), await upload(s, P + 'sony-xm4.jpg')];
const l = await call(s, 'POST', '/v1/listings', { title: 'Tai nghe Sony WH-1000XM4 đen, chống ồn tốt', price: 3200000, category_code: 'phones.headphones', condition: 'used', allow_offers: true, commune_code: '26743', photos });
for (let i = 0; i < 30; i++) { const g = await call(s, 'GET', '/v1/listings/' + l.id); if (g.status !== 'processing') { st.listing = { id: l.id, slug: g.slug }; console.log(g.status, g.slug); break; } await sleep(2000); }
fs.writeFileSync(F, JSON.stringify(st, null, 1), { mode: 0o600 });
