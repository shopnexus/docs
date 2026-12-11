#import "../../common/tokens.typ": *
#import "../../common/req.typ": *

= PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG

// Sơ đồ trôi về đầu hoặc cuối trang gần nhất, khỏi để trống nửa trang.
#show figure.where(kind: image): set figure(placement: none)

== Tác nhân và ca sử dụng

=== Các tác nhân của hệ thống

Hệ thống được xây dựng theo mô hình C2C, trong đó một tài khoản có thể tham gia cả hoạt động mua và bán. Vì vậy, "người mua" và "người bán" là vai trò của người dùng trong từng giao dịch, không phải hai loại tài khoản riêng. Các tác nhân khác gồm điều phối viên và quản trị viên phụ trách vận hành, cùng khách là người dùng chưa có tài khoản trên hệ thống.

#figure(
  kind: table,
  caption: [Các tác nhân của hệ thống],
  table(
    columns: (3.6cm, 1fr),
    align: (left + top, left + top),
    table.header([Tác nhân], [Vai trò chính]),
    [Khách], [Người chưa đăng nhập, có thể xem, tìm kiếm và duyệt tin đăng. Tài khoản được tự động tạo ở lần đăng nhập đầu tiên.],
    [Người dùng], [Người đã đăng nhập, có thể nhắn tin, quản lý hồ sơ, chặn người dùng, báo cáo vi phạm và gửi phiếu hỗ trợ.],
    [Người mua], [Vai trò khi mua hàng, gồm trả giá, yêu cầu COD, đồng kiểm tại cửa khi nhận hàng và đánh giá người bán.],
    [Người bán], [Vai trò khi bán hàng, gồm đăng tin, liên kết tài khoản GHTK/GHN, tạo vận đơn và đẩy tin.],
    [Điều phối viên], [Nhân viên xử lý ca báo cáo, ẩn tin, tạm khóa tài khoản và trả lời phiếu hỗ trợ.],
    [Quản trị viên], [Có thêm quyền quản lý điều phối viên, tra cứu nhật ký kiểm toán và cài đặt hệ thống.],
    [Hãng vận chuyển], [GHTK, GHN tiếp nhận vận đơn trên tài khoản người bán, thu hộ và cập nhật trạng thái.],
    [Cổng thanh toán SePay], [Thu phí gói đẩy tin và thông báo kết quả bằng IPN có chữ ký.],
    [Dịch vụ AI], [Mô hình ngôn ngữ lớn (LLM) và mô hình nhúng được gọi qua cổng AI Bifrost.],
  ),
) <c3-tac-nhan>

=== Lược đồ ca sử dụng

// Lược đồ đứng đúng chỗ, không trôi chen vào bảng danh sách ca.
#[
#show figure.where(kind: image): set figure(placement: none)
#uc-overview() <c3-ucd>

#uc-diagram("ACC") <c3-ucd-acc>

#uc-diagram("LST") <c3-ucd-lst>

#uc-diagram("DSC") <c3-ucd-dsc>

#uc-diagram("DEAL") <c3-ucd-deal>

#uc-diagram("TRS") <c3-ucd-trs>

#uc-diagram("MOD") <c3-ucd-mod>
]

=== Danh sách ca sử dụng

Các ca sử dụng được chia thành sáu nhóm nghiệp vụ. Các ca sử dụng dùng chung, gồm tải ảnh lên, ghi nhật ký kiểm toán và thông báo cho người dùng, không được tác nhân gọi trực tiếp mà được các ca sử dụng khác sử dụng thông qua quan hệ «include».

#uc-table() <c3-uc>

=== Đặc tả các ca sử dụng tiêu biểu

#ucspec-of("UC-LST-01") <c3-uc-lst-01>

#ucspec-of("UC-DSC-01") <c3-uc-dsc-01>

#ucspec-of("UC-DEAL-02") <c3-uc-deal-02>

#ucspec-of("UC-DEAL-03") <c3-uc-deal-03>

#ucspec-of("UC-DEAL-04") <c3-uc-deal-04>

#ucspec-of("UC-DEAL-05") <c3-uc-deal-05>

#ucspec-of("UC-MOD-08") <c3-uc-mod-08>

#ucspec-of("UC-MOD-06") <c3-uc-mod-06>

=== Lược đồ hoạt động của giao dịch COD

@c3-cod mô tả hoạt động của ba ca sử dụng UC-DEAL-03 (yêu cầu giao COD), UC-DEAL-04 (tạo vận đơn) và UC-DEAL-05 (nhận hàng đồng kiểm). Lược đồ gồm bốn làn tương ứng với người mua, hệ thống, người bán và hãng vận chuyển. Tiền hàng được nhân viên giao hàng thu từ người mua và được hãng vận chuyển chuyển cho người bán thông qua tài khoản vận chuyển của người bán, không đi qua hệ thống (BR-DEAL-01). Việc chốt giá không đồng nghĩa với giữ hàng. Tin chỉ được giữ chỗ khi người bán gửi hàng cho một người mua, đồng thời các đơn đang chờ khác được tự động hủy (BR-DEAL-04).

Mỗi khi trạng thái đơn thay đổi, hệ thống thông báo ngay cho bên còn lại qua thông báo trong ứng dụng, thông báo đẩy và email. Nếu trạng thái được hệ thống tự động cập nhật do quá hạn gửi hàng, hãng không lấy hàng, tự hoàn tất hoặc giao không thành, cả hai bên đều nhận được thông báo. Sau khi đơn hoàn tất hoặc giao không thành, hai bên thực hiện đánh giá theo ca sử dụng UC-TRS-01.

#fig(
  [Lược đồ hoạt động của giao dịch COD (UC-DEAL-03, 04, 05)],
  spacing: (8mm, 4.5mm),
  node((0, 0), strong[Người mua], stroke: none),
  node((1, 0), strong[Hệ thống], stroke: none),
  node((2, 0), strong[Người bán], stroke: none),
  node((3, 0), strong[Hãng vận chuyển], stroke: none),
  ..range(3).map(k => edge((k + 0.5, -0.3), (k + 0.5, 11.6), "-", stroke: 0.6pt + hairline)),
  nstart((0, 1), name: <st>),
  naction((0, 2), [Chốt giá \ hoặc bấm Mua ngay], name: <a1>),
  naction((0, 3), [Yêu cầu COD, \ chọn địa chỉ], name: <a2>),
  naction((1, 3), [Tạo đơn chờ gửi, hẹn 3 ngày; \ báo người bán], name: <s1>),
  nd((2, 4), [Gửi trong \ 3 ngày?], name: <d1>),
  naction((1, 4.6), [Hủy đơn vì quá hạn gửi; \ báo hai bên], name: <s2>),
  nend((0, 4.6), name: <e1>),
  naction((2, 5.6), [Tạo vận đơn: hãng, \ khối lượng, nơi lấy], name: <b1>),
  naction((1, 6.6), [Giữ tin, tạo vận đơn COD trên \ tài khoản người bán, hủy đơn \ chờ khác; báo người mua], name: <s3>),
  nd((3, 6.6), [Lấy hàng \ trong 3 ngày?], name: <d2>),
  naction((1, 7.8), [Hủy đơn và vận đơn, \ trả tin; báo hai bên], name: <s4>),
  nend((0, 7.8), name: <e2>),
  naction((3, 8.4), [Vận chuyển, \ giao tới cửa], name: <c1>),
  nd((0, 9.2), [Đồng kiểm: \ hàng đúng?], name: <d3>),
  naction((0, 10.4), [Trả tiền hàng và \ phí, nhận hàng], name: <a3>),
  naction((3, 10.4), [Hoàn hàng; phí hai \ chiều tính cho người bán], name: <c2>),
  naction((1, 10.4), [Hoàn tất (xác nhận hoặc tự \ hoàn tất sau 3 ngày); tin \ đã bán; báo người bán], name: <s5>),
  naction((2, 11.2), [Giao không thành; \ mở bán lại tin; \ báo hai bên], name: <s6>),
  nend((1, 11.3), name: <e3>),
  nend((2, 12.1), name: <e4>),
  edge(<st>, <a1>, "-|>"),
  edge(<a1>, <a2>, "-|>"),
  edge(<a2>, <s1>, "-|>"),
  edge(<s1>, <d1>, "-|>"),
  edge(<d1>, <s2>, "-|>", rel[không]),
  edge(<s2>, <e1>, "-|>"),
  edge(<d1>, <b1>, "-|>", rel[có]),
  edge(<b1>, <s3>, "-|>"),
  edge(<s3>, <d2>, "-|>"),
  edge(<d2>, <s4>, "-|>", rel[không]),
  edge(<s4>, <e2>, "-|>"),
  edge(<d2>, <c1>, "-|>", rel[có]),
  edge(<c1>, <d3>, "-|>"),
  edge(<d3>, <a3>, "-|>", rel[có]),
  edge(<d3>, <c2>, "-|>", rel[không], bend: -12deg),
  edge(<a3>, <s5>, "-|>"),
  edge(<s5>, <e3>, "-|>"),
  edge(<c2>, <s6>, "-|>"),
  edge(<s6>, <e4>, "-|>"),
) <c3-cod>

== Yêu cầu hệ thống

=== Yêu cầu chức năng

#figure(
  kind: table,
  caption: [Yêu cầu chức năng theo nhóm],
  table(
    columns: (2.9cm, 1fr, auto),
    align: (left + top, left + top, left + top),
    table.header([Nhóm], [Chức năng chính], [Mã]),
    [Tài khoản và định danh], [Đăng nhập bằng số điện thoại, Google hoặc mã OTP email. Quản lý phiên đăng nhập trên các thiết bị, hồ sơ, chế độ vắng mặt, sổ địa chỉ, chặn và xóa tài khoản. Liên kết tài khoản hãng vận chuyển của người bán.], [FR-ACC-01…09],
    [Đăng bán], [Đăng tin từ ảnh hoặc video với AI hỗ trợ điền thông tin và gợi ý giá. Quản lý tin, mua gói đẩy tin qua VNPay, nhập tin từ Chợ Tốt, tải và chuẩn hóa ảnh.], [FR-LST-01…04, \ FR-SHR-01],
    [Khám phá], [Tìm kiếm bằng ngôn ngữ tự nhiên và hình ảnh, lọc tin, duyệt danh mục và xem tin tương tự. Lưu tin, nhận thông báo giảm giá, xem hồ sơ người bán, truy cập trang chủ và theo dõi tìm kiếm.], [FR-DSC-01…06],
    [Trao đổi và giao dịch], [Trò chuyện theo cặp người dùng và tham gia phiên trả giá. Yêu cầu COD, tạo vận đơn, hủy đơn, đồng bộ trạng thái vận đơn và quản lý các thời hạn. Gửi thông báo trong ứng dụng, thông báo đẩy và email.], [FR-DEAL-01…04, \ FR-SHR-02],
    [Hậu giao dịch và uy tín], [Đánh giá hai chiều được ẩn tới khi cả hai bên cùng viết. Cung cấp số liệu uy tín và cảnh báo lừa đảo trong cuộc trò chuyện.], [FR-TRS-01, 03, 04],
    [Vận hành], [Báo cáo vi phạm và xử lý theo ca. Quản lý tài khoản nhân viên và nhật ký kiểm toán. Cung cấp trợ lý AI trên trang điều hành, phiếu hỗ trợ, góp ý, cài đặt AI và chức năng hỏi về tình trạng hệ thống.], [FR-MOD-01…07],
  ),
) <c3-fr>

=== Yêu cầu phi chức năng


#let c3-nfr = (
  "NFR-DUR-01", "NFR-IDEM-01", "NFR-CONC-01", "NFR-MSG-01", "NFR-ARCH-01",
  "NFR-API-01", "NFR-PERF-01", "NFR-SEC-01", "NFR-PRIV-01",
)
#figure(
  kind: table,
  caption: [Các yêu cầu phi chức năng chi phối thiết kế],
  table(
    columns: (auto, 4cm, 1fr),
    inset: (x: 6pt, y: 3pt),
    align: (left + top, left + top, left + top),
    table.header([Mã], [Thuộc tính], [Tiêu chí kiểm chứng]),
    ..c3-nfr.map(id => {
      let n = req-item(id)
      (box(id), [#n.attr], [#n.text.vi])
    }).flatten(),
  ),
) <c3-nfr>

=== Danh mục quy tắc nghiệp vụ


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

Các quyết định kiến trúc được xác định từ yêu cầu nghiệp vụ trước khi lựa chọn công nghệ. Mỗi quyết định kiến trúc (ADR) gắn với một ràng buộc cụ thể. Bảng dưới trình bày các ràng buộc, rủi ro của cách tiếp cận thông thường, phương án được chọn và lý do từng phương án đáp ứng ràng buộc.

#figure(
  kind: table,
  caption: [Yếu tố dẫn dắt và quyết định kiến trúc],
  table(
    columns: (1fr, 0.9fr, 1.5fr),
    align: (left + top, left + top, left + top),
    table.header([Yếu tố], [Quyết định], [Vì sao đáp ứng]),

    [Việc giữ tiền của người mua đến khi giao hàng hoàn tất cần giấy phép trung gian thanh toán và bộ phận phân xử khiếu nại. Đề tài không có hai điều kiện này nên hệ thống không giữ tiền giao dịch và không phân xử từng vụ việc.],
    [Giao dịch chỉ thực hiện theo hình thức COD đồng kiểm. Vận đơn được tạo trên tài khoản GHTK/GHN của người bán. Hệ thống không có ví hoặc mô-đun tài chính (ADR-0001).],
    [Tiền hàng được hãng vận chuyển thu từ người mua và chuyển trực tiếp cho người bán. Hệ thống không tiếp nhận tiền hàng nên không phát sinh khoản tiền phải giữ, hoàn trả hoặc phân xử. Rủi ro lớn nhất khi mua hàng cũ là hàng không đúng mô tả được giải quyết tại thời điểm giao nhận: người mua kiểm tra trước khi thanh toán và có thể từ chối nhận. Các số liệu uy tín cung cấp thêm cơ sở để người dùng tự đánh giá đối phương (@c3-uy-tin).],

    [Nhóm thực hiện có ít thành viên nhưng phải phát triển nhiều nghiệp vụ, đồng thời cần khả năng tách thành phần để vận hành độc lập. Việc triển khai nhiều dịch vụ ngay từ đầu làm tăng công việc triển khai và kiểm thử. Ngược lại, nếu các thành phần trong ứng dụng nguyên khối truy cập dữ liệu và gọi nhau tùy ý thì không thể tách độc lập về sau.],
    [Máy chủ được tổ chức thành một ứng dụng nguyên khối gồm các mô-đun có ranh giới tương tự dịch vụ độc lập (ADR-0005, NFR-ARCH-01).],
    [Mỗi mô-đun chỉ sử dụng bảng dữ liệu của mình và tương tác với mô-đun khác qua hợp đồng dịch vụ hoặc sự kiện. Một giao dịch cơ sở dữ liệu không vượt qua ranh giới mô-đun. Khi tách mô-đun, lời gọi nội bộ được thay bằng lời gọi qua mạng theo cùng hợp đồng, còn nghiệp vụ của hai bên được giữ nguyên. Kiểm thử tự động ngăn các phụ thuộc vi phạm ranh giới để duy trì quy tắc này trong quá trình phát triển. Mô-đun AI đã được triển khai riêng trên cụm theo cách tổ chức đó.],

    [Các quy trình tạo vận đơn, yêu cầu COD hoặc xác nhận nhận hàng gồm nhiều bước, trong đó có bước gọi hãng vận chuyển. Nếu máy chủ gặp sự cố giữa quá trình xử lý, tin có thể bị giữ chỗ mà chưa có vận đơn. Nếu thực hiện lại từ đầu, hãng tạo vận đơn thứ hai và người bán bị tính phí hai lần.],
    [Các quy trình nhiều bước được thực thi trên Restate theo mô hình durable execution (ADR-0002, NFR-DUR-01).],
    [Kết quả từng bước được ghi vào nhật ký. Sau sự cố, quy trình được thực thi lại và sử dụng kết quả đã lưu của các bước hoàn tất để tiếp tục đến cuối mà không lặp lại công việc đã thực hiện. Riêng lời gọi hãng vận chuyển vẫn có thể lặp lại nếu sự cố xảy ra sau khi gọi nhưng trước khi ghi nhật ký. Vì vậy, mỗi lời gọi ra ngoài sử dụng một mã cố định. Mã đơn của hệ thống được dùng làm mã tham chiếu tại hãng, khi nhận lại cùng mã, hãng trả về vận đơn đã có (@c3-seq-ship).],

    [Các chức năng đăng tin từ video, tìm kiếm bằng ngôn ngữ tự nhiên và cảnh báo lừa đảo đều sử dụng mô hình ngôn ngữ trả phí. Mô hình có thể phản hồi chậm, gặp lỗi hoặc phát sinh chi phí vượt kiểm soát khi số lượt gọi tăng cao. Nếu chức năng phụ thuộc hoàn toàn vào mô hình, sự cố của mô hình sẽ làm gián đoạn hoạt động ứng dụng.],
    [Mọi lời gọi mô hình đi qua cổng AI Bifrost có khóa ảo và ngân sách. Mỗi chức năng có phương án dự phòng không cần AI (ADR-0004).],
    [Bifrost là điểm truy cập duy nhất đến nhà cung cấp nên giới hạn ngân sách tại cổng áp dụng cho mọi thành phần gọi. Khi nhà cung cấp gặp lỗi, cổng chuyển sang mô hình dự phòng. Nếu vẫn không nhận được phản hồi, từng chức năng sử dụng phương án dự phòng: tìm kiếm chờ mô hình tối đa 4 giây rồi dùng truy vấn gốc, còn người bán tự điền thông tin khi đăng tin. Do đó, AI hỗ trợ thao tác nhưng không phải điều kiện bắt buộc để ứng dụng hoạt động.],

    [Trợ lý AI trên trang điều hành đọc dữ liệu người dùng và đề xuất các thay đổi như ẩn tin hoặc khóa tài khoản. Mô hình có thể hiểu sai hoặc bị nội dung do người dùng cung cấp dẫn dắt, vì vậy không được tự thay đổi dữ liệu hoặc có quyền vượt quá quyền của nhân viên.],
    [Trợ lý được thực thi trên runtime riêng có sandbox. Mọi lệnh được chuyển về máy chủ và thực hiện theo quyền của nhân viên đặt câu hỏi. Các thay đổi cần được nhân viên phê duyệt (ADR-0003, BR-MOD-03).],
    [Runtime không đọc dữ liệu trực tiếp mà chuyển từng lệnh về máy chủ. Máy chủ thực hiện lệnh qua API của trang điều hành với quyền của nhân viên đặt câu hỏi, vì vậy trợ lý không thể thực hiện thao tác ngoài quyền của nhân viên đó. Lệnh thay đổi dữ liệu được lưu thành yêu cầu phê duyệt, chỉ thực hiện khi nhân viên có quyền chấp thuận và được ghi vào nhật ký kiểm toán. Nếu mô hình bị dẫn dắt, đề xuất vẫn phải chờ nhân viên xem xét.],

    [Phí đẩy tin là khoản thu duy nhất của hệ thống. Việc giữ số dư hoặc hoàn tiền phát sinh yêu cầu đối soát và xử lý khiếu nại, là những công việc đã được loại khỏi phạm vi theo ADR-0001.],
    [Mỗi lần mua được thanh toán riêng qua VNPay. Hệ thống không có ví và không thực hiện hoàn tiền (ADR-0006, BR-LST-07).],
    [Hệ thống không duy trì số dư nên không có khoản tiền lưu lại để đối soát. Sau khi nhận thanh toán, gói dịch vụ luôn được kích hoạt, kể cả khi tin không ở trạng thái đang bán, do đó không phát sinh trường hợp cần hoàn tiền. Thời hạn thanh toán được gửi kèm sang cổng và các khoản thanh toán quá hạn bị từ chối, tránh việc thanh toán muộn cho gói đã hủy.],
  ),
) <c3-adr>

Đề tài đặt mục tiêu phát triển theo kiến trúc microservice. Tuy nhiên, với quy mô nhóm sinh viên, việc vận hành nhiều dịch vụ độc lập ngay từ đầu làm tăng việc vận hành trong khi chưa đem lại lợi ích về khả năng chịu tải [10]. Vì vậy, máy chủ được mô-đun hóa theo ranh giới dịch vụ. Mỗi mô-đun tương ứng với một ngữ cảnh nghiệp vụ, quản lý dữ liệu riêng và chỉ giao tiếp qua hợp đồng dịch vụ hoặc sự kiện, tương tự cách tổ chức giữa các microservice [11]. Khi cần triển khai độc lập, mô-đun sử dụng thành phần gọi qua mạng với cùng hợp đồng mà không phải thay đổi nghiệp vụ.

=== Kiến trúc tổng thể

@c3-tong-the trình bày các thành phần vận hành của hệ thống. Ba ứng dụng khách sử dụng chung HTTP API, gồm ứng dụng Android cho người dùng, website kết xuất phía máy chủ bằng Astro và trang điều hành React cho nhân viên. Đặc tả OpenAPI là hợp đồng giữa máy chủ và các ứng dụng khách [19]. Mỗi yêu cầu được kiểm tra theo đặc tả trước khi chuyển đến phần xử lý nghiệp vụ (NFR-API-01).

// Sinh bằng `make figs` từ common/figs/kien-truc.mjs.
#figure(
  assets("figs/kien-truc.svg", width: 100%),
  caption: [Kiến trúc tổng thể của hệ thống],
  kind: image,
) <c3-tong-the>

Máy chủ là một chương trình Go, cung cấp HTTP API, điểm gọi riêng cho Restate và kênh WebSocket để cập nhật cuộc trò chuyện, trạng thái đơn theo thời gian thực. Ba thành phần lưu trữ và thực thi phía dưới gồm PostgreSQL, Restate và Garage. PostgreSQL kết hợp ParadeDB lưu toàn bộ bảng dữ liệu, chỉ mục toàn văn BM25 và vector của tin đăng [20][21]. Restate thực thi các durable workflow và chuyển giao sự kiện giữa các mô-đun [22]. Garage lưu ảnh, video và tệp qua giao diện tương thích S3. Ứng dụng khách tải ảnh trực tiếp lên kho lưu trữ bằng URL ký sẵn. Mọi lời gọi mô hình ngôn ngữ đều đi qua Bifrost [16]. Trợ lý AI trên trang điều hành được thực thi trên den, một runtime riêng. Máy chủ gửi từng lượt thực thi đến den, còn den chuyển từng lệnh về máy chủ để thực hiện theo quyền của nhân viên đặt câu hỏi, không kết nối trực tiếp đến cơ sở dữ liệu.

Hệ thống có khả năng chịu lỗi từng phần. Khi Restate tạm ngừng, các thao tác đọc và thao tác không thuộc durable workflow vẫn hoạt động, còn sự kiện được giữ chờ trong bảng (NFR-MSG-01). Khi mô hình gặp lỗi, chức năng tìm kiếm sử dụng các từ trong truy vấn gốc.

@c3-module trình bày cấu trúc logic bên trong máy chủ. Các mô-đun được chia thành ba nhóm, sử dụng phần nền dùng chung và các bộ kết nối dịch vụ bên ngoài. Hệ thống không có mô-đun ví hoặc tài chính do không giữ tiền giao dịch. Uy tín cũng không có bảng dữ liệu riêng mà được tổng hợp từ các mô-đun quản lý dữ liệu gốc.

// Sinh bằng `make figs` từ common/figs/module.mjs.
#figure(
  assets("figs/module.svg", width: 100%),
  caption: [Các module của máy chủ và phần nền dùng chung],
  kind: image,
) <c3-module>

Mỗi mô-đun được chia thành các lớp với chiều gọi xác định. Lớp tiếp nhận yêu cầu và lớp tiếp nhận sự kiện gọi lớp dịch vụ, nơi cung cấp hợp đồng của mô-đun. Lớp dịch vụ gọi lớp lưu trữ để nạp và lưu từng aggregate, còn lớp miền chứa thực thể, quy tắc và lỗi nghiệp vụ. Các mô-đun chỉ gọi nhau qua hợp đồng dịch vụ, không đọc hoặc ghi bảng của mô-đun khác và phát sự kiện thông báo thay đổi mà không phụ thuộc vào bên nhận. Không mô-đun nào được gọi mô-đun tổng hợp màn hình hoặc xóa tài khoản, đồng thời không được có phụ thuộc vòng. Các phụ thuộc vi phạm được ngăn chặn bằng kiểm thử tự động.

Cùng một chương trình được vận hành theo hai vai trò. Vai trò API phục vụ ứng dụng khách và Restate, không nạp mô hình. Vai trò AI chỉ phục vụ các mô hình chạy tại chỗ, gồm chuyển giọng nói thành văn bản, tạo vector ảnh SigLIP 2 [13] và trích xuất khung hình video. Trên cụm k3s, vai trò AI được triển khai riêng để nhu cầu bộ nhớ và thời gian khởi động mô hình không cản trở hoạt động của API. Các mô-đun gọi mô-đun AI qua Restate mà không cần biết vị trí thực thi. Cách triển khai này kiểm chứng khả năng tách mô-đun thành dịch vụ độc lập mà không thay đổi nghiệp vụ.

=== Phối hợp giữa các module

Các mô-đun phối hợp theo ba cách, tùy thuộc vào mức độ nhất quán mà nghiệp vụ yêu cầu.

Gọi đồng bộ qua hợp đồng dịch vụ: Khi kết quả của mô-đun khác quyết định bước xử lý tiếp theo, mô-đun gọi trực tiếp hợp đồng dịch vụ tương ứng. Chẳng hạn, mô-đun trả giá gọi mô-đun tin đăng để giữ chỗ tin và gọi mô-đun vận chuyển để tạo vận đơn. Mô-đun vận chuyển cần đọc một số thông tin đơn hàng nhưng không phụ thuộc trực tiếp vào mô-đun trả giá. Nó chỉ khai báo thông tin cần đọc, còn mô-đun trả giá cung cấp khi hệ thống khởi động.

Sự kiện qua transactional outbox: Khi cần thông báo dữ liệu thay đổi, mô-đun ghi sự kiện vào bảng sự kiện trong cùng giao dịch cơ sở dữ liệu với thay đổi nghiệp vụ [11]. Hai thao tác cùng thành công hoặc cùng thất bại. Event bus được kích hoạt sau mỗi lần commit và quét định kỳ mỗi giây để lấy các bản ghi đang chờ, sau đó gửi đến Restate với mã sự kiện làm idempotency key. Restate tạo lời gọi riêng cho từng mô-đun đăng ký và thử lại độc lập đến khi thành công, do đó lỗi ở một mô-đun không ngăn các mô-đun khác xử lý.

#fig(
  [Luồng sự kiện qua transactional outbox và Restate],
  spacing: (17mm, 7mm),
  np((0, 1), [Module ghi \ thay đổi], name: <w>),
  nstore((1, 1), [Bảng sự kiện \ (outbox)], name: <ev>),
  np((2, 1), [Event bus], name: <bus>),
  np((3, 1), [Restate], name: <rs2>),
  np((4, 0), [Module trả giá], name: <s1>),
  np((4, 1), [Module thông báo], name: <s2>),
  np((4, 2), [Module uy tín, tìm kiếm…], name: <s3>),
  edge(<w>, <ev>, "-|>", rel[ghi cùng \ transaction]),
  edge(<bus>, <ev>, "-|>", rel[đọc dòng chờ]),
  edge(<bus>, <rs2>, "-|>", rel[giao sự kiện]),
  edge(<rs2>, <s1>, "-|>", rel[gọi handler]),
  edge(<rs2>, <s2>, "-|>", rel[gọi handler]),
  edge(<rs2>, <s3>, "-|>", rel[gọi handler]),
) <c3-outbox>

Sự kiện được chuyển giao ít nhất một lần nên các bên nhận phải bảo đảm tính idempotent [7]. Thiết kế sử dụng hai quy tắc:
- Thứ nhất, sự kiện chỉ chứa loại thay đổi, chẳng hạn tin đã bán hoặc phiên trả giá có bước mới, và mã định danh của đối tượng thay đổi. Bên nhận đọc trạng thái hiện tại qua hợp đồng của mô-đun nguồn nên thứ tự, độ trễ hoặc việc nhận trùng sự kiện không làm thay đổi kết quả.
- Thứ hai, bên nhận sử dụng mã sự kiện để sinh mã bản ghi khi ghi dữ liệu, do đó việc nhận lại không tạo thêm bản ghi. Ví dụ, khi tin đăng bị ẩn, đã bán hoặc bị xóa, mô-đun trả giá rút mức giá đang mở và hủy các đơn đang chờ tạo trên tin đó. Với mỗi bước mới của phiên trả giá, mô-đun trò chuyện tạo tin nhắn hệ thống cho hai bên, còn mô-đun thông báo tạo thông báo tương ứng.

Durable workflow trên Restate: Các ca sử dụng nhiều bước cần hoàn thành sau sự cố, gồm yêu cầu COD, tạo vận đơn, xác nhận nhận hàng, đăng tin và phân tích ảnh bằng AI, được thực thi dưới dạng durable workflow trên Restate [3][22]. Mỗi bước chỉ đọc, ghi dữ liệu hoặc gọi dịch vụ bên ngoài và lưu kết quả vào nhật ký. Các quyết định nghiệp vụ được thực hiện giữa các bước dựa trên giá trị đã lưu, bảo đảm quyết định không thay đổi khi quy trình được thực thi lại sau sự cố. Khi một bước thất bại do điều kiện nghiệp vụ, quy trình thực hiện thao tác bù trừ theo Saga [6]. Nếu hãng từ chối tạo vận đơn, tin đăng được giải phóng. Nếu đơn bị hủy khi vận đơn vừa được tạo, vận đơn tại hãng được hủy. Các thời hạn gửi hàng, lấy hàng và tự hoàn tất được quản lý bằng lời gọi hẹn giờ của Restate. Khi đến hạn, hệ thống đọc lại đơn và không xử lý nếu đơn đã chuyển trạng thái. Các thao tác chỉ đọc hoặc ghi một lần được thực hiện trực tiếp, không qua Restate.

== Thiết kế các module nghiệp vụ

Mục này trình bày quy tắc và cách xử lý của từng mô-đun nghiệp vụ trên cơ sở kiến trúc đã nêu. Phần hiện thực và triển khai được trình bày tại Chương 4.

=== Tài khoản và định danh

Người dùng đăng nhập bằng một trong ba phương thức xác thực: token Firebase xác nhận số điện thoại, token Google xác nhận email hoặc mã OTP sáu chữ số do máy chủ gửi qua email. Tài khoản được tự động đăng ký ở lần đăng nhập đầu tiên. Thành phần xử lý HTTP kiểm tra token và chỉ chuyển địa chỉ đã xác thực vào luồng Restate, do nhật ký của Restate có thể được đọc qua API quản trị. Phiên đăng nhập gồm access token JWT có thời hạn ngắn, được kiểm tra mà không cần truy cập cơ sở dữ liệu, và refresh token chỉ được lưu dưới dạng băm, được đổi mới sau mỗi lần sử dụng. Việc sử dụng lại refresh token cũ khiến toàn bộ phiên bị thu hồi. Mã OTP có giới hạn số lần gửi và số lần nhập thử. Phản hồi được giữ giống nhau dù email đã có tài khoản hay chưa.

Các chức năng đăng tin, mở phiên trả giá, mở cuộc trò chuyện, phân tích tin bằng AI và mua gói đẩy tin đều yêu cầu tài khoản có số điện thoại (BR-ACC-03). Hệ thống không thực hiện xác minh danh tính riêng do hãng vận chuyển đã xác minh người bán khi mở tài khoản. Người dùng không thể xóa tài khoản nếu còn đơn COD đang mở hoặc tài khoản đang bị tạm khóa. Khi xóa, bản ghi tài khoản được giữ lại dưới dạng bản ghi đánh dấu đã xóa, không có tên. Hệ thống phát sự kiện tài khoản đã xóa để từng mô-đun dọn dẹp dữ liệu của mình. Nhân viên đăng nhập trang điều hành bằng luồng riêng có mã TOTP.

=== Tin đăng và AI điền tin

Bản nháp tin đăng được lưu trên máy chủ để người bán có thể truy cập từ các thiết bị khác nhau, với thời hạn 30 ngày kể từ lần ghi cuối. Đăng tin được thực hiện dưới dạng durable workflow, lần lượt kiểm tra tài khoản, số điện thoại, hạn mức tin đang hoạt động và các trường bắt buộc gồm giá, ảnh, thông số của danh mục con. Hệ thống lưu tin ở trạng thái đang xử lý, gắn ảnh và chờ từng ảnh được xử lý xong trước khi chuyển tin sang đang bán hoặc bị từ chối. Khóa theo người bán ngăn hai yêu cầu đăng tin đồng thời cùng sử dụng phần hạn mức cuối còn lại. Tin đăng không khai báo dấu vết hoặc lỗi của món hàng (BR-LST-01). Thông tin tình trạng, thông số và ảnh mô tả món hàng, còn người mua kiểm tra trực tiếp khi đồng kiểm.

Mỗi danh mục con quy định các thông số bắt buộc. Vị trí tin đăng được xác định theo phường/xã thuộc địa giới sau sắp xếp năm 2025. Tọa độ GPS do người bán gửi được làm giảm độ chính xác trước khi lưu. Mô-đun giao dịch giữ chỗ tin cho một đơn khi hàng đang vận chuyển và chuyển tin sang đã bán khi đơn hoàn tất. Nhân viên có thể ẩn và giữ tin vi phạm. Mỗi thay đổi, như tin được đăng hoặc đã bán, đều phát sự kiện để chức năng tìm kiếm, chức năng thông báo và cơ chế thông báo cho công cụ tìm kiếm xử lý mà mô-đun tin đăng không cần biết bên tiếp nhận.

Người bán quay một video ngắn hoặc chụp một ảnh, sau đó ứng dụng gửi lên và nhận ngay trạng thái đang đọc. Các bước tiếp theo được thực hiện trong luồng Restate. Đối với video, mô-đun AI chọn một vài khung hình sắc nét và chuyển lời nói thành văn bản, trừ khi điện thoại đã gửi bản chép lời. Mô hình ngôn ngữ nhận khung hình và nội dung lời nói để tạo tiêu đề, mô tả và xác định có món hàng hay không. Nội dung được hiển thị dần trên ứng dụng qua Server-Sent Events. Danh mục được suy đoán từ vector của tiêu đề và mô tả. Mỗi bước gọi mô hình được thử lại trong thời hạn cho phép. Mô tả chỉ phản ánh nội dung người bán cung cấp hoặc thể hiện trong ảnh, không tự bổ sung nhãn hiệu.

Kết quả AI tạo ra là bản nháp để người bán kiểm tra trước khi đăng theo luồng thông thường. AI không tự đăng tin. Gợi ý giá là chức năng riêng, trong đó máy chủ lấy các tin tương đồng nhất theo vector văn bản và ảnh, có cùng danh mục và tình trạng, thuộc nhóm đã bán gần đây hoặc đang bán. Khoảng giá được tính theo tứ phân vị, với trọng số của tin đã bán gấp đôi tin đang bán. Người bán có tin trên Chợ Tốt có thể liên kết trang cá nhân để nhập tin sang hệ thống. Mô hình hỗ trợ điền phần thông tin còn thiếu cho từng tin nhập.

@c3-act-post mô tả luồng đăng tin có AI hỗ trợ của UC-LST-01. Kết quả phân tích chỉ được dùng để điền bản nháp, người bán kiểm tra và hoàn thiện thông tin trước khi đăng. Khi AI không trả được kết quả, người bán vẫn có thể tự điền biểu mẫu.

#fig(
  [Lược đồ hoạt động đăng tin có AI hỗ trợ],
  spacing: (34mm, 8mm),
  nstart((0, 0), name: <post-start>),
  naction((0, 0.8), [Người bán chọn ảnh \ hoặc video, tải lên], name: <post-upload>),
  naction((0, 1.8), [AI phân tích nội dung, \ hỗ trợ điền bản nháp], name: <post-ai>),
  nd((0, 2.9), [Có kết quả \ phân tích?], name: <post-result>),
  naction((1.7, 2.9), [Người bán tự điền \ tiêu đề và mô tả], name: <post-manual>),
  naction((0, 4.1), [Người bán kiểm tra, sửa thông tin, \ điền giá, tình trạng, thông số \ và vị trí rồi bấm Đăng], name: <post-review>),
  nd((0, 5.4), [Đủ điều kiện \ đăng tin?], name: <post-valid>),
  naction((1.7, 5.4), [Thông báo lý do, \ chưa đăng tin], name: <post-invalid>),
  nend((1.7, 6.3), name: <post-stop>),
  naction((0, 6.6), [Lưu tin đang xử lý, \ gắn và chuẩn hóa ảnh], name: <post-save>),
  nd((0, 7.8), [Mọi ảnh xử lý \ thành công?], name: <post-images>),
  naction((1.7, 7.8), [Tin bị từ chối, \ hiển thị lý do ảnh lỗi], name: <post-rejected>),
  nend((1.7, 8.7), name: <post-rejected-end>),
  naction((0, 9), [Chuyển tin sang đang bán, \ xuất hiện trong tìm kiếm], name: <post-published>),
  nend((0, 10), name: <post-end>),
  edge(<post-start>, <post-upload>, "-|>"),
  edge(<post-upload>, <post-ai>, "-|>"),
  edge(<post-ai>, <post-result>, "-|>"),
  edge(<post-result>, <post-review>, "-|>", rel[có]),
  edge(<post-result>, <post-manual>, "-|>", rel[không]),
  edge(<post-manual>, <post-review>, "-|>"),
  edge(<post-review>, <post-valid>, "-|>"),
  edge(<post-valid>, <post-save>, "-|>", rel[có]),
  edge(<post-valid>, <post-invalid>, "-|>", rel[không]),
  edge(<post-invalid>, <post-stop>, "-|>"),
  edge(<post-save>, <post-images>, "-|>"),
  edge(<post-images>, <post-published>, "-|>", rel[có]),
  edge(<post-images>, <post-rejected>, "-|>", rel[không]),
  edge(<post-rejected>, <post-rejected-end>, "-|>"),
  edge(<post-published>, <post-end>, "-|>"),
) <c3-act-post>

=== Trao đổi và trả giá

Mỗi cặp người dùng có đúng một cuộc trò chuyện, dùng chung cho mọi tin đăng và phiên trả giá giữa hai bên. Gửi tin nhắn được thực hiện dưới dạng durable workflow có lưu idempotency key để yêu cầu gửi lại không tạo thêm tin nhắn. Trong cùng một giao dịch cơ sở dữ liệu, hệ thống cập nhật tin nhắn cuối của cuộc trò chuyện, ghi sự kiện tin nhắn mới và ghi cập nhật vào luồng WebSocket của hai bên. Mô-đun trò chuyện tiếp nhận sự kiện của từng lượt trả giá và từng bước xử lý đơn COD để chèn tin nhắn hệ thống, giúp lưu lại diễn biến phiên trả giá trong cuộc trò chuyện.

Mỗi người mua có một phiên trả giá trên một tin đăng. Phiên giữ tối đa một mức giá đang mở, là giá đề nghị của người mua hoặc giá phản hồi của người bán. Số tiền phải là bội của 1.000 đồng và giá đề nghị phải ít nhất bằng một nửa giá niêm yết. Máy chủ tính và gửi kèm phạm vi giá hợp lệ để quy tắc được quản lý tại một nơi. Yêu cầu chấp nhận giá và yêu cầu COD phải kèm mức giá người dùng đã thấy. Nếu giá đã thay đổi, máy chủ từ chối yêu cầu. Khi hai bên thao tác đồng thời, thao tác lưu phát sinh xung đột bị từ chối và ứng dụng tải lại phiên (NFR-CONC-01). Khi tin bị sửa giá, ẩn, bán hoặc xóa, tiến trình nền cập nhật các phiên trả giá liên quan.

@c3-state-negotiation trình bày các trạng thái chính của phiên trả giá trong UC-DEAL-02 và mối liên hệ với đơn COD. Việc đưa giá, phản giá, từ chối hoặc rút giá là các bước trong trạng thái trả giá, không phải những trạng thái độc lập. Chốt giá chưa làm tin được giữ chỗ. Khi đơn bị hủy hoặc giao không thành, phiên quay lại trả giá và bỏ mức giá đã chốt.

#fig(
  [Lược đồ trạng thái của phiên trả giá],
  spacing: (25mm, 12mm),
  nstart((0, 1), name: <neg-start>),
  nt((1, 1), [đang trả giá], name: <neg-open>),
  nt((3, 1), [đã chốt giá], name: <neg-agreed>),
  nt((5, 1), [đã bán], name: <neg-sold>),
  edge(<neg-start>, <neg-open>, "-|>"),
  edge(<neg-open>, <neg-agreed>, "-|>", rel[chấp nhận giá; hoặc \ yêu cầu COD theo giá đã thấy]),
  edge(<neg-agreed>, <neg-open>, "-|>", rel[hủy chốt khi chưa có đơn; \ đơn hủy hoặc giao không thành], bend: -35deg),
  edge(<neg-agreed>, <neg-sold>, "-|>", rel[đơn COD \ hoàn tất]),
) <c3-state-negotiation>

=== Đơn COD và hãng vận chuyển

Đơn COD có các trạng thái chờ tạo đơn, đã gửi, hoàn tất, giao không thành và đã hủy. Người mua yêu cầu COD với mức giá đã thấy và một địa chỉ trong sổ địa chỉ. Đơn lưu bản sao địa chỉ nhận hàng. Mỗi người mua có tối đa 3 đơn đang mở, số lượng được kiểm tra dưới khóa theo người mua để các yêu cầu đồng thời không cùng vượt qua giới hạn (BR-DEAL-06). Người bán có 3 ngày để tạo vận đơn, hãng vận chuyển có 3 ngày để lấy hàng. Sau 3 ngày kể từ khi hãng báo đã giao, nếu người mua chưa xác nhận, hệ thống tự hoàn tất đơn. Sau khi gửi hàng, người bán không còn thao tác trên đơn. Trạng thái đơn chỉ thay đổi theo báo cáo của hãng và thao tác của người mua.

Nền tảng không giữ tiền giao dịch (BR-DEAL-05). Số tiền thu hộ trên vận đơn bằng giá món hàng, phí vận chuyển do người nhận thanh toán. Với GHN, vận đơn được thiết lập cho phép xem hàng nhưng không thử hàng (BR-DEAL-02). Hãng vận chuyển thu tiền từ người mua và chuyển trực tiếp cho người bán. Nếu người mua từ chối nhận tại thời điểm giao hàng, hãng hoàn hàng, đơn chuyển sang giao không thành và tin được mở bán lại. Nếu hãng làm mất hàng, đơn chuyển sang giao không thành nhưng không được tính vào số liệu của bên nào, đồng thời tin chuyển sang trạng thái ẩn.

Mỗi người bán liên kết một tài khoản sẵn có tại mỗi hãng GHTK hoặc GHN. Với GHTK, email và mật khẩu được sử dụng để lấy ngay token cửa hàng. Với GHN, người bán sử dụng token kèm mã cửa hàng hoặc số điện thoại và mã OTP qua API đối tác. Ở phương thức thứ hai, hệ thống hoạt động với vai trò nhân viên của cửa hàng GHN [17][18].

Thông tin trạng thái từ hãng được tiếp nhận qua hai cơ chế (FR-DEAL-04). Webhook chứa mã bí mật trong đường dẫn. Khi mã đúng, hệ thống luôn xác nhận đã nhận để tránh việc hãng gửi lại liên tục. Đồng thời, máy chủ truy vấn hãng định kỳ khi đơn đang gửi. Các sự kiện được lưu theo mã vận đơn và lọc trùng dưới khóa theo kiện hàng. Trạng thái riêng của từng hãng được ánh xạ về năm trạng thái vận chuyển chung, gồm chờ lấy, đang giao, đã giao, giao không thành và thất lạc.

Đơn đã gửi chỉ thay đổi trạng thái theo báo cáo của hãng hoặc thao tác của người mua. Trạng thái đã giao kích hoạt bộ hẹn giờ tự hoàn tất. Trạng thái hoàn hàng làm đơn chuyển sang giao không thành và đưa tin về đang bán. Nếu hàng ở trạng thái đang giao quá 30 ngày, hệ thống truy vấn lại hãng để phát hiện thất lạc. Mỗi bộ hẹn giờ đọc lại đơn khi được kích hoạt và không xử lý nếu đơn đã chuyển trạng thái. Trình tự tạo vận đơn được trình bày tại @c3-seq-ship.

=== Uy tín, đánh giá và cảnh báo lừa đảo

Do hệ thống không giữ tiền và không phân xử từng vụ việc, uy tín được thể hiện bằng các số liệu hoạt động quan sát được, không quy đổi thành điểm hoặc cấp bậc (BR-TRS-05). Người dùng tham khảo các số liệu này trước khi giao dịch. Mỗi số liệu cung cấp thông tin về một khía cạnh hoạt động cụ thể của người mua hoặc người bán.

#figure(
  kind: table,
  caption: [Các số liệu uy tín],
  table(
    columns: (3.8cm, 1fr),
    align: (left + top, left + top),
    table.header([Số liệu], [Cách tính]),
    [Sao khi bán, khi mua], [Số sao trung bình và số lượt đánh giá đã công khai theo từng vai trò, kèm số lần mỗi thẻ đánh giá được chọn.],
    [Số món đã bán], [Tổng số tin đã bán, thông qua đơn COD hoặc do người bán tự đánh dấu.],
    [Tỉ lệ trả lời], [Tỷ lệ cuộc trò chuyện về tin của người bán được trả lời trong 24 giờ, tính trong 90 ngày và yêu cầu ít nhất 5 cuộc trò chuyện.],
    [Thời gian thường trả lời], [Trung vị thời gian chờ của các lượt đã được trả lời trong 30 ngày, hiển thị theo khoảng vài phút, một giờ, vài giờ hoặc một ngày.],
    [Đơn COD và đơn giao không thành], [Số đơn của người dùng ở vai trò người mua trong 90 ngày, không tính trường hợp hàng bị hãng vận chuyển làm mất.],
    [Số điện thoại đã xác minh], [Trạng thái đã hoặc chưa xác minh. Số điện thoại không được hiển thị.],
  ),
) <c3-uy-tin>

Đánh giá được thực hiện hai chiều và được ẩn đến khi cả hai bên gửi đánh giá hoặc sau 7 ngày kể từ khi đơn đóng, để không bên nào đánh giá trả đũa dựa trên số sao của bên kia. Sau khi công khai, đánh giá không được chỉnh sửa và người được đánh giá có thể trả lời một lần. Các tài khoản áp dụng cùng hạn mức, gồm tối đa 20 tin đang bán và 3 đơn COD đang mở ở vai trò người mua. Giới hạn 3 đơn giúp hạn chế rủi ro cho người bán do họ phải chịu phí vận chuyển hai chiều nếu người mua từ chối nhận hàng. Nhân viên không áp dụng xử phạt tự động, chỉ ẩn tin hoặc tạm khóa tài khoản khi có hàng cấm, hàng giả, lừa đảo có tổ chức hoặc yêu cầu của cơ quan có thẩm quyền.

Chức năng cảnh báo lừa đảo hỗ trợ bảo vệ người dùng trong cuộc trò chuyện trước khi thanh toán. Sau mỗi tin nhắn có nội dung văn bản giữa hai người dùng, mô-đun uy tín kiểm tra các tin nhắn gần nhất. Các lượt kiểm tra trong cùng cuộc trò chuyện được thực hiện tuần tự và có hạn mức hằng ngày. Trước khi chuyển nội dung cho mô hình, số điện thoại, email, liên kết, số tài khoản và số thẻ được thay bằng ký hiệu thay thế, còn số tiền được giữ nguyên. Mô hình trả về các dấu hiệu thuộc danh mục cố định cho từng bên, gồm yêu cầu chuyển tiền trước, chuyển trao đổi ra ngoài ứng dụng, liên kết đáng ngờ, yêu cầu mã OTP hoặc số thẻ, mạo danh, bằng chứng thanh toán giả và hối thúc giao dịch. Hệ thống bổ sung hai dấu hiệu từ dữ liệu hoạt động: tài khoản được tạo dưới 7 ngày và giá thấp hơn trung vị của các tin tương tự ít nhất 30%. Cảnh báo chỉ được tạo khi có ít nhất một dấu hiệu từ tin nhắn (BR-TRS-06) và được gửi qua WebSocket đến người có nguy cơ bị lừa đảo. Bên bị nghi ngờ không nhìn thấy cảnh báo về mình.

Nội dung giải thích trong cảnh báo được máy chủ chuẩn bị sẵn, không do mô hình sinh. Người dùng có thể bỏ qua cảnh báo và cảnh báo chỉ xuất hiện lại khi có dấu hiệu mới. Hệ thống lưu mã tin nhắn cùng các dấu hiệu, không lưu nội dung trong dữ liệu cảnh báo và không tự động áp dụng chế tài. Các báo cáo vi phạm về cùng một tài khoản được gộp thành một ca báo cáo. Chỉ nhân viên quyết định ẩn tin hoặc tạm khóa tài khoản. Các thao tác được ghi vào nhật ký kiểm toán trong cùng giao dịch cơ sở dữ liệu. Trang uy tín trên website được minh họa tại @c4-anh-uy-tin.

=== Trợ lý AI của trang điều hành

Trợ lý AI trên trang điều hành được thực thi trên den, một runtime riêng. Máy chủ khởi tạo từng lượt hỏi và chuyển đến runtime. Runtime gọi mô hình qua Bifrost theo vòng lặp suy luận và hành động [14], đồng thời thực thi lệnh của mô hình trong sandbox. Trợ lý truy vấn và thao tác dữ liệu thông qua công cụ dòng lệnh. Mỗi lời gọi được runtime chuyển về máy chủ để thực hiện qua API của trang điều hành, sử dụng token của lượt thực thi và quyền của nhân viên đặt câu hỏi. Lời gọi chỉ được phép khi agent được cấp quyền tương ứng và vai trò của nhân viên cho phép thao tác đó. Runtime không kết nối đến cơ sở dữ liệu, không lưu giữ khóa và chỉ được truy cập Internet đến các tên miền đã duyệt khi quản trị viên cho phép.

Trợ lý không tự ý thay đổi dữ liệu (BR-MOD-03). Mỗi thao tác ghi được gọi, chẳng hạn tạm khóa tài khoản hoặc trả lời phiếu hỗ trợ, được lưu thành yêu cầu phê duyệt và hiển thị dưới dạng thẻ trong cuộc trò chuyện, như minh họa tại @c4-anh-tro-ly. Sau khi nhân viên phê duyệt, máy chủ thực hiện yêu cầu dưới tên người duyệt và ghi vào nhật ký kiểm toán. Mỗi lượt thực thi có thời hạn 60 giây. Khi quá hạn, lượt dừng và giữ lại kết quả đã thực hiện để nhân viên có thể chọn Tiếp tục. Kết quả được truyền về trang điều hành qua Server-Sent Events, do đó việc đóng trang không làm dừng lượt thực thi.

@c3-seq-agent minh họa trình tự thực hiện một lượt hỏi theo UC-MOD-08, bao gồm trường hợp nhân viên mở trợ lý từ một ca báo cáo theo UC-MOD-06. Công cụ chỉ được thực thi qua máy chủ sau khi kiểm tra quyền. Yêu cầu thay đổi dữ liệu được lưu chờ phê duyệt, tách biệt với bước mô hình đề nghị thao tác. Tại thời điểm phê duyệt, máy chủ kiểm tra lại quyền của cả người duyệt và nhân viên mà trợ lý đang làm thay.

#seqfig([Trình tự trợ lý AI và phê duyệt thao tác], {
  import chronos: *
  seq-par("staff", [Nhân viên])
  seq-par("console", [Trang \ điều hành])
  seq-par("server", [Máy chủ])
  seq-par("runtime", [den \ runtime])
  _seq("staff", "console", comment: [gửi câu hỏi và bản ghi liên quan])
  _seq("console", "server", comment: [mở lượt hỏi, kèm khóa chống trùng])
  _seq("server", "server", comment: [kiểm tra quyền, ghi nhân viên đặt câu hỏi])
  _seq("server", "runtime", comment: [chuyển lượt, lịch sử và token thực thi])
  _seq("runtime", "runtime", comment: [gọi mô hình qua Bifrost])
  _seq("runtime", "server", comment: [gọi công cụ qua API trang điều hành])
  _seq("server", "server", comment: [kiểm tra quyền nhân viên và quyền của agent])
  _alt(
    seq-if[công cụ đọc dữ liệu được phép], {
      _seq("server", "runtime", comment: [dữ liệu trong phạm vi quyền], dashed: true)
    },
    seq-if[công cụ đề nghị thay đổi dữ liệu], {
      _seq("server", "server", comment: [lưu yêu cầu chờ duyệt, chưa thực thi])
      _seq("server", "console", comment: [hiển thị thẻ phê duyệt qua SSE])
      _seq("server", "runtime", comment: [thao tác đang chờ phê duyệt], dashed: true)
    },
    seq-if[công cụ vượt quyền], {
      _seq("server", "runtime", comment: [từ chối thực thi], dashed: true)
    },
  )
  _seq("runtime", "server", comment: [kết quả lượt hỏi và dẫn chiếu dữ liệu], dashed: true)
  _seq("server", "console", comment: [lưu lịch sử, truyền kết quả qua SSE], dashed: true)
  _alt(
    seq-if[có yêu cầu chờ duyệt, nhân viên chấp thuận], {
      _seq("staff", "console", comment: [duyệt thay đổi])
      _seq("console", "server", comment: [gửi quyết định phê duyệt])
      _seq("server", "server", comment: [kiểm tra lại quyền của hai nhân viên])
      _alt(
        seq-if[cả hai vẫn đủ quyền], {
          _seq("server", "server", comment: [thực thi dưới tên người duyệt, ghi nhật ký])
          _seq("server", "console", comment: [kết quả thực thi], dashed: true)
        },
        seq-if[không còn đủ quyền], {
          _seq("server", "console", comment: [từ chối thực thi], dashed: true)
        },
      )
    },
    seq-if[có yêu cầu chờ duyệt, nhân viên từ chối], {
      _seq("staff", "console", comment: [từ chối thay đổi])
      _seq("console", "server", comment: [ghi nhận từ chối, không thực thi])
    },
  )
}) <c3-seq-agent>

== Thiết kế dữ liệu

Các mô-đun dùng chung một cơ sở dữ liệu PostgreSQL (ParadeDB), nhưng mỗi bảng thuộc đúng một mô-đun và không được mô-đun khác truy cập trực tiếp. Ranh giới dữ liệu được duy trì tương tự mô hình cơ sở dữ liệu riêng cho từng dịch vụ. Khi tách mô-đun, việc chuyển các bảng sang cơ sở dữ liệu riêng là công việc bổ sung, không làm thay đổi nghiệp vụ. Ảnh, video và tệp được lưu trong Garage, còn cơ sở dữ liệu chỉ lưu khóa đối tượng. @c3-erd trình bày các thực thể chính của luồng mua bán.

#fig(
  [Sơ đồ thực thể quan hệ các thực thể chính],
  spacing: (13mm, 9mm),
  nent((2, -1), <e-scam>, [CẢNH BÁO LỪA ĐẢO]),
  nent((0, 0), <e-carrier>, [TÀI KHOẢN HÃNG]),
  nent((1, 0), <e-acc>, [TÀI KHOẢN]),
  nent((2, 0), <e-conv>, [CUỘC TRÒ CHUYỆN]),
  nent((3, 0), <e-msg>, [TIN NHẮN]),
  nent((0, 1), <e-report>, [BÁO CÁO VI PHẠM]),
  nent((1, 1), <e-lst>, [TIN ĐĂNG]),
  nent((2, 1), <e-deal>, [PHIÊN TRẢ GIÁ]),
  nent((3, 1), <e-move>, [BƯỚC TRẢ GIÁ]),
  nent((1, 2), <e-boost>, [GÓI ĐẨY TIN]),
  nent((2, 2), <e-order>, [ĐƠN COD]),
  nent((3, 2), <e-ship>, [BÁO CÁO VẬN ĐƠN]),
  nent((1, 3), <e-pay>, [THANH TOÁN]),
  nent((2, 3), <e-review>, [ĐÁNH GIÁ]),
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

Một tài khoản có thể đăng nhiều tin và liên kết tối đa một tài khoản tại mỗi hãng vận chuyển. Mỗi cặp người mua và tin đăng có một phiên trả giá trong cuộc trò chuyện của hai người dùng. Mỗi lượt trả giá và bước xử lý đơn được ghi nhận thành một bước của phiên trả giá. Một phiên có thể phát sinh nhiều đơn COD nhưng chỉ có một đơn đang mở. Đơn lưu bản sao địa chỉ người nhận nên việc sửa sổ địa chỉ không làm thay đổi đơn cũ. Báo cáo vận đơn được lưu theo mã vận đơn, với nét đứt biểu diễn liên kết logic thay vì khóa ngoại, do thông báo từ hãng có thể đến trước khi đơn lưu mã vận đơn. Mỗi đơn có tối đa hai đánh giá và mỗi gói đẩy tin tương ứng với một lần thanh toán.

Thiết kế dữ liệu tuân theo bốn nguyên tắc. Thứ nhất, mỗi giao dịch cơ sở dữ liệu chỉ bao gồm một aggregate, như tài khoản, tin đăng hoặc phiên trả giá, cùng sự kiện và bản ghi nhật ký kiểm toán của thay đổi đó. Thứ hai, mỗi bản ghi aggregate có mã phiên bản của bản ghi. Thao tác lưu chỉ thành công nếu bản ghi chưa bị cập nhật bởi thao tác khác. Nếu dữ liệu đã thay đổi, thao tác lưu bị từ chối và trả thông báo thay vì ghi đè (NFR-CONC-01) [8]. Hạn mức liên quan đến nhiều bản ghi được kiểm tra dưới khóa theo tài khoản. Thứ ba, mỗi bản ghi được tạo có idempotency key được bảo đảm bằng ràng buộc duy nhất. Khóa này được lấy từ yêu cầu của ứng dụng hoặc mã sinh ở bước trước của quy trình (NFR-IDEM-01). Thứ tư, các quy tắc có thể biểu diễn ở mức một bản ghi cũng được thiết lập thành ràng buộc trong cơ sở dữ liệu.

== Thiết kế các luồng xử lý chính

=== Trạng thái của đơn COD và tin đăng

Đơn COD có năm trạng thái như trình bày tại @c3-don. Khi đơn hoàn tất, phiên trả giá chuyển sang đã bán. Khi đơn bị hủy hoặc giao không thành, phiên trở về trạng thái trả giá và bỏ mức giá đã chốt để người mua có thể gửi lại yêu cầu. Trường hợp hàng bị hãng vận chuyển làm mất sau khi lấy được xác định là lỗi của hãng. Đơn được ghi nhận giao không thành nhưng không tính vào số liệu của bên nào và không được đánh giá. Tin chuyển sang ẩn để người bán chủ động hiển thị lại nếu vẫn còn hàng.

#fig(
  [Sơ đồ trạng thái của đơn COD],
  spacing: (16mm, 8mm),
  node((0, 1), none, shape: circle, fill: ink, width: 7pt, height: 7pt, inset: 0pt, name: <o0>),
  nt((1, 1), [chờ tạo đơn], name: <o1>),
  nt((3, 1), [đã gửi], name: <o2>),
  nt((5, 0), [hoàn tất], name: <o3>),
  nt((5, 2), [giao không thành], name: <o4>),
  nt((2, 2.4), [đã hủy], name: <o5>),
  edge(<o0>, <o1>, "-|>"),
  edge(<o1>, <o2>, "-|>", rel[người bán tạo vận đơn]),
  edge(<o2>, <o3>, "-|>", rel[người mua xác nhận, \ hoặc 3 ngày sau khi giao]),
  edge(<o2>, <o4>, "-|>", rel[từ chối, hoàn \ hoặc mất hàng]),
  edge(<o1>, <o5>, "-|>", rel[một bên hủy, quá hạn gửi, \ gửi cho người khác, tin đóng], label-side: right),
  edge(<o2>, <o5>, "-|>", rel[hãng không lấy \ trong 3 ngày]),
) <c3-don>

Tin đăng có bảy trạng thái như trình bày tại @c3-tin. Tin mới đăng ở trạng thái đang xử lý cho đến khi toàn bộ ảnh được xử lý xong. Chỉ mô-đun trả giá được thiết lập trạng thái đang giữ chỗ khi người bán gửi hàng. Trong thời gian này, người bán không thể sửa, ẩn hoặc xóa tin. Nhân viên có thể ẩn và giữ tin, khi đó người bán không thể tự hiển thị lại. Mọi trạng thái, trừ đang giữ chỗ, đều có thể chuyển sang đã xóa. Bản ghi dữ liệu vẫn được giữ lại để đơn hàng và cuộc trò chuyện cũ hiển thị đúng ảnh bìa.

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

Tạo vận đơn là durable workflow có nhiều tình huống lỗi nhất do thay đổi trạng thái của ba mô-đun và gọi dịch vụ bên ngoài (@c3-seq-ship). Ứng dụng gửi kèm idempotency key để máy chủ trả lại kết quả lần đầu nếu khóa đã được sử dụng, không tạo thêm vận đơn. Mã đơn của hệ thống được dùng làm mã tham chiếu tại hãng. Nhờ đó, khi thử lại sau sự cố, hệ thống tìm được vận đơn đã có thay vì tạo vận đơn thứ hai [17][18].

#seqfig([Trình tự tạo đơn gửi hàng], {
  import chronos: *
  seq-par("app", [Ứng dụng \ người bán])
  seq-par("deal", [Module trả giá], sub: [durable workflow])
  seq-par("cat", [Module \ tin đăng])
  seq-par("ship", [Module \ vận chuyển])
  seq-par("hang", [Hãng \ GHTK/GHN])
  _seq("app", "deal", comment: [yêu cầu tạo vận đơn (idempotency key)], enable-dst: true, lifeline-style: seq-bar)
  _seq("deal", "deal", comment: [kiểm đơn, người bán, tin])
  _seq("deal", "cat", comment: [giữ tin cho đơn])
  _seq("cat", "deal", comment: [đã giữ], dashed: true)
  _seq("deal", "ship", comment: [tạo vận đơn trên tài khoản người bán])
  _seq("ship", "hang", comment: [tạo đơn COD, mã tham chiếu = mã đơn])
  _alt(
    seq-if[hãng nhận vận đơn, lưu thành công], {
      _seq("hang", "ship", comment: [mã vận đơn, phí], dashed: true)
      _seq("ship", "deal", comment: [mã vận đơn, cửa hàng, phí], dashed: true)
      _seq("deal", "deal", comment: [lưu đơn "đã gửi", phát sự kiện])
      _seq("deal", "deal", comment: [hủy các đơn chờ khác trên tin])
      _seq("deal", "deal", comment: [hẹn giờ lấy hàng 3 ngày; hỏi hãng mỗi 2 giờ])
      _seq("deal", "app", comment: [đơn đã gửi], dashed: true)
    },
    seq-if[hãng nhận vận đơn, nhưng đơn vừa bị hủy], {
      _seq("hang", "ship", comment: [mã vận đơn, phí], dashed: true)
      _seq("ship", "deal", comment: [mã vận đơn], dashed: true)
      _seq("deal", "cat", comment: [trả lại tin])
      _seq("deal", "ship", comment: [hủy vận đơn])
      _seq("ship", "hang", comment: [hủy đơn trên hãng])
      _seq("deal", "app", comment: [đơn đã bị hủy], dashed: true)
    },
    seq-if[hãng từ chối], {
      _seq("hang", "ship", comment: [từ chối, kèm lý do], dashed: true)
      _seq("ship", "deal", comment: [lỗi của hãng], dashed: true)
      _seq("deal", "cat", comment: [trả lại tin])
      _seq("deal", "app", comment: [lỗi, kèm lý do của hãng], dashed: true, disable-src: true)
    },
  )
}) <c3-seq-ship>

Khi hãng từ chối tạo vận đơn, hệ thống giải phóng tin và hiển thị lý do từ hãng trên ứng dụng. Nếu thao tác lưu trạng thái "đã gửi" thất bại do đơn đã bị hủy đồng thời, quy trình giải phóng tin và hủy vận đơn vừa tạo tại hãng. Sau khi gửi hàng, trạng thái vận đơn được cập nhật qua webhook hoặc truy vấn định kỳ mỗi 2 giờ. Hai cơ chế sử dụng chung một điểm tiếp nhận. Báo cáo không mới hơn báo cáo đã lưu không làm thay đổi dữ liệu, nhờ đó webhook đến muộn không ghi đè trạng thái mới hơn (NFR-IDEM-01).

=== Trình tự tìm kiếm bằng câu tự nhiên

Đối với người dùng đã đăng nhập, mô hình ngôn ngữ diễn giải câu tìm kiếm thành các điều kiện có cấu trúc, sau đó hệ thống thực hiện tìm kiếm lai trong một truy vấn (@c3-seq-search). Mô hình chỉ diễn giải nội dung, không thực hiện hành động thay người dùng. Các điều kiện được hiển thị dưới dạng thẻ (chip) mà người dùng có thể tắt (BR-DSC-01). Thẻ điều kiện ưu tiên xếp hạng các tin phù hợp, không loại bỏ tin.

#seqfig([Trình tự tìm kiếm bằng câu tự nhiên], {
  import chronos: *
  seq-par("app", [Ứng dụng \ khách])
  seq-par("dsc", [Module \ tìm kiếm])
  seq-par("bf", [Bifrost], sub: [LLM, nhúng văn bản])
  seq-par("ai", [Module AI], sub: [SigLIP 2])
  seq-par("cat", [Module tin đăng], sub: [ParadeDB, pgvector])
  _seq("app", "dsc", comment: [gửi câu tìm], enable-dst: true, lifeline-style: seq-bar)
  _seq("dsc", "dsc", comment: [tra bộ đệm câu đã đọc])
  _alt(
    seq-if[câu đã có trong bộ đệm], {
      _seq("dsc", "dsc", comment: [dùng tín hiệu đã lưu])
    },
    seq-if[chưa có, mô hình trả lời trong 4 giây], {
      _seq("dsc", "bf", comment: [đọc câu])
      _seq("bf", "dsc", comment: [tín hiệu, câu viết lại, mô tả], dashed: true)
      _seq("dsc", "dsc", comment: [lưu bộ đệm 7 ngày])
    },
    seq-if[mô hình lỗi hoặc quá 4 giây], {
      _seq("dsc", "dsc", comment: [tìm bằng câu gốc, không chip])
    },
  )
  _seq("dsc", "dsc", comment: [đối chiếu tín hiệu với dữ liệu thật → điều kiện, chip])
  _seq("dsc", "bf", comment: [nhúng câu viết lại])
  _seq("bf", "dsc", comment: [vector văn bản], dashed: true)
  _seq("dsc", "ai", comment: [nhúng mô tả hình dáng])
  _seq("ai", "dsc", comment: [vector ảnh], dashed: true)
  _seq("dsc", "cat", comment: [một truy vấn: BM25, hai danh sách vector, điểm cộng])
  _seq("cat", "cat", comment: [gộp RRF có trọng số])
  _seq("cat", "dsc", comment: [trang kết quả], dashed: true)
  _seq("dsc", "app", comment: [tin đăng, chip điều kiện], dashed: true, disable-src: true)
}) <c3-seq-search>

Mô hình trả về các tín hiệu gồm cụm từ, danh mục, giá, tình trạng, địa điểm và độ mới, không trả về trọng số. Kết quả còn có câu viết lại để tạo vector văn bản và mô tả ngoại hình để tạo vector ảnh. Mỗi giá trị được đối chiếu với dữ liệu thực tế hoặc bị loại bỏ. Mô-đun tin đăng thực hiện tối đa bốn danh sách xếp hạng trong một truy vấn, gồm BM25 [12], vector văn bản, vector ảnh [9] và điểm cộng, sau đó hợp nhất bằng Reciprocal Rank Fusion có trọng số [5]. Nếu mô hình gặp lỗi hoặc phản hồi quá 4 giây, hệ thống tìm bằng các từ trong truy vấn gốc. Nếu mô hình nhúng gặp lỗi, danh sách vector tương ứng được bỏ qua. Khách tìm kiếm bằng BM25 mà không gọi mô hình, nhờ đó chi phí mô hình được gắn với tài khoản người dùng. Tiêu đề, mô tả và thông số được lập chỉ mục ở cả dạng có dấu và không dấu, giúp truy vấn "xe dap" tìm được "Xe đạp". Cơ chế này cũng phục vụ tìm kiếm bằng ảnh, chỉ sử dụng danh sách vector ảnh, và tìm tin tương tự.
