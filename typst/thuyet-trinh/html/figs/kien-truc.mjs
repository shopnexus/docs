// Slide version of common/figs/kien-truc.mjs: same layers, one name per box.
import { sheet, tone } from "../../../common/figs/draw.mjs";

const s = sheet(1600, 670);
const col = [350, 624, 898], cw = 252, cx = col.map((x) => x + cw / 2);
const big = { size: 31 };

// Ứng dụng khách
s.zone(330, 10, 840, 150, tone.slate, "Ứng dụng khách");
["Android", "Website", "Trang điều hành"].forEach((t, i) => s.card(col[i], 52, cw, 90, t, null, big));
for (const x of cx) s.arrow([[x, 142], [x, 238]]);
s.text(cx[1] + 14, 190, "một HTTP API", { size: 24, color: "#5f6b7a", anchor: "start" });

// Máy chủ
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
s.zone(330, 500, 840, 160, tone.gray, "Lưu trữ");
[["PostgreSQL", "bảng, BM25, vector"], ["Restate", "durable workflow"], ["Garage", "ảnh, video"]].forEach(([t, sub], i) =>
  s.card(col[i], 542, cw, 98, t, sub, { size: 29, subSize: 23 }),
);
s.arrow([[cx[0], 410], [cx[0], 540]]);
s.arrow([[cx[1], 412], [cx[1], 540]], { mark: "both" });
s.arrow([[cx[2], 410], [cx[2], 540]]);

// Dịch vụ ngoài
s.zone(20, 240, 240, 170, tone.gray, "Bên ngoài", { dash: true });
["GHN, GHTK", "Firebase, Email"].forEach((t, i) =>
  s.card(38, 284 + i * 60, 204, 48, t, null, { size: 26, fill: "#f6f7f8", stroke: "#c9ced4" }),
);
s.arrow([[330, 340], [262, 340]]);

// Trợ lý AI
s.zone(1250, 240, 330, 300, tone.indigo, "Trợ lý AI");
s.card(1270, 282, 290, 96, "den", "AI harness", { size: 31, subSize: 23 });
s.card(1270, 424, 290, 96, "Bifrost", "cổng AI", { size: 31, subSize: 23 });
s.arrow([[1170, 330], [1268, 330]], { mark: "both" });
s.arrow([[1170, 390], [1210, 390], [1210, 472], [1268, 472]]);
s.arrow([[1415, 378], [1415, 422]]);
s.card(1270, 572, 290, 80, "Mô hình LLM", null, { size: 31, dash: true, fill: "#fafafa" });
s.arrow([[1415, 520], [1415, 570]]);

await Bun.write(new URL("./kien-truc.svg", import.meta.url), s.svg());
