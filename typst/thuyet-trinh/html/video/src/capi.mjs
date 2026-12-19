// capi.mjs <METHOD> <path> [json]: console API call with the staff session.
import fs from 'node:fs';
import { request } from './pw.mjs';
const [m, p, body] = process.argv.slice(2);
const rq = await request.newContext({ storageState: process.env.ST || 'd2-staff-storage.json', extraHTTPHeaders: { 'X-Requested-With': 'shopnexus-console', Origin: 'https://console.shopnexus.id.vn' } });
const r = await rq.fetch('https://api.shopnexus.id.vn' + p, { method: m, data: body ? JSON.parse(body) : undefined });
console.log(r.status(), (await r.text()).slice(0, +(process.env.MAX || 3000)));
await rq.dispose();
