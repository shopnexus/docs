# Kịch bản thuyết trình

Kịch bản đi theo deck HTML 24 slide (`html/deck.html`). Đọc liền một mạch khoảng 18
phút, tính cả 5 phút 15 giây của hai video demo. Nói thật, có ngắt nghỉ và chuyển slide,
khoảng 20 đến 22 phút. Ba người nói, chia theo pha:

| Người | Slide | Phần | Thời lượng |
|---|---|---|---|
| Người 1 | 1–8 | Mở đầu, khảo sát, phân tích | khoảng 5:45 |
| Người 2 | 9–17 | Thiết kế, hiện thực | khoảng 5:45 |
| Người 3 | 18–24 | Kiểm thử, triển khai, demo, kết luận | khoảng 7:25 |

Cách dùng:

- Đoạn trích dẫn (`>`) là lời nói. Không cần thuộc từng chữ, chỉ cần giữ ý và thứ tự.
- Chữ **đậm** là chỗ nên chỉ vào hình hoặc nhấn giọng.
- Thời lượng ghi cạnh tên slide là mức nên giữ. Mỗi người nên tập với đồng hồ một lần
  và tự rút gọn chỗ dài.
- Thuật ngữ đọc giống báo cáo: microservice, durable workflow, transactional
  outbox, BM25, RRF, COD đồng kiểm.

---

## Người 1 · Mở đầu, khảo sát, phân tích (slide 1–8)

### Slide 1 · Bìa (0:40)

> Kính thưa quý thầy cô trong hội đồng. Em là …, đại diện nhóm C27, lớp
> D22CQCNPM01-N, Khoa Công nghệ Thông tin 2. Nhóm em gồm ba thành viên: Đậu Văn Đăng
> Khoa, Hồ Công Toản và Nguyễn Tấn Khoa. Đề tài của nhóm là *Xây dựng hệ thống thương
> mại điện tử theo kiến trúc microservice, có tích hợp AI agent hỗ trợ người dùng tìm
> kiếm*, dưới sự hướng dẫn của thầy Nguyễn Đức Thịnh, giáo viên phản biện là thầy Lý
> Tuấn Anh.

### Slide 2 · Nội dung trình bày (0:25)

> Bài trình bày đi theo các pha của vòng đời phát triển phần mềm: **khảo sát, phân
> tích, thiết kế, hiện thực, kiểm thử và triển khai**. Cuối bài có hai video demo quay
> trên hệ thống đã triển khai, sau đó là kết luận và hướng phát triển.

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

### Slide 5 · Tác nhân của hệ thống (0:40)

> Sang pha phân tích. Người mua và người bán **không phải hai loại tài khoản**, mà là vai
> trò trong từng giao dịch: hôm nay bán, mai mua. Muốn đăng tin hay trả giá thì tài khoản
> phải xác minh số điện thoại. Khách chưa đăng nhập vẫn xem và tìm tin được. Phía nhân
> viên có điều phối viên và quản trị viên, làm việc trên trang điều hành. Bên ngoài là
> hãng vận chuyển, hệ thống thanh toán cho gói đẩy tin, và dịch vụ AI.

### Slide 6 · Yêu cầu chức năng (0:45)

> Yêu cầu chức năng được chia theo tác nhân. **Hàng trên** là người dùng, đi theo hành trình
> của một món đồ: có tài khoản, đăng bán, được tìm thấy, trả giá và giao COD, rồi đánh giá
> nhau. **Hai hàng dưới** là nhân viên trên trang điều hành. Điều phối viên xử lý báo cáo vi
> phạm, trả lời phiếu hỗ trợ và hỏi trợ lý AI. Quản trị viên quản lý tài khoản điều phối
> viên, tra cứu nhật ký kiểm toán và cài đặt AI.

### Slide 7 · Luồng giao dịch COD đồng kiểm (0:45)

> Đây là luồng chính của hệ thống, gồm bốn bước. Hai bên chốt giá xong, người mua **mua
> hàng bằng một yêu cầu COD**. Người bán **chấp nhận đơn**, và đó cũng là lúc hệ thống tạo
> vận đơn trên tài khoản hãng của chính người bán. Hãng đến **lấy hàng**, rồi **giao hàng và
> thu tiền COD**: người mua mở kiện kiểm, đúng mô tả thì trả tiền, sai thì từ chối nhận.
>
> Tiền chỉ đi giữa người mua và hãng vận chuyển, không lúc nào đi qua hệ thống.

### Slide 8 · Sơ đồ trạng thái đơn COD (0:50)

> Đơn COD có năm trạng thái. Chốt giá chưa giữ hàng, nên nhiều người có thể cùng chốt
> một món. Người bán gửi hàng cho ai thì tin được giữ cho người đó, các đơn đang chờ khác
> tự hủy.
>
> Mỗi bước đều có thời hạn: người bán có 3 ngày để gửi, hãng có 3 ngày để lấy. Khi đơn
> **đang giao**, trạng thái chỉ đổi theo báo cáo của hãng hoặc thao tác của người mua.
> Hãng báo đã giao mà người mua không xác nhận thì sau 3 ngày đơn tự hoàn tất.
>
> Phần tiếp theo là thiết kế, bạn … sẽ trình bày.

---

## Người 2 · Thiết kế, hiện thực (slide 9–17)

### Slide 9 · Kiến trúc tổng thể (0:50)

> Em xin trình bày pha thiết kế. Hệ thống có ba ứng dụng khách: **Android, website và
> trang điều hành**, dùng chung một HTTP API theo đặc tả OpenAPI. Máy chủ viết bằng Go.
> Phía dưới, PostgreSQL lưu dữ liệu, chỉ mục từ khóa và vector. Restate chạy các durable
> workflow và chuyển sự kiện. Garage lưu ảnh và video. Mọi lời gọi mô hình AI đi qua cổng
> Bifrost. Trợ lý AI của nhân viên chạy trên một runtime riêng có sandbox.

### Slide 10 · Cơ chế giao tiếp giữa các module (0:45)

> Các module giao tiếp theo ba cách. Cần kết quả ngay thì **sequential call trên Restate**,
> ví dụ sau khi chốt đơn, module đơn hàng yêu cầu module tin đăng khóa tin để người
> dùng khác không vô tình trả giá tiếp tin đăng đó. Quy trình nhiều bước thì chạy bằng **durable workflow trên Restate**,
> ví dụ luồng tạo đơn bị lỗi ở bước tạo vận đơn thì khi chạy lại sẽ không tạo dữ liệu
> trùng; slide sau nói kỹ luồng này. Còn chỉ cần báo cho module khác biết thì dùng
> **message queue, thêm kỹ thuật transactional outbox**, ví dụ module tin đăng báo cho
> các module khác tin đã bị ẩn mà không cần gọi từng module. Sự kiện được ghi trong cùng transaction với thay đổi
> nên không bị mất.

### Slide 11 · Luồng tạo vận đơn bằng durable workflow (0:55)

> Tạo vận đơn là quy trình dễ lỗi nhất. Giả sử máy chủ gặp sự cố **ngay sau khi gọi
> hãng nhưng chưa kịp lưu**. Nếu chạy lại từ đầu, hãng sẽ tạo vận đơn thứ hai và người
> bán bị tính phí hai lần.
>
> Với durable workflow, kết quả từng bước được ghi vào nhật ký. Khi chạy lại, **các bước
> đã ghi dùng lại kết quả cũ** chứ không chạy lại. Riêng lời gọi hãng vẫn có thể lặp nếu
> sự cố xảy ra đúng lúc vừa gọi, nên mã đơn được dùng làm mã tham chiếu: hãng nhận lại
> cùng mã thì trả về vận đơn đã có.

### Slide 12 · Các chức năng AI (0:25)

> Hệ thống có bốn chức năng AI: **điền tin từ video** cho người bán, **tìm kiếm bằng câu
> và ảnh** cho người mua, **cảnh báo lừa đảo** trong trò chuyện, và **trợ lý AI** cho nhân
> viên. Em đi lần lượt từng chức năng.

### Slide 13 · Điền tin đăng từ video (0:45)

> Người bán chỉ cần **quay một video ngắn**, từ 3 đến 35 giây, vừa quay vừa nói về món
> hàng: dùng bao lâu, kèm những gì. Hệ thống lấy **tối đa 8 khung hình rõ nét** làm ảnh tin
> đăng, chuyển **giọng nói thành văn bản**, rồi mô hình viết **tiêu đề và mô tả**; danh mục
> do hệ thống đoán. Mô tả chỉ nhắc lại điều người bán nói hoặc điều thấy trong hình.
>
> **Tình trạng và giá vẫn do người bán điền**, và tin chỉ được đăng khi người bán bấm đăng.

### Slide 14 · Hybrid search (0:50)

> Người mua gõ một câu tự nhiên. Mô hình chỉ làm một việc là **diễn giải câu thành điều
> kiện**: danh mục, giá, tình trạng, địa điểm. Mỗi điều kiện hiện thành một chip, người
> dùng tắt được.
>
> Sau đó một truy vấn chạy song song **BM25** trên từ khóa, **vector văn bản**, vector
> ảnh và điểm cộng theo điều kiện, rồi **hợp nhất bằng RRF**. Nếu mô hình chậm quá 4 giây
> thì hệ thống tìm bằng câu gốc, nên người dùng luôn có kết quả.

### Slide 15 · Phát hiện dấu hiệu lừa đảo trong trò chuyện (0:45)

> Sau mỗi tin nhắn, hệ thống kiểm tra vài tin gần nhất. Số điện thoại, số tài khoản,
> liên kết được **che trước khi gửi cho mô hình**. Mô hình chỉ được chọn dấu hiệu trong
> một danh mục cố định, ví dụ **yêu cầu chuyển tiền trước** hay **rủ trao đổi ngoài ứng
> dụng**. Cảnh báo chỉ hiện cho người có nguy cơ. Hệ thống không tự xử phạt, chỉ nhân
> viên mới được ẩn tin hay khóa tài khoản.

### Slide 16 · Trợ lý AI và cơ chế phê duyệt (0:40)

> Trợ lý AI giúp nhân viên kiểm tra báo cáo vi phạm. Mô hình có thể hiểu sai, nên trợ lý
> **chạy trong sandbox, không chạm trực tiếp cơ sở dữ liệu**. Mỗi lệnh được chuyển về
> máy chủ và chạy với quyền của nhân viên đang hỏi. Lệnh làm thay đổi dữ liệu, như ẩn
> tin, chỉ thành **thẻ chờ duyệt**. Nhân viên bấm duyệt thì máy chủ mới thực hiện và
> ghi nhật ký kiểm toán.

### Slide 17 · API contract (0:30)

> Sang pha hiện thực. Đặc tả **OpenAPI được viết trước** và là hợp đồng duy nhất giữa máy
> chủ và các ứng dụng. Máy chủ Go kiểm tra mọi yêu cầu theo đặc tả. Ứng dụng Android viết
> bằng Kotlin và Jetpack Compose, website bằng Astro và React, mã gọi API của hai ứng dụng
> này được sinh từ đặc tả. Trang điều hành viết bằng React.
>
> Phần kiểm thử và triển khai do bạn … trình bày.

---

## Người 3 · Kiểm thử, triển khai, demo, kết luận (slide 18–24)

### Slide 18 · Các mức kiểm thử theo mô hình chữ V (0:50)

> Em xin trình bày pha kiểm thử, đi theo **mô hình chữ V**: mỗi bước phát triển bên trái có
> một mức kiểm thử đối ứng bên phải. **Kiểm thử đơn vị** ứng với thiết kế module, kiểm các
> quy tắc nghiệp vụ trên PostgreSQL thật chứ không giả lập. **Kiểm thử tích hợp** ứng với
> thiết kế kiến trúc, kiểm các luồng durable workflow, chủ động gây lỗi giữa chừng để chắc
> chạy lại không tạo dữ liệu trùng. **Kiểm thử hệ thống** chạy cả máy chủ và đối chiếu mọi
> phản hồi với đặc tả OpenAPI. Trên cùng, **kiểm thử chấp nhận** ứng với phân tích yêu cầu:
> các kịch bản nghiệp vụ trọng tâm, từ đăng nhập đến đánh giá, đều đạt.

### Slide 19 · Kết quả kiểm thử hiệu năng (0:55)

> Hiệu năng được đo bằng k6, tăng dần số người dùng đồng thời. Mỗi người dùng xem trang
> chủ, tìm kiếm, mở tin đăng, nghỉ vài giây giữa các lượt. Mỗi bậc được giữ 3 phút.
>
> **Khung trái** là thông lượng: tăng đều theo số người dùng, đến khoảng 1.060 yêu cầu mỗi
> giây ở 5.000 người. **Khung phải** là độ trễ p95 khi mở tin đăng, màn hình chạm ngưỡng
> đầu tiên: giữ dưới 40 mili giây đến **5.000 người dùng đồng thời**, rồi lên 207 mili giây
> ở 5.500 người, vượt ngưỡng 200 mili giây. Vậy hệ thống đạt mọi ngưỡng đến 5.000 người
> dùng đồng thời, không có yêu cầu lỗi.
>
> **Dải dưới** là điều kiện đo: gần 110 nghìn tin đăng mẫu, tất cả chạy trên một máy 8 nhân,
> 32 GB RAM. Máy chủ, cụm và công cụ đo chạy chung một máy, nên trên máy riêng con số sẽ
> cao hơn.

### Slide 20 · CI/CD (0:30)

> Pha cuối là triển khai. Mỗi lần đẩy mã lên nhánh chính, **GitHub Actions** kiểm tra và
> dựng image, **Argo CD** đưa bản mới vào stack dev trên cụm k3s. Stack prod chỉ chạy bản
> phát hành có gắn thẻ. Sau đây là hai video demo quay trên hệ thống đã triển khai.

### Slide 21 · Demo 1 · Luồng giao dịch COD (video 1:53)

Nói câu dẫn rồi để video chạy. Video có phụ đề nên chỉ chêm một câu ngắn ở mỗi mốc,
hoặc im lặng.

> Video đầu tiên là luồng giao dịch COD. Người mua ở bên trái, người bán ở bên phải.

| Mốc | Câu chêm (tùy chọn) |
|---|---|
| 0:06 | Người mua trả giá ngay trong trò chuyện, người bán chốt giá. |
| 0:22 | Người mua chọn giao COD tới địa chỉ của mình. |
| 0:33 | Người bán gửi hàng, hệ thống tạo vận đơn GHN trên tài khoản của người bán. |
| 0:53 | Trạng thái của hãng được giả lập trên môi trường dev. Hãng báo đã giao, người mua xác nhận. |
| 1:15 | Hai bên đánh giá nhau. Đánh giá chỉ hiện khi cả hai cùng gửi. |

### Slide 22 · Demo 2 · Các chức năng AI (video 3:22)

> Video thứ hai là các chức năng AI, dùng mô hình thật.

| Mốc | Câu chêm (tùy chọn) |
|---|---|
| 0:05 | Người bán tải ảnh lên, mô hình điền tiêu đề, danh mục, tình trạng và mô tả. |
| 0:43 | Người mua tìm bằng một câu. Câu được tách thành các chip điều kiện, người mua tắt bớt chip. |
| 1:08 | Người bán đòi chuyển cọc qua ngân hàng. Người nhận thấy cảnh báo, người gửi thì không. |
| 1:34 | Người mua bấm Báo cáo ngay trong cảnh báo của khung chat: người bán bị báo cáo và bị chặn. |
| 1:48 | Nhân viên hỏi trợ lý AI ngay trong khung chat. Trợ lý tổng hợp việc trong ngày và gợi ý bước tiếp theo. |
| 1:59 | Nhân viên chọn gợi ý xem kỹ vụ báo cáo. Số điện thoại được che trước khi đến mô hình. |
| 2:11 | Trợ lý đề xuất ẩn tin, nhân viên bấm duyệt thì mới chạy. |
| 2:21 | Trợ lý trả lời nghiệp vụ từ tài liệu hệ thống, kèm sơ đồ. |
| 2:42 | Trợ lý đọc số liệu giám sát, vẽ biểu đồ và nhận ra đợt tăng tải sáng nay là một đợt kiểm thử tải. |

### Slide 23 · Kết luận và đề xuất (0:55)

> Tóm lại, nhóm đã đi hết một vòng phát triển.
>
> **Về kết quả**, nhóm xây dựng được nền tảng mua bán C2C có tích hợp vận chuyển, gồm ứng
> dụng Android, website và trang điều hành.
> Các kịch bản nghiệp vụ trọng tâm đều đạt, và hệ thống phục vụ được 5.000 người dùng đồng
> thời trong lượt đo.
>
> **Về hạn chế**, phiên bản công khai vẫn dùng dịch vụ giả lập của GHN và GHTK, xây theo tài
> liệu API. Ứng dụng di động mới có Android. Các tính năng AI như điền tin từ
> ảnh, tìm kiếm bằng câu tự nhiên, kiểm tra lừa đảo và trợ lý điều hành đều gọi mô hình trả
> phí, nên chi phí còn cao. Toàn hệ thống chạy trên một máy chủ, nên chưa
> chịu được khi máy đó hỏng.
>
> **Hướng phát triển** tiếp theo là kết nối thật với GHN và GHTK, làm ứng dụng
> iOS, huấn luyện mô hình phát hiện lừa đảo riêng để giảm chi phí, và mở rộng cụm ra nhiều
> máy chủ để chịu lỗi và tăng tải.

### Slide 24 · Cảm ơn (0:10)

> Phần trình bày của nhóm em đến đây là hết. Nhóm em cảm ơn quý thầy cô đã lắng nghe, và
> xin nhận câu hỏi từ hội đồng.

---

## Khi bị rút còn khoảng 15 phút

Bỏ theo thứ tự này, mỗi chỗ tiết kiệm được 20 đến 40 giây:

1. Slide 6 và 17: chỉ nói một câu, rồi chuyển slide.
2. Slide 10: chỉ nói "sequential call, durable workflow, hoặc message queue", để chi tiết cho
   phần hỏi đáp.
3. Slide 5: bỏ câu về tác nhân bên ngoài.
4. Demo 2: tua tới 0:43, bỏ bước điền tin (tiết kiệm khoảng 40 giây), vì slide 13 đã
   nói luồng này.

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
