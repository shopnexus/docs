// d2-listings.mjs [keep-id]: list the demo seller's listings and drafts; with "delete" removes all except keep.
import fs from 'node:fs';
import { call } from './api.mjs';
const t = JSON.parse(fs.readFileSync('d2-state.json')).seller.access_token;
const [cmd, keep] = process.argv.slice(2);
for (const pane of ['on_sale', 'sold']) {
  let r; try { r = await call(t, 'GET', `/v1/screens/my-listings?pane=${pane}&limit=50`); } catch (e) { console.log(pane, e.status); continue; }
  const items = r.items || r.listings || [];
  for (const it of items) {
    const l = it.listing || it;
    console.log(pane, l.id, l.status, l.title);
    if (cmd === 'delete' && l.id !== keep) { try { await call(t, 'DELETE', `/v1/listings/${l.id}`); console.log('  deleted'); } catch (e) { console.log('  delete failed', e.message.slice(0, 200)); } }
  }
}
const d = await call(t, 'GET', '/v1/listing-drafts');
for (const x of d.items || []) { console.log('draft', x.id, x.title); if (cmd === 'delete') { await call(t, 'DELETE', `/v1/listing-drafts/${x.id}`).then(() => console.log('  deleted'), (e) => console.log('  fail', e.message.slice(0, 150))); } }
