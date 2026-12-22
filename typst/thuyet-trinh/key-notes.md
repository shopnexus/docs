# Key notes thuyết trình

Bản nói theo ý cho deck HTML 16 slide (`html/deck.html`). Mỗi slide có ba phần: **ý chính**
(câu hội đồng phải nhớ khi slide qua), vài từ khóa để nói theo thứ tự, và câu chuyển sang
slide sau. Nhìn từ khóa rồi nói bằng lời của mình, không đọc.

`html/build.py` đưa từng mục `### Slide` vào speaker view của deck (nhấn **S** khi trình
chiếu).

## Ba điều hội đồng phải nhớ

1. **Khép kín giao dịch C2C mà không giữ tiền**: COD đồng kiểm, vận đơn tạo trên tài khoản
   hãng của chính người bán.
2. **Trợ lý AI an toàn nhờ thiết kế, không nhờ mô hình**: sandbox, quyền của nhân viên, mọi
   thay đổi chờ duyệt, mô hình chỉ thấy nhãn ẩn thay cho dữ liệu cá nhân.
3. **Có số đo**: 5.000 người dùng đồng thời trên một máy.

Mỗi người nói lại một trong ba ý này ở slide của mình: Người 1 ý 1 (slide 4, 6), Người 2 ý
2 và 3 (slide 10, 12), Người 3 cả ba ở slide 15.

---

## Người 1 · Mở đầu, khảo sát, phân tích

### Slide 1 · Bìa (0:40)

**Ý chính:** nhóm C27, mua bán C2C có AI.

- Kính chào hội đồng · nhóm C27 · lớp D22CQCNPM01-N · Khoa CNTT 2
- Ba thành viên: Đậu Văn Đăng Khoa, Hồ Công Toản, Nguyễn Tấn Khoa
- Đề tài: thương mại điện tử theo kiến trúc microservice, AI agent hỗ trợ tìm kiếm
- Hướng dẫn: thầy Nguyễn Đức Thịnh · phản biện: thầy Lý Tuấn Anh

### Slide 2 · Nội dung trình bày (0:25)

**Ý chính:** bài đi theo vòng đời phát triển phần mềm.

- Sáu pha: khảo sát → phân tích → thiết kế → hiện thực → kiểm thử → triển khai
- Trọng tâm: **luồng COD** và **AI harness** của trợ lý nhân viên
- Cuối bài: hai video demo, rồi kết luận

→ Chuyển: "Đầu tiên là bối cảnh."

### Slide 3 · Bối cảnh mua bán C2C (0:55)

**Ý chính:** giá đã chốt, vận đơn và tiền thu hộ nằm ở ba nơi, nên nền tảng không biết giao dịch có diễn ra hay không.

- C2C: cá nhân bán cho cá nhân, thường trên rao vặt
- Nền tảng chỉ có mặt **hai bước đầu**: đăng tin, trò chuyện chốt giá
- Sau đó người bán tự làm: mở app hãng → nhập lại địa chỉ → tạo đơn → gửi mã qua tin nhắn
- Hệ quả: không có cơ sở để đánh giá uy tín · tranh chấp chỉ còn ảnh chụp tin nhắn

### Slide 4 · Khảo sát các nền tảng hiện có (1:05)

**Ý chính:** trả giá như rao vặt, vận chuyển như Shopee, nhưng **không giữ tiền**.

- Chợ Tốt, Facebook: đăng nhanh, trả giá tự do → **giao nhận hai bên tự lo**
- Shopee: có vận chuyển → giá niêm yết, **sàn giữ tiền**, cần giấy phép trung gian thanh toán
- Chỉ vào **cột cuối**: đề tài
- Không giữ tiền → **COD đồng kiểm** · vận đơn trên tài khoản GHN/GHTK của người bán
- Không phân xử từng vụ · uy tín bằng số liệu: đánh giá hai chiều, số món đã bán

→ Chuyển: "Sang pha phân tích."

### Slide 5 · Yêu cầu chức năng (0:50)

**Ý chính:** người mua, người bán là vai trò trong từng giao dịch, không phải hai loại tài khoản.

- Đăng tin hoặc trả giá → phải xác minh số điện thoại
- **Hàng trên**, người dùng, theo hành trình món đồ: tài khoản → đăng bán → được tìm thấy → trả giá, giao COD → đánh giá nhau
- **Hai hàng dưới**, nhân viên trên trang điều hành:
  - điều phối viên: báo cáo vi phạm, phiếu hỗ trợ, hỏi trợ lý AI
  - quản trị viên: tài khoản, nhật ký kiểm toán, cài đặt AI

### Slide 6 · Luồng giao dịch COD đồng kiểm (0:45)

**Ý chính:** tiền chỉ đi giữa người mua và hãng, không lúc nào qua hệ thống.

- Đi theo số trên hình:
  - ① người mua gửi yêu cầu COD
  - ② người bán chấp nhận = hệ thống **tạo vận đơn** trên tài khoản hãng của người bán, giữ tin
  - ③ hãng lấy hàng
  - ④ giao hàng, thu tiền COD
- Đồng kiểm: mở kiện → đúng thì trả tiền, sai thì từ chối nhận, tin mở bán lại

→ Chuyển: "Phần tiếp theo do bạn … trình bày."

---

## Người 2 · Đơn COD, thiết kế, hiện thực, kiểm thử

### Slide 7 · Sơ đồ trạng thái đơn COD (0:50)

**Ý chính:** chốt giá chưa giữ hàng, mỗi bước có hạn 3 ngày.

- Năm trạng thái
- Nhiều người cùng chốt một món → gửi hàng cho ai thì giữ tin cho người đó, đơn chờ khác **tự hủy**
- Hạn: người bán 3 ngày để gửi · hãng 3 ngày để lấy
- **Đang giao**: chỉ đổi theo báo cáo của hãng hoặc thao tác của người mua
- Hãng báo đã giao, người mua không xác nhận → sau 3 ngày tự hoàn tất

### Slide 8 · Kiến trúc tổng thể (0:50)

**Ý chính:** ba ứng dụng khách dùng chung một API · Restate giữ cho vận đơn không bị tạo trùng.

- Pha thiết kế
- **Android, website, trang điều hành** → một HTTP API, đặc tả OpenAPI là hợp đồng
- Máy chủ Go, chia theo module nghiệp vụ
- PostgreSQL: bảng, chỉ mục từ khóa, vector
- **Restate**: durable workflow, sự cố giữa chừng thì chạy lại không tạo vận đơn trùng
- Bifrost: cổng cho mọi lời gọi mô hình · **den**: harness trợ lý nhân viên, nhóm tự xây

### Slide 9 · Kiến trúc AI harness (0:50)

**Ý chính:** trợ lý chạy theo vòng lặp, lệnh chạy trong sandbox, công cụ do máy chủ thực hiện.

- **Vòng lặp**: gọi mô hình → mô hình chọn lệnh → harness chạy lệnh → đọc kết quả → lặp đến khi có câu trả lời
- Phần bao quanh vòng lặp = AI harness · den chạy như một dịch vụ riêng
- **Sandbox** cách ly: không mạng, không giữ khóa
- Lời gọi công cụ → về **máy chủ**, chạy với quyền của nhân viên đang hỏi
- Mô hình gọi qua Bifrost

### Slide 10 · Phân quyền và phê duyệt thao tác (0:40)

**Ý chính:** mọi thay đổi dữ liệu phải có người bấm duyệt.

- Hai điều kiện: **agent được cấp quyền** (quản trị viên chọn) và **vai trò nhân viên** cho phép
- Lệnh đổi dữ liệu, như ẩn tin → **thẻ chờ duyệt**
- Bấm duyệt → máy chủ kiểm lại quyền, chạy dưới tên người duyệt, ghi nhật ký kiểm toán
- Prompt injection, tệ nhất: trợ lý đề xuất một thay đổi sai, nhân viên từ chối

### Slide 11 · Các chức năng AI cho người dùng (0:40)

**Ý chính:** AI gợi ý, người dùng quyết định.

- Pha hiện thực, trên ứng dụng Android
- **Điền tin**: ảnh hoặc video → tiêu đề, mô tả · người bán kiểm tra rồi mới đăng
- **Tìm kiếm**: bằng câu hoặc ảnh → chip điều kiện tắt được · BM25 + vector, hợp nhất bằng RRF · mô hình quá 4 giây thì tìm bằng câu gốc
- **Cảnh báo lừa đảo**: che số điện thoại, số tài khoản trước khi gửi mô hình · chỉ người có nguy cơ thấy · không tự xử phạt

### Slide 12 · Kết quả kiểm thử hiệu năng (0:45)

**Ý chính:** 5.000 người dùng đồng thời trên một máy.

- Pha kiểm thử · k6, tăng dần số người, mỗi bậc giữ 3 phút
- Chỉ biểu đồ: p95 mở tin đăng **dưới 40 ms đến 5.000 người**, khoảng 1.060 yêu cầu/giây
- 5.500 người → 207 ms, vượt ngưỡng 200 ms
- Một máy 8 nhân, 32 GB RAM, gần 110 nghìn tin đăng mẫu
- Nếu bị hỏi: máy chủ, cụm và k6 chạy chung một máy nên đây là mức thấp · chưa đo tìm kiếm có gọi mô hình

→ Chuyển: "Phần demo và kết luận do bạn … trình bày."

---

## Người 3 · Demo, kết luận

### Slide 13 · Demo 1 · Luồng giao dịch COD (video 1:54)

**Ý chính:** cả vòng COD chạy trên hệ thống đã triển khai.

- Dẫn: "Sang pha triển khai. Người mua bên trái, người bán bên phải." Rồi để video chạy.
- Chêm ngắn ở mỗi mốc, hoặc im lặng:
  - 0:06 trả giá trong trò chuyện, kèm luôn địa chỉ giao COD
  - 0:19 người bán Đồng ý → thành đơn COD ngay
  - 0:38 người bán gửi hàng → vận đơn GHN trên tài khoản người bán
  - 0:54 trạng thái hãng giả lập trên dev · người mua xác nhận
  - 1:16 đánh giá hai chiều, chỉ hiện khi cả hai cùng gửi

### Slide 14 · Demo 2 · Các chức năng AI (video 2:47)

**Ý chính:** mô hình không thấy số tài khoản thật mà vẫn nối được ba vụ lừa đảo.

- Dẫn: "Mô hình thật. Trợ lý của nhân viên bắt đầu từ phút 1:47."
- Phía người dùng:
  - 0:05 tải ảnh → mô hình điền tin
  - 0:43 tìm bằng một câu, tắt bớt chip
  - 1:08 đòi chuyển cọc → chỉ người nhận thấy cảnh báo
  - 1:34 báo cáo ngay trong cảnh báo
- Phía nhân viên:
  - 1:47 "Ask the agent" trên vụ mới
  - 2:06 ba tài khoản mới, cùng một số tài khoản
  - **2:16 nhấn giọng**: mô hình chỉ thấy nhãn ẩn, nhãn trùng nên biết là cùng một số
  - 2:19 chỉ nhân viên bấm nhãn mới xem số thật
  - 2:28 đề xuất khóa = ba thẻ chờ duyệt

### Slide 15 · Kết luận và đề xuất (0:55)

**Ý chính:** nhắc lại ba điều hội đồng phải nhớ, rồi nói thật hạn chế.

- **Kết quả**: C2C tích hợp vận chuyển, COD đồng kiểm · trợ lý trên den có sandbox, phân quyền, phê duyệt · 5.000 người đồng thời
- **Hạn chế**: hãng vận chuyển còn giả lập · chi phí AI còn cao · một máy chủ
- **Hướng phát triển**: nối thật GHN, GHTK · tự finetune một mô hình SLM riêng · cụm nhiều máy

### Slide 16 · Cảm ơn (0:10)

**Ý chính:** cảm ơn, xin nhận câu hỏi.

- "Phần trình bày của nhóm em đến đây là hết. Cảm ơn quý thầy cô đã lắng nghe, nhóm em xin nhận câu hỏi."
