// Slide version of common/figs/kien-truc.mjs: same layers, one name per box.
import { sheet, tone } from "../../../common/figs/draw.mjs";

const s = sheet(1600, 670);
const col = [350, 624, 898], cw = 252, cx = col.map((x) => x + cw / 2);
const big = { size: 31 };

// Ứng dụng khách
s.step(0.1);
s.zone(330, 10, 840, 150, tone.slate, "Ứng dụng khách");
["Android", "Website", "Trang điều hành"].forEach((t, i) => s.card(col[i], 52, cw, 90, t, null, big));
s.step(0.4);
for (const x of cx) s.arrow([[x, 142], [x, 238]]);
s.text(cx[1] + 14, 190, "một HTTP API", { size: 24, color: "#5f6b7a", anchor: "start" });

// Máy chủ
s.step(0.6);
s.zone(330, 240, 840, 170, tone.teal, "Máy chủ Go", { sub: "chia theo module" });
const chipW = (800 - 4 * 16) / 5;
["Tài khoản", "Tin đăng", "Giao dịch", "Nhắn tin", "Tìm kiếm và khám phá"].forEach((t, i) => {
  const x = 350 + i * (chipW + 16);
  if (t === "Tìm kiếm và khám phá") {
    s.card(x, 300, chipW, 80, "", null, { fill: "#f6f9f8" });
    s.text(x + chipW / 2, 326, "Tìm kiếm", { size: 22, weight: 500 });
    s.text(x + chipW / 2, 354, "và khám phá", { size: 22, weight: 500 });
  } else {
    s.card(x, 300, chipW, 80, t, null, { size: 26, fill: "#f6f9f8" });
  }
});

// Lưu trữ
s.step(1.2);
s.zone(330, 500, 840, 160, tone.gray, "Lưu trữ");
[["PostgreSQL", "bảng, BM25, vector"], ["Restate", "durable workflow"], ["Garage", "ảnh, video"]].forEach(([t, sub], i) =>
  s.card(col[i], 542, cw, 98, t, sub, { size: 29, subSize: 23 }),
);
s.step(1.4);
s.arrow([[cx[0], 410], [cx[0], 540]]);
s.arrow([[cx[1], 412], [cx[1], 540]], { mark: "both" });
s.arrow([[cx[2], 410], [cx[2], 540]]);

// Dịch vụ ngoài
s.step(0.9);
s.zone(20, 240, 240, 170, tone.gray, "Bên ngoài", { dash: true });
["GHN, GHTK", "Firebase, Email"].forEach((t, i) =>
  s.card(38, 284 + i * 60, 204, 48, t, null, { size: 26, fill: "#f6f7f8", stroke: "#c9ced4" }),
);
s.arrow([[330, 340], [262, 340]]);

// Trợ lý AI
s.step(1.65);
s.zone(1250, 240, 330, 300, tone.indigo, "Trợ lý AI");
s.card(1270, 282, 290, 96, "den", "AI harness", { size: 31, subSize: 23 });
s.card(1270, 424, 290, 96, "Bifrost", "cổng AI", { size: 31, subSize: 23 });
s.arrow([[1170, 330], [1268, 330]], { mark: "both" });
s.arrow([[1170, 390], [1210, 390], [1210, 472], [1268, 472]]);
s.arrow([[1415, 378], [1415, 422]]);
s.step(1.95);
s.card(1270, 572, 290, 80, "Mô hình LLM", null, { size: 31, dash: true, fill: "#fafafa" });
s.arrow([[1415, 520], [1415, 570]]);

// Live traffic once the picture is built: small packets loop along the main paths.
const packet = (pts, at, dur = 2.4) =>
  s.raw(`<g class="tok" opacity="0" data-path="M${pts.map((p) => p.join(",")).join(" L")}" data-at="${at}" data-dur="${dur}"` +
    ` data-rep="indefinite" data-pause="0.55"><circle r="7" fill="#0B6B5D" stroke="#fff" stroke-width="2.5"/></g>`);
cx.forEach((x, i) => packet([[x, 142], [x, 238]], 2.5 + i * 0.5));
packet([[cx[1], 412], [cx[1], 540]], 2.8);
packet([[cx[0], 410], [cx[0], 540]], 3.6);
packet([[1170, 330], [1268, 330]], 3.0);
packet([[1415, 378], [1415, 422]], 3.3);
packet([[1415, 520], [1415, 570]], 3.6);
packet([[330, 340], [262, 340]], 4.1);

await Bun.write(new URL("./kien-truc.svg", import.meta.url), s.svg());
