// Small client for the dev API: quick accounts, JSON calls with idempotency keys.
import crypto from 'node:crypto';
export const API = 'https://api.shopnexus.id.vn';
export const SITE = 'https://shopnexus.id.vn';
export async function call(token, method, path, body, extra = {}) {
  const headers = { 'content-type': 'application/json', ...extra };
  if (token) headers.authorization = `Bearer ${token}`;
  if (method !== 'GET') headers['Idempotency-Key'] = crypto.randomUUID();
  const r = await fetch(API + path, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) });
  const text = await r.text();
  let json; try { json = text ? JSON.parse(text) : null; } catch { json = text; }
  if (!r.ok) { const e = new Error(`${method} ${path} -> ${r.status} ${text.slice(0, 400)}`); e.status = r.status; e.body = json; throw e; }
  return json;
}
export async function quickAccount(device = 'Demo recorder') {
  return call(null, 'POST', '/v1/dev/quick-accounts', { device_name: device });
}
export function cookiesFor(t) {
  return [
    { name: 'sn_at', value: t.access_token, url: SITE, httpOnly: true, secure: true, sameSite: 'Lax' },
    { name: 'sn_rt', value: t.refresh_token, url: SITE, httpOnly: true, secure: true, sameSite: 'Lax' },
  ];
}
import fs from 'node:fs';
export async function upload(token, file, type = 'image/jpeg') {
  const data = fs.readFileSync(file);
  const u = await call(token, 'POST', '/v1/uploads', { content_type: type, size: data.length });
  const r = await fetch(u.url, { method: 'PUT', headers: u.headers, body: data });
  if (!r.ok) throw new Error(`PUT upload ${r.status} ${await r.text()}`);
  return u.upload_id;
}
export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
