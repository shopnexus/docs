#import "../../common/tokens.typ": *
#import "../../common/req.typ": *

= PHÂN TÍCH YÊU CẦU

// Các bước của luồng trong bảng đặc tả: cột số thứ tự canh sát, nội dung thụt treo.
#let buoc(..xs) = grid(
  columns: (auto, 1fr), column-gutter: 4pt, row-gutter: 5pt,
  ..xs.pos().enumerate().map(((i, x)) => ([#(i + 1).], x)).flatten(),
)
#let nhanh(..xs) = grid(
  columns: (auto, 1fr), column-gutter: 4pt, row-gutter: 5pt,
  ..xs.pos().chunks(2).map(((m, x)) => ([#m.], x)).flatten(),
)
#let elabel(body) = box(fill: white, inset: (x: 2pt, y: 1pt), text(size: 8pt, body))
#let lane-v = (paint: luma(60%), thickness: 0.6pt, dash: "dashed")
#let lane-h = (paint: luma(75%), thickness: 0.5pt)
// Số mục còn dùng trong registry, để văn bản không lệch bảng.
#let _n(xs) = str(xs.filter(x => x.at("status", default: "") != "retired").len())
#let n-uc = _n(req.uc.filter(u => not u.id.starts-with("UC-SHR")))
#let n-br = _n(req.br)
#let n-fr = _n(req.fr)
#let n-nfr = _n(req.nfr)

== Tác nhân và ngữ cảnh hệ thống

Hệ thống có bốn loại tác nhân người. Khách là người chưa đăng nhập, chỉ xem và tìm kiếm; mọi thao tác thay đổi dữ liệu đều đòi đăng nhập. Người dùng sở hữu một tài khoản vừa mua vừa bán, hệ thống không có vai trò người bán riêng; tùy ngữ cảnh, người dùng được gọi là Người mua hoặc Người bán. Điều phối viên và Quản trị viên là nhân viên, dùng tài khoản riêng tách khỏi tài khoản người dùng và đăng nhập trang điều hành bằng email, mật khẩu và mã TOTP (UC-MOD-10). Quản trị viên làm được mọi việc của điều phối viên, thêm phần cài đặt AI và các câu hỏi về tình trạng hệ thống; quản trị viên chỉ được tạo bằng công cụ dòng lệnh của máy chủ, trang điều hành chỉ quản lý điều phối viên (BR-MOD-04).

Phía hệ thống ngoài có bảy nhóm: GHTK và GHN tạo, hủy vận đơn, báo phí và báo trạng thái giao hàng trên tài khoản hãng của chính người bán [17], [18]; dịch vụ xác thực số điện thoại (Firebase) và tài khoản Google; dịch vụ gửi email mã OTP; dịch vụ AI gồm mô hình ngôn ngữ lớn (LLM) và mô hình nhúng văn bản, mọi lời gọi đều đi qua cổng AI của hệ thống (ADR-0004); dịch vụ đẩy thông báo tới điện thoại và trình duyệt; Chợ Tốt, nơi người bán liên kết trang cá nhân và mang tin đang có sang (UC-LST-04); cổng thanh toán VNPay, nơi người bán trả phí đẩy tin (UC-LST-03). Ngoài ra còn tác nhân thời gian bên trong hệ thống: các thời hạn 3 ngày của đơn COD, thời hạn 30 ngày theo dõi vận đơn sau khi lấy hàng, lượt hỏi lại hãng mỗi 2 giờ, lượt quét theo dõi tìm kiếm mỗi 30 phút và lượt đưa tin được đẩy lên đầu mỗi 24 giờ.

Hình 3.1 đặt hệ thống ở giữa và chỉ vẽ những gì đi qua đường biên của nó. Tiền của giao dịch mua bán không đi qua hệ thống: tiền hàng và phí vận chuyển đi từ người mua sang shipper tại cửa, từ shipper về hãng, rồi từ hãng vào tài khoản ngân hàng người bán đã khai với hãng; hệ thống chỉ nhận về trạng thái vận đơn. Đây là ràng buộc BR-DEAL-01 nhìn từ ngoài vào: hệ thống không có ví, không có số dư, không giữ và không hoàn khoản tiền nào của giao dịch. Khoản tiền duy nhất đi qua đường biên là phí đẩy tin người bán trả cho nền tảng qua VNPay, trả theo từng lần mua và không hoàn (ADR-0006, BR-LST-07); hệ thống chỉ ghi một lần thanh toán là đã trả khi VNPay báo kết quả có chữ ký đúng (NFR-SEC-02).

#fig(
  [Sơ đồ ngữ cảnh hệ thống],
  spacing: (30mm, 7.5mm),

  node(enclose: ((1, 0), (1, 6)), align(center + horizon, stack(spacing: 6pt,
      text(size: 13pt, weight: 700)[Hệ thống],
      text(size: 8pt)[ứng dụng Android\ và website\ cho người dùng;\ trang điều hành\ cho nhân viên])),
    fill: rgb("#E4E4E4"), stroke: 1pt + ink, corner-radius: 5pt, width: 40mm, name: <sys>),

  nt((0, 0), [Khách]),
  nt((0, 2), [Người dùng\ (mua và bán)]),
  nt((0, 4), [Điều phối viên]),
  nt((0, 6), [Quản trị viên]),

  np((2, 0), [GHTK / GHN]),
  np((2, 1), [Xác thực số\ điện thoại, Google]),
  np((2, 2), [Gửi email]),
  np((2, 3), [Dịch vụ AI\ (LLM, nhúng)]),
  np((2, 4), [Dịch vụ đẩy\ thông báo]),
  np((2, 5), [Chợ Tốt]),
  np((2, 6), [Cổng thanh\ toán VNPay]),

  edge((0, 0), (1, 0), "-|>", snap-to: (auto, <sys>), elabel[xem, tìm kiếm]),
  edge((0, 2), (1, 2), "<|-|>", snap-to: (auto, <sys>),
    elabel[tin đăng, tin nhắn, trả giá,\ yêu cầu COD, đánh giá,\ phiếu hỗ trợ, gói đẩy tin]),
  edge((0, 4), (1, 4), "<|-|>", snap-to: (auto, <sys>),
    elabel[phiếu hỗ trợ, báo cáo, góp ý,\ tạm khóa, hỏi trợ lý AI]),
  edge((0, 6), (1, 6), "<|-|>", snap-to: (auto, <sys>),
    elabel[điều phối viên, cài đặt AI,\ nhật ký kiểm toán]),

  edge((1, 0), (2, 0), "<|-|>", snap-to: (<sys>, auto),
    elabel[tạo/hủy vận đơn, phí;\ trạng thái giao hàng]),
  edge((1, 1), (2, 1), "<|-|>", snap-to: (<sys>, auto), elabel[mã OTP]),
  edge((1, 2), (2, 2), "-|>", snap-to: (<sys>, auto), elabel[mã OTP]),
  edge((1, 3), (2, 3), "<|-|>", snap-to: (<sys>, auto),
    elabel[ảnh, video, câu tìm, tin nhắn;\ tin điền sẵn, điều kiện, cảnh báo]),
  edge((1, 4), (2, 4), "-|>", snap-to: (<sys>, auto), elabel[thông báo đẩy]),
  edge((1, 5), (2, 5), "<|-|>", snap-to: (<sys>, auto),
    elabel[trang cá nhân, tin cần nhập;\ nội dung, ảnh, giá]),
  edge((1, 6), (2, 6), "<|-|>", snap-to: (<sys>, auto),
    elabel[lần thanh toán đẩy tin;\ kết quả có chữ ký]),

  // Đường tiền hàng: nằm hẳn ngoài đường biên hệ thống
  nr((0, 7.4), [Người mua]),
  nr((0.67, 7.4), [Shipper]),
  nr((1.33, 7.4), [Hãng vận chuyển]),
  nr((2, 7.4), [Người bán]),
  edge((0, 7.4), (0.67, 7.4), "-|>", stroke: (dash: "dashed")),
  edge((0.67, 7.4), (1.33, 7.4), "-|>", stroke: (dash: "dashed")),
  edge((1.33, 7.4), (2, 7.4), "-|>", stroke: (dash: "dashed")),
  node((1, 8.1), text(size: 8pt)[Đường tiền hàng và phí vận chuyển (COD): đi ngoài hệ thống],
    stroke: none, fill: none),
)

== Ca sử dụng

Bảng 3.1 liệt kê #n-uc ca sử dụng nghiệp vụ chia thành sáu nhóm, cộng ba ca dùng chung UC-SHR-01, UC-SHR-02 và UC-SHR-03 được các ca khác gọi qua quan hệ «include». Mỗi ca ứng với một mục tiêu trọn vẹn của tác nhân. Vì một tài khoản vừa mua vừa bán, cột tác nhân ghi Người mua hoặc Người bán theo vai mà tài khoản đóng trong ca đó, không phải theo loại tài khoản.

#uc-table()

Hình 3.2 chỉ vẽ lõi giao dịch, gồm nhóm D, phần đánh giá và uy tín của nhóm E và phiếu hỗ trợ, vì đây là phần có ba tác nhân cùng tham gia một chuỗi ca nối tiếp và có quan hệ «extend» thật giữa các ca. Các nhóm còn lại chủ yếu là một tác nhân nối với một ca, Bảng 3.1 đã thể hiện đủ. UC-DEAL-02 «extend» UC-DEAL-01 vì việc trả giá diễn ra trong cuộc trò chuyện theo tin đăng và chỉ có khi tin cho phép trả giá. UC-MOD-09 «extend» UC-DEAL-05 tại điểm mở rộng "đơn đã báo giao", chỉ khi người mua chưa nhận được hàng.

#fig(
  [Sơ đồ ca sử dụng lõi giao dịch],
  spacing: (22mm, 2.6mm),
  node(enclose: (<u13>, <u14>, <u15>, <u16>, <u18>, <u17>, <u19>, <u22>, <u29>),
    inset: 10pt, stroke: (paint: ink, dash: "dashed", thickness: 0.9pt),
    fill: none, corner-radius: 8pt, name: <bien>),
  node((1, -1.6), text(size: 9pt, weight: 700)[Hệ thống: trao đổi, giao dịch, hậu giao dịch],
    fill: soft, stroke: none, inset: 3pt),

  // Mọi ca cùng một bề rộng; đường nối tác nhân dừng ở đầu mút trái hoặc phải
  // của ca nên không cắt qua ca khác.
  ..{
    let ca(p, nm, id) = nt(p, uc(id), name: nm, width: 86mm, inset: 5.5pt)
    (
      ca((1, 0), <u13>, "UC-DEAL-01"),
      ca((1, 2), <u14>, "UC-DEAL-02"),
      ca((1, 3), <u15>, "UC-DEAL-03"),
      ca((1, 4), <u16>, "UC-DEAL-04"),
      ca((1, 5), <u18>, "UC-DEAL-06"),
      ca((1, 6), <u17>, "UC-DEAL-05"),
      ca((1, 8), <u29>, "UC-MOD-09"),
      ca((1, 10), <u19>, "UC-TRS-01"),
      ca((1, 11), <u22>, "UC-TRS-04"),
    )
  },

  nact((-0.2, 5.5), text(size: 9pt)[Người mua], name: <mua>),
  nact((2.2, 7.5), text(size: 9pt)[Người bán], name: <ban>),
  nact((2.8, 3.5), text(size: 8pt)[Hãng vận\ chuyển], name: <hang>),

  ..{
    let noi(a, u, ben) = edge(a, (rel: (ben * 43mm, 0mm), to: u), snap-to: (auto, none),
      stroke: 0.7pt + blue-s)
    (
      ..(<u13>, <u14>, <u15>, <u17>, <u18>, <u29>, <u19>, <u22>).map(u => noi(<mua>, u, -1)),
      ..(<u13>, <u14>, <u16>, <u18>, <u19>, <u22>).map(u => noi(<ban>, u, 1)),
      ..(<u16>, <u17>, <u18>).map(u => noi(<hang>, u, 1)),
    )
  },

  edge(<u14>, <u13>, "-|>", stroke: (dash: "dashed"), label-side: right, elabel[«extend»]),
  edge(<u29>, <u17>, "-|>", stroke: (dash: "dashed"), label-side: right, elabel[«extend»]),
)

== Đặc tả ca sử dụng trọng yếu

Ba ca được đặc tả đầy đủ là ba ca mang nghiệp vụ riêng của đề tài: đăng tin với AI điền giúp (Bảng 3.2), tìm kiếm bằng câu tự nhiên (Bảng 3.3) và nhận hàng đồng kiểm (Bảng 3.4). Bảng 3.4 gộp phần theo dõi đơn và phần nhận hàng của UC-DEAL-05, coi UC-DEAL-04 là tiền điều kiện.

#ucspec-of("UC-LST-01")

#ucspec-of("UC-DSC-01")

#ucspec-of("UC-DEAL-05")

== Quy tắc nghiệp vụ

Bảng 3.5 gom #n-br quy tắc nghiệp vụ. Chúng suy ra từ hai ràng buộc gốc: hệ thống không giữ tiền của giao dịch (BR-DEAL-01) và hệ thống không phán xử từng vụ việc (BR-MOD-01). Vì không giữ tiền, hệ thống không có khoản nào để hoàn, nên "hoàn tiền" trở thành từ chối nhận tại cửa (BR-DEAL-08); phí đẩy tin là khoản riêng người bán trả cho nền tảng và cũng không được hoàn (BR-LST-07). Vì không phán xử, tin đăng không có phần khai vết và người mua tự xem tình trạng hàng tại cửa (BR-LST-01, BR-DEAL-02); đơn đi theo dữ kiện hãng báo và các thời hạn tự động, kể cả khi hãng làm mất hàng thì đơn giao không thành mà không tính cho bên nào (BR-DEAL-07, BR-DEAL-11); uy tín là các số liệu quan sát được, không có điểm hay bậc, cùng đánh giá hai chiều (BR-TRS-04, BR-TRS-05); nhân viên chỉ xử lý vài nhóm việc không tăng theo số đơn, còn trợ lý AI của trang điều hành chỉ đọc và đề xuất, mọi thay đổi do nhân viên duyệt (BR-MOD-01, BR-MOD-03).

#br-table()

== Mô hình hóa quy trình

Hình 3.3 mô tả quy trình giao dịch từ lúc chốt giá đến khi đơn kết thúc, theo bốn làn Người mua, Người bán, Hệ thống và Hãng vận chuyển. Quy trình có bốn điểm quyết định. Thứ nhất, hệ thống đếm số đơn COD đang mở của người mua và từ chối khi đã đủ 3 đơn (BR-DEAL-06); hai yêu cầu gửi cùng lúc cũng không vượt được hạn mức. Thứ hai, người bán phải gửi hàng trong 3 ngày, không thì đơn tự hủy và tin vẫn đang bán (BR-DEAL-07); gửi hàng nghĩa là tạo vận đơn GHTK hoặc GHN trên tài khoản hãng người bán đã liên kết, vận đơn thu hộ tiền hàng và người nhận trả phí vận chuyển (BR-DEAL-05). Thứ ba, hãng phải lấy hàng trong 3 ngày, không thì đơn bị hủy và vận đơn trên tài khoản hãng bị hủy theo (BR-DEAL-07). Thứ tư, tại cửa người mua xem hàng rồi nhận hoặc từ chối. Việc trả tiền diễn ra giữa người mua và shipper, hệ thống chỉ biết kết quả qua báo cáo của hãng. Để sơ đồ dễ đọc, hai nhánh ít gặp chỉ ghi bằng lời: trước khi gửi hàng, mỗi bên đều hủy được đơn (UC-DEAL-06); sau khi lấy hàng, nếu hãng làm mất hàng hoặc 30 ngày sau vẫn không còn biết vận đơn thì đơn giao không thành với vận đơn thất lạc (UC-DEAL-05 E4), nhánh này được vẽ ở Hình 3.4.

#fig(
  [Sơ đồ hoạt động quy trình giao dịch COD đồng kiểm],
  spacing: (10mm, 3.2mm), node-inset: 4pt,

  edge((0.5, -0.5), (0.5, 19.5), stroke: lane-v),
  edge((1.5, -0.5), (1.5, 19.5), stroke: lane-v),
  edge((2.5, -0.5), (2.5, 19.5), stroke: lane-v),
  edge((-0.55, 0.5), (3.55, 0.5), stroke: lane-h),

  ncore((0, 0), [NGƯỜI MUA]),
  ncore((1, 0), [NGƯỜI BÁN]),
  ncore((2, 0), [HỆ THỐNG]),
  ncore((3, 0), [HÃNG VẬN CHUYỂN]),

  ..{
    let w = 40mm
    let s(b) = text(size: 9.5pt, b)
    let quyet(p, b) = nd(p, text(size: 9pt, b), inset: 6.5pt)
    (
      nt((0, 1), s[Hai bên đã chốt giá]),
      np((0, 2), s[Chọn giao COD,\ chọn địa chỉ nhận], width: w),
      quyet((2, 3), [Đủ 3 đơn\ COD mở?]),
      nr((0, 3), s[Nhận báo vượt hạn mức], width: w),
      nt((0, 5), s[Kết thúc]),
      np((2, 5), s[Lưu đơn chờ tạo đơn,\ báo người bán], width: w),
      quyet((1, 6), [Gửi hàng\ trong 3 ngày?]),
      ng((2, 6), s[Đơn tự hủy,\ tin vẫn đang bán], width: w),
      nt((3, 6), s[Kết thúc]),
      np((1, 8), s[Chọn hãng, dịch vụ,\ nơi lấy hàng; tạo đơn], width: w),
      np((2, 8), s[Tạo vận đơn trên tài\ khoản hãng của người bán], width: w),
      np((3, 8), s[Tạo vận đơn,\ báo phí thật], width: w),
      ng((2, 10), s[Đơn đã gửi, tin đang\ giữ chỗ, hủy các\ yêu cầu COD khác], width: w),
      quyet((2, 12), [Hãng lấy hàng\ trong 3 ngày?]),
      np((3, 12), s[Lấy hàng,\ vận chuyển], width: w),
      ng((2, 14), s[Đơn đã hủy, hủy vận\ đơn, tin về đang bán], width: w),
      nt((1, 14), s[Kết thúc]),
      np((3, 15), s[Giao tới cửa,\ người mua mở xem], width: w),
      quyet((0, 16), [Nhận hay\ từ chối?]),
      np((3, 16), s[Hoàn hàng về người bán,\ tính phí hai chiều], width: w),
      nr((0, 18), s[Trả tiền hàng và phí\ vận chuyển cho shipper], width: w),
      ng((2, 18), s[Đơn giao không thành,\ tin về đang bán], width: w),
      nt((1, 18), s[Kết thúc]),
      ng((2, 19), s[Người mua bấm đã nhận\ hoặc sau 3 ngày: đơn\ hoàn tất, tin đã bán], width: w),
      nt((3, 19), s[Kết thúc]),
    )
  },

  edge((0, 1), (0, 2), "-|>"),
  edge((0, 2), (2, 2), (2, 3), "-|>", corner-radius: 4pt),
  edge((2, 3), (0, 3), "-|>", label-side: right, label-pos: 0.3, elabel[Có]),
  edge((0, 3), (0, 5), "-|>"),
  edge((2, 3), (2, 5), "-|>", label-side: left, label-sep: 5pt, elabel[Không]),
  edge((2, 5), (1, 6), "-|>"),
  edge((1, 6), (2, 6), "-|>", label-side: left, label-pos: 0.45, elabel[Không]),
  edge((2, 6), (3, 6), "-|>"),
  edge((1, 6), (1, 8), "-|>", label-side: right, label-sep: 5pt, elabel[Có]),
  edge((1, 8), (2, 8), "-|>"),
  edge((2, 8), (3, 8), "<|-|>"),
  edge((2, 8), (2, 10), "-|>"),
  edge((2, 10), (2, 12), "-|>"),
  edge((2, 12), (2, 14), "-|>", label-side: right, label-sep: 5pt, elabel[Không]),
  edge((2, 14), (1, 14), "-|>"),
  edge((2, 12), (3, 12), "-|>", label-side: left, label-pos: 0.4, elabel[Có]),
  edge((3, 12), (3, 15), "-|>"),
  edge((3, 15), (0, 15), (0, 16), "-|>", corner-radius: 4pt),
  edge((0, 16), (0, 18), "-|>", label-side: right, label-sep: 5pt, elabel[Nhận]),
  edge((0, 16), (3, 16), "-|>", label-side: left, label-pos: 0.3, elabel[Từ chối]),
  edge((3, 16), (3, 18), (2, 18), "-|>", corner-radius: 4pt, label-pos: 0.75, label-side: right,
    elabel[hãng báo hoàn]),
  edge((2, 18), (1, 18), "-|>"),
  edge((0, 18), (0, 19), (2, 19), "-|>", corner-radius: 4pt, label-pos: 0.6, label-side: left,
    elabel[hãng báo đã giao]),
  edge((2, 19), (3, 19), "-|>"),
)

Hình 3.4 là sơ đồ trạng thái của đơn COD, mỗi cạnh ghi sự kiện làm đơn đổi trạng thái. Đơn mang mã dạng SN-100001, bắt đầu ở trạng thái chờ tạo đơn khi người mua gửi yêu cầu kèm một địa chỉ trong sổ địa chỉ của mình; đơn giữ bản sao địa chỉ nên người mua sửa sổ địa chỉ sau đó không làm đơn đổi. Ba trạng thái nền xám là trạng thái cuối. Từ đã gửi trở đi, người dùng không tự hủy đơn được; chỉ thời hạn lấy hàng của hãng mới hủy được đơn đã gửi. Mỗi lần đơn đổi trạng thái, tin đăng và phiên trả giá liên quan đổi theo: khi đơn đã gửi, tin chuyển sang đang giữ chỗ và các yêu cầu COD khác trên tin bị hủy; khi đơn hoàn tất, tin và phiên trả giá chuyển sang đã bán; khi đơn đã hủy, hoặc giao không thành vì người mua từ chối hay hãng hoàn hàng, tin về đang bán và phiên trả giá về đang trả giá. Giao không thành vì hãng làm mất hàng là trường hợp riêng: vận đơn ghi thất lạc, đơn không tính vào số đơn giao không thành của người mua và không mở đánh giá; tin chuyển sang đang ẩn vì người bán không còn hàng, người bán tự hiện lại khi có hàng; hai bên đều được báo, người bán tự yêu cầu hãng bồi thường trên tài khoản của mình. Hệ thống ghi thay đổi của đơn cùng một giao dịch với sự kiện gửi cho các module liên quan, nên không có trường hợp đơn đã đổi mà tin nhắn hay thông báo bị sót (NFR-MSG-01).

Tin đăng có vòng đời riêng: từ đang xử lý sang đang bán hoặc bị từ chối tùy kết quả xử lý ảnh; đang bán và đang ẩn chuyển qua lại và cùng sang được đã bán khi người bán đánh dấu, tin đánh dấu bán bằng tay thì bỏ đánh dấu được; sửa tin có thêm ảnh đưa tin về đang xử lý; đang bán sang đang giữ chỗ khi người bán gửi hàng, rồi sang đã bán, về đang bán hoặc sang đang ẩn theo kết quả đơn; mọi trạng thái sang được đã xóa, trừ việc tin đang giữ chỗ không sửa, ẩn hay xóa được. Tin bị nhân viên ẩn trên trang điều hành thì người bán không tự hiện lại được cho tới khi nhân viên gỡ.

#fig(
  [Sơ đồ trạng thái của đơn COD],
  spacing: (30mm, 9mm),

  node((0, 0), [], shape: circle, radius: 5pt, fill: ink, stroke: none),
  np((1, 0), [Chờ tạo đơn]),
  np((2, 0), [Đã gửi]),
  ng((1.3, 2.3), [Hoàn tất]),
  ng((2.7, 2.3), [Giao không thành\ #text(size: 8pt)[thất lạc: tin chuyển sang ẩn,\ không tính cho người mua]]),
  ng((1.5, -2.2), [Đã hủy\ #text(size: 8pt)[lý do: một bên hủy, người bán quá hạn,\ hãng quá hạn lấy hàng, đã gửi cho người khác,\ tin bị ẩn, bán hoặc xóa]]),

  edge((0, 0), (1, 0), "-|>", label-side: right, elabel[người mua gửi\ yêu cầu COD]),
  edge((1, 0), (2, 0), "-|>", label-side: left, elabel[người bán tạo\ vận đơn qua hãng]),
  edge((2, 0), (1.3, 2.3), "-|>", label-side: right, label-pos: 0.62, elabel[người mua bấm đã nhận /\ 3 ngày sau khi hãng báo giao]),
  edge((2, 0), (2.7, 2.3), "-|>", label-side: left, elabel[từ chối nhận, hãng hoàn hàng /\ hãng làm mất hàng]),
  edge((1, 0), (1.5, -2.2), "-|>", label-side: left, label-pos: 0.22, elabel[một bên hủy, người bán\ quá 3 ngày, tin đóng,\ đã gửi cho người khác]),
  edge((2, 0), (1.5, -2.2), "-|>", label-side: right, label-pos: 0.35, elabel[hãng chưa lấy\ hàng sau 3 ngày]),
)

== Yêu cầu chức năng và phi chức năng

Bảng 3.6 liệt kê #n-fr yêu cầu chức năng rút ra từ các ca sử dụng và quy tắc ở trên. Cột thứ ba ghi module nghiệp vụ chịu trách nhiệm, là căn cứ phân rã kiến trúc ở chương 4.

#fr-table()

Bảng 3.7 liệt kê #n-nfr yêu cầu phi chức năng, mỗi yêu cầu viết thành một tiêu chí kiểm chứng được bằng kiểm thử hoặc số đo; chương 6 đối chiếu kết quả kiểm thử với từng mã.

#nfr-table()
