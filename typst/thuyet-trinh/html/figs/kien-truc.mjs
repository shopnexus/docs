// Slide version of common/figs/kien-truc.mjs: the server shows its entry point and real modules.
import { sheet, tone } from "../../../common/figs/draw.mjs";

const s = sheet(1600, 880);
const col = [302, 554, 806], cw = 236, cx = col.map((x) => x + cw / 2);

// Ứng dụng khách
s.zone(280, 14, 780, 156, tone.slate, "Ứng dụng khách");
s.card(col[0], 56, cw, 94, "Ứng dụng Android", "người dùng");
s.card(col[1], 56, cw, 94, "Website", "Astro, người dùng");
s.card(col[2], 56, cw, 94, "Trang điều hành", "React, nhân viên");

// Máy chủ
s.zone(280, 240, 780, 286, tone.teal, "Máy chủ Go");
s.card(col[0], 282, 740, 84, "HTTP API và WebSocket", "kiểm mọi yêu cầu theo OpenAPI, đẩy cập nhật tới ứng dụng");
s.text(col[0], 398, "Các module nghiệp vụ", { size: 22, weight: 600, color: "#55606e", anchor: "start" });
const chips = [["Tài khoản", "Tin đăng", "Tìm kiếm", "Trò chuyện"], ["Trả giá, COD", "Vận chuyển", "Uy tín", "Trợ lý AI"]];
const chipW = (740 - 3 * 12) / 4;
chips.forEach((row, r) => row.forEach((t, i) =>
  s.card(col[0] + i * (chipW + 12), 418 + r * 52, chipW, 42, t, null, { size: 24, fill: "#f6f9f8" }),
));

for (const x of cx) s.arrow([[x, 150], [x, 238]]);
s.text(cx[1] + 12, 195, "gọi API", { size: 22, color: "#5f6b7a", anchor: "start" });
s.arrow([[1020, 280], [1020, 152]], { dash: true });
s.text(1034, 205, "đẩy cập nhật", { size: 22, color: "#5f6b7a", anchor: "start" });

// Dịch vụ bên ngoài
s.zone(16, 250, 212, 290, tone.gray, "Dịch vụ ngoài", { dash: true });
["GHTK, GHN", "Thanh toán", "Firebase", "Email", "Chợ Tốt"].forEach((t, i) =>
  s.card(34, 292 + i * 48, 176, 40, t, null, { size: 23, fill: "#f6f7f8", stroke: "#c9ced4" }),
);
s.arrow([[280, 455], [230, 455]]);

// Giám sát
s.card(16, 630, 212, 100, "Grafana LGTM", "vết, log, số liệu");
s.arrow([[280, 505], [252, 505], [252, 680], [230, 680]], { label: "gửi số liệu", at: [262, 595], anchor: "start" });

// Lưu trữ
s.zone(280, 630, 780, 160, tone.gray, "Lưu trữ");
s.card(col[0], 672, cw, 100, "PostgreSQL", "bảng, BM25, vector");
s.card(col[1], 672, cw, 100, "Restate", "durable workflow");
s.card(col[2], 672, cw, 100, "Garage", "ảnh, video, tệp");
s.arrow([[cx[0], 526], [cx[0], 670]], { label: "đọc, ghi", at: [cx[0] + 12, 598], anchor: "start" });
s.arrow([[cx[1], 528], [cx[1], 670]], { mark: "both", label: "workflow, sự kiện", at: [cx[1] + 12, 598], anchor: "start" });
s.arrow([[cx[2], 526], [cx[2], 670]], { label: "lưu ảnh, tệp", at: [cx[2] + 12, 598], anchor: "start" });

// Trợ lý AI
// Khe giữa hai vùng rộng 200 để nhãn trên mũi tên không chạm viền vùng.
s.zone(1260, 240, 324, 342, tone.indigo, "Trợ lý AI");
s.card(1282, 284, 280, 100, "Runtime den", "mỗi lượt một sandbox");
s.card(1282, 462, 280, 100, "Cổng AI Bifrost", "khóa, hạn mức, log");
s.arrow([[1062, 316], [1280, 316]], { label: "gửi lượt", at: [1160, 296] });
s.arrow([[1280, 356], [1062, 356]], { label: "trả lệnh", at: [1160, 378] });
s.arrow([[1062, 500], [1280, 500]], { label: "gọi mô hình", at: [1160, 478] });
s.arrow([[1422, 384], [1422, 460]], { label: "gọi mô hình", at: [1434, 422], anchor: "start" });
s.card(1282, 672, 280, 100, "Nhà cung cấp", "mô hình ngôn ngữ", { dash: true, fill: "#fafafa" });
s.arrow([[1422, 562], [1422, 670]], { label: "chuyển lời gọi", at: [1434, 625], anchor: "start" });

// Chú giải
const ly = 838;
s.arrow([[300, ly], [370, ly]]);
s.text(382, ly, "bên gọi → bên được gọi", { size: 22, color: "#5f6b7a", anchor: "start" });
s.arrow([[690, ly], [760, ly]], { dash: true });
s.text(772, ly, "máy chủ đẩy tới", { size: 22, color: "#5f6b7a", anchor: "start" });
s.card(1000, ly - 18, 60, 36, "", null, { dash: true, fill: "#fafafa" });
s.text(1072, ly, "bên ngoài hệ thống", { size: 22, color: "#5f6b7a", anchor: "start" });

await Bun.write(new URL("./kien-truc.svg", import.meta.url), s.svg());
