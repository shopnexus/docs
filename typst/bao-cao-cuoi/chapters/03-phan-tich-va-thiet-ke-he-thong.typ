#import "../../common/tokens.typ": *
#import "../../common/req.typ": *

= PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG

// Sơ đồ trôi về đầu hoặc cuối trang gần nhất, khỏi để trống nửa trang.
#show figure.where(kind: image): set figure(placement: auto)

Chương này phân tích yêu cầu của hệ thống, mô hình hóa các ca sử dụng, rồi trình bày thiết kế kiến trúc, dữ liệu và các luồng xử lý chính. Mọi mã yêu cầu (UC, FR, BR, NFR, ADR) lấy từ một danh mục duy nhất của dự án; các bảng ca sử dụng, yêu cầu phi chức năng và đặc tả ca trong chương được sinh trực tiếp từ danh mục đó, nên luôn khớp với tài liệu và mã nguồn.

== Phân tích yêu cầu hệ thống

=== Các tác nhân của hệ thống

Hệ thống là mô hình C2C: một tài khoản vừa có thể mua vừa có thể bán, nên "người mua" và "người bán" là vai trò trong từng giao dịch chứ không phải hai loại tài khoản. Phía vận hành có hai loại nhân viên đăng nhập riêng vào trang điều hành. Ba tác nhân còn lại là hệ thống bên ngoài.

#figure(
  kind: table,
  caption: [Các tác nhân của hệ thống],
  table(
    columns: (3.6cm, 1fr),
    align: (left + top, left + top),
    table.header([Tác nhân], [Vai trò chính]),
    [Khách], [Người chưa đăng nhập: xem, tìm và duyệt tin đăng; lần đăng nhập đầu tiên tự tạo tài khoản.],
    [Người dùng], [Tài khoản đã đăng nhập: nhắn tin, quản lý hồ sơ, chặn, báo cáo vi phạm, gửi phiếu hỗ trợ.],
    [Người mua], [Vai khi mua: trả giá, yêu cầu COD, đồng kiểm tại cửa, đánh giá người bán.],
    [Người bán], [Vai khi bán: đăng tin với AI điền giúp, liên kết GHTK/GHN, tạo vận đơn, đẩy tin.],
    [Điều phối viên], [Nhân viên xử lý ca báo cáo, ẩn tin, tạm khóa tài khoản, trả lời phiếu hỗ trợ.],
    [Quản trị viên], [Thêm quyền quản lý điều phối viên, nhật ký kiểm toán, cài đặt AI.],
    [Hãng vận chuyển], [GHTK, GHN: nhận vận đơn trên tài khoản người bán, thu hộ, báo trạng thái.],
    [Cổng thanh toán VNPay], [Thu tiền gói đẩy tin và báo kết quả bằng IPN có chữ ký.],
    [Dịch vụ AI], [Mô hình ngôn ngữ lớn (LLM) và mô hình nhúng, gọi qua cổng AI Bifrost.],
  ),
) <c3-tac-nhan>

=== Yêu cầu chức năng

Danh mục có 34 yêu cầu chức năng đang hiệu lực. Bảng dưới gom chúng theo sáu nhóm nghiệp vụ, cùng cách chia nhóm của ca sử dụng.

#figure(
  kind: table,
  caption: [Yêu cầu chức năng theo nhóm],
  table(
    columns: (2.9cm, 1fr, auto),
    align: (left + top, left + top, left + top),
    table.header([Nhóm], [Chức năng chính], [Mã]),
    [Tài khoản và định danh], [Đăng nhập bằng số điện thoại, Google hoặc mã OTP email; quản lý phiên đăng nhập trên các thiết bị; hồ sơ và chế độ vắng mặt; sổ địa chỉ; chặn; xóa tài khoản; liên kết tài khoản hãng vận chuyển của người bán.], [FR-ACC-01…09],
    [Đăng bán], [Đăng tin từ ảnh hoặc video với AI điền giúp và gợi ý giá; quản lý tin; mua gói đẩy tin qua VNPay; mang tin từ Chợ Tốt sang; tải và chuẩn hóa ảnh.], [FR-LST-01…04, \ FR-SHR-01],
    [Khám phá], [Tìm bằng câu tự nhiên và bằng ảnh; lọc, duyệt danh mục, tin tương tự; lưu tin và báo giảm giá; hồ sơ người bán; Trang chủ; theo dõi tìm kiếm.], [FR-DSC-01…06],
    [Trao đổi và giao dịch], [Trò chuyện theo cặp người dùng; phiên trả giá; yêu cầu COD, tạo vận đơn, hủy đơn; đồng bộ trạng thái vận đơn và các thời hạn; thông báo trong ứng dụng, thông báo đẩy và email.], [FR-DEAL-01…04, \ FR-SHR-02],
    [Hậu giao dịch và uy tín], [Đánh giá hai chiều ẩn tới khi cả hai cùng viết; số liệu uy tín; cảnh báo lừa đảo trong cuộc trò chuyện.], [FR-TRS-01, 03, 04],
    [Vận hành], [Báo cáo vi phạm và xử lý theo ca; tài khoản nhân viên và nhật ký kiểm toán; trợ lý AI của trang điều hành; phiếu hỗ trợ; góp ý; cài đặt AI; hỏi về tình trạng hệ thống.], [FR-MOD-01…07],
  ),
) <c3-fr>

=== Yêu cầu phi chức năng

Các yêu cầu phi chức năng tập trung vào những điểm mà một giao dịch COD qua hãng ngoài dễ hỏng: quy trình nhiều bước bị đứt giữa chừng, yêu cầu bị gửi lại do mạng chập chờn, hai người cùng sửa một dữ liệu, và thông báo giữa các module bị mất. Danh mục có 15 yêu cầu phi chức năng, mỗi yêu cầu có tiêu chí kiểm chứng được. Bảng dưới in chín yêu cầu chi phối thiết kế ở chương này; sáu yêu cầu còn lại (an toàn thanh toán, quan trắc, hiệu năng và quyền riêng tư của trợ lý AI, giao diện di động) được đối chiếu cùng cả danh mục ở chương 5.

#let c3-nfr = (
  "NFR-DUR-01", "NFR-IDEM-01", "NFR-CONC-01", "NFR-MSG-01", "NFR-ARCH-01",
  "NFR-API-01", "NFR-PERF-01", "NFR-SEC-01", "NFR-PRIV-01",
)
#figure(
  kind: table,
  caption: [Các yêu cầu phi chức năng chi phối thiết kế],
  table(
    columns: (auto, 2.7cm, 1fr),
    inset: (x: 6pt, y: 3pt),
    align: (left + top, left + top, left + top),
    table.header([Mã], [Thuộc tính], [Tiêu chí kiểm chứng]),
    ..c3-nfr.map(id => {
      let n = req-item(id)
      (box(id), [#n.attr], [#n.text.vi])
    }).flatten(),
  ),
) <c3-nfr>

== Mô hình ca sử dụng

=== Danh sách ca sử dụng

Hệ thống có 42 ca sử dụng đang hiệu lực, chia theo sáu nhóm nghiệp vụ. Ba ca dùng chung (tải ảnh lên, ghi nhật ký kiểm toán, thông báo cho người dùng) không do tác nhân gọi trực tiếp mà được các ca khác gộp vào bằng quan hệ «include».

#uc-table() <c3-uc>

=== Đặc tả các ca sử dụng tiêu biểu

Hai ca được chọn đặc tả đầy đủ là hai bước giữa của giao dịch COD: người mua yêu cầu COD và người bán tạo vận đơn. Đây là hai ca có nhiều luồng ngoại lệ nhất, vì chúng chạm tới hạn mức, trạng thái tin đăng và dịch vụ của hãng vận chuyển cùng lúc.

#ucspec-of("UC-DEAL-03") <c3-uc-deal-03>

#ucspec-of("UC-DEAL-04") <c3-uc-deal-04>

=== Danh mục quy tắc nghiệp vụ

Danh mục có 34 quy tắc nghiệp vụ. Bảng dưới chọn những quy tắc định hình mô hình giao dịch và cơ chế uy tín; các quy tắc về giới hạn trường nhập, thông báo và đẩy tin được trình bày tại module tương ứng ở chương 4.

#let c3-br = (
  "BR-DEAL-01", "BR-DEAL-05", "BR-DEAL-04", "BR-DEAL-06", "BR-DEAL-07",
  "BR-DEAL-08", "BR-DSC-01", "BR-TRS-05", "BR-TRS-06", "BR-MOD-03",
)
#figure(
  kind: table,
  caption: [Các quy tắc nghiệp vụ trọng tâm],
  table(
    columns: (auto, 1fr),
    inset: (x: 6pt, y: 3.2pt),
    align: (left + top, left + top),
    table.header([Mã], [Nội dung]),
    ..c3-br.map(id => (box(id), [#req-item(id).text.vi])).flatten(),
  ),
) <c3-br>

== Thiết kế kiến trúc hệ thống

=== Yếu tố dẫn dắt thiết kế

Kiến trúc được quyết định bởi nghiệp vụ trước, công nghệ sau. Bảy quyết định kiến trúc (ADR) của dự án đều xuất phát từ một ràng buộc cụ thể; bảng dưới tóm tắt sáu quyết định có ảnh hưởng tới thiết kế ở chương này.

#figure(
  kind: table,
  caption: [Yếu tố dẫn dắt và quyết định kiến trúc],
  table(
    columns: (1fr, 1.25fr),
    align: (left + top, left + top),
    table.header([Ràng buộc], [Quyết định]),
    [Hệ thống không giữ tiền giao dịch, không phân xử từng vụ.], [Giao dịch duy nhất là COD đồng kiểm qua tài khoản GHTK/GHN của chính người bán; không có module ví hay tài chính (ADR-0001).],
    [Nhóm nhỏ, nhiều nghiệp vụ, vẫn cần tách được dịch vụ.], [Máy chủ là một khối gồm nhiều module có ranh giới như dịch vụ riêng (ADR-0005, NFR-ARCH-01).],
    [Thao tác nhiều bước gọi ra ngoài không được bỏ dở khi máy chủ gặp sự cố.], [Quy trình nhiều bước chạy trên Restate theo mô hình thực thi bền (ADR-0002, NFR-DUR-01).],
    [Mô hình ngôn ngữ tốn tiền, có thể lỗi hoặc chậm.], [Mọi lời gọi mô hình đi qua cổng AI Bifrost có khóa ảo và ngân sách; mỗi tính năng có đường lùi không cần AI (ADR-0004).],
    [Trợ lý AI đọc dữ liệu cá nhân, đề xuất thay đổi.], [Trợ lý chạy trên runtime riêng (den, có sandbox); mọi lệnh quay về máy chủ với quyền của nhân viên, thay đổi chờ nhân viên duyệt (ADR-0003, BR-MOD-03).],
    [Phí đẩy tin là khoản tiền duy nhất hệ thống thu.], [Thanh toán theo từng lần mua qua cổng VNPay, có bản giả cho môi trường phát triển, không ví, không hoàn tiền (ADR-0006).],
  ),
) <c3-adr>

Đề tài đặt mục tiêu "theo kiến trúc microservice", nhưng với quy mô một nhóm sinh viên, chạy nhiều dịch vụ riêng ngay từ đầu sẽ tốn công vận hành mà chưa đem lại lợi ích về tải [10]. Vì vậy hệ thống chọn hướng module hóa theo ranh giới dịch vụ: mỗi module là một ngữ cảnh nghiệp vụ, giữ dữ liệu riêng và chỉ giao tiếp qua hợp đồng dịch vụ hoặc sự kiện, đúng như giữa các microservice [11]. Khi cần, một module được tách ra chạy riêng sau một client mạng có cùng hợp đồng mà không phải sửa nghiệp vụ.

=== Kiến trúc tổng thể

@c3-tong-the trình bày các thành phần chạy của hệ thống. Ba ứng dụng khách gọi cùng một HTTP API: ứng dụng Android cho người dùng, website kết xuất phía máy chủ bằng Astro, và trang điều hành React cho nhân viên. Đặc tả OpenAPI là hợp đồng giữa máy chủ và các ứng dụng khách [19]; mỗi yêu cầu được kiểm theo đặc tả trước khi tới nghiệp vụ (NFR-API-01).

#fig(
  [Kiến trúc tổng thể của hệ thống],
  spacing: (9mm, 10mm),
  np((0, 0), [Ứng dụng Android \ #text(size: 8pt)[Kotlin, Compose]], name: <app>),
  np((1, 0), [Website \ #text(size: 8pt)[Astro, kết xuất phía máy chủ]], name: <web>),
  np((2, 0), [Trang điều hành \ #text(size: 8pt)[React]], name: <con>),
  ncore((1, 1), [Máy chủ Go: một khối nhiều module \ #text(weight: 400, size: 8pt)[HTTP API · điểm gọi của Restate · WebSocket]], name: <srv>),
  ng((-0.35, 1), [Dịch vụ bên ngoài \ #text(size: 8pt)[GHTK, GHN, VNPay, Firebase, \ FCM, email, Chợ Tốt, IndexNow]], name: <out>),
  np((2.55, 1), [Runtime trợ lý AI \ #text(size: 8pt)[den, sandbox]], name: <den>),
  nt((0, 2), [PostgreSQL \ #text(size: 8pt)[ParadeDB, pgvector]], name: <pg>),
  nt((1, 2), [Restate \ #text(size: 8pt)[quy trình bền, sự kiện]], name: <rs>),
  nt((2, 2), [Garage \ #text(size: 8pt)[lưu trữ đối tượng S3]], name: <gr>),
  np((3.2, 2), [Cổng AI Bifrost], name: <bf>),
  nr((3.2, 3), [Nhà cung cấp mô hình], name: <llm>),
  nr((0.6, 3), [OpenTelemetry → Grafana LGTM], name: <obs>),
  edge(<app>, <srv>, "-|>"),
  edge(<web>, <srv>, "-|>"),
  edge(<con>, <srv>, "-|>"),
  edge(<srv>, <out>, "-|>"),
  edge(<srv>, <den>, "<|-|>", rel[lượt chạy, lệnh]),
  edge(<srv>, <pg>, "-|>"),
  edge(<srv>, <rs>, "<|-|>"),
  edge(<srv>, <gr>, "-|>"),
  edge(<srv>, <bf>, "-|>"),
  edge(<den>, <bf>, "-|>"),
  edge(<den>, <gr>, "-|>"),
  edge(<bf>, <llm>, "-|>"),
  edge(<srv>, <obs>, "-|>", stroke: (dash: "dashed")),
) <c3-tong-the>

Máy chủ là một chương trình Go duy nhất. Nó phục vụ HTTP API, một điểm gọi riêng cho Restate và kênh WebSocket cập nhật thời gian thực cho cuộc trò chuyện và trạng thái đơn. Phía sau là ba kho dữ liệu: PostgreSQL với ParadeDB giữ mọi bảng, chỉ mục toàn văn BM25 và vector của tin đăng [20][21]; Restate chạy các quy trình bền và giao sự kiện giữa các module [22]; Garage giữ ảnh, video và tệp của trợ lý AI qua giao diện S3, ứng dụng khách tải ảnh thẳng lên bằng URL ký sẵn. Mọi lời gọi mô hình ngôn ngữ đi qua Bifrost [16]. Trợ lý AI của trang điều hành chạy trên den, một runtime riêng: máy chủ gửi từng lượt cho den, và den trả mỗi lệnh về máy chủ để chạy với quyền của nhân viên đã hỏi, nên den không bao giờ nối thẳng vào cơ sở dữ liệu.

Hệ thống chịu lỗi từng phần: khi Restate tạm ngừng, thao tác đọc và mọi thao tác không phải quy trình bền vẫn chạy, sự kiện nằm chờ trong bảng (NFR-MSG-01); khi mô hình lỗi, tìm kiếm lùi về tìm bằng từ của câu.

@c3-module là góc nhìn logic bên trong máy chủ. Hai mươi hai module chia thành ba nhóm; dưới chúng là phần nền dùng chung và các bộ kết nối dịch vụ ngoài. Không có module ví hay tài chính, vì hệ thống không giữ tiền giao dịch; uy tín cũng không có bảng riêng mà là số liệu đọc từ các module đang giữ dữ liệu gốc.

#fig(
  [Các module của máy chủ và phần nền dùng chung],
  spacing: (0mm, 7mm),
  band((0, 0), [Module nghiệp vụ lõi],
    ([account], [catalog], [media], [deal], [shipping], [chat], [trust], [discovery]),
    ghi: [tài khoản, tin đăng, ảnh, trả giá và đơn COD, vận chuyển, trò chuyện, uy tín, tìm kiếm]),
  band((0, 1), [Module hỗ trợ và tích hợp],
    ([assist], [chotot], [boost], [payment], [notification], [support], [feedback]),
    ghi: [AI điền tin, Chợ Tốt, đẩy tin, thanh toán VNPay, thông báo, phiếu hỗ trợ, góp ý]),
  band((0, 2), [Module vận hành, AI và tổng hợp],
    ([console], [agent], [ai], [monitoring], [beacon], [erasure], [screen]),
    ghi: [nhân viên, trợ lý AI, mô hình chạy tại chỗ, giám sát, báo lỗi khách, xóa tài khoản, màn hình tổng hợp]),
  band((0, 3), [Nền dùng chung],
    ([cấu hình], [PostgreSQL], [Restate], [bus sự kiện], [HTTP], [WebSocket], [lỗi, ngôn ngữ], [OpenTelemetry]), cot: 8, nen: teal-l),
  band((0, 4), [Bộ kết nối dịch vụ ngoài],
    ([Firebase, Google], [FCM, email], [GHTK, GHN], [VNPay], [Chợ Tốt], [Bifrost], [mô hình nhúng]), nen: teal-l),
  edge((0, 0), (0, 1), "-|>"),
  edge((0, 1), (0, 2), "-|>"),
  edge((0, 2), (0, 3), "-|>"),
  edge((0, 3), (0, 4), "-|>"),
) <c3-module>

Bên trong, mỗi module có tối đa năm lớp gọi theo một chiều: handler (HTTP) và worker (sự kiện) gọi service, là hợp đồng của module; service gọi repository, nơi nạp và lưu từng aggregate; domain giữ thực thể, quy tắc và lỗi nghiệp vụ. Giữa các module có năm luật: chỉ gọi nhau qua service; không đọc hay ghi bảng của module khác; thông báo thay đổi bằng sự kiện mà không biết ai lắng nghe; không ai gọi module screen hay erasure; khi cần lời gọi ngược thì chiều đó được truyền vào thay vì hai module nhập lẫn nhau. Một bài kiểm thử tự động từ chối mọi lần nhập vi phạm các luật này.

Cùng một chương trình chạy ở hai vai. Vai API phục vụ HTTP và Restate, không nạp mô hình nào. Vai ai chỉ phục vụ các mô hình chạy tại chỗ của module ai (chuyển giọng nói thành chữ, vector ảnh SigLIP 2 [13], cắt khung hình video). Trên cụm k3s, vai ai là một bản triển khai riêng để bộ nhớ và thời gian khởi động của mô hình không cản API; các module gọi module ai qua Restate nên không cần biết nó chạy ở đâu. Đây cũng là bằng chứng cụ thể rằng một module tách ra chạy riêng được mà không sửa nghiệp vụ.

=== Phối hợp giữa các module

Các module phối hợp theo ba cách, chọn theo mức nhất quán mà nghiệp vụ cần.

*Gọi đồng bộ qua service.* Khi kết quả của module khác quyết định bước tiếp theo, module gọi thẳng service của nó, ví dụ module deal gọi catalog để giữ tin đăng và gọi shipping để tạo vận đơn. Module shipping cần đọc vài thông tin của đơn nhưng không nhập deal: nó khai báo một giao diện, và deal truyền chính mình vào khi khởi tạo.

*Sự kiện qua transactional outbox.* Khi một module chỉ cần báo rằng dữ liệu của mình đã đổi, nó ghi sự kiện vào bảng `events` trong cùng giao dịch với thay đổi [11]. Thay đổi và sự kiện vì thế cùng thành công hoặc cùng thất bại. Bus sự kiện trong máy chủ thức dậy theo thông báo của PostgreSQL ở mỗi lần commit và mỗi giây, lấy các dòng đang chờ, gửi sang Restate với mã sự kiện làm khóa chống trùng. Restate mở một lần gọi riêng cho từng module đăng ký và thử lại từng lần gọi cho tới khi thành công, nên một module lỗi không chặn module khác.

#fig(
  [Luồng sự kiện qua transactional outbox và Restate],
  spacing: (17mm, 4mm),
  np((0, 1), [Lưu thay đổi \ của module], name: <w>),
  nt((1, 1), [Bảng `events`], name: <ev>),
  np((2, 1), [Bus sự kiện], name: <bus>),
  ncore((3, 1), [Restate], name: <rs2>),
  np((4, 0), [worker của deal], name: <s1>),
  np((4, 1), [worker của notification], name: <s2>),
  np((4, 2), [worker của trust, discovery…], name: <s3>),
  edge(<w>, <ev>, "-|>", rel[cùng commit]),
  edge(<ev>, <bus>, "-|>", rel[mỗi commit]),
  edge(<bus>, <rs2>, "-|>", rel[mã sự kiện]),
  edge(<rs2>, <s1>, "-|>"),
  edge(<rs2>, <s2>, "-|>"),
  edge(<rs2>, <s3>, "-|>"),
) <c3-outbox>

Sự kiện được giao ít nhất một lần, nên mọi bên nhận phải idempotent [7]. Thiết kế đạt điều này bằng hai quy tắc. Sự kiện mỏng, chỉ mang loại (dạng `listing.sold`, `deal.moved`) và mã của thứ đã đổi; bên nhận đọc trạng thái hiện tại qua service của module nguồn, nên thứ tự, độ trễ hay giao trùng không đổi kết quả. Bên nhận nào ghi dữ liệu của mình thì lấy mã từ mã sự kiện, nên lần giao thứ hai không ghi thêm gì. Ví dụ, khi tin đăng bị ẩn, bán hay xóa, worker của deal rút giá đang mở và hủy đơn chờ tạo đơn trên tin đó; mỗi `deal.moved` được module chat đổi thành tin nhắn hệ thống trong cuộc trò chuyện của hai bên, còn module notification đổi thành thông báo.

*Quy trình bền trên Restate.* Ca nghiệp vụ có nhiều bước phải hoàn thành sau sự cố (yêu cầu COD, tạo vận đơn, xác nhận nhận hàng, đăng tin, đọc ảnh bằng AI) chạy như một service Restate [3][22]. Mỗi bước chỉ đọc, ghi kho hoặc gọi dịch vụ ngoài, và kết quả được ghi nhật ký; mọi quyết định nghiệp vụ nằm giữa các bước, trên giá trị nhật ký đã giữ, nên khi chạy lại sau sự cố hệ thống ra đúng quyết định cũ. Bước nào thất bại vì lý do nghiệp vụ thì quy trình bù lại các bước đã làm theo tinh thần Saga [6]: hãng từ chối vận đơn thì tin đăng được trả lại; đơn bị hủy đúng lúc vận đơn vừa tạo thì vận đơn bị hủy trên hãng. Các thời hạn của đơn (người bán gửi hàng, hãng lấy hàng, tự hoàn tất) là lời gọi Restate hẹn giờ, đọc lại đơn khi tới hạn và không làm gì nếu đơn đã đi tiếp. Thao tác chỉ đọc hoặc ghi một lần thì chạy thẳng, không qua Restate.

=== Thiết kế uy tín và cảnh báo lừa đảo

Vì hệ thống không giữ tiền và không phân xử từng vụ, uy tín được thiết kế như một tập số liệu quan sát được mà người dùng tự đọc trước khi giao dịch, không có điểm hay bậc (BR-TRS-05). Mỗi số liệu trả lời một câu hỏi cụ thể của người mua hoặc người bán.

#figure(
  kind: table,
  caption: [Các số liệu uy tín],
  table(
    columns: (3.8cm, 1fr),
    align: (left + top, left + top),
    table.header([Số liệu], [Cách tính]),
    [Sao khi bán, khi mua], [Trung bình và số đánh giá đã hiện ở từng vai, kèm số lần mỗi thẻ được chọn.],
    [Số món đã bán], [Mọi tin đã bán, qua đơn COD hoặc tự đánh dấu.],
    [Tỉ lệ trả lời], [Phần trăm cuộc trò chuyện về tin của người bán được trả lời trong 24 giờ, trong 90 ngày; cần ít nhất 5 cuộc.],
    [Thời gian thường trả lời], [Trung vị thời gian chờ đã được trả lời trong 30 ngày, hiện theo khoảng (vài phút, một giờ, vài giờ, một ngày).],
    [Đơn COD và đơn giao không thành], [Của người dùng khi mua, trong 90 ngày; hàng do hãng làm mất không tính.],
    [Số điện thoại đã xác minh], [Có hay không; số điện thoại không bao giờ hiện ra.],
  ),
) <c3-uy-tin>

Đánh giá là hai chiều và ẩn cho tới khi cả hai bên cùng viết, hoặc 7 ngày sau khi đơn đóng, để không bên nào trả đũa sao của bên kia. Đánh giá đã hiện thì khóa, người được đánh giá trả lời một lần. Hạn mức giống nhau cho mọi tài khoản: tối đa 20 tin đang bán và 3 đơn COD đang mở khi mua. Hạn mức 3 đơn giới hạn rủi ro cho người bán, vì người mua từ chối nhận thì người bán chịu phí vận chuyển hai chiều. Nhân viên không xử phạt tự động; họ chỉ ẩn tin hoặc tạm khóa tài khoản khi có hàng cấm, hàng giả, lừa đảo có tổ chức hoặc yêu cầu của cơ quan có thẩm quyền.

Cảnh báo lừa đảo bảo vệ người dùng ngay trong cuộc trò chuyện, trước khi tiền rời khỏi tay họ. Sau mỗi tin nhắn có chữ trong cuộc trò chuyện giữa hai người, module trust nhận sự kiện `message.sent` và chạy một lượt kiểm tra; các lượt của cùng một cuộc trò chuyện chạy lần lượt. Lượt kiểm tra lấy 20 tin nhắn có chữ gần nhất, tối đa 50 lần mỗi 24 giờ. Trước khi mô hình đọc, số điện thoại, email, đường link và dãy 8 đến 19 chữ số (số tài khoản, số thẻ) được thay bằng chỗ giữ, còn số tiền được giữ nguyên. Mô hình trả về các dấu hiệu cố định cho từng bên: đòi chuyển tiền trước, kéo ra ngoài ứng dụng, link đáng ngờ, xin mã OTP hay số thẻ, mạo danh, bằng chứng thanh toán giả, hối thúc. Hệ thống ghép thêm hai dấu hiệu tính từ dữ liệu: tài khoản dưới 7 ngày tuổi và giá thấp hơn trung vị của các tin tương tự ít nhất 30%. Cảnh báo chỉ được tạo khi có ít nhất một dấu hiệu từ tin nhắn (BR-TRS-06), rồi được đẩy qua WebSocket tới người bị nhắm; người bị nghi không bao giờ thấy cảnh báo về mình.

== Thiết kế dữ liệu

Mọi module dùng chung một cơ sở dữ liệu PostgreSQL (ParadeDB), nhưng mỗi bảng thuộc đúng một module và không module nào chạm vào bảng của module khác. Ranh giới dữ liệu vì thế vẫn giống như cơ sở dữ liệu riêng của từng dịch vụ; tách bảng của một module ra cơ sở dữ liệu khác là việc làm thêm nhưng không đổi nghiệp vụ. Ảnh, video và tệp nằm trong Garage, cơ sở dữ liệu chỉ giữ khóa đối tượng. @c3-erd trình bày các thực thể chính của luồng mua bán.

#fig(
  [Sơ đồ thực thể quan hệ các bảng chính],
  spacing: (13mm, 9mm),
  nent((2, -1), <e-scam>, [SCAM_WARNING]),
  nent((0, 0), <e-carrier>, [CARRIER_ACCOUNT]),
  nent((1, 0), <e-acc>, [ACCOUNT]),
  nent((2, 0), <e-conv>, [CONVERSATION]),
  nent((3, 0), <e-msg>, [MESSAGE]),
  nent((0, 1), <e-report>, [REPORT]),
  nent((1, 1), <e-lst>, [LISTING]),
  nent((2, 1), <e-deal>, [DEAL]),
  nent((3, 1), <e-move>, [DEAL_MOVE]),
  nent((1, 2), <e-boost>, [BOOST]),
  nent((2, 2), <e-order>, [ORDER]),
  nent((3, 2), <e-ship>, [SHIPMENT_EVENT]),
  nent((1, 3), <e-pay>, [PAYMENT]),
  nent((2, 3), <e-review>, [REVIEW]),
  edge(<e-acc>, <e-carrier>, "1!-n?"),
  edge(<e-acc>, <e-conv>, "1!-n?"),
  edge(<e-conv>, <e-msg>, "1!-n?"),
  edge(<e-conv>, <e-scam>, "1!-n?"),
  edge(<e-acc>, <e-lst>, "1!-n?"),
  edge(<e-acc>, <e-report>, "1!-n?"),
  edge(<e-lst>, <e-report>, "1?-n?"),
  edge(<e-lst>, <e-deal>, "1!-n?"),
  edge(<e-conv>, <e-deal>, "1!-n?"),
  edge(<e-deal>, <e-move>, "1!-n!"),
  edge(<e-deal>, <e-order>, "1!-n?"),
  edge(<e-order>, <e-ship>, "1!-n?", stroke: (dash: "dashed")),
  edge(<e-order>, <e-review>, "1!-n?"),
  edge(<e-lst>, <e-boost>, "1!-n?"),
  edge(<e-boost>, <e-pay>, "1!-1!"),
) <c3-erd>

Một tài khoản (ACCOUNT) đăng nhiều tin (LISTING) và liên kết tối đa một tài khoản ở mỗi hãng (CARRIER_ACCOUNT). Mỗi cặp người mua và tin đăng có một phiên trả giá (DEAL) trong cuộc trò chuyện của cặp người dùng đó; mỗi lượt trả giá và bước của đơn là một DEAL_MOVE. Một phiên có thể qua nhiều đơn COD (ORDER) nhưng chỉ một đơn đang mở; đơn chép lại địa chỉ người nhận nên sửa sổ địa chỉ không đổi đơn cũ. SHIPMENT_EVENT giữ báo cáo của hãng theo mã vận đơn (nét đứt: liên kết logic, không phải khóa ngoại), vì webhook có thể tới trước khi đơn lưu mã. Mỗi đơn có tối đa hai đánh giá (REVIEW); mỗi gói đẩy tin (BOOST) ứng với một lần thanh toán (PAYMENT).

Thiết kế dữ liệu theo bốn nguyên tắc. Thứ nhất, một giao dịch cơ sở dữ liệu chỉ bao một aggregate (một tài khoản, một tin đăng, một phiên trả giá), cùng sự kiện và dòng nhật ký kiểm toán của thay đổi đó. Thứ hai, mỗi dòng aggregate mang mã lần ghi (`write_id`); lần lưu chỉ thành công nếu dòng chưa bị người khác ghi, nên người ghi sau được báo dữ liệu đã đổi thay vì ghi đè (NFR-CONC-01) [8]; hạn mức trải trên nhiều dòng được đếm dưới khóa tư vấn theo tài khoản. Thứ ba, mọi dòng được tạo có khóa chống trùng giữ bằng ràng buộc duy nhất, lấy từ `Idempotency-Key` hoặc từ mã sinh ở bước trước của quy trình (NFR-IDEM-01). Thứ tư, quy tắc nào một dòng thể hiện được thì cũng là ràng buộc `CHECK`. Lược đồ thay đổi bằng các tệp migration đánh số, chạy giống nhau ở Docker Compose và trên cụm k3s.

== Thiết kế các luồng xử lý chính

=== Quy trình giao dịch COD đồng kiểm

@c3-cod mô tả toàn bộ giao dịch theo bốn làn: người mua, hệ thống, người bán và hãng vận chuyển. Tiền hàng đi từ người mua qua shipper tới người bán trên tài khoản hãng của người bán, không qua hệ thống (BR-DEAL-01). Chốt giá không giữ hàng: tin chỉ được giữ chỗ khi người bán gửi hàng cho một người, và các đơn chờ khác tự hủy (BR-DEAL-04).

#fig(
  [Quy trình giao dịch COD đồng kiểm],
  spacing: (6mm, 3.8mm),
  node((0, 0), strong[Người mua], stroke: none),
  node((1, 0), strong[Hệ thống], stroke: none),
  node((2, 0), strong[Người bán], stroke: none),
  node((3, 0), strong[Hãng vận chuyển], stroke: none),
  nt((0, 1), [Trả giá, chốt giá \ hoặc Mua ngay], name: <a1>),
  np((0, 2), [Yêu cầu COD, \ chọn địa chỉ], name: <a2>),
  np((1, 2), [Tạo đơn chờ tạo đơn, \ hẹn 3 ngày], name: <s1>),
  nd((2, 3), [Gửi trong \ 3 ngày?], name: <d1>),
  np((1, 3), [Hủy đơn \ (quá hạn gửi)], name: <s2>),
  np((2, 4), [Tạo vận đơn: hãng, \ khối lượng, nơi lấy], name: <b1>),
  np((1, 5), [Giữ tin, tạo vận đơn COD \ trên tài khoản người bán, \ hủy đơn chờ khác], name: <s3>),
  nd((3, 5), [Lấy hàng \ trong 3 ngày?], name: <d2>),
  np((3, 4), [Hủy đơn và vận đơn, \ trả tin], name: <s4>),
  np((3, 6), [Vận chuyển, \ giao tới cửa], name: <c1>),
  nd((0, 7), [Đồng kiểm: \ hàng đúng?], name: <d3>),
  np((0, 8), [Trả tiền hàng và \ phí vận chuyển], name: <a3>),
  np((3, 7), [Hoàn hàng, phí hai \ chiều tính cho người bán], name: <c2>),
  ng((1, 8), [Hoàn tất (xác nhận hoặc \ 3 ngày sau khi giao); \ tin đã bán], name: <s5>),
  ng((2, 8), [Giao không thành; \ tin mở bán lại], name: <s6>),
  nt((1.5, 9), [Hai bên đánh giá nhau], name: <end>),
  edge(<a1>, <a2>, "-|>"),
  edge(<a2>, <s1>, "-|>"),
  edge(<s1>, <d1>, "-|>"),
  edge(<d1>, <s2>, "-|>", rel[không]),
  edge(<d1>, <b1>, "-|>", rel[có]),
  edge(<b1>, <s3>, "-|>"),
  edge(<s3>, <d2>, "-|>"),
  edge(<d2>, <s4>, "-|>", rel[không]),
  edge(<d2>, <c1>, "-|>", rel[có]),
  edge(<c1>, <d3>, "-|>"),
  edge(<d3>, <a3>, "-|>", rel[có]),
  edge(<d3>, <c2>, "-|>", rel[không]),
  edge(<a3>, <s5>, "-|>"),
  edge(<c2>, <s6>, "-|>"),
  edge(<s5>, <end>, "-|>"),
  edge(<s6>, <end>, "-|>"),
) <c3-cod>

=== Trạng thái của đơn COD và tin đăng

Đơn COD có năm trạng thái (@c3-don). Đơn hoàn tất làm phiên trả giá thành đã bán; đơn bị hủy hoặc giao không thành đưa phiên về trạng thái trả giá và bỏ giá đã chốt, để người mua có thể yêu cầu lại. Hàng bị hãng làm mất sau khi lấy là lỗi của hãng: đơn giao không thành nhưng không tính cho bên nào, không được đánh giá, và tin bị ẩn cho người bán tự hiện lại khi còn hàng.

#fig(
  [Sơ đồ trạng thái của đơn COD],
  spacing: (16mm, 8mm),
  node((0, 1), none, shape: circle, fill: ink, width: 7pt, height: 7pt, inset: 0pt, name: <o0>),
  nt((1, 1), [chờ tạo đơn \ #text(size: 8pt)[`pending`]], name: <o1>),
  nt((3, 1), [đã gửi \ #text(size: 8pt)[`shipped`]], name: <o2>),
  nt((5, 0), [hoàn tất \ #text(size: 8pt)[`completed`]], name: <o3>),
  nt((5, 2), [giao không thành \ #text(size: 8pt)[`failed`]], name: <o4>),
  nt((2, 2.4), [đã hủy \ #text(size: 8pt)[`cancelled`]], name: <o5>),
  edge(<o0>, <o1>, "-|>"),
  edge(<o1>, <o2>, "-|>", rel[người bán tạo vận đơn]),
  edge(<o2>, <o3>, "-|>", rel[người mua xác nhận, \ hoặc 3 ngày sau khi giao]),
  edge(<o2>, <o4>, "-|>", rel[từ chối, hoàn \ hoặc mất hàng]),
  edge(<o1>, <o5>, "-|>", rel[một bên hủy, quá hạn gửi, \ gửi cho người khác, tin đóng], label-side: right),
  edge(<o2>, <o5>, "-|>", rel[hãng không lấy \ trong 3 ngày]),
) <c3-don>

Tin đăng có bảy trạng thái (@c3-tin). Tin mới đăng ở trạng thái đang xử lý cho tới khi mọi ảnh được xử lý xong. Trạng thái đang giữ chỗ chỉ do module deal đặt khi người bán gửi hàng; trong lúc đó người bán không sửa, ẩn hay xóa tin được. Nhân viên có thể ẩn và giữ một tin; người bán không tự hiện lại tin đang bị giữ. Mọi trạng thái trừ đang giữ chỗ đều có thể chuyển sang đã xóa; dòng dữ liệu vẫn còn để đơn và cuộc trò chuyện cũ hiện đúng ảnh bìa.

#fig(
  [Sơ đồ trạng thái của tin đăng],
  spacing: (17mm, 9mm),
  node((0, 1), none, shape: circle, fill: ink, width: 7pt, height: 7pt, inset: 0pt, name: <l0>),
  nt((1, 1), [đang xử lý], name: <l1>),
  nt((1, 2.3), [bị từ chối], name: <l2>),
  nt((3, 1), [đang bán], name: <l3>),
  nt((3, 2.3), [đang ẩn], name: <l4>),
  nt((5, 1), [đang giữ chỗ], name: <l5>),
  nt((3, -0.3), [đã bán], name: <l6>),
  edge(<l0>, <l1>, "-|>", rel[đăng tin]),
  edge(<l1>, <l3>, "-|>", rel[ảnh xử lý xong]),
  edge(<l3>, <l1>, "-|>", rel[sửa, thêm ảnh], bend: 25deg),
  edge(<l1>, <l2>, "-|>", rel[ảnh lỗi], bend: -20deg),
  edge(<l2>, <l1>, "-|>", rel[sửa], bend: -20deg),
  edge(<l3>, <l4>, "-|>", rel[ẩn], bend: -20deg),
  edge(<l4>, <l3>, "-|>", rel[hiện], bend: -20deg),
  edge(<l3>, <l6>, "-|>", rel[đánh dấu \ đã bán], bend: 20deg),
  edge(<l6>, <l3>, "-|>", rel[bỏ \ đánh dấu], bend: 20deg),
  edge(<l3>, <l5>, "-|>", rel[đơn được gửi]),
  edge(<l5>, <l3>, "-|>", rel[đơn giao không thành], bend: 25deg),
  edge(<l5>, <l6>, "-|>", rel[đơn hoàn tất]),
  edge(<l5>, <l4>, "-|>", rel[hãng làm mất hàng], bend: 20deg),
) <c3-tin>

=== Trình tự tạo đơn gửi hàng

Tạo vận đơn là quy trình bền có nhiều cách hỏng nhất, vì nó đổi trạng thái của ba module và gọi một dịch vụ ngoài (@c3-seq-ship). Ứng dụng gửi kèm `Idempotency-Key`; nếu khóa đã dùng thì máy chủ trả lại kết quả lần đầu mà không tạo thêm vận đơn. Mã đơn của hệ thống được dùng làm mã tham chiếu ở hãng, nên một lần tạo bị thử lại sau sự cố sẽ tìm thấy vận đơn đã có thay vì tạo vận đơn thứ hai [17][18].

#fig(
  [Trình tự tạo đơn gửi hàng],
  spacing: (15mm, 7.5mm),
  np((0, 0), [Ứng dụng \ người bán]),
  np((1, 0), [deal \ #text(size: 8pt)[quy trình Restate]]),
  np((2, 0), [catalog]),
  np((3, 0), [shipping]),
  np((4, 0), [Hãng \ GHTK/GHN]),
  ..lifelines(5, y0: 0.5, y1: 13.6),
  msg(0, 1, 1, [POST …/shipment]),
  step(1, 2, [kiểm đơn, \ người bán, tin]),
  msg(1, 2, 3, [giữ tin cho đơn]),
  msg(1, 3, 4, [tạo vận đơn trên tài khoản người bán]),
  msg(3, 4, 5, [tạo đơn COD (mã đơn)]),
  rmsg(4, 3, 6, [mã vận đơn, phí]),
  rmsg(3, 1, 7, [mã vận đơn, cửa hàng, phí]),
  durable(1, 8, [lưu "đã gửi" + deal.moved; \ hủy đơn chờ khác]),
  durable(1, 9, [hẹn giờ lấy hàng; \ hỏi hãng mỗi 2 giờ]),
  rmsg(1, 0, 10, [phiên trả giá mới]),
  ..khung("opt", 0, 4, 11, 13.2),
  dkien(2.5, 11, [hãng từ chối hoặc đơn bị hủy đồng thời]),
  msg(1, 2, 12, [trả lại tin]),
  rmsg(1, 0, 13, [lỗi, kèm lý do]),
) <c3-seq-ship>

Khi hãng từ chối, tin được trả lại và ứng dụng hiện lý do của hãng; khi lần lưu "đã gửi" thua một lần hủy đơn đồng thời, quy trình trả tin và hủy vận đơn vừa tạo trên hãng. Sau khi gửi, trạng thái vận đơn về hai đường: webhook của hãng và lần hỏi định kỳ mỗi 2 giờ. Cả hai cùng đi qua một điểm vào; báo cáo không mới hơn báo cáo đã lưu thì không đổi gì, nên webhook tới muộn không đè trạng thái mới hơn (NFR-IDEM-01).

=== Trình tự tìm kiếm bằng câu tự nhiên

Với người đã đăng nhập, câu tìm được mô hình ngôn ngữ đọc thành điều kiện có cấu trúc rồi chạy tìm kiếm lai trên một câu SQL (@c3-seq-search). Mô hình chỉ đọc câu, không hành động thay người dùng; mọi điều kiện nó đặt ra hiện thành chip người dùng tắt được (BR-DSC-01).

#fig(
  [Trình tự tìm kiếm bằng câu tự nhiên],
  spacing: (15mm, 7.5mm),
  np((0, 0), [Ứng dụng]),
  np((1, 0), [discovery]),
  np((2, 0), [Bifrost \ #text(size: 8pt)[LLM, nhúng văn bản]]),
  np((3, 0), [module ai \ #text(size: 8pt)[SigLIP 2]]),
  np((4, 0), [catalog \ #text(size: 8pt)[ParadeDB, pgvector]]),
  ..lifelines(5, y0: 0.5, y1: 12.4),
  msg(0, 1, 1, [GET /v1/search?q=]),
  step(1, 2, [tra bộ đệm \ câu đã đọc]),
  ..khung("opt", 1, 2, 3, 5),
  dkien(1.6, 3, [chưa có trong đệm]),
  msg(1, 2, 4, [đọc câu (JSON, ≤ 4 s)]),
  rmsg(2, 1, 5, [tín hiệu, câu viết lại, mô tả]),
  step(1, 6, [đối chiếu tín hiệu \ → điều kiện, chip]),
  msg(1, 2, 7, [nhúng câu viết lại]),
  msg(1, 3, 8, [nhúng mô tả hình dáng]),
  msg(1, 4, 9, [một câu SQL: BM25, hai danh sách vector, điểm cộng]),
  step(4, 10, [gộp RRF \ có trọng số]),
  rmsg(4, 1, 11, [trang kết quả]),
  rmsg(1, 0, 12, [tin đăng, chip, search_id]),
) <c3-seq-search>

Mô hình trả về tín hiệu chứ không trả trọng số: cụm từ, danh mục, giá, tình trạng, nơi chốn, độ mới, kèm một câu viết lại cho vector văn bản và một mô tả hình dáng cho vector ảnh; mỗi giá trị được đối chiếu với dữ liệu thật hoặc bị bỏ. Catalog chạy tối đa bốn danh sách trong một câu SQL (BM25 [12], vector văn bản, vector ảnh [9], điểm cộng) rồi gộp bằng Reciprocal Rank Fusion có trọng số [5]. Mô hình lỗi hoặc chậm quá 4 giây thì tìm bằng từ của câu; mô hình nhúng lỗi thì bỏ danh sách vector tương ứng. Khách không qua mô hình mà tìm bằng BM25, để chi phí mô hình đi theo tài khoản.
