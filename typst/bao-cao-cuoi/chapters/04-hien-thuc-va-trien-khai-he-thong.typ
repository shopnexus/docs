#import "../../common/tokens.typ": *

= Hiện thực và triển khai hệ thống


== Môi trường và công nghệ hiện thực

=== Hạ tầng dịch vụ nền và cơ sở dữ liệu

Máy chủ viết bằng Go và được biên dịch thành một tệp chạy chứa mọi module (ADR-0005). Trong mỗi module, mã được chia thành bốn lớp, phụ thuộc theo một chiều. Lớp ngoài cùng nhận yêu cầu HTTP và sự kiện. Lớp dịch vụ là hợp đồng của module, mỗi ca sử dụng là một thao tác. Lớp kho đọc và ghi dữ liệu. Lớp trong cùng chứa thực thể và quy tắc nghiệp vụ. Ranh giới giữa các module và cách chúng phối hợp đã được trình bày ở chương 3 (@c3-module).

Toàn bộ dữ liệu nằm trên PostgreSQL với hai phần mở rộng. ParadeDB cung cấp chỉ mục BM25, được cập nhật trong cùng database transaction với dữ liệu. pgvector lưu vector của tin đăng và ảnh với chỉ mục HNSW [9][20][21]. Máy chủ từ chối khởi động khi lược đồ cơ sở dữ liệu chưa được cập nhật.

Ảnh và video được lưu trong Garage, một kho đối tượng có API tương thích S3. Ứng dụng tải tệp thẳng lên Garage bằng URL ký sẵn. Máy chủ xử lý mỗi lần tải lên thành một ảnh công khai và một ảnh thu nhỏ. Website lấy ảnh đúng kích thước qua một dịch vụ đổi cỡ ảnh.

Thay đổi được gửi tới ứng dụng đang mở qua WebSocket. Mỗi tài khoản có một nhật ký cập nhật đánh số liên tục, được ghi trong cùng database transaction với thay đổi. Khi kết nối lại, ứng dụng nhận tiếp từ đúng vị trí đã dừng. Nội dung AI sinh dần khi đọc tin đăng được truyền qua Server-Sent Events.

=== Dịch vụ điều phối durable execution

Restate [22] chỉ chạy những ca sử dụng nhiều bước cần hoàn tất sau sự cố, như ghi dữ liệu rồi gửi email, hoặc giữ chỗ tin rồi tạo vận đơn ở hãng (ADR-0002). Các ca còn lại gọi thẳng PostgreSQL. Vì vậy, khi Restate ngừng, người dùng vẫn đọc được dữ liệu và làm mới được phiên đăng nhập. Cách chia bước, bù trừ và transactional outbox đã được trình bày ở chương 3 (@c3-outbox). Mục này chỉ nêu các chi tiết hiện thực.

Hai chi tiết giúp một luồng chạy lại sau sự cố cho đúng kết quả cũ [3]. Thứ nhất, đồng hồ được đọc một lần và lưu vào nhật ký của Restate, nên lần chạy lại dùng đúng thời điểm cũ. Thứ hai, mã định danh của bản ghi được sinh ở bước trước bước chèn. Nhờ đó, một lần chèn được thử lại rơi vào đúng bản ghi cũ thay vì tạo bản ghi mới.

Tính idempotent dựa vào dữ liệu, không dựa vào khóa của Restate. Lần chèn đầu tiên của luồng lưu idempotency key của người gọi. Khi yêu cầu được gửi lại, máy chủ tìm thấy bản ghi đó và trả đúng kết quả lần đầu [7]. Các trường hợp bị từ chối vì lý do nghiệp vụ, như vượt hạn mức hoặc tài khoản bị tạm khóa, được trả về dưới dạng dữ liệu để ứng dụng nhận đủ chi tiết lỗi.

Các bộ hẹn giờ của đơn COD là lời gọi trễ của Restate. Bộ phát sự kiện trong máy chủ giao sự kiện cho Restate với mã sự kiện làm idempotency key [8]. Các công việc định kỳ được gửi kèm một khóa theo chu kỳ, nên mỗi chu kỳ chỉ chạy một lần dù có nhiều bản sao máy chủ.

=== Cấu hình xử lý trí tuệ nhân tạo và AI Gateway

Máy chủ dùng hai loại mô hình (ADR-0004). Loại thứ nhất là mô hình từ xa, gồm các mô hình ngôn ngữ lớn (LLM) và mô hình nhúng văn bản bge-m3 [4]. Mô hình từ xa chỉ được gọi qua Bifrost [16], cổng AI riêng của mỗi môi trường. Mỗi mục đích gọi mô hình là một agent, gồm đọc câu tìm kiếm, nhúng văn bản, đọc tin đăng, kiểm tra lừa đảo và trợ lý AI của trang điều hành. Mỗi agent có ngân sách tháng và các mô hình dự phòng. Mỗi phần mã gọi agent dùng một khóa ảo có hạn mức theo phút.

Chính sách này được lưu trong cơ sở dữ liệu của máy chủ và được quản trị viên chỉnh trên trang điều hành. Một bộ đối soát định kỳ ghi chính sách sang Bifrost. Các khóa không nằm trong git hay cơ sở dữ liệu. Máy chủ đọc khóa từ Bifrost và chỉ giữ trong bộ nhớ.

Loại thứ hai là mô hình tự chạy trong module AI. Các mô hình này chuyển giọng nói tiếng Việt thành văn bản, chọn khung hình sắc nét từ video và tạo vector ảnh bằng SigLIP 2 [13]. Cùng một tệp chạy có ba chế độ. Chế độ đầy đủ chạy mọi phần và được dùng với Docker Compose. Chế độ HTTP chỉ phục vụ yêu cầu và không nạp mô hình. Chế độ AI chỉ chạy module AI. Các module khác gọi module AI qua Restate nên không cần biết module này chạy ở đâu.

Khi mô hình lỗi hoặc hết ngân sách, mỗi chức năng có một đường lùi riêng. Tìm kiếm dùng câu gốc của người dùng. Tin đăng chưa tạo được vector sẽ được thử lại sau. Kiểm tra lừa đảo bỏ qua lượt đó. Kiểm tra sẵn sàng của máy chủ không phụ thuộc vào mô hình hay hãng vận chuyển.

=== Triển khai và giám sát

Hệ thống chạy theo hai cách, dùng chung một cấu hình. Docker Compose dựng các môi trường dev, prod và test trên một máy. Mỗi môi trường có cơ sở dữ liệu, Restate và Garage riêng. Môi trường thật là một cụm k3s chạy hai stack dev và prod tách biệt (@c4-trien-khai).

Mỗi lần mã được đẩy lên nhánh chính, GitHub Actions chạy kiểm tra rồi dựng image. Sau đó Argo CD đưa image mới vào stack dev. Stack prod chỉ chạy bản phát hành có gắn thẻ của kho gốc. Ở chế độ prod, máy chủ không khởi động nếu còn bật hãng vận chuyển giả lập, cổng thanh toán giả lập hoặc số điện thoại thử nghiệm. Hiện tại, stack prod chưa bật hãng vận chuyển, SePay và trợ lý AI.

#figure(
  table(
    columns: (auto, 1fr, auto, auto),
    align: (left, left, center, center),
    table.header([Thành phần], [Vai trò], [dev], [prod]),
    [Máy chủ], [Phục vụ HTTP và các luồng Restate], [1], [3],
    [Máy chủ AI], [Chạy các mô hình tự chạy], [1], [1],
    [PostgreSQL], [Cơ sở dữ liệu có ParadeDB], [1], [2],
    [Restate], [Điều phối durable execution], [1 node], [3 node],
    [Garage], [Kho ảnh, video, tệp của trợ lý AI], [1], [1],
    [Bifrost], [Cổng AI tới nhà cung cấp mô hình], [1], [1],
    [den], [Runtime của trợ lý AI, có sandbox], [1], [tắt],
    [Giao diện web], [Website, trang điều hành, trang tài liệu], [1], [2 / 2 / 1],
    [Grafana LGTM], [Nhật ký, truy vết và đo lường], [1], [1],
  ),
  caption: [Các thành phần của một stack trên cụm k3s và số bản sao],
  placement: auto,
) <c4-trien-khai>

Giám sát dùng OpenTelemetry. Máy chủ gửi nhật ký, vết và số đo tới Grafana LGTM của stack. Mỗi phản hồi và mỗi thông báo lỗi mang mã vết của yêu cầu. Nhờ đó, từ một lỗi người dùng báo, nhân viên tìm được ngay vết yêu cầu trong Tempo và các dòng nhật ký trong Loki. Số điện thoại và email được che trong nhật ký. Mật khẩu, mã OTP và token không bao giờ được ghi. Runtime của trợ lý AI gửi vết vào cùng Tempo, nên một câu hỏi của nhân viên được theo dõi liền mạch qua các lần gọi mô hình và các lệnh.

=== Kết nối hãng vận chuyển

Token tài khoản hãng của người bán được niêm phong bằng khóa riêng, không bao giờ được trả ra hay ghi vào nhật ký (NFR-PRIV-01). Mỗi stack chạy từng hãng ở một trong ba chế độ: thật, giả lập hoặc tắt. Hợp đồng với hãng nằm ngoài phạm vi đề tài. Vì vậy, stack dev chạy bản giả lập dựng theo tài liệu API của hai hãng, còn stack prod tắt cả hai.

== Hiện thực giao diện người dùng và trang điều hành

=== Ứng dụng di động Android

Ứng dụng viết bằng Kotlin và Jetpack Compose với Material 3, theo kiến trúc nhiều module mà Android khuyến nghị [15]. Các module nền gồm mạng, dữ liệu, design system và điều hướng. Mỗi tính năng, như đăng tin, tìm kiếm, hộp thư và đơn COD, là một module riêng. Mã gọi API được sinh từ đặc tả OpenAPI [19] của máy chủ, và CI báo lỗi khi mã sinh lệch với đặc tả. Mỗi màn hình đọc dữ liệu bằng một lời gọi do máy chủ ghép sẵn từ nhiều module, và tải lại khi WebSocket báo có thay đổi liên quan. Ứng dụng chạy từ Android 12 trở lên, có giao diện tối và hỗ trợ tiếng Việt, tiếng Anh.

#anh-mobile(
  [Một số màn hình của ứng dụng Android],
  ("home.png", "results.png", "chat-offering.png"),
  nhan: ("Trang chủ", "Tìm bằng câu tự nhiên", "Trả giá trong trò chuyện"),
  cao: 9.6cm,
) <c4-anh-mobile>

=== Ứng dụng Web Client

Website viết bằng Astro, kết xuất trên máy chủ Node và dùng các đảo React cho phần tương tác. Website đóng vai trò backend-for-frontend. Access token và refresh token nằm trong cookie HttpOnly mà trình duyệt không đọc được, và website tự làm mới token khi hết hạn. Kiểu dữ liệu gọi API được sinh từ cùng đặc tả OpenAPI.

Trang tin đăng có địa chỉ thân thiện, gồm tiêu đề bỏ dấu và một mã băm. Máy chủ cung cấp sitemap theo tin, người bán, danh mục và khu vực, và báo cho IndexNow mỗi khi một tin công khai thay đổi. Website có cùng các luồng mua bán với ứng dụng, gồm tìm kiếm, trả giá, yêu cầu COD, thiết lập giao COD, uy tín và phiếu hỗ trợ (@c4-anh-web, @c4-anh-cod, @c4-anh-uy-tin).

#figure(
  grid(
    columns: (1fr, 1fr), column-gutter: 4mm,
    stack(spacing: 4pt, assets("web/listing.png", width: 100%), align(center, text(size: 8pt, fill: muted)[(a) Trang tin đăng])),
    stack(spacing: 4pt, assets("web/search.png", width: 100%), align(center, text(size: 8pt, fill: muted)[(b) Tìm bằng câu tự nhiên])),
  ),
  caption: [Website cho người mua và người bán],
  kind: image,
) <c4-anh-web>

#figure(
  grid(
    columns: (auto, auto), column-gutter: 6mm, align: bottom,
    stack(spacing: 4pt, assets("web/cod.png", height: 6.4cm), text(size: 8pt, fill: muted)[(a) Thiết lập giao COD trên website]),
    stack(spacing: 4pt, assets("mobile/order-ship-to-create.png", height: 6.4cm), text(size: 8pt, fill: muted)[(b) Tạo vận đơn]),
  ),
  caption: [Người bán liên kết hãng vận chuyển và tạo vận đơn],
  kind: image,
) <c4-anh-cod>

#figure(
  assets("web/rep.png", width: 12cm),
  caption: [Trang uy tín của người dùng trên website: số liệu quan sát được và hạn mức],
  kind: image,
) <c4-anh-uy-tin>

=== Trang điều hành

Trang điều hành là ứng dụng React với hai vai trò. Điều phối viên xử lý phiếu hỗ trợ, ca báo cáo, góp ý và tài khoản. Quản trị viên làm thêm việc quản lý điều phối viên, đọc nhật ký kiểm toán và cài đặt AI, gồm agent, mô hình, giá và ngân sách. Nhân viên đăng nhập bằng email, mật khẩu và mã TOTP. Bước TOTP có thể tắt bằng cấu hình và hiện đang tắt trên các stack. Phiên đăng nhập là cookie HttpOnly có hiệu lực 8 giờ và không được gia hạn.

Mỗi bản ghi, như tài khoản, phiếu hỗ trợ hoặc ca báo cáo, có một cuộc trò chuyện dùng chung với trợ lý AI. Nhờ đó, nhân viên xử lý sau thấy được những gì đã được hỏi trước đó (@c4-anh-tro-ly). Các bảng điều khiển vận hành, gồm Grafana, Restate, Bifrost, Garage và Argo CD, nằm sau lớp đăng nhập của trang điều hành. Mỗi bảng được mở bằng vé dùng một lần và yêu cầu vai trò tối thiểu do quản trị viên đặt.

#figure(
  assets("console/agent-turn.png", width: 13cm),
  caption: [Hỏi đáp trợ lý AI trên trang điều hành: các thay đổi chờ nhân viên duyệt],
  kind: image,
) <c4-anh-tro-ly>
