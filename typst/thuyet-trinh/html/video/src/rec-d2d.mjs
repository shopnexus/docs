// Demo 2, part D: staff asks the console agent about the report case; the agent
// proposes hiding the listing and the staff member approves (APPROVE=0 rejects, for tests).
import fs from 'node:fs';
import { Session, click, type, cursor, moveTo, btn, sleep } from './rec.mjs';
import { CONSOLE } from './console.mjs';

export async function recordConsole(out = 'raw/d2d', approve = process.env.APPROVE !== '0') {
  const R = new Session(out); await R.launch();
  const P = await R.pane('staff', { width: 1500, height: 672, dpr: 1.25, storage: 'd2-staff-storage.json' });
  const p = P.page;
  let ok = false;
  try {
    await p.goto(`${CONSOLE}/reports`, { waitUntil: 'networkidle' });
    const fold = p.getByRole('button', { name: 'Collapse the sidebar' });
    if (await fold.isVisible().catch(() => false)) { await fold.click(); await sleep(600); }
    await sleep(500); await R.startCapture(); await sleep(1200);
    R.step(4, 'Trợ lý AI đề xuất ẩn tin, nhân viên duyệt');
    R.cap('Nhân viên mở hồ sơ báo cáo trên trang điều hành.');
    await click(p, p.locator('a:visible, button:visible', { hasText: 'Phạm Gia Huy' }).first(), { after: 1800 });
    R.cap('Nhân viên nhờ trợ lý AI kiểm tra hồ sơ này.');
    await click(p, btn(p, /Ask the agent/), { after: 1500 });
    await click(p, p.locator('button:visible', { hasText: /assistant/ }).last(), { after: 700 });
    await click(p, p.locator(':is(button,[role=menuitem],[role=option]):visible', { hasText: 'Moderation assistant' }).first(), { after: 500 });
    await type(p, p.locator('textarea:visible').first(), 'Kiểm tra hồ sơ báo cáo này. Nếu tin bị báo cáo có dấu hiệu lừa đảo, hãy đề xuất ẩn tin để tôi duyệt.', { delay: [30, 60] });
    await p.keyboard.press('Enter');
    await cursor(p, false);
    R.cap('Trợ lý đọc hồ sơ, tài khoản và tin đăng bằng các công cụ chỉ đọc.');
    const t0 = Date.now();
    const approveBtn = p.getByRole('button', { name: /^Approve$/ }).first();
    for (let round = 0; ; round++) {
      const done = p.getByText(/tokens$/).last();
      const r = await Promise.race([approveBtn.waitFor({ state: 'visible', timeout: 150000 }).then(() => 'approve'), done.waitFor({ state: 'visible', timeout: 150000 }).then(() => 'answered')]);
      if (r === 'approve') break;
      if (round > 1) throw new Error('no proposal');
      if (await approveBtn.isVisible()) break;
      R.log('answered-without-proposal', { round });
      const chip = p.locator('button:visible').filter({ hasText: /ẩn tin/ }).first();
      if (!(await chip.count())) throw new Error('no proposal chip');
      R.cap('Nhân viên chọn gợi ý ẩn tin của trợ lý.');
      await click(p, chip, { after: 800 }); await cursor(p, false);
    }
    R.log('proposal', { ms: Date.now() - t0 });
    await sleep(1200);
    R.cap('Trợ lý đề xuất ẩn tin; thao tác chỉ chạy khi nhân viên duyệt.');
    await moveTo(p, p.getByText(/waits? for your approval/).first().locator('xpath=ancestor::*[.//button][1]'));
    await sleep(2200);
    if (approve) {
      await click(p, approveBtn, { after: 1500 });
      R.cap('Nhân viên duyệt, tin đăng bị ẩn khỏi chợ.');
      await p.getByText(/Approved by/).first().waitFor({ timeout: 30000 }).catch(() => {});
    } else {
      await click(p, p.getByRole('button', { name: /^Reject$/ }).first(), { after: 1500 });
    }
    await cursor(p, false);
    await p.getByText(/tokens$/).last().waitFor({ timeout: 60000 }).catch(() => {});
    await sleep(3000);
    R.log('end'); ok = true;
  } catch (e) { console.log('FAILED D', e.message.split('\n')[0]); await p.screenshot({ path: R.dir + '/fail.png' }).catch(() => {}); R.log('failed', { msg: e.message.split('\n')[0] }); }
  finally { fs.writeFileSync('d2-staff-storage.json', JSON.stringify(await P.ctx.storageState()), { mode: 0o600 }); await R.finish(); }
  return ok;
}
if (process.argv[1].endsWith('rec-d2d.mjs')) await recordConsole();
