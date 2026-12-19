// Pickup for part D's last shot: reopen the chat, hold on the chart, scroll to the findings (TO regex).
// merge: node rec-d2e-pick.mjs merge <raw> <pick> <cut ms> replaces the raw take's tail after <cut> with the pickup.
import fs from 'node:fs';
import path from 'node:path';
import { Session, sleep, cursor } from './rec.mjs';
import { CONSOLE } from './console.mjs';
const [cmd, a, b, c] = process.argv.slice(2);
if (cmd === 'merge') {
  const tl = JSON.parse(fs.readFileSync(path.join(a, 'timeline.json'))), pk = JSON.parse(fs.readFileSync(path.join(b, 'timeline.json')));
  const cut = +c, pane = Object.keys(tl.panes)[0], start = pk.events.find((e) => e.type === 'start')?.t ?? pk.panes[pane].frames[0].t;
  tl.panes[pane].frames = tl.panes[pane].frames.filter((f) => f.t < cut)
    .concat(pk.panes[pane].frames.filter((f) => f.t >= start).map((f) => ({ t: cut + f.t - start, file: path.relative(path.join(a, pane), path.resolve(b, pane, f.file)) })));
  tl.events = tl.events.filter((e) => e.t < cut); tl.end = cut + pk.end - start;
  fs.writeFileSync(path.join(a, 'timeline.json'), JSON.stringify(tl)); console.log('merged, end', tl.end);
} else {
  const R = new Session(a || 'raw/d2e-pick'); await R.launch();
  const P = await R.pane('staff', { width: 1875, height: 840, dpr: 1, storage: 'd2e-staff-storage.json' });
  const p = P.page;
  await p.goto(`${CONSOLE}/agent/${b}`, { waitUntil: 'networkidle' });
  const fold = p.getByRole('button', { name: 'Collapse the sidebar' });
  if (await fold.isVisible().catch(() => false)) { await fold.click(); await sleep(600); }
  const chart = p.locator('.vega-answer').last();
  await chart.waitFor({ timeout: 20000 }); await sleep(2500);
  await chart.evaluate((el) => el.scrollIntoView({ block: 'center' })); await sleep(1500);
  await cursor(p, false); await sleep(400);
  await R.startCapture(); R.log('start'); await sleep(1800);
  await p.getByText(new RegExp(process.env.TO || 'Diễn biến')).last().evaluate((el) => el.scrollIntoView({ behavior: 'smooth', block: 'start' }));
  await sleep(+(process.env.HOLD || 5000)); R.log('end');
  await R.finish();
}
