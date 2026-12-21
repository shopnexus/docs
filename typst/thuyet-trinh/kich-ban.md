# Kịch bản thuyết trình

Kịch bản đi theo deck HTML 16 slide (`html/deck.html`). Đọc liền một mạch khoảng 14
phút rưỡi, tính cả 4 phút 40 giây của hai video demo. Nói thật, có ngắt nghỉ và chuyển slide,
khoảng 16 phút rưỡi. Ba người nói:

| Người | Slide | Phần | Thời lượng |
|---|---|---|---|
| Người 1 | 1–6 | Mở đầu, khảo sát, phân tích | khoảng 4:40 |
| Người 2 | 7–12 | Đơn COD, thiết kế, hiện thực, kiểm thử | khoảng 4:35 |
| Người 3 | 13–16 | Demo, kết luận | khoảng 5:45 |

Cách dùng:

- Đoạn trích dẫn (`>`) là lời nói. Không cần thuộc từng chữ, chỉ cần giữ ý và thứ tự.
- Chữ **đậm** là chỗ nên chỉ vào hình hoặc nhấn giọng.
- Thời lượng ghi cạnh tên slide là mức nên giữ. Mỗi người nên tập với đồng hồ một lần
  và tự rút gọn chỗ dài.
- Thuật ngữ đọc giống báo cáo: microservice, durable workflow, BM25, RRF, COD đồng kiểm, AI harness, sandbox, broker.

---

## Người 1 · Mở đầu, khảo sát, phân tích (slide 1–6)

### Slide 1 · Bìa (0:40)

> Kính thưa quý thầy cô trong hội đồng. Em là …, đại diện nhóm C27, lớp
> D22CQCNPM01-N, Khoa Công nghệ Thông tin 2. Nhóm em gồm ba thành viên: Đậu Văn Đăng
> Khoa, Hồ Công Toản và Nguyễn Tấn Khoa. Đề tài của nhóm là *Xây dựng hệ thống thương
> mại điện tử theo kiến trúc microservice, có tích hợp AI agent hỗ trợ người dùng tìm
> kiếm*, dưới sự hướng dẫn của thầy Nguyễn Đức Thịnh, giáo viên phản biện là thầy Lý
> Tuấn Anh.

### Slide 2 · Nội dung trình bày (0:25)

> Bài trình bày đi theo các pha của vòng đời phát triển phần mềm: **khảo sát, phân
> tích, thiết kế, hiện thực, kiểm thử và triển khai**. Trọng tâm là luồng giao dịch COD và
> AI harness của trợ lý nhân viên. Cuối bài có hai video demo, sau đó là kết luận.

### Slide 3 · Bối cảnh mua bán C2C (0:55)

> Đầu tiên là bối cảnh. Đề tài tập trung vào **mua bán giữa cá nhân với cá nhân**, tức mô
> hình C2C. Ở Việt Nam, việc này thường diễn ra trên các nền tảng rao vặt. Trên đó, nền
> tảng chỉ có mặt ở **hai bước đầu**: đăng tin và trò chuyện, chốt giá. Chốt xong, người
> bán phải tự mở ứng dụng hãng vận chuyển, nhập lại địa chỉ người mua để tạo đơn vận
> chuyển, gửi mã qua tin nhắn, rồi hai bên tự theo dõi đơn ở ngoài nền tảng.
>
> Hệ quả là **giá đã chốt, vận đơn và tiền thu hộ không nằm ở cùng một nơi**. Nền tảng
> không biết giao dịch có diễn ra hay không, nên không dựa vào đó để đánh giá uy tín được,
> và khi có tranh chấp thì hai bên chỉ còn ảnh chụp tin nhắn.

### Slide 4 · Khảo sát các nền tảng hiện có (1:05)

> Nhóm em khảo sát ba nền tảng. Chợ Tốt và Facebook đăng tin nhanh, trả giá tự do, nhưng
> **giao nhận thì hai bên tự xử lý**. Shopee có tích hợp vận chuyển, nhưng giá niêm yết,
> không trả giá, và **sàn giữ tiền của người mua**, việc này cần giấy phép trung gian
> thanh toán.
>
> Đề tài chọn **cột cuối**: giữ cách đăng tin và trả giá của rao vặt, tích hợp vận chuyển
> như Shopee, nhưng không giữ tiền. Không giữ tiền thì giao dịch đi bằng **COD đồng kiểm**:
> người bán liên kết tài khoản GHN hoặc GHTK của mình, hệ thống tạo vận đơn trên chính tài
> khoản đó. Hệ thống cũng không phân xử từng vụ việc, uy tín được thể hiện bằng số liệu như
> đánh giá hai chiều và số món đã bán.

### Slide 5 · Yêu cầu chức năng (0:50)

> Sang pha phân tích. Người mua và người bán **không phải hai loại tài khoản**, mà là vai
> trò trong từng giao dịch; muốn đăng tin hay trả giá thì phải xác minh số điện thoại.
> **Hàng trên** là người dùng, đi theo hành trình của một món đồ: có tài khoản, đăng bán,
> được tìm thấy, trả giá và giao COD, rồi đánh giá nhau. **Hai hàng dưới** là nhân viên trên
> trang điều hành: điều phối viên xử lý báo cáo vi phạm và hỏi trợ lý AI, quản trị viên quản
> lý tài khoản, nhật ký kiểm toán và cài đặt AI.

### Slide 6 · Luồng giao dịch COD đồng kiểm (0:45)

> Đây là luồng chính của hệ thống, gồm bốn bước. Hai bên chốt giá xong, người mua **mua
> hàng bằng một yêu cầu COD**. Người bán **chấp nhận đơn**, và đó cũng là lúc hệ thống tạo
> vận đơn trên tài khoản hãng của chính người bán. Hãng đến **lấy hàng**, rồi **giao hàng và
> thu tiền COD**: người mua mở kiện kiểm, đúng mô tả thì trả tiền, sai thì từ chối nhận.
>
> Tiền chỉ đi giữa người mua và hãng vận chuyển, không lúc nào đi qua hệ thống.
>
> Phần tiếp theo do bạn … trình bày.

---

## Người 2 · Đơn COD, thiết kế, hiện thực, kiểm thử (slide 7–12)

### Slide 7 · Sơ đồ trạng thái đơn COD (0:50)

> Đơn COD có năm trạng thái. Chốt giá chưa giữ hàng, nên nhiều người có thể cùng chốt
> một món. Người bán gửi hàng cho ai thì tin được giữ cho người đó, các đơn đang chờ khác
> tự hủy.
>
> Mỗi bước đều có thời hạn: người bán có 3 ngày để gửi, hãng có 3 ngày để lấy. Khi đơn
> **đang giao**, trạng thái chỉ đổi theo báo cáo của hãng hoặc thao tác của người mua.
> Hãng báo đã giao mà người mua không xác nhận thì sau 3 ngày đơn tự hoàn tất.

---

### Slide 8 · Kiến trúc tổng thể (0:50)

> Sang pha thiết kế. Hệ thống có ba ứng dụng khách: **Android, website và trang điều
> hành**, dùng chung một HTTP API. Máy chủ viết bằng Go. PostgreSQL lưu dữ liệu, chỉ mục
> từ khóa và vector. **Restate** chạy các durable workflow, ví dụ tạo vận đơn: máy chủ sự cố
> giữa chừng thì chạy lại không tạo vận đơn trùng. Mọi lời gọi mô hình đi qua cổng Bifrost.
> Trợ lý AI của nhân viên chạy trên **den**, AI harness nhóm tự xây.

### Slide 9 · Kiến trúc AI harness (0:50)

> Trợ lý của nhân viên không gọi mô hình một lần mà chạy theo **vòng lặp**: gọi mô hình,
> mô hình chọn lệnh, harness **chạy lệnh**, **đọc kết quả** rồi lặp lại đến khi có câu trả
> lời. Phần bao quanh vòng lặp đó gọi là **AI harness**, nhóm tự xây harness tên là den.
>
> Lệnh chạy trong **sandbox** cách ly. Lời gọi công cụ được chuyển về **máy chủ**, máy chủ
> thực hiện với quyền của nhân viên đang hỏi. Mô hình được gọi qua cổng Bifrost.

### Slide 10 · Phân quyền và phê duyệt thao tác (0:40)

> Một lời gọi chỉ chạy khi **agent được cấp quyền** đó và **vai trò của nhân viên** cho
> phép. Lệnh làm thay đổi dữ liệu, như ẩn tin, chỉ thành **thẻ chờ duyệt**. Nhân viên bấm
> duyệt thì máy chủ kiểm lại quyền, thực hiện dưới tên người duyệt và ghi nhật ký kiểm
> toán. Nên chỉ dẫn ẩn trong dữ liệu, tệ nhất, chỉ khiến trợ lý đề xuất một thay đổi sai,
> và nhân viên sẽ từ chối.

### Slide 11 · Các chức năng AI cho người dùng (0:40)

> Sang pha hiện thực. Trên ứng dụng Android có ba chức năng AI cho người dùng. **Điền tin**:
> mô hình viết tiêu đề và mô tả từ ảnh hoặc video, người bán kiểm tra rồi mới đăng. **Tìm
> kiếm** bằng câu hoặc ảnh, kết hợp BM25 và vector. **Cảnh báo lừa đảo** chỉ hiện cho người
> có nguy cơ.

### Slide 12 · Kết quả kiểm thử hiệu năng (0:45)

> Sang pha kiểm thử. Hiệu năng được đo bằng k6, tăng dần số người dùng đồng thời, mỗi
> bậc giữ 3 phút.
> Biểu đồ là độ trễ p95 khi mở tin đăng: dưới 40 mili giây đến **5.000 người dùng đồng
> thời**, lúc đó khoảng 1.060 yêu cầu mỗi giây, rồi lên 207 mili giây ở 5.500 người, vượt
> ngưỡng 200. Tất cả chạy trên một máy 8 nhân, 32 GB RAM, với gần 110 nghìn tin đăng mẫu.
>
> Phần demo và kết luận do bạn … trình bày.

---

## Người 3 · Demo, kết luận (slide 13–16)

### Slide 13 · Demo 1 · Luồng giao dịch COD (video 1:53)

Nói câu dẫn rồi để video chạy. Video có phụ đề nên chỉ chêm một câu ngắn ở mỗi mốc,
hoặc im lặng.

> Sang pha triển khai, hai video quay trên hệ thống đã triển khai. Video đầu tiên là luồng
> giao dịch COD. Người mua ở bên trái, người bán ở bên phải.

| Mốc | Câu chêm (tùy chọn) |
|---|---|
| 0:06 | Người mua trả giá ngay trong trò chuyện, người bán chốt giá. |
| 0:22 | Người mua chọn giao COD tới địa chỉ của mình. |
| 0:33 | Người bán gửi hàng, hệ thống tạo vận đơn GHN trên tài khoản của người bán. |
| 0:53 | Trạng thái của hãng được giả lập trên môi trường dev. Hãng báo đã giao, người mua xác nhận. |
| 1:15 | Hai bên đánh giá nhau. Đánh giá chỉ hiện khi cả hai cùng gửi. |

### Slide 14 · Demo 2 · Các chức năng AI (video 2:47)

> Video thứ hai là các chức năng AI, dùng mô hình thật. Phần trợ lý của nhân viên bắt
> đầu ở phút 1:47: trợ lý điều tra một vụ báo cáo lừa đảo.

| Mốc | Câu chêm (tùy chọn) |
|---|---|
| 0:05 | Người bán tải ảnh lên, mô hình điền tiêu đề, danh mục, tình trạng và mô tả. |
| 0:43 | Người mua tìm bằng một câu. Câu được tách thành các chip điều kiện, người mua tắt bớt chip. |
| 1:08 | Người bán đòi chuyển cọc qua ngân hàng. Người nhận thấy cảnh báo, người gửi thì không. |
| 1:34 | Người mua bấm Báo cáo ngay trong cảnh báo của khung chat: người bán bị báo cáo và bị chặn. |
| 1:47 | Một vụ báo cáo mới: người bán đòi chuyển cọc. Nhân viên bấm "Ask the agent" ngay trên vụ đó. |
| 2:06 | Trợ lý tự đọc các vụ đang chờ và thấy ba tài khoản mới cùng đòi cọc vào một số tài khoản. |
| 2:16 | **Điểm khác các trợ lý khác:** mô hình chưa từng đọc số tài khoản, chỉ thấy nhãn ẩn. Nhãn trùng nên nó biết là cùng một số. |
| 2:19 | Chỉ nhân viên bấm vào nhãn mới xem được số thật. |
| 2:28 | Trợ lý chỉ đề xuất khóa ba tài khoản; mỗi thay đổi là một thẻ chờ nhân viên duyệt. |

### Slide 15 · Kết luận và đề xuất (0:55)

> Tóm lại, nhóm đã đi hết một vòng phát triển.
>
> **Về kết quả**, nhóm xây dựng được nền tảng mua bán C2C có tích hợp vận chuyển, giao dịch
> bằng COD đồng kiểm. Trợ lý AI của nhân viên chạy trên harness den, có sandbox, phân quyền
> và phê duyệt. Hệ thống phục vụ
> được 5.000 người dùng đồng thời trong lượt đo.
>
> **Về hạn chế**, hãng vận chuyển vẫn dùng dịch vụ giả lập. Kiểm thử tự động của trợ lý
> trong hệ thống còn dùng runtime giả. Toàn hệ
> thống chạy trên một máy chủ.
>
> **Hướng phát triển** là kết nối thật với GHN và GHTK, xây bộ đánh giá trợ lý với công cụ
> thật của hệ thống, và mở rộng cụm ra nhiều máy chủ.

### Slide 16 · Cảm ơn (0:10)

> Phần trình bày của nhóm em đến đây là hết. Nhóm em cảm ơn quý thầy cô đã lắng nghe, và
> xin nhận câu hỏi từ hội đồng.

---

## Khi bị rút còn khoảng 13 phút

1. Demo 2: tua tới 1:47, chỉ chiếu phần trợ lý của nhân viên (tiết kiệm khoảng 1:45),
   vì slide 11 đã nói các chức năng phía người dùng.
2. Slide 5 và 8: chỉ nói một câu, rồi chuyển slide.

## Câu hỏi dễ gặp

**Đề tài ghi microservice, sao máy chủ là một chương trình?**
Nhóm chia module theo đúng ranh giới microservice nhưng chạy chung một chương trình để
giảm việc vận hành. Mỗi module có dữ liệu riêng và chỉ gọi nhau qua hợp đồng, nên tách ra
chỉ cần thay lời gọi nội bộ bằng lời gọi qua mạng. Module AI đã được tách như vậy.

**Không giữ tiền thì người mua được bảo vệ thế nào?**
Người mua mở kiện kiểm tra trước khi trả tiền. Sai mô tả thì từ chối nhận, hàng quay về
người bán và người mua không mất tiền. Ngoài ra còn đánh giá hai chiều và cảnh báo lừa đảo.

**Hãng vận chuyển có được tích hợp thật không?**
Hệ thống tích hợp theo tài liệu API của GHN và GHTK, và đã thử liên kết tài khoản trên môi
trường staging của GHN. Trên môi trường dev, trạng thái giao hàng được giả lập. Tích hợp
thật nằm trong phần đề xuất.

**Vì sao tự xây harness mà không dùng framework có sẵn?**
Trợ lý đọc dữ liệu người dùng và chạy lệnh, nên cần cách ly: lệnh chạy trong sandbox không
mạng, không giữ khóa, mọi lời gọi công cụ do máy chủ thực hiện với quyền của nhân viên, và
mọi thay đổi phải chờ duyệt. Tự xây giúp nhóm kiểm soát trọn những điểm này.

**Nếu dữ liệu người dùng chứa chỉ dẫn độc (prompt injection) thì sao?**
Mô hình có thể bị dẫn dắt, nên thiết kế không dựa vào việc mô hình luôn đúng. Sandbox không
có mạng, không có khóa; lời gọi chỉ đi qua broker và chạy với quyền của nhân viên; mọi thay
đổi dữ liệu cần nhân viên duyệt. Tệ nhất là trợ lý đề xuất một thay đổi sai và bị từ chối.

**Harness được đánh giá thế nào?**
Mỗi thay đổi điều mô hình đọc được đo bằng mô hình thật, trước và sau thay đổi, cùng mô
hình và cùng kịch bản, mỗi kịch bản 5 lần. Ví dụ thêm một dòng ghi chú cho lệnh không trả nội
dung: trên 7 mô hình, số lượt đọc đúng tăng từ 11 lên 33 (lệnh đã xong) và từ 17 lên 33
(lệnh đang chờ), trên 35 lượt. Năm lần mỗi kịch bản chỉ cho thấy xu hướng.

**Các module giao tiếp với nhau thế nào?**
Ba cách: cần kết quả ngay thì sequential call trên Restate; quy trình nhiều bước như tạo
vận đơn thì chạy bằng durable workflow, mỗi bước ghi nhật ký nên chạy lại không lặp; chỉ cần
báo cho module khác thì dùng message queue với transactional outbox, sự kiện ghi cùng
transaction với thay đổi nên không mất.

**Kiểm thử hệ thống được tổ chức thế nào?**
Theo mô hình chữ V: kiểm thử đơn vị trên PostgreSQL thật, kiểm thử tích hợp chủ động gây lỗi
giữa các durable workflow, kiểm thử hệ thống đối chiếu mọi phản hồi với đặc tả OpenAPI, và
kiểm thử chấp nhận theo các kịch bản nghiệp vụ trọng tâm. Mã gọi API của Android và website
được sinh từ đặc tả OpenAPI; mỗi lần đẩy mã, GitHub Actions kiểm tra và Argo CD triển khai.

**Mô hình AI lỗi hoặc chậm thì sao?**
Tìm kiếm quá 4 giây thì tìm bằng câu gốc. Điền tin lỗi thì người bán tự điền. Cảnh báo
lừa đảo và trợ lý không tự xử phạt, mọi thao tác thay đổi dữ liệu đều cần nhân viên duyệt.

**Vì sao dùng Restate mà không tự viết hàng đợi và thử lại?**
Tạo vận đơn gồm nhiều bước gọi ra ngoài. Tự viết thì phải tự lưu tiến độ từng bước, xử lý
chạy lại và tránh tạo vận đơn trùng. Restate ghi kết quả từng bước nên khi chạy lại không
lặp bước đã xong.

**Con số 5.000 người dùng đồng thời có thực tế không?**
Đó là mức đo trên một máy, máy chủ, cụm và công cụ đo chạy chung, nên là mức thấp. Lượt đo
không gọi mô hình trả phí, nên tìm kiếm có bước diễn giải bằng mô hình chưa được đo.
