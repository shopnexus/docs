// Sign the throwaway admin in, save the storage state, print the console agents and the guard switch.
// node setup-staff.mjs [grant]: grant adds the change capabilities the take needs (saved to agent-caps.json to restore).
import fs from 'node:fs';
import { chromium, CHROME } from './pw.mjs';
import { consoleLogin, CONSOLE } from './console.mjs';
const API = 'https://api.shopnexus.id.vn';
const H = { 'X-Requested-With': 'shopnexus-console', 'Content-Type': 'application/json', Origin: CONSOLE };
const b = await chromium.launch({ executablePath: CHROME });
const ctx = await b.newContext(fs.existsSync('staff-storage.json') ? { storageState: 'staff-storage.json' } : {});
const email = fs.readFileSync('admin-email.txt', 'utf8').trim();
if (!fs.existsSync('staff-storage.json')) {
  if (!(await consoleLogin(ctx, email, 'admin.txt'))) throw new Error('login failed');
  fs.writeFileSync('staff-storage.json', JSON.stringify(await ctx.storageState()), { mode: 0o600 });
}
const get = async (p) => { const r = await ctx.request.get(API + p, { headers: H }); return [r.status(), await r.json().catch(() => null)]; };
const [s1, agents] = await get('/v1/console/settings/agents');
console.log('agents', s1);
for (const a of agents.items || agents) console.log(a.id, a.name, a.kind || '', a.enabled, JSON.stringify(a.capabilities));
console.log('guardrails', JSON.stringify((await get('/v1/console/settings/guardrails'))[1]));
const mode = process.argv[2];
if (mode === 'grant' || mode === 'restore') {
  const a = (agents.items || agents).find((x) => /Console assistant/i.test(x.name));
  let caps;
  if (mode === 'grant') {
    if (!fs.existsSync('agent-caps.json')) fs.writeFileSync('agent-caps.json', JSON.stringify({ id: a.id, capabilities: a.capabilities }));
    caps = [...new Set([...a.capabilities, 'accounts.suspend'])].filter((c) => c !== 'reports.resolve' && c !== 'listings.hide');
  } else caps = JSON.parse(fs.readFileSync('agent-caps.json')).capabilities;
  const r = await ctx.request.patch(`${API}/v1/console/settings/agents/${a.id}`, { headers: H, data: { capabilities: caps } });
  console.log(mode, r.status(), JSON.stringify((await r.json()).capabilities));
}
fs.writeFileSync('staff-storage.json', JSON.stringify(await ctx.storageState()), { mode: 0o600 });
await b.close();
