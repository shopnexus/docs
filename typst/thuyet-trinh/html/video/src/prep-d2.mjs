// Demo 2 prep, off camera: the seller is a real (not quick) account, since listing reads and
// price guides refuse quick accounts. Email-code sign-in on dev (code read from the server logs),
// a phone in the dev-only range, an address and GHN. Writes d2-state.json.
import fs from 'node:fs';
import crypto from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { call, sleep } from './api.mjs';

const EMAIL = process.env.EMAIL || 'demo2-seller@devseed.test';
const NAME = 'Phạm Gia Huy';
const cl = (cmd) => execFileSync('sh', ['/home/beanbocchi/shopnexus/tmp/cl.sh', cmd], { encoding: 'utf8' });

const since = new Date().toISOString().replace(/\.\d+Z$/, 'Z');
const ch = await call(null, 'POST', '/v1/auth/email-codes', { email: EMAIL });
let code = '';
for (let i = 0; i < 6 && !code; i++) {
  await sleep(2500);
  const pods = cl("kubectl -n shopnexus-dev get pods --no-headers -o custom-columns=:metadata.name | grep '^server-'").trim().split('\n');
  const logs = pods.map((p) => cl(`kubectl -n shopnexus-dev logs ${p} --since-time=${since}`)).join('\n');
  code = logs.split('\n').filter((l) => l.includes(`"to":"${EMAIL}"`)).map((l) => l.match(/: (\d{6})/)?.[1]).filter(Boolean).pop() || '';
}
if (!code) throw new Error('no email code in the logs');
const S = await call(null, 'POST', '/v1/auth/sign-in', { email_code: { challenge_id: ch.challenge_id, code }, device_name: 'Chrome trên Linux' });
const st = { seller: S };
const save = () => fs.writeFileSync('d2-state.json', JSON.stringify(st, null, 1), { mode: 0o600 });
save();
const s = S.access_token;
await call(s, 'PATCH', '/v1/accounts/me', { display_name: NAME });
let me = await call(s, 'GET', '/v1/accounts/me');
if (!me.identities.some((i) => i.kind === 'phone')) {
  const phone = '+8490999' + String(crypto.randomInt(0, 10000)).padStart(4, '0');
  const sql = `INSERT INTO account.identities (id, account_id, kind, identifier) VALUES (uuidv7(), '${me.id}', 'phone', '${phone}')`;
  console.log(cl(`kubectl -n shopnexus-dev exec postgres-1 -c postgres -- psql -d app -c "${sql}"`).trim());
  me = await call(s, 'GET', '/v1/accounts/me');
}
S.me = me; S.name = me.display_name;
S.phone = me.identities.find((i) => i.kind === 'phone').value.replace('+84', '0');
save();
const addrs = (await call(s, 'GET', '/v1/addresses')).items || [];
const addr = addrs[0] || await call(s, 'POST', '/v1/addresses', { name: S.name, phone: S.phone, street: '128 Nguyễn Thị Minh Khai', commune_code: '26743', kind: 'home', is_default: true });
// COD ready, so "Đăng tin" confirms instead of opening the setup gate.
await call(s, 'PUT', '/v1/carrier-accounts/ghn', { token: 'ghn-demo-token-' + crypto.randomBytes(3).toString('hex'), shop_id: String(4000000 + crypto.randomInt(999999)) });
await call(s, 'PUT', '/v1/me/shipping-settings', { pickup: { address_id: addr.id, phone: S.phone } });
console.log('seller', S.name, S.phone, S.account.id, 'addresses', addrs.length);
