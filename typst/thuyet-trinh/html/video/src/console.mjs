// Console sign-in for a throwaway admin inside a Playwright context (cookie lands in its jar).
import crypto from 'node:crypto';
import fs from 'node:fs';
export const CONSOLE = 'https://console.shopnexus.id.vn';
const API = 'https://api.shopnexus.id.vn';
const H = { 'X-Requested-With': 'shopnexus-console', 'Content-Type': 'application/json', Origin: CONSOLE };
function b32(s) { const a = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567'; let bits = ''; for (const c of s.replace(/=+$/, '')) bits += a.indexOf(c).toString(2).padStart(5, '0'); const out = []; for (let i = 0; i + 8 <= bits.length; i += 8) out.push(parseInt(bits.slice(i, i + 8), 2)); return Buffer.from(out); }
function totp(secret) { const b = Buffer.alloc(8); b.writeBigUInt64BE(BigInt(Math.floor(Date.now() / 30000))); const m = crypto.createHmac('sha1', b32(secret)).update(b).digest(); const o = m[19] & 15; return String((m.readUInt32BE(o) & 0x7fffffff) % 1000000).padStart(6, '0'); }
export async function consoleLogin(ctx, email, tempFile) {
  const temp = fs.readFileSync(tempFile, 'utf8').match(/temporary password: (\S+)/)[1];
  const neu = 'Demo-video-' + crypto.randomBytes(8).toString('hex');
  const post = (path, data) => ctx.request.post(API + path, { headers: H, data });
  let r = await post('/v1/console/login', { email, password: temp, new_password: neu }); console.log('login1', r.status());
  r = await post('/v1/console/login/totp-enrollment', { email, password: neu }); console.log('enroll', r.status());
  const sec = (await r.json()).secret;
  r = await post('/v1/console/login', { email, password: neu, code: totp(sec) }); console.log('login2', r.status());
  return r.ok();
}
export async function consoleLogout(ctx) { const r = await ctx.request.post(API + '/v1/console/logout', { headers: H }); console.log('logout', r.status()); }
