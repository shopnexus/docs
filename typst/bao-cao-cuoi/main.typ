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
#sechead([PHÊ DUYỆT], outlined: false)

#align(center)[Đồ án tốt nghiệp với đề tài “#info.de-tai” do nhóm #info.ma-nhom, lớp #info.lop thực hiện, đã được giáo viên hướng dẫn xem xét và đồng ý cho bảo vệ trước hội đồng.]

#v(0.6cm)
#set par(first-line-indent: 0pt)
Nhận xét của giáo viên hướng dẫn:

#for _ in range(8) [#box(width: 1fr, repeat[.]) \ ]

Điểm đánh giá: #box(width: 4cm, repeat[.]) (bằng chữ: #box(width: 1fr, repeat[.]))

#v(1cm)
#align(right, block(width: 55%, align(center)[
  #emph[TP.HCM, ngày … tháng 12 năm 2026] \
  #strong[GIÁO VIÊN HƯỚNG DẪN] \
  #emph[(Ký và ghi rõ họ tên)] \
  #v(2cm)
  #info.gvhd
]))
#set par(first-line-indent: (amount: 1cm, all: true))

#pagebreak()

// ---------------- GIAO NHIỆM VỤ ----------------
#sechead([GIAO NHIỆM VỤ ĐỀ TÀI], outlined: false)

#table(
  columns: (3.6cm, 1fr),
  fill: none,
  inset: (x: 8pt, y: 7pt),
  [*Tên đề tài*], [#info.de-tai],
  [*Nhóm*], [#info.ma-nhom: #info.sinh-vien.map(((t, m)) => [#t (#m)]).join(", ")],
  [*Lớp*], [#info.lop],
  [*Giáo viên hướng dẫn*], [#info.gvhd],
  [*Nội dung nhiệm vụ*], align(left)[
    #set enum(indent: 0pt)
    1. Khảo sát giao dịch C2C giữa các cá nhân tại Việt Nam, đề xuất mô hình nghiệp vụ trong đó hệ thống không giữ tiền và không phán xử.
    2. Phân tích, đặc tả yêu cầu bằng UML: ca sử dụng, quy tắc nghiệp vụ, yêu cầu chức năng và phi chức năng.
    3. Thiết kế hệ thống theo các phân hệ nghiệp vụ: tài khoản, tin đăng, tìm kiếm, trò chuyện, trả giá và đơn COD, vận chuyển, đánh giá và uy tín, hỗ trợ, thông báo.
    4. Hiện thực dịch vụ nền, ứng dụng Android và website cho người mua, người bán, trang điều hành cho nhân viên; tích hợp GHTK, GHN cho đơn COD đồng kiểm; dùng AI để điền tin đăng, hiểu câu tìm kiếm, cảnh báo lừa đảo và hỗ trợ nhân viên.
    5. Kiểm thử trên hạ tầng thật, đánh giá kết quả và viết báo cáo.
  ],
  [*Sản phẩm*], [Hệ thống dịch vụ nền, ứng dụng Android, website, trang điều hành cho nhân viên, bộ kịch bản kiểm thử và quyển báo cáo đồ án.],
  [*Thời gian thực hiện*], [12 tuần, từ tháng 9/2026 đến tháng 12/2026.],
)

#v(0.8cm)
#grid(
  columns: (1fr, 1fr, 1fr),
  align: center,
  [*Giáo viên hướng dẫn* \ #emph[(Ký và ghi rõ họ tên)]],
  [*Trưởng bộ môn* \ #emph[(Ký và ghi rõ họ tên)]],
  [*Khoa* \ #emph[(Ký và ghi rõ họ tên)]],
)

#pagebreak()

// ---------------- LỜI CẢM ƠN ----------------
#sechead([LỜI CẢM ƠN], outlined: false)

Chúng em xin cảm ơn Ban Giám hiệu #info.truong-thuong #info.co-so-ngan và các thầy cô Khoa Công nghệ Thông tin 2 đã giảng dạy và tạo điều kiện để nhóm thực hiện đồ án tốt nghiệp này.

Chúng em xin gửi lời cảm ơn đến thầy #info.gvhd đã hướng dẫn nhóm trong suốt mười hai tuần, góp ý cho từng giai đoạn từ mô hình nghiệp vụ, kiến trúc cho đến cách kiểm thử và trình bày báo cáo.

Do thời gian và kinh nghiệm còn hạn chế, đồ án khó tránh khỏi thiếu sót. Nhóm mong nhận được ý kiến của quý thầy cô để hoàn thiện đề tài.

#ky-nhom

#pagebreak()

// ---------------- LỜI CAM ĐOAN ----------------
#sechead([LỜI CAM ĐOAN], outlined: false)

Chúng em xin cam đoan rằng đây là đồ án do nhóm sinh viên thực hiện dưới sự hướng dẫn của thầy #info.gvhd. Các nội dung, mã nguồn và kết quả trình bày trong đồ án là trung thực, do nhóm tự xây dựng và chưa từng được công bố trong bất kỳ công trình nào khác. Những tài liệu, số liệu và ý tưởng tham khảo từ các nguồn khác đều được trích dẫn và ghi rõ trong danh mục tài liệu tham khảo.

Nếu phát hiện có bất kỳ sự gian lận nào, nhóm xin hoàn toàn chịu trách nhiệm trước Hội đồng và Học viện.

#ky-nhom

#pagebreak()

#muc-luc()
#pagebreak()

// ---------------- CHỮ VIẾT TẮT ----------------
#sechead([DANH MỤC CÁC KÝ HIỆU VÀ CHỮ VIẾT TẮT], outlined: false)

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

#pagebreak()

#danh-muc-bang()
#danh-muc-hinh()

// ============================================================
//  RUỘT — đánh số trang Ả Rập
// ============================================================
#pagebreak()
#set page(numbering: "1")
#counter(page).update(1)

#sechead([MỞ ĐẦU])

Mua bán đồ giữa các cá nhân trên mạng ngày càng phổ biến, nhưng phần lớn vẫn dựa vào lời hứa của người lạ: người mua chuyển khoản trước hoặc hai bên tự hẹn giao nhận, và khi hàng không đúng mô tả thì không có quy tắc chung nào để dựa vào. Các sàn lớn giải bài toán niềm tin bằng cách giữ tiền của người mua, điều đòi hỏi giấy phép trung gian thanh toán và một bộ phận phân xử khiếu nại. Đề tài "#info.de-tai" đi theo hướng khác: để hãng vận chuyển giữ vai trò trung gian qua hình thức giao hàng thu tiền hộ có đồng kiểm, còn hệ thống chỉ ghi nhận dữ kiện và giúp hai bên tìm thấy nhau.

Mục đích của đồ án là xây dựng một hệ thống mua bán C2C gồm ứng dụng Android, website cho người mua và người bán, trang điều hành cho nhân viên và máy chủ dùng chung. Giao dịch trong hệ thống là đơn COD đồng kiểm tạo trên tài khoản GHTK hoặc GHN của chính người bán; hệ thống không giữ tiền và không phán xử từng vụ việc, uy tín của mỗi người là các số liệu quan sát được. AI được dùng để viết tin đăng từ ảnh hoặc video, hiểu câu tìm kiếm tự nhiên, cảnh báo dấu hiệu lừa đảo trong trò chuyện và hỗ trợ nhân viên tra cứu, xử lý hồ sơ.

Đối tượng nghiên cứu là quy trình mua bán giữa các cá nhân và các quy tắc nghiệp vụ giúp hai bên tin nhau khi hệ thống không giữ tiền. Phạm vi là một hệ thống thử nghiệm; không gồm thanh toán tạm giữ, ứng dụng iOS, gian hàng doanh nghiệp và việc ký hợp đồng với hãng vận chuyển. Nhóm khảo sát các nền tảng hiện có, mô hình hóa nghiệp vụ bằng UML, ghi yêu cầu và quy tắc thành danh mục có mã, rồi xây dựng và kiểm thử hệ thống theo các kịch bản nghiệp vụ.

Báo cáo gồm sáu chương. Chương 1 giới thiệu đề tài. Chương 2 trình bày khảo sát, mô hình nghiệp vụ và cơ sở lý thuyết. Chương 3 phân tích yêu cầu và thiết kế hệ thống. Chương 4 mô tả việc hiện thực và triển khai. Chương 5 trình bày kiểm thử và đánh giá. Chương 6 nêu kết luận và hướng phát triển.

#pagebreak()
#sechead([BẢNG PHÂN CÔNG NHIỆM VỤ NHÓM THỰC HIỆN])

#table(
  columns: (0.9cm, 1fr, 3.3cm, 1.7cm, 2.3cm),
  inset: (x: 6pt, y: 5pt),
  align: (center, left, left, center, center),
  table.header([STT], [Nội dung công việc], [Người thực hiện], [Thời gian (tuần)], [Mức độ hoàn thành]),
  [1], [Khảo sát giao dịch C2C, xây dựng mô hình nghiệp vụ], [Cả nhóm], [1], [Hoàn thành],
  [2], [Phân tích, đặc tả ca sử dụng, quy tắc nghiệp vụ, yêu cầu phi chức năng], [Cả nhóm], [1–2], [Hoàn thành],
  [3], [Thiết kế tổng thể: các module nghiệp vụ, sự kiện, quy trình bền với Restate], [Đậu Văn Đăng Khoa], [2–3], [Hoàn thành],
  [4], [Nguyên mẫu toàn bộ màn hình ứng dụng Android, design system], [Nguyễn Tấn Khoa], [1–4], [Hoàn thành],
  [5], [Module tài khoản, đăng nhập, phiên và tài khoản nhân viên có TOTP], [Đậu Văn Đăng Khoa], [2–6], [Hoàn thành],
  [6], [Module tin đăng, ảnh và video; AI đọc tin, gợi ý giá; nhập tin Chợ Tốt], [Hồ Công Toản], [2–7], [Hoàn thành],
  [7], [Module trò chuyện, trả giá và đơn COD], [Đậu Văn Đăng Khoa, Nguyễn Tấn Khoa], [3–8], [Hoàn thành],
  [8], [Module vận chuyển, kết nối GHTK, GHN trên tài khoản người bán], [Đậu Văn Đăng Khoa], [6–7], [Hoàn thành],
  [9], [Module tìm kiếm và khám phá: từ khóa, ngữ nghĩa, ảnh, theo dõi tìm kiếm], [Hồ Công Toản], [5–7], [Hoàn thành],
  [10], [Đánh giá hai chiều, uy tín, cảnh báo lừa đảo, báo cáo vi phạm, thông báo], [Hồ Công Toản], [6–8], [Hoàn thành],
  [11], [Nối ứng dụng Android với hệ thống, sinh mã từ OpenAPI], [Nguyễn Tấn Khoa], [6–8], [Hoàn thành],
  [12], [Website cho người mua và người bán], [Nguyễn Tấn Khoa], [7–9], [Hoàn thành],
  [13], [Phiếu hỗ trợ, góp ý và trang điều hành cho nhân viên], [Đậu Văn Đăng Khoa, Hồ Công Toản], [7–10], [Hoàn thành],
  [14], [Trợ lý AI của trang điều hành trên den: sandbox, phê duyệt thay đổi, tệp, internet], [Đậu Văn Đăng Khoa, Hồ Công Toản], [9–12], [Hoàn thành],
  [15], [Cổng AI Bifrost, hạn mức chi phí và cài đặt AI], [Đậu Văn Đăng Khoa, Hồ Công Toản], [10–11], [Hoàn thành],
  [16], [Đẩy tin, thanh toán qua VNPay], [Hồ Công Toản], [9–11], [Hoàn thành],
  [17], [Kiểm thử đầu-cuối, kiểm thử tải, đo chất lượng tìm kiếm], [Cả nhóm], [8–12], [Hoàn thành],
  [18], [Triển khai trên cụm Kubernetes với Argo CD, giám sát hệ thống], [Đậu Văn Đăng Khoa], [5–12], [Hoàn thành],
  [19], [Trang tài liệu hệ thống, giao diện tiếng Anh], [Đậu Văn Đăng Khoa, Nguyễn Tấn Khoa], [11–12], [Hoàn thành],
  [20], [Viết báo cáo đồ án], [Cả nhóm], [11–12], [Hoàn thành],
)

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
#let nhom-tltk(ten) = block(above: 1.1em, below: 0.5em)[#strong(ten)]

#nhom-tltk[Tiếng Việt]
#enum(
  numbering: n => "[" + str(n) + "]",
  start: 1,
  [Quốc hội nước Cộng hòa xã hội chủ nghĩa Việt Nam, Luật Bảo vệ quyền lợi người tiêu dùng số 19/2023/QH15, Công báo, Hà Nội (2023).],
  [Quốc hội nước Cộng hòa xã hội chủ nghĩa Việt Nam, Luật Thương mại điện tử số 122/2025/QH15, Công báo, Hà Nội (2025).],
)

#nhom-tltk[Tiếng Anh]
#enum(
  numbering: n => "[" + str(n) + "]",
  start: 3,
  [Burckhardt S., Gillum C., Justo D., Kallas K., McMahon C., Meiklejohn C. S., Durable Functions: Semantics for Stateful Serverless, Proceedings of the ACM on Programming Languages, vol. 5, OOPSLA, article 133, pp. 1–27 (2021).],
  [Chen J., Xiao S., Zhang P., Luo K., Lian D., Liu Z., M3-Embedding: Multi-Linguality, Multi-Functionality, Multi-Granularity Text Embeddings Through Self-Knowledge Distillation, Findings of the Association for Computational Linguistics: ACL 2024, pp. 2318–2335, Bangkok, Thailand (2024).],
  [Cormack G. V., Clarke C. L. A., Büttcher S., Reciprocal Rank Fusion Outperforms Condorcet and Individual Rank Learning Methods, Proceedings of the 32nd International ACM SIGIR Conference, pp. 758–759, Boston, USA (2009).],
  [Garcia-Molina H., Salem K., Sagas, ACM SIGMOD Record, vol. 16, no. 3, pp. 249–259 (1987).],
  [Helland P., Idempotence Is Not a Medical Condition, ACM Queue, vol. 10, no. 4, pp. 30–46 (2012).],
  [Kleppmann M., Designing Data-Intensive Applications, O'Reilly Media, Sebastopol, CA, USA (2017).],
  [Malkov Y. A., Yashunin D. A., Efficient and Robust Approximate Nearest Neighbor Search Using Hierarchical Navigable Small World Graphs, IEEE Transactions on Pattern Analysis and Machine Intelligence, vol. 42, no. 4, pp. 824–836 (2020).],
  [Newman S., Building Microservices: Designing Fine-Grained Systems, 2nd ed., O'Reilly Media, Sebastopol, CA, USA (2021).],
  [Richardson C., Microservices Patterns: With Examples in Java, Manning Publications, Shelter Island, NY, USA (2018).],
  [Robertson S., Zaragoza H., The Probabilistic Relevance Framework: BM25 and Beyond, Foundations and Trends in Information Retrieval, vol. 3, no. 4, pp. 333–389 (2009).],
  [Tschannen M., Gritsenko A., Wang X., et al., SigLIP 2: Multilingual Vision-Language Encoders with Improved Semantic Understanding, Localization, and Dense Features, arXiv:2502.14786 (2025).],
  [Yao S., Zhao J., Yu D., Du N., Shafran I., Narasimhan K., Cao Y., ReAct: Synergizing Reasoning and Acting in Language Models, International Conference on Learning Representations (ICLR), Kigali, Rwanda (2023).],
)

#nhom-tltk[Website]
#enum(
  numbering: n => "[" + str(n) + "]",
  start: 15,
  [Android Developers, Guide to app architecture, https:\/\/developer.android.com/topic/architecture.],
  [Bifrost Documentation: Open-Source LLM Gateway, https:\/\/docs.getbifrost.ai.],
  [Giao Hàng Nhanh, GHN Developer API Documentation, https:\/\/api.ghn.vn.],
  [Giao Hàng Tiết Kiệm, GHTK OpenAPI Documentation, https:\/\/docs.giaohangtietkiem.vn.],
  [OpenAPI Initiative, OpenAPI Specification v3.2.0, https:\/\/spec.openapis.org/oas/v3.2.0.],
  [ParadeDB Documentation: Full-Text Search in PostgreSQL, https:\/\/docs.paradedb.com.],
  [pgvector: Open-Source Vector Similarity Search for PostgreSQL, https:\/\/github.com/pgvector/pgvector.],
  [Restate Documentation: Durable Execution Engine, https:\/\/docs.restate.dev.],
)
