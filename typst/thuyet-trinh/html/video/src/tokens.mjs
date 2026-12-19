// tokens.mjs <file> [key...]: refresh the stored tokens (rotates them) and write them back.
import fs from 'node:fs';
import { call } from './api.mjs';
export async function refresh(file, key) {
  const st = JSON.parse(fs.readFileSync(file)); const t = key ? st[key] : st;
  try {
    const n = await call(null, 'POST', '/v1/auth/refresh', { refresh_token: t.refresh_token });
    Object.assign(t, n); fs.writeFileSync(file, JSON.stringify(st, null, 1), { mode: 0o600 }); return true;
  } catch (e) { console.log(file, key || '', 'refresh failed', e.status); return false; }
}
if (process.argv[1].endsWith('tokens.mjs')) {
  const [file, ...keys] = process.argv.slice(2);
  for (const k of keys.length ? keys : [undefined]) console.log(file, k || '', await refresh(file, k));
}
