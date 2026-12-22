// ============================================================
//  BÁO CÁO TÓM TẮT ĐỒ ÁN TỐT NGHIỆP (toàn văn) — Mẫu 11 của khoa.
//  Khoảng 8 trang, viết cho người đọc cần cái nhìn tổng quan.
//  Nộp 03 bản cho Hội đồng trong ngày bảo vệ.
//  Biên dịch: make tom-tat   (Makefile ở thư mục typst/)
// ============================================================
#import "../common/tokens.typ": *
#import "../common/info.typ" as info

#set document(title: "Báo cáo tóm tắt đồ án tốt nghiệp")
#set page(
  paper: "a4",
  margin: (top: 2.2cm, bottom: 2cm, left: 3cm, right: 2cm),
  numbering: "1",
  header: context {
    set text(font: font-quyen, size: 10pt)
    grid(columns: (1fr, auto), [Đồ án tốt nghiệp Đại học], [Báo cáo tóm tắt])
  },
  footer: context {
    set text(font: font-quyen, size: 10pt)
    grid(columns: (1fr, auto), column-gutter: 1em, [#info.nhom], counter(page).display())
  },
)
#set text(font: font-quyen, size: 13pt, lang: "vi")
#set par(justify: true, leading: 0.7em, spacing: 0.8em, first-line-indent: (amount: 1cm, all: true))
#set list(indent: 0.6em, body-indent: 0.5em, spacing: 0.6em)
#show figure: set block(above: 1.1em, below: 1.1em)
#show figure.caption: set text(size: 11pt, style: "italic")
#set table(stroke: 0.6pt + luma(140), inset: (x: 6pt, y: 5pt))
#show table: set par(justify: false, first-line-indent: 0pt)
#show table: set text(size: 11pt)
#show table.cell.where(y: 0): set text(weight: "bold")

// Mục 1–6 của mẫu và mục con 4.1, 5.2…
#let muc(n, body) = block(above: 1.3em, below: 0.7em, sticky: true, text(weight: "bold")[#n. #body])
#let muc-con(n, body) = block(above: 1em, below: 0.6em, sticky: true, text(weight: "bold", style: "italic")[#n. #body])
#let hoa-dau(s) = s.split(" ").map(w => upper(w.first()) + lower(w.slice(w.first().len()))).join(" ")
#let khong-thut(body) = { set par(first-line-indent: 0pt); body }

#align(center, text(size: 14pt, weight: "bold")[BÁO CÁO TÓM TẮT ĐỒ ÁN TỐT NGHIỆP])
#v(0.4em)

#muc(1)[Tên đồ án tốt nghiệp:]
#khong-thut[#info.de-tai.]

#muc(2)[Nhóm sinh viên:]
#grid(
  columns: (auto, 1fr, auto, 1fr), column-gutter: 6pt, row-gutter: 8pt,
  ..info.sinh-vien.map(((ten, mssv)) => (
    [- Mã sinh viên:], [#mssv], [- Họ và tên:], [#hoa-dau(ten)],
    [], [Lớp: #info.lop], [], [],
  )).flatten(),
)

#muc(3)[Giáo viên hướng dẫn:]
#khong-thut[ThS. #hoa-dau(info.gvhd.slice("ThS. ".len())).]

// ------------------------------------------------------------
#muc(4)[Mục tiêu của đồ án tốt nghiệp:]

#muc-con("4.1")[Bối cảnh và lý do chọn đề tài]

Mua bán đồ đã qua sử dụng giữa các cá nhân trên mạng ngày càng phổ biến: người bán tận dụng được giá trị còn lại của món đồ không dùng nữa, người mua có hàng với giá hợp lý. Tuy vậy, giao dịch này vẫn dựa nhiều vào lời hứa giữa những người không quen biết. Người mua thường phải chuyển khoản trước, còn khi hàng không đúng mô tả thì không có quy tắc chung nào để dựa vào. Mỗi món đồ cũ lại khác nhau về tình trạng, phụ kiện, lịch sử sửa chữa, nên người mua cần nhiều thông tin hơn hẳn so với mua hàng mới.

Các nền tảng hiện nay giải quyết bài toán niềm tin theo hai hướng. Các trang rao vặt như Chợ Tốt hay Facebook Marketplace để hai bên tự lo giao nhận và thanh toán, nên người dùng tự chịu rủi ro lừa đảo. Các sàn thương mại điện tử như Shopee giữ tiền của người mua đến khi nhận hàng và tự phân xử khiếu nại; cách này tạo được niềm tin nhưng đòi hỏi giấy phép trung gian thanh toán và một bộ phận xử lý khiếu nại lớn.

Đề tài chọn một hướng ở giữa: để hãng vận chuyển làm trung gian thông qua hình thức giao hàng thu tiền hộ (COD – Cash on Delivery) có đồng kiểm, tức người mua được xem hàng trước khi trả tiền. Hệ thống không giữ tiền, không phân xử, chỉ ghi nhận diễn biến giao dịch và giúp hai bên tìm thấy nhau. @tt-so-sanh tóm tắt sự khác biệt.

#figure(
  table(
    columns: (2.6cm, 1fr, 1fr, 1.2fr),
    align: left + horizon,
    table.header([Tiêu chí], [Trang rao vặt], [Sàn thương mại điện tử], [Hệ thống của đề tài]),
    [Giao nhận, thanh toán], [Hai bên tự thỏa thuận], [Sàn giữ tiền đến khi nhận hàng], [COD đồng kiểm qua hãng vận chuyển, hệ thống không giữ tiền],
    [Khi hàng không đúng], [Người dùng tự giải quyết], [Sàn xét trả hàng, hoàn tiền], [Người mua từ chối nhận ngay khi kiểm hàng],
    [Uy tín], [Đánh giá đơn giản], [Đánh giá sản phẩm, gian hàng], [Số liệu hoạt động thực tế, đánh giá hai chiều],
    [Nguồn thu], [Dịch vụ tin nổi bật], [Phí trên mỗi đơn], [Chỉ thu phí đẩy tin],
  ),
  caption: [So sánh hướng tiếp cận của đề tài với các nền tảng hiện có],
) <tt-so-sanh>

#muc-con("4.2")[Mục tiêu cụ thể]

Mục tiêu tổng quát là xây dựng một hệ thống mua bán giữa các cá nhân (C2C – Consumer to Consumer) cho cả hàng mới và hàng đã qua sử dụng, kết hợp giao dịch COD có đồng kiểm với các chức năng hỗ trợ bằng trí tuệ nhân tạo (AI). Cụ thể:

- Tổ chức giao dịch COD đồng kiểm trên tài khoản Giao Hàng Tiết Kiệm (GHTK) hoặc Giao Hàng Nhanh (GHN) của chính người bán.
- Xây dựng cơ chế uy tín dựa trên số liệu quan sát được và nguồn thu từ phí đẩy tin.
- Ứng dụng AI vào những chỗ người dùng mất nhiều công nhất: viết tin đăng, tìm hàng, nhận biết lừa đảo, và hỗ trợ nhân viên tra cứu hồ sơ.
- Tổ chức máy chủ theo từng mảng nghiệp vụ để dễ phát triển, chịu được sự cố và có thể tách thành các dịch vụ riêng (microservice) khi cần.
- Xây dựng ứng dụng Android, website cho người mua và người bán, cùng trang điều hành cho nhân viên; triển khai và kiểm chứng hệ thống bằng các kịch bản sử dụng thực tế.

#muc-con("4.3")[Phạm vi]

Hệ thống phục vụ sáu nhóm tác nhân: khách, người mua, người bán, hãng vận chuyển, điều phối viên và quản trị viên. Nằm ngoài phạm vi là việc giữ tiền, ví điện tử, hoàn tiền hàng, phân xử tranh chấp, ứng dụng iOS và việc ký hợp đồng thật với hãng vận chuyển. Khi chưa có hợp đồng, việc kết nối hãng vận chuyển và cổng thanh toán được kiểm chứng bằng bản giả lập dựng đúng theo tài liệu kỹ thuật của từng bên.

#muc-con("4.4")[Cách thực hiện]

Nhóm bắt đầu bằng việc khảo sát cách người dùng đang mua bán trên các nền tảng hiện có và những rủi ro họ thường gặp, đồng thời tìm hiểu quy định pháp luật về thương mại điện tử và tài liệu kỹ thuật của hai hãng vận chuyển. Từ đó, nhóm mô hình hóa nghiệp vụ bằng các sơ đồ UML (ngôn ngữ mô hình hóa thống nhất) và ghi lại các quy tắc nghiệp vụ thành một danh mục thống nhất giữa báo cáo, tài liệu và mã nguồn.

Trước khi lập trình, giao diện được vẽ bản mẫu cho từng màn hình, còn giao tiếp giữa máy chủ và các ứng dụng được đặc tả trước để ba ứng dụng phát triển song song trên cùng một "hợp đồng". Cuối cùng, hệ thống được kiểm chứng bằng các kịch bản sử dụng thực tế và bài kiểm thử tải.

// ------------------------------------------------------------
#muc(5)[Kết quả đã thực hiện được:]

#muc-con("5.1")[Mô hình mua bán]

Một giao dịch đi qua các bước trong @tt-luong. Người bán đăng tin, người mua tìm thấy và nhắn tin, hai bên trả giá ngay trong cuộc trò chuyện. Khi đồng ý giá, đơn COD được tạo với địa chỉ của người mua. Người bán có 3 ngày để gửi hàng qua tài khoản GHTK hoặc GHN của mình. Nhân viên giao hàng đến tận cửa, người mua kiểm tra hàng: đúng thì trả tiền và nhận, không đúng thì từ chối và hàng được hoàn về người bán. Tiền hàng do hãng vận chuyển chuyển thẳng cho người bán, không đi qua hệ thống. Sau giao dịch, hai bên đánh giá lẫn nhau.

#fig(
  [Các bước của một giao dịch],
  spacing: (9mm, 6mm),
  np((0, 0), [Người bán \ đăng tin], name: <a>),
  np((1, 0), [Người mua \ tìm kiếm], name: <b>),
  np((2, 0), [Trò chuyện, \ trả giá], name: <c>),
  np((3, 0), [Tạo \ đơn COD], name: <d>),
  np((4, 0), [Hãng giao, \ đồng kiểm], name: <e>),
  np((5, 0), [Đánh giá \ hai chiều], name: <f>),
  edge(<a>, <b>, "-|>"), edge(<b>, <c>, "-|>"), edge(<c>, <d>, "-|>"),
  edge(<d>, <e>, "-|>"), edge(<e>, <f>, "-|>"),
) <tt-luong>

Vì hệ thống không giữ tiền và không phân xử, uy tín của mỗi người được thể hiện bằng các con số có thật thay vì một điểm tổng hợp: số sao khi bán và khi mua, số món đã bán, tỉ lệ và thời gian trả lời tin nhắn, số đơn giao không thành, số điện thoại đã xác minh hay chưa. Đánh giá được ẩn đến khi cả hai bên cùng gửi để không ai đánh giá trả đũa. Mọi tài khoản dùng chung một hạn mức, ví dụ mỗi người mua có tối đa 3 đơn đang mở, để người bán không phải chịu phí ship hai chiều quá nhiều lần khi gặp người mua bỏ hàng.

Nguồn thu duy nhất của nền tảng là phí đẩy tin: người bán mua gói theo tháng hoặc lượt lẻ để đưa tin lên đầu danh sách, thanh toán qua cổng SePay. Nhân viên không xử lý từng vụ giữa người mua và người bán, chỉ can thiệp khi có hàng cấm, hàng giả, lừa đảo có tổ chức, yêu cầu của cơ quan chức năng hoặc phiếu hỗ trợ.

#anh-mobile(
  [Một số màn hình mua bán trên ứng dụng Android],
  ("home.png", "chat-offering.png", "order-ship-to-create.png"),
  nhan: ("Trang chủ", "Trả giá trong trò chuyện", "Người bán tạo vận đơn"),
  cao: 8.6cm,
) <tt-mua-ban>

#muc-con("5.2")[AI hỗ trợ người dùng và nhân viên]

AI được đặt ở bốn chỗ, mỗi chỗ giải quyết một việc cụ thể:

- *Viết tin đăng:* người bán chỉ cần chụp vài tấm ảnh hoặc quay một đoạn video, AI nhận ra món hàng và điền sẵn tên, mô tả, danh mục, tình trạng. Người bán xem lại và sửa trước khi đăng.
- *Tìm kiếm bằng câu tự nhiên và bằng ảnh:* người mua gõ như nói chuyện, ví dụ "xe đạp thể thao cũ dưới 5 triệu", hoặc chụp một tấm ảnh món đồ muốn tìm. Hệ thống hiểu được cả câu viết tắt, sai chính tả, không dấu.
- *Cảnh báo lừa đảo:* khi tin nhắn có dấu hiệu như đòi chuyển cọc trước, kéo ra ngoài ứng dụng, gửi đường link lạ hay xin mã OTP, người nhận thấy một cảnh báo kèm giải thích. Hệ thống chỉ cảnh báo, không tự khóa tài khoản.
- *Trợ lý cho nhân viên:* trên trang điều hành, nhân viên hỏi trợ lý để tra cứu tài khoản, tin đăng, đơn hàng, lịch sử trò chuyện liên quan đến một phiếu hỗ trợ hay báo cáo vi phạm. Trợ lý chỉ được đề xuất; mọi thay đổi dữ liệu như ẩn tin hay tạm khóa tài khoản đều chờ nhân viên có quyền bấm duyệt.

Khi dịch vụ AI gặp lỗi hoặc hết ngân sách, các chức năng chính vẫn chạy: tìm kiếm dùng nguyên văn câu của người dùng, tin đăng vẫn đăng được bằng tay. Chi phí gọi mô hình được giới hạn theo từng mục đích sử dụng và theo số lượt mỗi ngày của từng người.

#anh-mobile(
  [Các chức năng AI trên ứng dụng Android],
  ("sell-video-filled.png", "results.png", "chat-scam.png"),
  nhan: ("AI điền tin từ ảnh", "Tìm bằng câu tự nhiên", "Cảnh báo lừa đảo"),
  cao: 8.6cm,
) <tt-ai>

#muc-con("5.3")[Kiến trúc hệ thống]

@tt-kien-truc là bức tranh tổng thể. Ba ứng dụng (Android, website, trang điều hành) cùng nói chuyện với một máy chủ chung qua một bộ giao diện lập trình (API) được đặc tả trước. Bên trong máy chủ, mỗi mảng nghiệp vụ như tài khoản, tin đăng, trò chuyện, đơn hàng, vận chuyển, uy tín là một module riêng, giữ dữ liệu riêng và chỉ trao đổi với module khác qua những "hợp đồng" đã định. Nhờ vậy, khi cần, một module có thể tách ra chạy thành dịch vụ độc lập mà không phải viết lại nghiệp vụ. Đồ án đã làm điều này với module AI: phần chạy mô hình cần nhiều bộ nhớ được tách thành một dịch vụ riêng trên cụm máy chủ.

#figure(
  assets("figs/kien-truc.svg", width: 100%),
  caption: [Kiến trúc tổng thể của hệ thống],
  kind: image,
) <tt-kien-truc>

Những việc gồm nhiều bước, như tạo đơn rồi tạo vận đơn ở hãng, hay nhận thanh toán rồi kích hoạt gói đẩy tin, được ghi lại từng bước. Nếu máy chủ gặp sự cố giữa chừng, việc đó tự chạy tiếp từ bước dở dang chứ không làm lại từ đầu, và không tạo ra đơn hay vận đơn trùng. Khi người dùng mạng yếu bấm gửi hai lần, hệ thống cũng nhận ra và chỉ xử lý một lần. Các thay đổi như tin nhắn mới hay trạng thái đơn được đẩy ngay tới ứng dụng đang mở.

#muc-con("5.4")[Sản phẩm đã hoàn thiện]

- *Ứng dụng Android* cho người mua và người bán, chạy từ Android 12 trở lên, có giao diện tối.
- *Website* với đầy đủ các bước mua bán như trên ứng dụng; trang tin đăng được tối ưu để xuất hiện trên công cụ tìm kiếm.
- *Trang điều hành* cho điều phối viên và quản trị viên: xử lý phiếu hỗ trợ, báo cáo vi phạm, tài khoản, xem nhật ký thao tác và cài đặt AI.
- Cả ba ứng dụng có tiếng Việt và tiếng Anh. Hệ thống còn có trang tài liệu mô tả toàn bộ luồng nghiệp vụ.

#figure(
  assets("web/home.png", width: 92%),
  caption: [Trang chủ của website],
  kind: image,
) <tt-web>

#figure(
  assets("console/agent-turn.png", width: 100%),
  caption: [Trợ lý AI trên trang điều hành: đề xuất ẩn tin đang chờ nhân viên duyệt],
  kind: image,
) <tt-tro-ly>

#muc-con("5.5")[Triển khai và kiểm thử]

Hệ thống chạy được theo hai cách từ cùng một cấu hình: gọn trên một máy để phát triển, và trên một cụm máy chủ Kubernetes với hai môi trường thử nghiệm và chính thức tách biệt. Mỗi lần cập nhật mã, hệ thống tự kiểm tra rồi tự đưa bản mới lên môi trường thử nghiệm. Nhật ký, lỗi và số đo hiệu năng được gom về một chỗ, nên từ một lỗi người dùng báo có thể lần ra ngay yêu cầu gây lỗi.

Về kiểm thử, nhóm kiểm tra theo vòng đời của một giao dịch, từ đăng ký, đăng tin, tìm kiếm, trả giá, tạo đơn, giao hàng đến đánh giá, cùng các tình huống dễ sai như gửi trùng yêu cầu, hai người thao tác cùng lúc, hãng vận chuyển báo trạng thái trùng hoặc trễ. Tất cả các kịch bản trọng tâm đều đạt. Ở bài kiểm thử tải, hệ thống phục vụ đồng thời tới 787 người dùng ảo, gấp 2,5 lần mức cao điểm dự kiến, với 42.819 yêu cầu không có yêu cầu nào lỗi; 95% yêu cầu được trả lời trong khoảng 100 mili giây và máy chủ vẫn chưa đến giới hạn tải.

// ------------------------------------------------------------
#muc(6)[Kết luận – Hướng phát triển của đồ án:]

#muc-con("6.1")[Kết luận]

Đồ án đã xây dựng được một hệ thống mua bán giữa các cá nhân hoàn chỉnh trên ba nền tảng, đi trọn từ lúc đăng tin đến lúc đánh giá sau giao dịch. Kết quả cho thấy giao dịch giữa người lạ có thể dựa vào việc kiểm hàng trước khi trả tiền và uy tín đo bằng số liệu thật, thay vì để nền tảng giữ tiền. Cách làm này giúp nền tảng gọn nhẹ về pháp lý và vận hành, trong khi người mua vẫn được bảo vệ ở thời điểm quan trọng nhất là lúc nhận hàng.

Về kỹ thuật, việc chia máy chủ theo mảng nghiệp vụ và ghi lại từng bước của các quy trình giúp hệ thống chịu được sự cố và sẵn sàng tách dịch vụ khi lượng người dùng tăng. AI được dùng ở những chỗ đem lại lợi ích rõ ràng cho người dùng, còn các quyết định ảnh hưởng đến tài khoản của người khác luôn do con người duyệt.

#muc-con("6.2")[Hạn chế]

- Kết nối với hãng vận chuyển và cổng thanh toán mới được kiểm chứng trên bản giả lập theo tài liệu của từng bên, chưa vận hành với hệ thống thật.
- Chưa có ứng dụng iOS; mới hỗ trợ hai hãng vận chuyển GHTK và GHN.
- Mỗi tin nhắn và mỗi lượt tìm kiếm mới đều phát sinh chi phí gọi mô hình AI; ngân sách mới chia theo mục đích, chưa theo từng người dùng.
- Cảnh báo lừa đảo dùng mô hình ngôn ngữ đa năng, chưa có mô hình được huấn luyện riêng cho dữ liệu của hệ thống.

#muc-con("6.3")[Hướng phát triển]

- Ký hợp đồng và vận hành với hệ thống thật của hãng vận chuyển, mở rộng thêm hãng.
- Phát triển ứng dụng iOS và thêm các gói dịch vụ cho người bán.
- Tách các phần chịu tải lớn như tìm kiếm và trò chuyện thời gian thực thành dịch vụ riêng khi lượng người dùng tăng.
- Dùng dữ liệu cảnh báo và báo cáo vi phạm đã tích lũy để huấn luyện mô hình nhận diện lừa đảo riêng, vừa chính xác hơn vừa giảm chi phí.
