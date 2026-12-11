// ============================================================
//  ĐỒ ÁN TỐT NGHIỆP ĐẠI HỌC — BÁO CÁO CUỐI (Tháng 12/2026)
//  Đề tài đọc từ common/info.typ. Thứ tự phần đầu theo hướng dẫn
//  ĐATN (QĐ 449/QĐ-HV): phê duyệt, giao nhiệm vụ, lời cảm ơn,
//  lời cam đoan, mục lục, chữ viết tắt, danh mục bảng và hình;
//  sau đó mở đầu, bảng phân công, 7 chương và tài liệu tham khảo.
//  Biên dịch: make cuoi   (Makefile ở thư mục typst/)
// ============================================================
#import "../common/style-quyen.typ": *
#import "../common/info.typ" as info

#show: quyen.with(
  tieu-de: ("ĐỒ ÁN", "TỐT NGHIỆP ĐẠI HỌC"),
  chay: "Đồ án tốt nghiệp Đại học",
  thoi-diem: "Tháng 12/2026",
)

// Khối ký tên canh phải dùng chung cho lời cảm ơn và lời cam đoan
#let ky-nhom = {
  v(1cm)
  align(right, block(width: 55%, align(center)[
    #emph[TP.HCM, ngày … tháng 12 năm 2026] \
    #strong[ĐẠI DIỆN NHÓM SINH VIÊN] \
    #emph[(Ký và ghi rõ họ tên)]
  ]))
}

#set page(numbering: "i")
#counter(page).update(1)

// ---------------- PHÊ DUYỆT ----------------
// #sechead([PHÊ DUYỆT], outlined: false)

// #align()[Đồ án tốt nghiệp với đề tài “#info.de-tai” do nhóm #info.ma-nhom, lớp #info.lop thực hiện, đã được giáo viên hướng dẫn xem xét và đồng ý cho bảo vệ trước hội đồng.]

// #v(0.6cm)
// #set par(first-line-indent: 0pt)
// Nhận xét của giáo viên hướng dẫn:

// #for _ in range(8) [#box(width: 1fr, repeat[.]) \ ]

// Điểm đánh giá: #box(width: 4cm, repeat[.]) (bằng chữ: #box(width: 1fr, repeat[.]))

// #v(1cm)
// #align(right, block(width: 55%, align(center)[
//   #emph[TP.HCM, ngày … tháng 12 năm 2026] \
//   #strong[GIÁO VIÊN HƯỚNG DẪN] \
//   #emph[(Ký và ghi rõ họ tên)] \
//   #v(2cm)
//   #info.gvhd
// ]))
// #set par(first-line-indent: (amount: 1cm, all: true))

// #pagebreak()

// // ---------------- GIAO NHIỆM VỤ ----------------
// #sechead([GIAO NHIỆM VỤ ĐỀ TÀI], outlined: false)

// #table(
//   columns: (3.6cm, 1fr),
//   fill: none,
//   inset: (x: 8pt, y: 7pt),
//   [*Tên đề tài*], [#info.de-tai],
//   [*Nhóm*], [#info.ma-nhom: #info.sinh-vien.map(((t, m)) => [#t (#m)]).join(", ")],
//   [*Lớp*], [#info.lop],
//   [*Giáo viên hướng dẫn*], [#info.gvhd],
//   [*Nội dung nhiệm vụ*], align(left)[
//     #set enum(indent: 0pt)
//     1. Khảo sát giao dịch C2C giữa các cá nhân tại Việt Nam, đề xuất mô hình nghiệp vụ trong đó hệ thống không giữ tiền và không phán xử.
//     2. Phân tích, đặc tả yêu cầu bằng UML: ca sử dụng, quy tắc nghiệp vụ, yêu cầu chức năng và phi chức năng.
//     3. Thiết kế hệ thống theo các phân hệ nghiệp vụ: tài khoản, tin đăng, tìm kiếm, trò chuyện, trả giá và đơn COD, vận chuyển, đánh giá và uy tín, hỗ trợ, thông báo.
//     4. Hiện thực dịch vụ nền, ứng dụng Android và website cho người mua, người bán, trang điều hành cho nhân viên; tích hợp GHTK, GHN cho đơn COD đồng kiểm; dùng AI để điền tin đăng, hiểu câu tìm kiếm, cảnh báo lừa đảo và hỗ trợ nhân viên.
//     5. Kiểm thử trên hạ tầng thật, đánh giá kết quả và viết báo cáo.
//   ],
//   [*Sản phẩm*], [Hệ thống dịch vụ nền, ứng dụng Android, website, trang điều hành cho nhân viên, bộ kịch bản kiểm thử và quyển báo cáo đồ án.],
//   [*Thời gian thực hiện*], [10 tuần, từ ngày 28/09/2026 đến ngày 06/12/2026.],
// )

// #v(0.8cm)
// #grid(
//   columns: (1fr, 1fr, 1fr),
//   align: center,
//   [*Giáo viên hướng dẫn* \ #emph[(Ký và ghi rõ họ tên)]],
//   [*Trưởng bộ môn* \ #emph[(Ký và ghi rõ họ tên)]],
//   [*Khoa* \ #emph[(Ký và ghi rõ họ tên)]],
// )

// #pagebreak()

// ---------------- LỜI CẢM ƠN ----------------
#sechead([LỜI CẢM ƠN], outlined: true)


Trong suốt quá trình nghiên cứu và thực hiện đồ án, nhóm chúng em đã nhận được sự quan tâm, hướng dẫn và giúp đỡ tận tình từ quý thầy cô thuộc Khoa Công nghệ thông tin 2, Học viện Công nghệ Bưu chính Viễn thông – Cơ sở tại TP. Hồ Chí Minh.

Trước hết, nhóm chúng em xin chân thành cảm ơn Học viện đã tạo điều kiện thuận lợi về cơ sở vật chất, môi trường học tập và nghiên cứu, giúp nhóm có thể vận dụng những kiến thức đã học vào quá trình thực hiện đồ án. Đồng thời, nhóm chúng em xin gửi lời cảm ơn sâu sắc đến quý thầy cô Khoa Công nghệ thông tin 2 đã tận tình giảng dạy, truyền đạt kiến thức chuyên môn và hỗ trợ nhóm trong suốt quá trình học tập.

Đặc biệt, nhóm chúng em xin bày tỏ lòng biết ơn chân thành đến thầy Nguyễn Đức Thịnh, giảng viên Học viện Công nghệ Bưu chính Viễn thông – Cơ sở tại TP. Hồ Chí Minh, đã tận tình hướng dẫn, định hướng và đóng góp những ý kiến quý báu, giúp nhóm từng bước hoàn thiện đồ án.

Mặc dù đã nỗ lực thực hiện đồ án với tinh thần nghiêm túc và trách nhiệm, nhưng do thời gian thực hiện có hạn và kiến thức, kinh nghiệm thực tiễn còn hạn chế, đồ án khó tránh khỏi những thiếu sót. Nhóm chúng em kính mong nhận được những ý kiến nhận xét và góp ý từ quý thầy cô để có thể bổ sung, khắc phục những hạn chế và hoàn thiện hơn trong quá trình học tập, nghiên cứu sau này.

Nhóm chúng em xin chân thành cảm ơn!


#ky-nhom

#pagebreak()

// ---------------- LỜI CAM ĐOAN ----------------
#sechead([LỜI CAM ĐOAN], outlined: true)

  Chúng em xin cam đoan rằng đây là đồ án do nhóm sinh viên thực hiện dưới sự hướng dẫn của thầy #info.gvhd. Các nội dung, mã nguồn và kết quả trình bày trong đồ án là trung thực, do nhóm tự xây dựng và chưa từng được công bố trong bất kỳ công trình nào khác. Những tài liệu, số liệu và ý tưởng tham khảo từ các nguồn khác đều được trích dẫn và ghi rõ trong danh mục tài liệu tham khảo.
  
  Nếu phát hiện có bất kỳ sự gian lận nào, nhóm xin hoàn toàn chịu trách nhiệm trước Hội đồng và Học viện.

#ky-nhom

#pagebreak()

#muc-luc()
#pagebreak()

// ---------------- CHỮ VIẾT TẮT ----------------
#sechead([DANH MỤC CÁC KÝ HIỆU VÀ CHỮ VIẾT TẮT], outlined: true)

#table(
  inset: (x: 7pt, y: 3.5pt),
  columns: (auto, 1.4fr, 1.6fr),
  table.header([Viết tắt], [Cụm từ đầy đủ], [Ý nghĩa]),
  [AD], [Activity Diagram], [Sơ đồ hoạt động (mã AD-xx)],
  [ADR], [Architecture Decision Record], [Quyết định kiến trúc (mã ADR-xxxx)],
  [AI], [Artificial Intelligence], [Trí tuệ nhân tạo],
  [API], [Application Programming Interface], [Giao diện lập trình ứng dụng],
  [B2C], [Business to Consumer], [Giao dịch giữa doanh nghiệp và người tiêu dùng],
  [BM25], [Best Matching 25], [Hàm xếp hạng theo từ khóa],
  [BR], [Business Rule], [Quy tắc nghiệp vụ (mã BR-xx)],
  [C2C], [Consumer to Consumer], [Giao dịch giữa các cá nhân],
  [COD], [Cash on Delivery], [Thanh toán khi nhận hàng],
  [CSDL], [], [Cơ sở dữ liệu],
  [FR], [Functional Requirement], [Yêu cầu chức năng (mã FR-xx)],
  [GHN], [Giao Hàng Nhanh], [Hãng vận chuyển],
  [GHTK], [Giao Hàng Tiết Kiệm], [Hãng vận chuyển],
  [GPS], [Global Positioning System], [Hệ thống định vị toàn cầu],
  [HNSW], [Hierarchical Navigable Small World], [Đồ thị phân tầng cho tìm lân cận gần đúng],
  [LLM], [Large Language Model], [Mô hình ngôn ngữ lớn],
  [nDCG], [Normalized Discounted Cumulative Gain], [Độ đo chất lượng xếp hạng có chuẩn hóa],
  [NFR], [Non-Functional Requirement], [Yêu cầu phi chức năng (mã NFR-xx)],
  [OTP], [One-Time Password], [Mã dùng một lần],
  [RRF], [Reciprocal Rank Fusion], [Hợp nhất xếp hạng theo nghịch đảo thứ hạng],
  [SDK], [Software Development Kit], [Bộ công cụ phát triển phần mềm],
  [SMS], [Short Message Service], [Tin nhắn văn bản],
  [SSE], [Server-Sent Events], [Luồng sự kiện máy chủ gửi về trình duyệt],
  [TC], [Test Case], [Ca kiểm thử (mã TC-xx)],
  [TMĐT], [], [Thương mại điện tử],
  [TOTP], [Time-based One-Time Password], [Mã dùng một lần theo thời gian],
  [UC], [Use Case], [Ca sử dụng (mã UC-xx)],
  [UML], [Unified Modeling Language], [Ngôn ngữ mô hình hóa thống nhất],
)

// Thuật ngữ kỹ thuật giữ tiếng Anh; nội dung đọc từ i18n/glossary.yaml, nơi
// make i18n cũng chặn các cách gọi khác trong báo cáo.
#pagebreak()
#sechead([DANH MỤC THUẬT NGỮ], outlined: true)

#{
  let sec = yaml("/i18n/glossary.yaml").sections.find(s => s.title == "Thuật ngữ kỹ thuật")
  table(
    inset: (x: 7pt, y: 3.5pt),
    columns: (auto, 1fr),
    table.header([Thuật ngữ], [Ý nghĩa]),
    ..sec.terms.map(t => ([#t.vi.use.first()], [#upper(t.meaning.first())#t.meaning.slice(t.meaning.first().len()).])).flatten(),
  )
}

#pagebreak()

#danh-muc-bang()
#pagebreak()
#danh-muc-hinh()

// ============================================================
//  RUỘT — đánh số trang Ả Rập
// ============================================================
#pagebreak()
#set page(numbering: "1")
#counter(page).update(1)

#sechead([MỞ ĐẦU])

Mua bán đồ giữa các cá nhân trên mạng ngày càng phổ biến, nhưng phần lớn vẫn dựa vào lời hứa của người lạ: người mua chuyển khoản trước hoặc hai bên tự hẹn giao nhận, và khi hàng không đúng mô tả thì không có quy tắc chung nào để dựa vào. Các sàn lớn giải bài toán niềm tin bằng cách giữ tiền của người mua, điều đòi hỏi giấy phép trung gian thanh toán và một bộ phận phân xử khiếu nại. Đề tài "#info.de-tai" đi theo hướng khác: để hãng vận chuyển giữ vai trò trung gian qua hình thức giao hàng thu tiền hộ có đồng kiểm, còn hệ thống chỉ ghi nhận dữ kiện và giúp hai bên tìm thấy nhau.

Mục đích của đồ án là xây dựng một hệ thống mua bán C2C trên ứng dụng Android, website cho người dùng trao đổi mua bán, bên cạnh đó cũng bao gồm trang web điều hành cho nhân viên. Giao dịch trong hệ thống là đơn COD đồng kiểm tạo trên tài khoản GHTK hoặc GHN của chính người bán; hệ thống không giữ tiền và không phán xử các vụ việc hậu giao dịch, uy tín của mỗi người là các số liệu quan sát được. AI được dùng để viết tin đăng từ ảnh hoặc video, hiểu câu tìm kiếm tự nhiên, cảnh báo dấu hiệu lừa đảo trong trò chuyện và hỗ trợ nhân viên tra cứu, xử lý hồ sơ.

Đối tượng nghiên cứu là quy trình mua bán giữa các cá nhân và các quy tắc nghiệp vụ giúp hai bên tin nhau khi hệ thống không giữ tiền. Phạm vi là một hệ thống thử nghiệm; không gồm thanh toán tạm giữ, ứng dụng iOS, gian hàng doanh nghiệp và việc ký hợp đồng với hãng vận chuyển. Nhóm khảo sát các nền tảng hiện có, mô hình hóa nghiệp vụ bằng UML, ghi yêu cầu và quy tắc thành danh mục có mã, rồi xây dựng và kiểm thử hệ thống theo các kịch bản nghiệp vụ.

#pagebreak()
// Theo mẫu "Phân công nhiệm vụ nhóm thực hiện" của khoa (12/2026). Thời gian
// hoàn thành là ngày cuối của tuần kết thúc việc, tính từ ngày bắt đầu đồ án.
#sechead([PHÂN CÔNG NHIỆM VỤ NHÓM THỰC HIỆN])

#let bat-dau = datetime(year: 2026, month: 9, day: 28)
#let het-tuan(n) = (bat-dau + duration(days: 7 * n - 1)).display("[day]/[month]/[year]")
#let viec = (
  ([Khảo sát giao dịch C2C, xây dựng mô hình nghiệp vụ], [Cả nhóm], 1),
  ([Phân tích, đặc tả ca sử dụng, quy tắc nghiệp vụ, yêu cầu phi chức năng], [Cả nhóm], 2),
  ([Thiết kế tổng thể: các module nghiệp vụ, sự kiện, durable workflow với Restate], [Đậu Văn Đăng Khoa], 3),
  ([Nguyên mẫu toàn bộ màn hình ứng dụng Android, design system], [Nguyễn Tấn Khoa], 3),
  ([Module tài khoản, đăng nhập, phiên và tài khoản nhân viên có TOTP], [Đậu Văn Đăng Khoa], 5),
  ([Module tin đăng, ảnh và video; AI đọc tin, gợi ý giá; nhập tin Chợ Tốt], [Hồ Công Toản], 6),
  ([Module trò chuyện, trả giá và đơn COD], [Đậu Văn Đăng Khoa, Nguyễn Tấn Khoa], 7),
  ([Module vận chuyển, kết nối GHTK, GHN trên tài khoản người bán], [Đậu Văn Đăng Khoa], 6),
  ([Module tìm kiếm và khám phá: từ khóa, ngữ nghĩa, ảnh, theo dõi tìm kiếm], [Hồ Công Toản], 6),
  ([Đánh giá hai chiều, uy tín, cảnh báo lừa đảo, báo cáo vi phạm, thông báo], [Hồ Công Toản], 7),
  ([Nối ứng dụng Android với hệ thống, sinh mã từ OpenAPI], [Nguyễn Tấn Khoa], 7),
  ([Website cho người mua và người bán], [Nguyễn Tấn Khoa], 8),
  ([Phiếu hỗ trợ, góp ý và trang điều hành cho nhân viên], [Đậu Văn Đăng Khoa, Hồ Công Toản], 8),
  ([Trợ lý AI của trang điều hành trên den: sandbox, phê duyệt thay đổi, tệp, internet], [Đậu Văn Đăng Khoa, Hồ Công Toản], 10),
  ([Cổng AI Bifrost, hạn mức chi phí và cài đặt AI], [Đậu Văn Đăng Khoa, Hồ Công Toản], 9),
  ([Đẩy tin, thanh toán qua VNPay], [Hồ Công Toản], 9),
  ([Kiểm thử đầu-cuối, kiểm thử tải, đo chất lượng tìm kiếm], [Cả nhóm], 10),
  ([Triển khai trên cụm Kubernetes với Argo CD, giám sát hệ thống], [Đậu Văn Đăng Khoa], 10),
  ([Trang tài liệu hệ thống, giao diện tiếng Anh], [Đậu Văn Đăng Khoa, Nguyễn Tấn Khoa], 10),
  ([Viết báo cáo đồ án], [Cả nhóm], 10),
)
#table(
  columns: (1cm, 1fr, 4cm, 2.6cm),
  inset: (x: 6pt, y: 5pt),
  align: (center + horizon, left + horizon, left + horizon, center + horizon),
  table.header([*TT*], [*Công việc/Nhiệm vụ*], [*Sinh viên thực hiện*], [*Thời gian hoàn thành*]),
  ..viec.enumerate(start: 1).map(((i, (cv, sv, tuan))) => ([#i], cv, sv, het-tuan(tuan))).flatten(),
)

#v(8pt)
#align(center, text(weight: 700, size: 14pt)[NHÓM THỰC HIỆN TỰ ĐÁNH GIÁ])
#v(2pt)
// Điểm từ 0 đến 5, do nhóm tự chấm.
#let diem = (
  ([Đậu Văn Đăng Khoa], [5], [5], [5], [5], [5]),
  ([Hồ Công Toản], [5], [5], [5], [5], [5]),
  ([Nguyễn Tấn Khoa], [5], [5], [5], [5], [5]),
)
#table(
  columns: (1cm, 1fr, 2.1cm, 2.1cm, 2.1cm, 2.1cm, 2.1cm),
  inset: (x: 5pt, y: 5pt),
  align: (center + horizon, left + horizon) + (center + horizon,) * 5,
  table.header([*TT*], [*Sv thực hiện*], [*Thái độ tham gia*], [*Mức hoàn thành CV*], [*Kỹ năng giao tiếp*], [*Kỹ năng hợp tác*], [*Kỹ năng lãnh đạo*]),
  ..diem.enumerate(start: 1).map(((i, r)) => ([#i],) + r).flatten(),
)

#block(above: 10pt, text(size: 11pt)[
  _Ghi chú:_
  - _Thái độ tham gia:_ điểm thái độ tham gia công việc chung của nhóm (từ 0: không tham gia, đến 5: chủ động, tích cực).
  - _Mức hoàn thành công việc:_ điểm mức độ hoàn thành công việc được giao (từ 0: không hoàn thành, đến 5: hoàn thành xuất sắc).
  - _Kỹ năng giao tiếp:_ điểm khả năng tương tác, giao tiếp trong nhóm (từ 0: không hoặc giao tiếp rất yếu, đến 5: giao tiếp xuất sắc).
  - _Kỹ năng hợp tác:_ điểm khả năng hợp tác, hỗ trợ lẫn nhau, giải quyết mâu thuẫn, xung đột (từ 0 đến 5).
  - _Kỹ năng lãnh đạo:_ điểm khả năng lãnh đạo (từ 0: không có khả năng lãnh đạo, đến 5: lãnh đạo tốt, tổ chức và điều phối công việc trong nhóm hiệu quả).
])

// ---- Các chương (template tự ngắt trang trước mỗi chương) --
#include "chapters/01-gioi-thieu-de-tai.typ"
#include "chapters/02-khao-sat-va-co-so-ly-thuyet.typ"
#include "chapters/03-phan-tich-va-thiet-ke-he-thong.typ"
#include "chapters/04-hien-thuc-va-trien-khai-he-thong.typ"
#include "chapters/05-kiem-thu-danh-gia.typ"
#include "chapters/06-ket-luan-va-kien-nghi.typ"

#pagebreak()
#sechead([DANH MỤC TÀI LIỆU THAM KHẢO])

// Danh mục dựng THỦ CÔNG, không dùng #bibliography, vì quy cách đòi tách theo
// ngôn ngữ (Tiếng Việt / Tiếng Anh / Website), điều bibliography() của Typst
// không làm được. Số thứ tự chạy liên tục qua 3 nhóm, khớp với trích dẫn [n]
// gõ tay trong thân bài. Danh từ riêng giữ nguyên ngôn ngữ gốc.
#let nhom-tltk(ten) = block(above: 0.8em, below: 0.35em)[#strong(ten)]
#show enum: set par(spacing: 0.45em, leading: 0.55em)
#set enum(spacing: 0.45em)

#nhom-tltk[Tiếng Việt]
#enum(
  numbering: n => "[" + str(n) + "]",
  start: 1,
  [Quốc hội, Luật Bảo vệ quyền lợi người tiêu dùng số 19/2023/QH15 (2023).],
  [Quốc hội, Luật Thương mại điện tử số 122/2025/QH15 (2025).],
)

#nhom-tltk[Tiếng Anh]
#enum(
  numbering: n => "[" + str(n) + "]",
  start: 3,
  [Burckhardt S. et al., Durable Functions: Semantics for Stateful Serverless, Proc. ACM Program. Lang., OOPSLA (2021).],
  [Chen J. et al., M3-Embedding: Multi-Linguality, Multi-Functionality, Multi-Granularity Text Embeddings, Findings of ACL (2024).],
  [Cormack G. V., Clarke C. L. A., Büttcher S., Reciprocal Rank Fusion Outperforms Condorcet and Individual Rank Learning Methods, SIGIR (2009).],
  [Garcia-Molina H., Salem K., Sagas, ACM SIGMOD Record 16(3) (1987).],
  [Helland P., Idempotence Is Not a Medical Condition, ACM Queue 10(4) (2012).],
  [Kleppmann M., Designing Data-Intensive Applications, O'Reilly (2017).],
  [Malkov Y. A., Yashunin D. A., Efficient and Robust Approximate Nearest Neighbor Search Using HNSW Graphs, IEEE TPAMI 42(4) (2020).],
  [Newman S., Building Microservices, 2nd ed., O'Reilly (2021).],
  [Richardson C., Microservices Patterns, Manning (2018).],
  [Robertson S., Zaragoza H., The Probabilistic Relevance Framework: BM25 and Beyond, Found. Trends Inf. Retr. 3(4) (2009).],
  [Tschannen M. et al., SigLIP 2: Multilingual Vision-Language Encoders, arXiv:2502.14786 (2025).],
  [Yao S. et al., ReAct: Synergizing Reasoning and Acting in Language Models, ICLR (2023).],
)

#nhom-tltk[Website]
#enum(
  numbering: n => "[" + str(n) + "]",
  start: 15,
  [Android Developers, Guide to app architecture, developer.android.com/topic/architecture.],
  [Bifrost, Open-Source LLM Gateway, docs.getbifrost.ai.],
  [Giao Hàng Nhanh, GHN Developer API, api.ghn.vn.],
  [Giao Hàng Tiết Kiệm, GHTK OpenAPI, docs.giaohangtietkiem.vn.],
  [OpenAPI Initiative, OpenAPI Specification v3.2.0, spec.openapis.org.],
  [ParadeDB, Full-Text Search in PostgreSQL, docs.paradedb.com.],
  [pgvector, Vector Similarity Search for PostgreSQL, github.com/pgvector/pgvector.],
  [Restate, Durable Execution Engine, docs.restate.dev.],
  [den, Design at a glance, #link("https://den-agent.github.io/den/design/")[den-agent.github.io/den/design/].],
)
