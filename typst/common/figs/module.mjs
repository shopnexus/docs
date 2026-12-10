// Hình "Các module của máy chủ và phần nền dùng chung" (bao-cao-cuoi, chương 3).
import { sheet, tone } from "./draw.mjs";

const chipH = 44, rowGap = 12, top = 58;

// Chips in rows of n inside a zone that starts at (x, y) with width w.
function chips(x, y, w, n, items) {
  const cw = (w - 36 - (n - 1) * 12) / n;
  items.forEach((t, i) =>
    s.card(x + 18 + (i % n) * (cw + 12), y + top + Math.floor(i / n) * (chipH + rowGap), cw, chipH, t, null, { size: 24 }),
  );
}
const zoneH = (r) => top + r * chipH + (r - 1) * rowGap + 18;
const gw = 480, gh = zoneH(4), by = 16 + gh + 80, bh = zoneH(3);
const s = sheet(1500, by + bh + 16);

// Ba nhóm module
const groups = [
  [tone.teal, "Nghiệp vụ lõi", ["Tài khoản", "Tin đăng", "Ảnh, video", "Trả giá, đơn COD", "Vận chuyển", "Trò chuyện", "Uy tín", "Tìm kiếm"]],
  [tone.slate, "Hỗ trợ và tích hợp", ["AI điền tin", "Chợ Tốt", "Đẩy tin", "Thanh toán", "Thông báo", "Hỗ trợ", "Góp ý"]],
  [tone.indigo, "Vận hành, AI, tổng hợp", ["Nhân viên", "Trợ lý AI", "Mô hình tại chỗ", "Giám sát", "Báo lỗi ứng dụng", "Xóa tài khoản", "Màn hình tổng hợp"]],
];
groups.forEach(([t, title, items], i) => {
  const x = 16 + i * (gw + 14);
  s.zone(x, 16, gw, gh, t, title);
  chips(x, 16, gw, 2, items);
});

// Nền dùng chung và bộ kết nối
s.zone(16, by, 744, bh, tone.gray, "Nền dùng chung");
chips(16, by, 744, 3, ["Cấu hình", "PostgreSQL", "Restate", "Event bus", "HTTP", "WebSocket", "Lỗi, ngôn ngữ", "OpenTelemetry"]);
s.zone(774, by, 710, bh, tone.sand, "Bộ kết nối dịch vụ ngoài");
chips(774, by, 710, 3, ["Firebase, Google", "FCM, email", "GHTK, GHN", "VNPay", "Chợ Tốt", "Bifrost", "Mô hình nhúng"]);

const ay = 16 + gh;
s.arrow([[388, ay + 2], [388, by - 2]], { label: "mọi module dùng", at: [400, ay + 40], anchor: "start" });
s.arrow([[1129, ay + 2], [1129, by - 2]], { label: "gọi dịch vụ ngoài qua", at: [1141, ay + 40], anchor: "start" });

await s.save("module");
