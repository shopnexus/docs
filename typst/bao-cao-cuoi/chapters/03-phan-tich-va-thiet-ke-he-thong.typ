#import "../../common/tokens.typ": *
#import "../../common/req.typ": *

= PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG

// Sơ đồ trôi về đầu hoặc cuối trang gần nhất, khỏi để trống nửa trang.
#show figure.where(kind: image): set figure(placement: auto)

Chương này mô hình hóa các tác nhân và ca sử dụng, từ đó rút ra yêu cầu của hệ thống, rồi trình bày thiết kế kiến trúc, dữ liệu và các luồng xử lý chính. Mọi mã yêu cầu (UC, FR, BR, NFR, ADR) lấy từ một danh mục duy nhất của dự án; các bảng ca sử dụng, yêu cầu phi chức năng và đặc tả ca trong chương được sinh trực tiếp từ danh mục đó, nên luôn khớp với tài liệu và mã nguồn.

== Tác nhân và ca sử dụng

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

=== Lược đồ ca sử dụng

@c3-ucd cho thấy các tác nhân và sáu nhóm ca sử dụng. Người mua và người bán là hai vai của người dùng (quan hệ tổng quát hóa), nên ca nào người dùng làm được thì hai vai này cũng làm được. Các hình tiếp theo vẽ chi tiết từng nhóm. Ca dùng chung (tải ảnh lên, ghi nhật ký kiểm toán, thông báo cho người dùng) được các ca khác gộp vào bằng quan hệ «include», nên không nối trực tiếp với tác nhân nào.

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

Các ca sử dụng chia theo sáu nhóm nghiệp vụ. Các ca dùng chung (tải ảnh lên, ghi nhật ký kiểm toán, thông báo cho người dùng) không do tác nhân gọi trực tiếp mà được các ca khác gộp vào bằng quan hệ «include».

#uc-table() <c3-uc>

=== Đặc tả các ca sử dụng tiêu biểu

Hai ca được chọn đặc tả đầy đủ là hai bước giữa của giao dịch COD: người mua yêu cầu COD và người bán tạo vận đơn. Đây là hai ca có nhiều luồng ngoại lệ nhất, vì chúng chạm tới hạn mức, trạng thái tin đăng và dịch vụ của hãng vận chuyển cùng lúc.

#ucspec-of("UC-DEAL-03") <c3-uc-deal-03>

#ucspec-of("UC-DEAL-04") <c3-uc-deal-04>

=== Lược đồ hoạt động của giao dịch COD

@c3-cod là lược đồ hoạt động của ba ca UC-DEAL-03 (yêu cầu giao COD), UC-DEAL-04 (tạo vận đơn) và UC-DEAL-05 (nhận hàng đồng kiểm), chia bốn làn: người mua, hệ thống, người bán và hãng vận chuyển. Tiền hàng đi từ người mua qua shipper tới người bán trên tài khoản hãng của người bán, không qua hệ thống (BR-DEAL-01). Chốt giá không giữ hàng: tin chỉ được giữ chỗ khi người bán gửi hàng cho một người, và các đơn chờ khác tự hủy (BR-DEAL-04).

Mỗi lần đơn đổi trạng thái, hệ thống báo ngay cho bên kia bằng thông báo trong ứng dụng, thông báo đẩy và email. Khi chính hệ thống đổi trạng thái (quá hạn gửi, hãng không lấy hàng, tự hoàn tất, giao không thành), cả hai bên đều được báo. Sau khi đơn hoàn tất hoặc giao không thành, hai bên đánh giá nhau theo ca UC-TRS-01.

#fig(
  [Lược đồ hoạt động của giao dịch COD (UC-DEAL-03, UC-DEAL-04, UC-DEAL-05)],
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

Bảng dưới gom các yêu cầu chức năng theo sáu nhóm nghiệp vụ, cùng cách chia nhóm của ca sử dụng.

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

Các yêu cầu phi chức năng tập trung vào những điểm mà một giao dịch COD qua hãng ngoài dễ hỏng: quy trình nhiều bước bị đứt giữa chừng, yêu cầu bị gửi lại do mạng chập chờn, hai người cùng sửa một dữ liệu, và thông báo giữa các module bị mất. Mỗi yêu cầu có tiêu chí kiểm chứng được. Bảng dưới in các yêu cầu chi phối thiết kế ở chương này; các yêu cầu còn lại (an toàn thanh toán, quan trắc, trợ lý AI, giao diện di động) được đối chiếu ở chương 5.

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

=== Danh mục quy tắc nghiệp vụ

Bảng dưới chọn những quy tắc định hình mô hình giao dịch và cơ chế uy tín; các quy tắc về giới hạn trường nhập, thông báo và đẩy tin được trình bày tại module tương ứng ở mục Thiết kế các module nghiệp vụ.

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

Kiến trúc được quyết định bởi nghiệp vụ trước, công nghệ sau. Mỗi quyết định kiến trúc (ADR) xuất phát từ một ràng buộc cụ thể. Với từng quyết định, bảng dưới nêu ràng buộc và điều sẽ hỏng nếu làm theo cách thông thường, quyết định đã chọn, và vì sao quyết định đó tránh được điều hỏng. Cơ chế chi tiết nằm ở các mục sau của chương.

#figure(
  kind: table,
  caption: [Yếu tố dẫn dắt và quyết định kiến trúc],
  table(
    columns: (1fr, 0.9fr, 1.5fr),
    align: (left + top, left + top, left + top),
    table.header([Yếu tố], [Quyết định], [Vì sao đáp ứng]),

    [Giữ tiền người mua tới khi giao xong cần giấy phép trung gian thanh toán và một bộ phận phân xử khiếu nại. Đề tài không có cả hai, nên hệ thống không được giữ tiền giao dịch và không phân xử từng vụ.],
    [Giao dịch duy nhất là COD đồng kiểm, vận đơn tạo trên tài khoản GHTK/GHN của chính người bán; không có ví hay module tài chính (ADR-0001).],
    [Tiền hàng đi từ người mua qua hãng thẳng tới người bán. Hệ thống không chạm vào tiền nên không có khoản nào phải giữ, hoàn hay phân xử. Rủi ro lớn nhất của đồ cũ là hàng không đúng mô tả, và rủi ro này được giải quyết ngay tại cửa: người mua xem hàng trước khi trả tiền và có thể từ chối nhận. Phần còn lại là số liệu uy tín để người dùng tự đánh giá đối phương (@c3-uy-tin).],

    [Nhóm nhỏ phải làm nhiều nghiệp vụ, nhưng vẫn cần tách được một phần ra chạy riêng khi cần. Chạy nhiều dịch vụ ngay từ đầu tốn công triển khai và kiểm thử. Ngược lại, một khối mà các phần đọc dữ liệu và gọi nhau tùy ý thì về sau không tách được nữa.],
    [Máy chủ là một khối gồm nhiều module có ranh giới như dịch vụ riêng (ADR-0005, NFR-ARCH-01).],
    [Mỗi module chỉ dùng bảng của mình, chỉ gọi module khác qua hợp đồng dịch vụ hoặc sự kiện, và một database transaction không vượt ra ngoài một module. Vì vậy, tách một module chỉ là thay lời gọi trong chương trình bằng lời gọi qua mạng với cùng hợp đồng, còn nghiệp vụ hai bên giữ nguyên. Một bài kiểm thử tự động chặn mọi phụ thuộc sai ranh giới, nên quy tắc không bị phá dần theo thời gian. Module AI đã chạy riêng trên cụm theo đúng cách này.],

    [Tạo vận đơn, yêu cầu COD hay xác nhận nhận hàng gồm nhiều bước, trong đó có bước gọi hãng. Nếu máy chủ sập giữa chừng, tin có thể bị giữ mà không có vận đơn. Nếu chạy lại từ đầu, hãng tạo vận đơn thứ hai và người bán bị tính phí hai lần.],
    [Quy trình nhiều bước chạy trên Restate theo mô hình durable execution (ADR-0002, NFR-DUR-01).],
    [Kết quả của mỗi bước được ghi nhật ký. Sau sự cố, quy trình chạy lại, và bước nào đã ghi thì lấy lại kết quả cũ, nên quy trình luôn đi hết mà không làm lại việc đã xong. Riêng bước gọi hãng vẫn có thể chạy hai lần nếu sự cố rơi đúng lúc đã gọi mà chưa kịp ghi. Vì vậy mỗi lời gọi ra ngoài mang một mã cố định: mã đơn của hệ thống là mã tham chiếu ở hãng, hãng nhận lại cùng mã thì trả vận đơn đã có (@c3-seq-ship).],

    [Đăng tin từ video, tìm bằng câu tự nhiên và cảnh báo lừa đảo đều gọi mô hình ngôn ngữ trả phí. Mô hình có thể chậm, lỗi, hoặc bị gọi quá nhiều làm chi phí vượt kiểm soát. Nếu tính năng phụ thuộc hẳn vào mô hình thì mô hình hỏng là ứng dụng hỏng.],
    [Mọi lời gọi mô hình đi qua cổng AI Bifrost có khóa ảo và ngân sách; mỗi tính năng có đường lùi không cần AI (ADR-0004).],
    [Cổng là lối ra duy nhất tới nhà cung cấp, nên ngân sách đặt ở đó chặn được mọi bên gọi; nhà cung cấp lỗi thì cổng chuyển sang mô hình dự phòng. Khi vẫn không có câu trả lời, từng tính năng tự lùi: tìm kiếm chờ mô hình tối đa 4 giây rồi tìm bằng câu gốc, còn đăng tin thì người bán tự điền. AI vì thế giúp người dùng làm nhanh hơn, nhưng không phải điều kiện để ứng dụng chạy.],

    [Trợ lý AI của trang điều hành đọc dữ liệu người dùng và đề xuất thay đổi như ẩn tin hay khóa tài khoản. Mô hình có thể hiểu sai, hoặc bị nội dung do người dùng viết dẫn dắt, nên không được tự thay đổi hay có quyền rộng hơn nhân viên.],
    [Trợ lý chạy trên runtime riêng có sandbox; mọi lệnh quay về máy chủ với quyền của nhân viên đã hỏi, thay đổi chờ nhân viên duyệt (ADR-0003, BR-MOD-03).],
    [Runtime của trợ lý không đọc dữ liệu trực tiếp mà gửi từng lệnh về máy chủ. Máy chủ chạy lệnh qua đúng API của trang điều hành với quyền của nhân viên đang hỏi, nên trợ lý không làm được việc mà nhân viên đó không được làm. Lệnh thay đổi trở thành yêu cầu phê duyệt, chỉ chạy khi một nhân viên có quyền bấm duyệt, và được ghi nhật ký kiểm toán. Mô hình có bị dẫn dắt thì cũng chỉ tạo ra một đề xuất chờ người xem xét.],

    [Phí đẩy tin là khoản tiền duy nhất hệ thống thu. Giữ số dư hay hoàn tiền sẽ kéo theo đối soát và xử lý khiếu nại, đúng phần việc ADR-0001 đã loại bỏ.],
    [Mỗi lần mua là một lần thanh toán riêng qua cổng VNPay; không ví, không hoàn tiền (ADR-0006, BR-LST-07).],
    [Không có số dư thì không có tiền nằm lại trong hệ thống để đối soát. Tiền đã về thì gói luôn chạy, kể cả khi tin lúc đó không đang bán, nên không có trường hợp nào phải hoàn. Mỗi lần thanh toán mang thời hạn sang cổng, và cổng từ chối thanh toán sau hạn, nên không có khoản trả muộn cho một gói đã hủy.],
  ),
) <c3-adr>

Đề tài đặt mục tiêu "theo kiến trúc microservice", nhưng với quy mô một nhóm sinh viên, chạy nhiều dịch vụ riêng ngay từ đầu sẽ tốn công vận hành mà chưa đem lại lợi ích về tải [10]. Vì vậy hệ thống chọn hướng module hóa theo ranh giới dịch vụ: mỗi module là một ngữ cảnh nghiệp vụ, giữ dữ liệu riêng và chỉ giao tiếp qua hợp đồng dịch vụ hoặc sự kiện, đúng như giữa các microservice [11]. Khi cần, một module được tách ra chạy riêng sau một client mạng có cùng hợp đồng mà không phải sửa nghiệp vụ.

=== Kiến trúc tổng thể

@c3-tong-the trình bày các thành phần chạy của hệ thống. Ba ứng dụng khách gọi cùng một HTTP API: ứng dụng Android cho người dùng, website kết xuất phía máy chủ bằng Astro, và trang điều hành React cho nhân viên. Đặc tả OpenAPI là hợp đồng giữa máy chủ và các ứng dụng khách [19]; mỗi yêu cầu được kiểm theo đặc tả trước khi tới nghiệp vụ (NFR-API-01).

// Sinh bằng `make figs` từ common/figs/kien-truc.mjs.
#figure(
  assets("figs/kien-truc.svg", width: 100%),
  caption: [Kiến trúc tổng thể của hệ thống],
  kind: image,
) <c3-tong-the>

Máy chủ là một chương trình Go duy nhất. Nó phục vụ HTTP API, một điểm gọi riêng cho Restate và kênh WebSocket cập nhật thời gian thực cho cuộc trò chuyện và trạng thái đơn. Phía sau là ba kho dữ liệu: PostgreSQL với ParadeDB giữ mọi bảng, chỉ mục toàn văn BM25 và vector của tin đăng [20][21]; Restate chạy các durable workflow và giao sự kiện giữa các module [22]; Garage giữ ảnh, video và tệp của trợ lý AI qua giao diện S3, ứng dụng khách tải ảnh thẳng lên bằng URL ký sẵn. Mọi lời gọi mô hình ngôn ngữ đi qua Bifrost [16]. Trợ lý AI của trang điều hành chạy trên den, một runtime riêng: máy chủ gửi từng lượt cho den, và den trả mỗi lệnh về máy chủ để chạy với quyền của nhân viên đã hỏi, nên den không bao giờ nối thẳng vào cơ sở dữ liệu.

Hệ thống chịu lỗi từng phần: khi Restate tạm ngừng, thao tác đọc và mọi thao tác không phải durable workflow vẫn chạy, sự kiện nằm chờ trong bảng (NFR-MSG-01); khi mô hình lỗi, tìm kiếm lùi về tìm bằng từ của câu.

@c3-module là góc nhìn logic bên trong máy chủ. Các module chia thành ba nhóm; dưới chúng là phần nền dùng chung và các bộ kết nối dịch vụ ngoài. Không có module ví hay tài chính, vì hệ thống không giữ tiền giao dịch; uy tín cũng không có bảng riêng mà là số liệu đọc từ các module đang giữ dữ liệu gốc.

// Sinh bằng `make figs` từ common/figs/module.mjs.
#figure(
  assets("figs/module.svg", width: 100%),
  caption: [Các module của máy chủ và phần nền dùng chung],
  kind: image,
) <c3-module>

Bên trong, mỗi module chia lớp gọi theo một chiều: lớp nhận yêu cầu và lớp nhận sự kiện gọi lớp dịch vụ, là hợp đồng của module; lớp dịch vụ gọi lớp lưu trữ, nơi nạp và lưu từng aggregate; lớp miền giữ thực thể, quy tắc và lỗi nghiệp vụ. Giữa các module, luật là: chỉ gọi nhau qua hợp đồng dịch vụ; không đọc hay ghi bảng của module khác; thông báo thay đổi bằng sự kiện mà không biết ai lắng nghe; không module nào gọi module tổng hợp màn hình hay xóa tài khoản; không có phụ thuộc vòng. Một bài kiểm thử tự động chặn mọi phụ thuộc vi phạm các luật này.

Cùng một chương trình chạy ở hai vai. Vai API phục vụ ứng dụng khách và Restate, không nạp mô hình nào. Vai AI chỉ phục vụ các mô hình chạy tại chỗ (chuyển giọng nói thành chữ, vector ảnh SigLIP 2 [13], cắt khung hình video). Trên cụm k3s, vai AI là một bản triển khai riêng để bộ nhớ và thời gian khởi động của mô hình không cản API; các module gọi module AI qua Restate nên không cần biết nó chạy ở đâu. Đây cũng là bằng chứng cụ thể rằng một module tách ra chạy riêng được mà không sửa nghiệp vụ.

=== Phối hợp giữa các module

Các module phối hợp theo ba cách, chọn theo mức nhất quán mà nghiệp vụ cần.

*Gọi đồng bộ qua hợp đồng dịch vụ.* Khi kết quả của module khác quyết định bước tiếp theo, module gọi thẳng hợp đồng của nó, ví dụ module trả giá gọi module tin đăng để giữ tin và gọi module vận chuyển để tạo vận đơn. Module vận chuyển cần đọc vài thông tin của đơn nhưng không phụ thuộc module trả giá: nó chỉ nêu điều cần đọc, và module trả giá cung cấp khi khởi động.

*Sự kiện qua transactional outbox.* Khi một module chỉ cần báo rằng dữ liệu của mình đã đổi, nó ghi sự kiện vào bảng sự kiện trong cùng database transaction với thay đổi [11]. Thay đổi và sự kiện vì thế cùng thành công hoặc cùng thất bại. Event bus trong máy chủ thức dậy sau mỗi lần commit và định kỳ mỗi giây, lấy các dòng đang chờ, gửi sang Restate với mã sự kiện làm idempotency key. Restate mở một lần gọi riêng cho từng module đăng ký và thử lại từng lần gọi cho tới khi thành công, nên một module lỗi không chặn module khác.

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

Sự kiện được giao ít nhất một lần, nên mọi bên nhận phải idempotent [7]. Thiết kế đạt điều này bằng hai quy tắc. Sự kiện mỏng, chỉ mang loại (như tin đã bán, phiên trả giá có bước mới) và mã của thứ đã đổi; bên nhận đọc trạng thái hiện tại qua hợp đồng của module nguồn, nên thứ tự, độ trễ hay giao trùng không đổi kết quả. Bên nhận nào ghi dữ liệu của mình thì lấy mã từ mã sự kiện, nên lần giao thứ hai không ghi thêm gì. Ví dụ, khi tin đăng bị ẩn, bán hay xóa, module trả giá rút giá đang mở và hủy đơn chờ tạo đơn trên tin đó; mỗi bước mới của phiên trả giá được module trò chuyện đổi thành tin nhắn hệ thống của hai bên, còn module thông báo đổi thành thông báo.

*Durable workflow trên Restate.* Ca nghiệp vụ có nhiều bước phải hoàn thành sau sự cố (yêu cầu COD, tạo vận đơn, xác nhận nhận hàng, đăng tin, đọc ảnh bằng AI) chạy như một durable workflow trên Restate [3][22]. Mỗi bước chỉ đọc, ghi kho hoặc gọi dịch vụ ngoài, và kết quả được ghi nhật ký; mọi quyết định nghiệp vụ nằm giữa các bước, trên giá trị nhật ký đã giữ, nên khi chạy lại sau sự cố hệ thống ra đúng quyết định cũ. Bước nào thất bại vì lý do nghiệp vụ thì quy trình bù lại các bước đã làm theo tinh thần Saga [6]: hãng từ chối vận đơn thì tin đăng được trả lại; đơn bị hủy đúng lúc vận đơn vừa tạo thì vận đơn bị hủy trên hãng. Các thời hạn của đơn (người bán gửi hàng, hãng lấy hàng, tự hoàn tất) là lời gọi Restate hẹn giờ, đọc lại đơn khi tới hạn và không làm gì nếu đơn đã đi tiếp. Thao tác chỉ đọc hoặc ghi một lần thì chạy thẳng, không qua Restate.

== Thiết kế các module nghiệp vụ

Mục này trình bày quy tắc và cách xử lý của từng module nghiệp vụ, nối tiếp kiến trúc ở trên. Chương 4 chỉ còn phần hiện thực và triển khai.

=== Tài khoản và định danh

Người dùng đăng nhập, hoặc tự đăng ký ở lần đầu, bằng một trong ba bằng chứng: token Firebase chứng minh số điện thoại, token Google chứng minh email, hoặc mã OTP sáu chữ số máy chủ gửi qua email. Phần HTTP kiểm token và chỉ chuyển địa chỉ đã chứng minh vào luồng Restate, vì nhật ký của Restate đọc được qua API quản trị. Phiên đăng nhập gồm access token JWT ngắn hạn, kiểm mà không cần đọc cơ sở dữ liệu, và refresh token chỉ lưu dạng băm, đổi mới mỗi lần dùng; một refresh token cũ bị dùng lại làm thu hồi cả phiên. Mã OTP có hạn mức gửi và số lần đoán, và câu trả lời như nhau dù email đã có tài khoản hay chưa.

Đăng tin, mở trả giá, mở cuộc trò chuyện, nhờ AI đọc tin và mua gói đẩy tin đều đòi tài khoản có số điện thoại (BR-ACC-03); không có bước xác minh danh tính riêng vì hãng vận chuyển đã xác minh người bán khi mở tài khoản cho họ. Khi xóa tài khoản, tài khoản đang có đơn COD mở hoặc đang bị tạm khóa thì không xóa được; khi xóa, dòng tài khoản ở lại làm bia mộ không tên, hệ thống phát sự kiện tài khoản đã xóa, và mỗi module tự dọn dữ liệu của mình. Nhân viên đăng nhập trang điều hành bằng một luồng riêng có mã TOTP.

=== Tin đăng và AI điền tin

Bản nháp tin đăng lưu trên máy chủ để các thiết bị khác của người bán cùng thấy, sống 30 ngày kể từ lần ghi cuối. Đăng tin là một durable workflow: kiểm tài khoản, số điện thoại, hạn mức tin đang hoạt động và các trường bắt buộc (giá, ảnh, thông số của danh mục con), lưu tin ở trạng thái đang xử lý, gắn ảnh, rồi chờ xử lý xong từng ảnh mới chuyển sang đang bán hoặc bị từ chối. Một khóa theo người bán ngăn hai lần đăng cùng lúc cùng chiếm chỗ cuối của hạn mức. Tin đăng không khai vết hay lỗi của món hàng (BR-LST-01); tình trạng, thông số và ảnh mô tả món hàng, còn người mua xem tận tay khi đồng kiểm.

Mỗi danh mục con khai các thông số bắt buộc. Vị trí của tin là phường/xã theo địa giới sau sắp xếp năm 2025; tọa độ GPS người bán gửi bị làm nhòe ngay rồi mới lưu. Module giao dịch giữ chỗ tin cho một đơn khi hàng đang đi, và bán tin khi đơn hoàn tất; nhân viên có thể ẩn và giữ một tin vi phạm. Mỗi thay đổi phát một sự kiện (tin được đăng, tin đã bán...), để tìm kiếm, thông báo và việc báo công cụ tìm kiếm phản ứng mà module tin đăng không cần biết ai nghe.

Người bán quay một video ngắn hoặc chụp một ảnh, ứng dụng gửi lên và nhận ngay trạng thái đang đọc; một luồng Restate làm phần còn lại. Với video, module AI chọn vài khung hình sắc nét và chuyển lời nói thành chữ, trừ khi điện thoại đã gửi sẵn bản chép lời; mô hình ngôn ngữ nhận các khung hình và lời nói rồi trả tiêu đề, mô tả và việc có món hàng hay không. Chữ hiện dần trên ứng dụng qua Server-Sent Events. Danh mục được đoán bằng vector của tiêu đề và mô tả. Mỗi bước mô hình được thử lại trong thời hạn; mô tả chỉ nói lại điều người bán đã nói hoặc ảnh cho thấy, không tự thêm nhãn hiệu.

Kết quả chỉ là bản nháp: người bán kiểm tra rồi đăng bằng luồng đăng tin thường, nên AI không bao giờ tự đăng tin. Bước định giá là chức năng riêng: máy chủ lấy các tin giống nhất theo vector văn bản và ảnh, cùng danh mục và tình trạng, đã bán gần đây hoặc đang bán, rồi tính khoảng giá theo tứ phân vị, trong đó tin đã bán nặng gấp đôi. Người bán đang có tin trên Chợ Tốt có thể liên kết trang cá nhân và mang tin sang; mô hình điền phần còn thiếu cho từng tin nhập.

=== Trao đổi và trả giá

Hai người dùng có đúng một cuộc trò chuyện, dùng chung cho mọi tin đăng và phiên trả giá giữa họ. Mỗi lần gửi tin nhắn là một durable workflow giữ idempotency key, nên một lần bấm gửi lại chỉ tạo một tin nhắn. Khi tin nhắn được gửi, cùng một database transaction dời tin nhắn cuối của cuộc trò chuyện, ghi sự kiện tin nhắn mới và ghi cập nhật vào luồng WebSocket của hai bên. Mỗi lượt trả giá và mỗi bước của đơn COD được module trò chuyện đọc từ sự kiện của giao dịch và chèn thành tin nhắn hệ thống, nên cuộc trò chuyện kể lại cả phiên trả giá.

Một người mua có một phiên trả giá trên một tin đăng; phiên giữ tối đa một mức giá đang mở, là giá đề nghị của người mua hoặc phản giá của người bán. Số tiền là bội của 1.000 đồng, giá đề nghị ít nhất bằng nửa giá niêm yết; phạm vi hợp lệ do máy chủ tính và gửi kèm để quy tắc chỉ nằm ở một chỗ. Chấp nhận giá và yêu cầu COD mang theo mức giá người dùng đã thấy; giá đã đổi thì máy chủ từ chối. Hai người thao tác cùng lúc thì lần lưu thua bị từ chối và ứng dụng đọc lại phiên (NFR-CONC-01). Khi tin bị sửa giá, ẩn, bán hay xóa, một tiến trình nền cập nhật các phiên trả giá trên tin đó.

=== Đơn COD và hãng vận chuyển

Đơn COD đi qua các trạng thái chờ tạo đơn, đã gửi, hoàn tất, giao không thành và đã hủy. Người mua yêu cầu COD với mức giá đã thấy và một địa chỉ trong sổ địa chỉ; đơn chép lại địa chỉ, và mỗi người mua có tối đa 3 đơn đang mở, đếm dưới khóa trên người mua để hai yêu cầu cùng lúc không cùng lọt qua (BR-DEAL-06). Người bán có 3 ngày để tạo vận đơn, hãng có 3 ngày để lấy hàng, và 3 ngày sau khi hãng báo đã giao mà người mua chưa xác nhận thì hệ thống tự hoàn tất đơn. Sau khi gửi hàng, người bán không còn thao tác nào trên đơn: chỉ báo cáo của hãng và người mua làm đơn đổi trạng thái.

Nền tảng không giữ tiền (BR-DEAL-05). Vận đơn thu hộ đúng giá món hàng, người nhận trả phí vận chuyển, và ở GHN vận đơn được đánh dấu cho xem hàng không thử (BR-DEAL-02). Hãng thu tiền của người mua và trả thẳng cho người bán. Người mua từ chối tại cửa thì hãng hoàn hàng, đơn thành giao không thành và tin mở bán lại; hãng làm mất hàng thì đơn giao không thành, không tính vào số liệu của bên nào, và tin chuyển sang ẩn.

Mỗi người bán liên kết tài khoản sẵn có của mình ở GHTK hoặc GHN, mỗi hãng một tài khoản: GHTK bằng email và mật khẩu, đổi ngay lấy token của cửa hàng; GHN bằng token kèm mã cửa hàng, hoặc bằng số điện thoại và mã OTP qua API đối tác, khi đó hệ thống làm nhân viên của cửa hàng GHN [17][18].

Báo cáo của hãng về theo hai đường (FR-DEAL-04). Webhook có bí mật trong đường dẫn và luôn báo đã nhận khi bí mật đúng để hãng không gửi lại vô hạn. Bên cạnh đó, máy chủ hỏi hãng định kỳ khi đơn đang gửi. Mọi sự kiện hãng báo được lưu theo mã vận đơn và lọc trùng dưới khóa của kiện hàng, rồi mỗi trạng thái riêng của hãng được ánh xạ về năm trạng thái vận chuyển chung: chờ lấy, đang giao, đã giao, giao không thành và thất lạc.

Đơn đã gửi chỉ còn đổi trạng thái theo báo cáo của hãng và thao tác của người mua. Báo đã giao bật hẹn giờ tự hoàn tất; báo hoàn hàng làm đơn giao không thành và trả tin về đang bán; hàng nằm ở trạng thái đang giao quá 30 ngày thì hệ thống hỏi lại hãng để phát hiện thất lạc. Mỗi hẹn giờ khi chạy đọc lại đơn và không làm gì nếu đơn đã sang bước khác. Trình tự tạo vận đơn trình bày ở @c3-seq-ship.

=== Uy tín, đánh giá và cảnh báo lừa đảo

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

Cảnh báo lừa đảo bảo vệ người dùng ngay trong cuộc trò chuyện, trước khi tiền rời khỏi tay họ. Sau mỗi tin nhắn có chữ trong cuộc trò chuyện giữa hai người, module uy tín chạy một lượt kiểm tra trên các tin nhắn gần nhất; các lượt của cùng một cuộc trò chuyện chạy lần lượt và có hạn mức mỗi ngày. Trước khi mô hình đọc, số điện thoại, email, đường link, số tài khoản và số thẻ được thay bằng chỗ giữ, còn số tiền được giữ nguyên. Mô hình trả về các dấu hiệu cố định cho từng bên: đòi chuyển tiền trước, kéo ra ngoài ứng dụng, link đáng ngờ, xin mã OTP hay số thẻ, mạo danh, bằng chứng thanh toán giả, hối thúc. Hệ thống ghép thêm hai dấu hiệu tính từ dữ liệu: tài khoản dưới 7 ngày tuổi và giá thấp hơn trung vị của các tin tương tự ít nhất 30%. Cảnh báo chỉ được tạo khi có ít nhất một dấu hiệu từ tin nhắn (BR-TRS-06), rồi được đẩy qua WebSocket tới người bị nhắm; người bị nghi không bao giờ thấy cảnh báo về mình.

Lời giải thích trong cảnh báo do máy chủ viết sẵn chứ không do mô hình sinh. Người dùng bỏ qua được cảnh báo; nó chỉ quay lại khi có dấu hiệu mới. Hệ thống lưu mã tin nhắn và dấu hiệu chứ không lưu nội dung, và cảnh báo không kèm chế tài tự động nào. Báo cáo vi phạm về cùng một tài khoản gom thành một ca báo cáo; chỉ nhân viên quyết định ẩn tin hay tạm khóa tài khoản, và mọi thao tác ghi vào nhật ký kiểm toán trong cùng database transaction. Trang uy tín trên website minh họa ở @c4-anh-uy-tin.

=== Trợ lý AI của trang điều hành

Trợ lý AI của trang điều hành chạy trên den, một runtime riêng: máy chủ mở mỗi lượt hỏi và giao cho runtime, runtime gọi mô hình qua Bifrost theo vòng suy luận và hành động [14], và chạy lệnh của mô hình trong một sandbox. Trợ lý đọc và thao tác dữ liệu bằng một công cụ dòng lệnh; mỗi lời gọi được runtime chuyển ngược về máy chủ, và máy chủ chạy nó trên API của trang điều hành với token của lượt, dưới danh nghĩa nhân viên đã hỏi. Một lời gọi chỉ được phép khi agent giữ quyền tương ứng và vai trò của nhân viên cũng được dùng thao tác đó. Runtime không kết nối cơ sở dữ liệu, không giữ khóa, và chỉ ra Internet khi quản trị viên bật cho các tên miền được duyệt.

Trợ lý không tự thay đổi gì (BR-MOD-03). Mỗi thao tác ghi nó gọi, như tạm khóa tài khoản hay trả lời phiếu hỗ trợ, được lưu thành một yêu cầu phê duyệt hiện dạng thẻ trong cuộc trò chuyện (minh họa ở @c4-anh-tro-ly); khi nhân viên duyệt, máy chủ mới chạy yêu cầu dưới tên người duyệt và ghi vào nhật ký kiểm toán. Một lượt có hạn 60 giây; quá hạn thì dừng, giữ phần đã làm, và nhân viên bấm Tiếp tục. Kết quả chảy về trang điều hành qua Server-Sent Events, nên đóng trang không làm dừng lượt.

== Thiết kế dữ liệu

Mọi module dùng chung một cơ sở dữ liệu PostgreSQL (ParadeDB), nhưng mỗi bảng thuộc đúng một module và không module nào chạm vào bảng của module khác. Ranh giới dữ liệu vì thế vẫn giống như cơ sở dữ liệu riêng của từng dịch vụ; tách bảng của một module ra cơ sở dữ liệu khác là việc làm thêm nhưng không đổi nghiệp vụ. Ảnh, video và tệp nằm trong Garage, cơ sở dữ liệu chỉ giữ khóa đối tượng. @c3-erd trình bày các thực thể chính của luồng mua bán.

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

Một tài khoản đăng nhiều tin và liên kết tối đa một tài khoản ở mỗi hãng. Mỗi cặp người mua và tin đăng có một phiên trả giá trong cuộc trò chuyện của cặp người dùng đó; mỗi lượt trả giá và bước của đơn là một bước trả giá. Một phiên có thể qua nhiều đơn COD nhưng chỉ một đơn đang mở; đơn chép lại địa chỉ người nhận nên sửa sổ địa chỉ không đổi đơn cũ. Báo cáo vận đơn giữ theo mã vận đơn (nét đứt: liên kết logic, không phải khóa ngoại), vì báo cáo của hãng có thể tới trước khi đơn lưu mã. Mỗi đơn có tối đa hai đánh giá; mỗi gói đẩy tin ứng với một lần thanh toán.

Thiết kế dữ liệu theo bốn nguyên tắc. Thứ nhất, một database transaction chỉ bao một aggregate (một tài khoản, một tin đăng, một phiên trả giá), cùng sự kiện và dòng nhật ký kiểm toán của thay đổi đó. Thứ hai, mỗi dòng aggregate mang mã lần ghi; lần lưu chỉ thành công nếu dòng chưa bị người khác ghi, nên người ghi sau được báo dữ liệu đã đổi thay vì ghi đè (NFR-CONC-01) [8]; hạn mức trải trên nhiều dòng được đếm dưới một khóa theo tài khoản. Thứ ba, mọi dòng được tạo có idempotency key giữ bằng ràng buộc duy nhất, lấy từ idempotency key ứng dụng gửi kèm hoặc từ mã sinh ở bước trước của quy trình (NFR-IDEM-01). Thứ tư, quy tắc nào một dòng thể hiện được thì cũng là ràng buộc trong cơ sở dữ liệu.

== Thiết kế các luồng xử lý chính

=== Trạng thái của đơn COD và tin đăng

Đơn COD có năm trạng thái (@c3-don). Đơn hoàn tất làm phiên trả giá thành đã bán; đơn bị hủy hoặc giao không thành đưa phiên về trạng thái trả giá và bỏ giá đã chốt, để người mua có thể yêu cầu lại. Hàng bị hãng làm mất sau khi lấy là lỗi của hãng: đơn giao không thành nhưng không tính cho bên nào, không được đánh giá, và tin bị ẩn cho người bán tự hiện lại khi còn hàng.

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

Tin đăng có bảy trạng thái (@c3-tin). Tin mới đăng ở trạng thái đang xử lý cho tới khi mọi ảnh được xử lý xong. Trạng thái đang giữ chỗ chỉ do module trả giá đặt khi người bán gửi hàng; trong lúc đó người bán không sửa, ẩn hay xóa tin được. Nhân viên có thể ẩn và giữ một tin; người bán không tự hiện lại tin đang bị giữ. Mọi trạng thái trừ đang giữ chỗ đều có thể chuyển sang đã xóa; dòng dữ liệu vẫn còn để đơn và cuộc trò chuyện cũ hiện đúng ảnh bìa.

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

Tạo vận đơn là durable workflow có nhiều cách hỏng nhất, vì nó đổi trạng thái của ba module và gọi một dịch vụ ngoài (@c3-seq-ship). Ứng dụng gửi kèm một idempotency key; nếu khóa đã dùng thì máy chủ trả lại kết quả lần đầu mà không tạo thêm vận đơn. Mã đơn của hệ thống được dùng làm mã tham chiếu ở hãng, nên một lần tạo bị thử lại sau sự cố sẽ tìm thấy vận đơn đã có thay vì tạo vận đơn thứ hai [17][18].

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

Khi hãng từ chối, tin được trả lại và ứng dụng hiện lý do của hãng; khi lần lưu "đã gửi" thua một lần hủy đơn đồng thời, quy trình trả tin và hủy vận đơn vừa tạo trên hãng. Sau khi gửi, trạng thái vận đơn về hai đường: webhook của hãng và lần hỏi định kỳ mỗi 2 giờ. Cả hai cùng đi qua một điểm vào; báo cáo không mới hơn báo cáo đã lưu thì không đổi gì, nên webhook tới muộn không đè trạng thái mới hơn (NFR-IDEM-01).

=== Trình tự tìm kiếm bằng câu tự nhiên

Với người đã đăng nhập, câu tìm được mô hình ngôn ngữ đọc thành điều kiện có cấu trúc rồi chạy tìm kiếm lai trong một truy vấn (@c3-seq-search). Mô hình chỉ đọc câu, không hành động thay người dùng; mọi điều kiện nó đặt ra hiện thành chip người dùng tắt được (BR-DSC-01). Chip đẩy tin hợp ý lên trước chứ không loại tin; lọc cứng vẫn do bộ lọc bên cạnh đảm nhận.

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

Mô hình trả về tín hiệu chứ không trả trọng số: cụm từ, danh mục, giá, tình trạng, nơi chốn, độ mới, kèm một câu viết lại cho vector văn bản và một mô tả hình dáng cho vector ảnh; mỗi giá trị được đối chiếu với dữ liệu thật hoặc bị bỏ. Module tin đăng chạy tối đa bốn danh sách trong một truy vấn (BM25 [12], vector văn bản, vector ảnh [9], điểm cộng) rồi gộp bằng Reciprocal Rank Fusion có trọng số [5]. Mô hình lỗi hoặc chậm quá 4 giây thì tìm bằng từ của câu; mô hình nhúng lỗi thì bỏ danh sách vector tương ứng. Khách không qua mô hình mà tìm bằng BM25, để chi phí mô hình đi theo tài khoản. Chỉ mục giữ tiêu đề, mô tả và thông số hai lần, có dấu và bỏ dấu, nên "xe dap" vẫn tìm ra "Xe đạp". Cùng cơ chế phục vụ tìm bằng ảnh (chỉ danh sách vector ảnh) và xem tin tương tự.
