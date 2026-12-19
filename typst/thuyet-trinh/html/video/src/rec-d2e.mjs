// Demo 2, part D: a staff member works with the console assistant from the chat. It sums up the day and
// suggests next steps, reviews a report case, proposes hiding the listing and waits for approval, then
// explains a flow with a diagram and charts the morning's traffic. The assistant needs listings.hide for
// the take. Waits for the model play fast (compose 'ff').
import fs from 'node:fs';
import { Session, click, type, cursor, moveTo, sleep } from './rec.mjs';
import { CONSOLE } from './console.mjs';

const Q = {
  day: 'Hôm nay có việc gì cần tôi xử lý không?',
  review: 'Xem kỹ vụ báo cáo lừa đảo mới giúp tôi.',
  hide: 'Ẩn tin này trong lúc chờ xác minh.',
  flow: 'Quy trình xử lý một báo cáo lừa đảo diễn ra thế nào? Vẽ sơ đồ giúp tôi.',
  health: 'Từ 10 giờ sáng nay hệ thống có lúc nào chậm không? Vẽ biểu đồ lưu lượng và độ trễ giúp tôi.',
};

export async function recordAgent(out = 'raw/d2e', storage = 'd2e-staff-storage.json') {
  const R = new Session(out); await R.launch();
  // 80% zoom: the same 1875x840 frame shows more of the chat
  const P = await R.pane('staff', { width: 1875, height: 840, dpr: 1, storage });
  const p = P.page;
  const done = () => p.getByText(/tokens$/);
  const approveBtn = p.getByRole('button', { name: /^Approve$/ }).first();
  // Plays the wait fast until the turn ends (or, with approval, until its card shows).
  async function wait(before, { approval = false, timeout = 180000 } = {}) {
    R.log('ff', { on: true }); const t0 = Date.now();
    for (;;) {
      if ((await done().count()) > before) break;
      if (approval && await approveBtn.isVisible().catch(() => false)) break;
      if (Date.now() - t0 > timeout) throw new Error('turn timeout');
      await sleep(250);
    }
    await sleep(600); R.log('ff', { on: false, ms: Date.now() - t0 });
  }
  async function ask(text) {
    const before = await done().count();
    await type(p, p.locator('textarea:visible').first(), text, { delay: [28, 55] });
    await p.keyboard.press('Enter'); await cursor(p, false);
    return before;
  }
  const show = async (loc, block = 'start') => {
    await loc.evaluate((el, b) => el.scrollIntoView({ behavior: 'smooth', block: b }), block, { timeout: 3000 }).catch(() => {});
    await sleep(900);
  };
  const lastAnswer = () => p.locator('text=/^Worked for/').last();
  // quick-reply chips (not the inline entity links) that follow the last answer
  const chips = () => lastAnswer().locator('xpath=following::button[contains(@class,"min-h-9") and contains(@class,"rounded-full")]');
  async function newChip(re, not) {
    const all = chips(), n = await all.count();
    for (let i = n - 1; i >= 0; i--) {
      const t = await all.nth(i).innerText().catch(() => '');
      if (re.test(t) && !(not && not.test(t))) return all.nth(i);
    }
    return null;
  }
  let ok = false;
  try {
    await p.goto(`${CONSOLE}/`, { waitUntil: 'networkidle' });
    const fold = p.getByRole('button', { name: 'Collapse the sidebar' });
    if (await fold.isVisible().catch(() => false)) { await fold.click(); await sleep(600); }
    await sleep(500); await R.startCapture(); await sleep(1200);
    R.step(4, 'Trợ lý AI hỗ trợ nhân viên điều hành');

    R.cap('Nhân viên hỏi trợ lý AI ngay trong khung chat của trang điều hành.');
    await wait(await ask(Q.day));
    R.cap('Trợ lý tự đọc ticket, báo cáo, phản hồi và số liệu hệ thống, rồi gợi ý việc tiếp theo.');
    await show(lastAnswer()); await sleep(2600);
    // quick replies differ per run; pick one that reviews the report case, else ask it
    const chip = await newChip(/báo cáo|tài khoản|lịch sử|Xem/, /ticket|phản hồi|Ẩn|Chưa cần|Soạn/i);
    if (chip) { await show(chip, 'center'); await sleep(600); }
    else { await show(chips().last(), 'center'); await sleep(1200); }

    let before = await done().count();
    if (chip) { R.cap('Nhân viên chọn một gợi ý: trợ lý xem kỹ vụ báo cáo lừa đảo mới.'); await click(p, chip, { after: 300 }); }
    else { R.cap('Nhân viên nhờ trợ lý xem kỹ vụ báo cáo lừa đảo mới.'); await type(p, p.locator('textarea:visible').first(), Q.review, { delay: [28, 55] }); await p.keyboard.press('Enter'); }
    await cursor(p, false);
    await wait(before);
    R.cap('Trợ lý đối chiếu tài khoản, tin đăng và báo cáo; số điện thoại được che trước khi đến mô hình.');
    await show(lastAnswer()); await sleep(1500);
    await p.mouse.wheel(0, 260); await sleep(2600);

    // the review usually ends with a quick reply that hides the listing
    const hideChip = await newChip(/^\s*Ẩn tin/);
    before = await done().count();
    if (hideChip) {
      await show(hideChip, 'center'); R.cap('Nhân viên chọn gợi ý ẩn tin của trợ lý.');
      await click(p, hideChip, { after: 300 });
    } else {
      R.cap('Nhân viên yêu cầu ẩn tin trong lúc chờ xác minh.');
      await type(p, p.locator('textarea:visible').first(), Q.hide, { delay: [28, 55] }); await p.keyboard.press('Enter');
    }
    await cursor(p, false);
    await wait(before, { approval: true });
    R.cap('Trợ lý chỉ đề xuất; thay đổi chạy khi nhân viên bấm duyệt.');
    await moveTo(p, p.getByText(/waits? for your approval/).first().locator('xpath=ancestor::*[.//button][1]'));
    await sleep(2200);
    await click(p, approveBtn, { after: 600 }); await cursor(p, false);
    R.cap('Nhân viên duyệt, tin đăng bị ẩn khỏi chợ; trợ lý biết kết quả ở lượt sau.');
    await p.getByText(/Approved by/).first().waitFor({ timeout: 30000 });
    await sleep(800);
    // the turn may still be writing its reply when the card is approved
    for (let t0 = Date.now(); Date.now() - t0 < 60000 && await p.getByRole('button', { name: /^Pause$/ }).isVisible().catch(() => false);) await sleep(250);
    await sleep(2200);

    R.cap('Nhân viên hỏi nghiệp vụ; trợ lý trả lời từ tài liệu hệ thống, kèm sơ đồ.');
    await wait(await ask(Q.flow));
    await show(p.locator('[role=img][aria-label=Diagram]').last(), 'center'); await sleep(3200);
    await show(p.getByText('From the docs').last(), 'center'); await sleep(1800);

    R.cap('Trợ lý đọc số liệu giám sát, vẽ biểu đồ và chỉ ra đợt tăng tải sáng nay.');
    await wait(await ask(Q.health), { timeout: 240000 });
    await show(p.locator('.vega-answer').last(), 'center'); await sleep(3500);
    // then the first heading after the chart (its findings), or a little further down
    const after = p.locator('.vega-answer').last().locator('xpath=following::*[self::strong or self::h2 or self::h3][1]');
    if (await after.count()) await show(after, 'start'); else { await p.mouse.wheel(0, 420); await sleep(900); }
    await sleep(4000);
    R.log('end'); ok = true;
  } catch (e) { console.log('FAILED E', e.message.split('\n')[0]); await p.screenshot({ path: R.dir + '/fail.png' }).catch(() => {}); R.log('failed', { msg: e.message.split('\n')[0] }); }
  finally { fs.writeFileSync(storage, JSON.stringify(await P.ctx.storageState()), { mode: 0o600 }); await R.finish(); }
  return ok;
}
if (process.argv[1].endsWith('rec-d2e.mjs')) await recordAgent();
