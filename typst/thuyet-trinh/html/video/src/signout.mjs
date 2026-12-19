// signout.mjs <file> [key]: delete that session's listings (if any) and sign it out.
import fs from 'node:fs';
import { call } from './api.mjs';
import { refresh } from './tokens.mjs';
const [file, key] = process.argv.slice(2);
if (!(await refresh(file, key))) process.exit(0);
const t = (key ? JSON.parse(fs.readFileSync(file))[key] : JSON.parse(fs.readFileSync(file))).access_token;
for (const pane of ['on_sale', 'sold']) {
  const r = await call(t, 'GET', `/v1/screens/my-listings?pane=${pane}&limit=50`).catch(() => ({ items: [] }));
  for (const it of r.items || []) { const l = it.listing || it; await call(t, 'DELETE', `/v1/listings/${l.id}`).then(() => console.log(file, key, 'deleted listing', l.status, l.title), (e) => console.log(file, key, 'listing', l.status, 'not deleted', e.status)); }
}
await call(t, 'DELETE', '/v1/auth/sessions/current').then(() => console.log(file, key, 'signed out'), (e) => console.log('signout', e.status));
