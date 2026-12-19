// delacc.mjs <file> [key]: refresh then DELETE /v1/accounts/me for that stored session.
import fs from 'node:fs';
import { call } from './api.mjs';
import { refresh } from './tokens.mjs';
const [file, key] = process.argv.slice(2);
if (!(await refresh(file, key))) process.exit(1);
const st = JSON.parse(fs.readFileSync(file)); const t = key ? st[key] : st;
const me = await call(t.access_token, 'GET', '/v1/accounts/me');
try { const r = await call(t.access_token, 'DELETE', '/v1/accounts/me'); console.log('deleted', me.display_name, me.id, JSON.stringify(r)?.slice(0, 200)); }
catch (e) { console.log('delete failed', me.display_name, e.message.slice(0, 300)); }
