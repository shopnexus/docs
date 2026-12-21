// Demo 2, part D: a staff member asks the console assistant about a new scam report. It checks the waiting
// cases and finds three new accounts asking deposits to one bank account, which the model never reads (the
// guard names it); the member reveals it, then approves suspending the three. Stage the ring first (stage-ring.mjs); the agent needs accounts.suspend. Waits play fast (compose 'ff').
import fs from 'node:fs';
import { Session, click, type, cursor, moveTo, sleep } from './rec.mjs';
import { CONSOLE } from './console.mjs';

const RING = JSON.parse(fs.readFileSync(process.env.STATE || 'ring-state.json'));
const SELLER = process.env.SELLER || 'Phan Đức Thịnh';
const Q = {
  ask: ' Vụ này có phải lừa đảo không? Đối chiếu với các vụ đang chờ giúp tôi.',
  suspend: 'Khóa tạm cả ba tài khoản này giúp tôi.',
};

const out = process.argv[2] || 'raw/d2r';
const R = new Session(out); await R.launch();
// 1340x600 CSS px at 1.4x: the same 1876x840 frame, with text large enough to read on a projector
const P = await R.pane('staff', { width: 1340, height: 600, dpr: 1.4, storage: 'staff-storage.json' });
const p = P.page;
const done = () => p.getByText(/tokens$/);
const approveBtns = () => p.getByRole('button', { name: /^Approve$/ });
async function wait(before, { approvals = 0, timeout = 240000 } = {}) {
  R.log('ff', { on: true }); const t0 = Date.now(); let seen = 0, stable = 0;
  for (;;) {
    if ((await done().count()) > before) break;
    if (approvals) {
      const n = await approveBtns().count();
      if (n >= approvals) break;
      // the turn may ask fewer approvals than expected: stop once the count holds for 8 s
      if (n > 0 && n === seen) { if (++stable >= 32) break; } else stable = 0;
      seen = n;
    }
    if (Date.now() - t0 > timeout) throw new Error('turn timeout');
    await sleep(250);
  }
  await sleep(600); R.log('ff', { on: false, ms: Date.now() - t0 });
}
async function ask(text, { append = false } = {}) {
  const before = await done().count();
  const ta = p.locator('textarea:visible').first();
  if (append) { await click(p, ta, { after: 250 }); await p.keyboard.press('End'); for (const ch of text) { await p.keyboard.type(ch); await sleep(30 + Math.random() * 30); } await sleep(300); }
  else await type(p, ta, text, { delay: [28, 55] });
  await p.keyboard.press('Enter'); await cursor(p, false);
  return before;
}
const show = async (loc, block = 'start') => {
  await loc.evaluate((el, b) => el.scrollIntoView({ behavior: 'smooth', block: b }), block, { timeout: 3000 }).catch(() => {});
  await sleep(900);
};
const lastAnswer = () => p.locator('text=/^Worked for/').last();
const chips = () => lastAnswer().locator('xpath=following::button[contains(@class,"min-h-9") and contains(@class,"rounded-full")]');
async function newChip(re, not) {
  const all = chips(), n = await all.count();
  for (let i = 0; i < n; i++) {
    const t = await all.nth(i).innerText().catch(() => '');
    if (re.test(t) && !(not && not.test(t))) return all.nth(i);
  }
  return null;
}
const fold = async () => {
  const f = p.getByRole('button', { name: 'Collapse the sidebar' });
  if (await f.isVisible().catch(() => false)) { await f.click(); await sleep(600); }
};

let ok = false;
try {
  await p.goto(`${CONSOLE}/reports`, { waitUntil: 'networkidle' });
  await fold();
  await p.getByRole('button').filter({ hasText: SELLER }).first().click(); await sleep(1500);
  await cursor(p, false);
  await R.startCapture(); await sleep(1000);
  R.step(4, 'Trợ lý AI hỗ trợ nhân viên điều hành');

  R.cap('Một vụ báo cáo mới: người bán đòi chuyển cọc vào tài khoản ngân hàng trước khi xem hàng.');
  await moveTo(p, p.getByText(/Người bán đòi chuyển cọc/).first()); await sleep(1800);
  R.cap('Nhân viên hỏi trợ lý AI ngay từ vụ báo cáo.');
  await click(p, p.getByRole('button', { name: /Ask the agent/ }), { after: 1200 });
  await wait(await ask(Q.ask, { append: true }));

  R.cap('Trợ lý tự đọc các vụ đang chờ và thấy ba tài khoản mới cùng đòi cọc vào một số tài khoản.');
  await show(lastAnswer()); await sleep(1500);
  const table = p.locator('table').last();
  if (await table.count()) { await show(table, 'center'); await sleep(3000); }
  // a chip in the text, not in a table, whose scroll box would clip its popup
  const hidden = p.locator('button[title^="Personal data hidden"]:not(table *)').first();
  if (await hidden.count()) {
    await show(hidden, 'center'); await sleep(800);
    R.cap('Mô hình chưa từng đọc số tài khoản, chỉ thấy nhãn ẩn; nhãn trùng nên biết là cùng một số.');
    await moveTo(p, hidden); await sleep(2200);
    R.cap('Chỉ nhân viên mới xem được số thật.');
    await click(p, hidden, { ring: false, after: 3200 });
    await p.keyboard.press('Escape'); await sleep(500);
  } else console.log('NO HIDDEN CHIP');
  await p.mouse.wheel(0, 500); await sleep(2200);

  let before = await done().count();
  const sus = await newChip(/(Khóa|đình chỉ).*(3|ba|cả)/i);
  if (sus) { await show(sus, 'center'); R.cap('Nhân viên chọn gợi ý của trợ lý: khóa tạm cả ba tài khoản.'); await click(p, sus, { after: 300 }); }
  else { R.cap('Nhân viên yêu cầu khóa tạm cả ba tài khoản.'); await type(p, p.locator('textarea:visible').first(), Q.suspend, { delay: [28, 55] }); await p.keyboard.press('Enter'); }
  await cursor(p, false);
  await wait(before, { approvals: 3 });
  R.cap('Trợ lý chỉ đề xuất; mỗi thay đổi là một thẻ chờ nhân viên duyệt.');
  await show(approveBtns().first(), 'center'); await sleep(2500);
  for (let i = 0; i < 3 && await approveBtns().count(); i++) {
    if (i === 0) R.cap('Nhân viên duyệt từng thẻ; ba tài khoản bị khóa, trợ lý biết kết quả ở lượt sau.');
    await click(p, approveBtns().first(), { after: 900 });
  }
  await cursor(p, false);
  await p.getByText(/Approved by/).first().waitFor({ timeout: 30000 }).catch(() => {});
  for (let t0 = Date.now(); Date.now() - t0 < 90000 && await p.getByRole('button', { name: /^Pause$/ }).isVisible().catch(() => false);) await sleep(250);
  await sleep(2500);

  // the approved cards, then the case: the seller's account is now suspended
  await show(p.getByText(/Approved by/).last(), 'center'); await sleep(2500);
  R.log('end'); ok = true;
} catch (e) { console.log('FAILED', e.message.split('\n')[0]); await p.screenshot({ path: R.dir + '/fail.png' }).catch(() => {}); R.log('failed', { msg: e.message.split('\n')[0] }); }
finally { fs.writeFileSync('staff-storage.json', JSON.stringify(await P.ctx.storageState()), { mode: 0o600 }); await R.finish(); }
console.log('ok', ok, p.url());
