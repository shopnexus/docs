# Typst: những chỗ cần sửa

Ghi ngày 2026-11-27, sau đợt rà docs cho release. Site docs và
`registry/requirements.yaml` đã đúng với code; các file Typst chưa sửa.
Bảng và đặc tả lấy từ registry qua `common/req.typ` (ví dụ `#ucspec-of`,
`n-uc`) sẽ tự đúng khi build lại. Danh sách dưới đây là chữ viết tay.

Báo cáo cuối (`bao-cao-cuoi/`) đã viết lại theo docs site ngày 2026-12-09.
Định kỳ 1 và 2 đã nộp, chỉ sửa nếu cần build lại.

## Định kỳ 2 (đã nộp, chỉ sửa khi build lại)

- BR-DEAL-12: `03-phan-tich-va-thiet-ke-he-thong.typ:351, 474, 855, 920`,
  `04-hien-thuc-va-trien-khai-he-thong.typ:203`, `05-kiem-thu-danh-gia.typ:77`.
- Mã nhập tay trong đặc tả UC-DEAL-04: `03-…typ:325, 334, 335`.
- Link Chợ Tốt: `02-thiet-ke-hien-thuc.typ:18`, `03-…typ:37, 118, 211,
  229, 244`.
- UC-DSC-03 gồm theo dõi tìm kiếm: `02-thiet-ke-hien-thuc.typ:63`,
  `03-…typ:42, 136, 271`.
- Bảng UC thiếu UC-SHR-03 (`03-…typ:202`); FR-SHR-02 (`03-…typ:51`).
- "phân hệ": 82 chỗ.

Định kỳ 1 (`dinh-ky-1/chapters/02-phan-tich-yeu-cau.typ:52`) mô tả mô
hình cũ; để nguyên.

Kiểm lại sau khi sửa: từ thư mục umbrella chạy `make trace`; phần cảnh báo
"BR-DEAL-12 is retired" trong Typst phải hết.
