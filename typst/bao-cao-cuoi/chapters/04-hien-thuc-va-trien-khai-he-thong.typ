#import "../../common/tokens.typ": *

= Hiện thực và triển khai hệ thống

Chương này trình bày cách thiết kế ở chương 3 được hiện thực và đưa vào vận hành: các dịch vụ nền mà máy chủ dựa vào, cấu hình AI, cách triển khai và giám sát, việc kết nối hãng vận chuyển, và giao diện cho người dùng và nhân viên. Quy tắc nghiệp vụ của từng module đã trình bày ở chương 3.

== Môi trường và công nghệ hiện thực

=== Hạ tầng dịch vụ nền và cơ sở dữ liệu

Máy chủ viết bằng Go, biên dịch thành một tệp chạy duy nhất gồm nhiều module nghiệp vụ (ADR-0005). Mỗi module chia lớp theo một chiều: lớp nhận yêu cầu và sự kiện, lớp dịch vụ là hợp đồng của module với mỗi ca sử dụng là một thao tác, lớp đọc ghi dữ liệu, và lớp thực thể cùng quy tắc nghiệp vụ. Module chỉ gọi module khác qua hợp đồng dịch vụ và không bao giờ đọc dữ liệu của module khác; một kiểm thử tự động từ chối mọi phụ thuộc trái quy tắc này. Nhờ vậy một module có thể tách sang tiến trình riêng sau một lời gọi mạng cùng hợp đồng mà không sửa nghiệp vụ [10][11]. Đó là cách đề tài hiện thực hướng microservice: ranh giới dịch vụ có từ đầu, còn việc tách tiến trình chỉ làm khi tải hoặc tổ chức đòi hỏi.

Toàn bộ dữ liệu nằm trong một PostgreSQL 18 có phần mở rộng ParadeDB (chỉ mục BM25 cập nhật trong cùng database transaction với dữ liệu) và pgvector (vector của tin đăng và ảnh, chỉ mục HNSW [9][20][21]). Máy chủ từ chối khởi động khi lược đồ cơ sở dữ liệu chưa được cập nhật. Ảnh và video nằm trong Garage, kho đối tượng có API tương thích S3: ứng dụng tải thẳng lên bằng URL ký sẵn, máy chủ xử lý mỗi lần tải thành ảnh công khai và ảnh thu nhỏ, còn website lấy ảnh đúng cỡ qua một dịch vụ đổi cỡ ảnh. Thay đổi cho ứng dụng đang mở đi qua một WebSocket: mỗi tài khoản có một nhật ký cập nhật đánh số liên tục, ghi cùng database transaction với thay đổi, nên kết nối lại tiếp đúng chỗ đã dừng. Luồng chữ của AI khi đọc tin đăng thì đi qua Server-Sent Events.

=== Dịch vụ điều phối durable execution

Restate [22] chạy những ca sử dụng có nhiều bước phải hoàn tất sau sự cố, như ghi dữ liệu rồi gửi email, hay giữ chỗ tin rồi tạo vận đơn ở hãng (ADR-0002). Những ca còn lại là lời gọi thường thẳng vào PostgreSQL, nên khi Restate ngừng thì việc đọc dữ liệu và làm mới phiên vẫn chạy. Mỗi bước của một luồng chỉ đọc ghi kho hoặc gọi dịch vụ ngoài và được Restate ghi vào nhật ký; mọi quyết định nghiệp vụ nằm giữa các bước, trên giá trị nhật ký đã giữ, nên khi chạy lại sau sự cố luồng đưa ra đúng quyết định cũ [3]. Đồng hồ được đọc một lần qua nhật ký và mã định danh được sinh trước bước chèn, nên một lần chèn bị thử lại rơi vào đúng dòng cũ.

Tính idempotent không dựa vào khóa của Restate mà dựa vào dữ liệu: lần chèn đầu tiên của luồng giữ idempotency key của người gọi, nên yêu cầu gửi lại tìm thấy dòng đó và trả đúng kết quả lần đầu [7]. Từ chối nghiệp vụ, như hết hạn mức hay tài khoản bị tạm khóa, trả về dưới dạng dữ liệu để ứng dụng nhận đủ chi tiết lỗi. Các bộ hẹn giờ của đơn COD là lời gọi trễ của Restate. Restate còn chuyển sự kiện giữa các module: thay đổi và sự kiện được ghi trong cùng một database transaction (transactional outbox), một bộ phát trong máy chủ đọc các sự kiện này và giao cho Restate với mã sự kiện làm idempotency key, rồi Restate gọi từng module đăng ký và thử lại riêng từng module [8]. Việc định kỳ được gửi kèm khóa theo chu kỳ để chỉ chạy một lần dù có nhiều bản sao máy chủ.

=== Cấu hình xử lý trí tuệ nhân tạo và AI Gateway

Máy chủ dùng hai loại mô hình (ADR-0004). Mô hình từ xa, gồm các mô hình ngôn ngữ lớn (LLM) và mô hình nhúng văn bản bge-m3 [4], chỉ được gọi qua Bifrost [16], cổng AI của mỗi môi trường. Mỗi mục đích gọi mô hình là một agent (đọc câu tìm kiếm, nhúng văn bản, đọc tin đăng, kiểm tra lừa đảo, trợ lý AI của trang điều hành), mỗi agent có ngân sách tháng và các mô hình dự phòng; mỗi phần mã gọi agent có một khóa ảo với hạn mức theo phút. Chính sách này nằm trong cơ sở dữ liệu của máy chủ và được quản trị viên sửa trên trang điều hành; một bộ đối soát định kỳ ghi chính sách sang Bifrost. Khóa không nằm trong git hay cơ sở dữ liệu: máy chủ đọc chúng từ Bifrost vào bộ nhớ.

Mô hình tự chạy nằm trong module AI: chuyển giọng nói tiếng Việt thành chữ, cắt khung hình sắc nét từ video, và vector ảnh SigLIP 2 [13]. Cùng một tệp chạy có thể chạy đủ mọi phần (cho Docker Compose), chỉ phục vụ HTTP mà không nạp mô hình, hoặc chỉ chạy module AI. Các module gọi module AI qua Restate nên không cần biết nó chạy ở đâu. Khi mô hình lỗi hoặc hết ngân sách, mỗi chức năng có đường lùi riêng: tìm kiếm dùng câu gốc, tin đăng chưa nhúng được thử lại sau, kiểm tra lừa đảo bỏ qua lượt đó. Kiểm tra sẵn sàng của máy chủ không phụ thuộc mô hình hay hãng vận chuyển.

=== Triển khai và giám sát

Hệ thống chạy theo hai cách đọc chung một cấu hình. Docker Compose dựng các môi trường dev, prod và test trên một máy, mỗi môi trường có cơ sở dữ liệu, Restate và Garage riêng. Môi trường thật là một cụm k3s chạy hai stack dev và prod tách biệt (@c4-trien-khai). Mỗi lần đẩy mã lên nhánh chính, GitHub Actions kiểm tra rồi dựng image, và Argo CD đưa image mới vào stack dev. Stack prod chỉ chạy một bản phát hành có gắn thẻ của kho gốc. Máy chủ từ chối khởi động ở chế độ prod nếu còn bật hãng vận chuyển giả lập, cổng thanh toán giả lập hay số điện thoại thử nghiệm; hiện prod chưa bật hãng vận chuyển, VNPay và trợ lý AI.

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

Giám sát dùng OpenTelemetry. Máy chủ gửi nhật ký, vết và số đo tới Grafana LGTM của stack. Mỗi phản hồi và mỗi thông báo lỗi mang mã vết của yêu cầu, nên từ một lỗi người dùng báo có thể tìm ngay vết yêu cầu trong Tempo và các dòng nhật ký trong Loki. Số điện thoại và email bị che trong nhật ký; mật khẩu, mã OTP và token không bao giờ được ghi. Runtime của trợ lý AI gửi vết vào cùng Tempo, nên một câu hỏi của nhân viên được theo dõi liền qua các lần gọi mô hình và lệnh.

=== Kết nối hãng vận chuyển

Token tài khoản hãng của người bán được niêm phong bằng khóa riêng và không bao giờ trả ra hay ghi nhật ký (NFR-PRIV-01). Mỗi stack chạy từng hãng ở chế độ thật, giả lập hoặc tắt. Do hợp đồng với hãng nằm ngoài phạm vi đề tài, dev chạy bản giả lập dựng theo tài liệu API của hai hãng, còn prod tắt cả hai.

== Hiện thực giao diện người dùng và trang điều hành

=== Ứng dụng di động Android

Ứng dụng viết bằng Kotlin và Jetpack Compose với Material 3, theo kiến trúc nhiều module mà Android khuyến nghị [15]: các module nền (mạng, dữ liệu, design system, điều hướng) và mỗi tính năng như đăng tin, tìm kiếm, hộp thư, đơn COD một module. Mã gọi API được sinh từ đặc tả OpenAPI [19] của máy chủ, và CI báo lỗi khi mã sinh lệch đặc tả. Mỗi màn hình đọc dữ liệu bằng một lời gọi do máy chủ ghép sẵn từ nhiều module, và tải lại khi WebSocket báo có thay đổi liên quan. Ứng dụng chạy từ Android 12 trở lên, có giao diện tối, tiếng Việt và tiếng Anh.

#anh-mobile(
  [Một số màn hình của ứng dụng Android],
  ("home.png", "results.png", "chat-offering.png"),
  nhan: ("Trang chủ", "Tìm bằng câu tự nhiên", "Trả giá trong trò chuyện"),
  cao: 9.6cm,
) <c4-anh-mobile>

=== Ứng dụng Web Client

Website viết bằng Astro, kết xuất trên máy chủ Node, có các đảo React cho phần tương tác. Website đóng vai trò backend-for-frontend: access token và refresh token nằm trong cookie HttpOnly mà trình duyệt không đọc được, website tự làm mới token khi hết hạn, và kiểu dữ liệu gọi API được sinh từ cùng đặc tả OpenAPI. Trang tin đăng có địa chỉ thân thiện gồm tiêu đề bỏ dấu và một mã băm, máy chủ cung cấp sitemap theo tin, người bán, danh mục và khu vực, và báo IndexNow mỗi khi một tin công khai thay đổi. Website có cùng các luồng mua bán với ứng dụng: tìm kiếm, trả giá, yêu cầu COD, thiết lập giao COD, uy tín và phiếu hỗ trợ (@c4-anh-web, @c4-anh-cod, @c4-anh-uy-tin).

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
  caption: [Người bán liên kết hãng vận chuyển và tạo vận đơn trên tài khoản của chính mình],
  kind: image,
) <c4-anh-cod>

#figure(
  assets("web/rep.png", width: 12cm),
  caption: [Trang uy tín của người dùng trên website: số liệu quan sát được và hạn mức],
  kind: image,
) <c4-anh-uy-tin>

=== Trang điều hành

Trang điều hành là ứng dụng React. Có hai vai trò: điều phối viên xử lý phiếu hỗ trợ, ca báo cáo, góp ý và tài khoản; quản trị viên làm thêm việc quản lý điều phối viên, đọc nhật ký kiểm toán và cài đặt AI (agent, mô hình, giá, ngân sách). Nhân viên đăng nhập bằng email, mật khẩu và mã TOTP; bước TOTP tắt được bằng cấu hình và các stack hiện đang tắt. Phiên là cookie HttpOnly sống 8 giờ và không gia hạn. Mỗi bản ghi (tài khoản, phiếu hỗ trợ, ca báo cáo) có một cuộc trò chuyện dùng chung với trợ lý AI để ca sau thấy ca trước đã hỏi gì. Các bảng điều khiển vận hành (Grafana, Restate, Bifrost, Garage, Argo CD) nằm sau lớp đăng nhập của trang điều hành, mở bằng vé dùng một lần, và mỗi bảng có vai trò tối thiểu do quản trị viên đặt.

#figure(
  assets("console/agent-turn.png", width: 13cm),
  caption: [Một lượt hỏi trợ lý AI trên trang điều hành: các lệnh đã chạy và thay đổi chờ nhân viên duyệt],
  kind: image,
) <c4-anh-tro-ly>
