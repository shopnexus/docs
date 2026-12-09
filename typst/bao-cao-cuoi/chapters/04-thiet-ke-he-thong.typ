#import "../../common/tokens.typ": *

// Nhãn thông điệp của sơ đồ trình tự: nền trắng để đường sinh đi sau nhãn không cắt chữ.
#let ml(b) = lbl(text(size: 8.5pt, b))

= THIẾT KẾ HỆ THỐNG

Chương này đi từ những yêu cầu chi phối thiết kế tới kiến trúc tổng thể, cách các module phối hợp với nhau, thiết kế uy tín và cảnh báo lừa đảo, dữ liệu, hai quy trình chính, các chức năng AI cùng trợ lý AI của trang điều hành, giao diện lập trình và bảo mật. Trọng tâm là hệ thống bảo đảm gì cho người mua, người bán và nhân viên; cách hiện thực cụ thể được trình bày ở Chương 5.

== Yếu tố dẫn dắt thiết kế

Phần lớn yêu cầu chức năng ở Chương 3 chỉ thêm một chức năng vào một module đã có. Tám yếu tố trong Bảng 4.1 thì khác: bỏ qua chúng sẽ phải thay đổi cấu trúc hệ thống. Mỗi yếu tố gắn với yêu cầu sinh ra nó và cách thiết kế đáp ứng; các mục sau lần lượt triển khai từng cách.

#figure(
  kind: table,
  caption: [Các yếu tố dẫn dắt thiết kế và cách hệ thống đáp ứng],
  table(
    columns: (0.5fr, 1.7fr, 0.6fr, 2.3fr),
    align: (center + horizon, left + horizon, left + horizon, left + horizon),
    table.header([Mã], [Yếu tố], [Nguồn], [Cách thiết kế đáp ứng]),
    [AD-01], [Quy trình nhiều bước có liên quan tới hãng vận chuyển hay cổng thanh toán không được dừng dở dang], [NFR-DUR-01],
    [Mỗi quy trình ghi nhận từng bước đã xong; máy chủ gặp sự cố thì quy trình chạy tiếp từ bước đã ghi, không làm lại bước cũ [3]],
    [AD-02], [Người dùng bấm lặp, mạng chập chờn hoặc hãng báo trùng không được tạo hai đơn, hai vận đơn], [NFR-IDEM-01],
    [Mỗi thao tác tạo dữ liệu mang một mã yêu cầu do ứng dụng sinh; gửi lại cùng mã thì nhận lại kết quả của lần đầu [7]],
    [AD-03], [Hai người cùng thao tác trên một phiên trả giá; hạn mức đơn COD và số tin đang bán không được vượt], [NFR-CONC-01],
    [Chỉ lượt ghi đến trước được nhận, lượt sau được báo dữ liệu đã đổi để xem lại; hạn mức được đếm lần lượt theo từng người],
    [AD-04], [Tin báo giữa các module, như đơn đã hoàn tất hay tin đã bán, không được mất], [NFR-MSG-01],
    [Tin báo được lưu cùng lúc với thay đổi sinh ra nó và được gửi lại cho tới khi nơi nhận xử lý xong [8]],
    [AD-05], [Tách một module ra chạy riêng khi tải tăng mà không viết lại nghiệp vụ], [NFR-ARCH-01],
    [Máy chủ là một khối gồm nhiều module; module chỉ gọi nhau qua giao diện dịch vụ đã công bố và chỉ dùng bảng dữ liệu của chính mình [10]],
    [AD-06], [Tìm kiếm có AI phải trả kết quả nhanh và không kém tìm theo từ khóa], [NFR-PERF-01],
    [Mô hình đọc câu một lần, tối đa 4 giây, cách đọc được lưu 7 ngày; quá hạn hoặc lỗi thì tìm bằng câu gốc],
    [AD-07], [Chi phí gọi mô hình phải kiểm soát được và một chức năng dùng quá mức không làm hỏng chức năng khác], [ADR-0004],
    [Mọi lời gọi mô hình đi qua một cổng AI; mỗi bên gọi có khóa ảo riêng, mỗi chức năng có hạn mức chi tiêu theo tháng [16]],
    [AD-08], [Trợ lý AI đọc văn bản người dùng viết nên có thể bị dẫn dắt; nó không được tự thay đổi dữ liệu], [BR-MOD-03],
    [Trợ lý AI chạy trong hộp cách ly, gọi hệ thống bằng quyền của nhân viên đã hỏi; mọi thay đổi nó yêu cầu chờ một nhân viên duyệt],
  ),
)

== Kiến trúc tổng thể

Hình 4.1 trình bày kiến trúc theo năm tầng. Tầng khách gồm ứng dụng Android và website cho người mua, người bán, cùng trang điều hành cho nhân viên; cả ba gọi cùng một giao diện lập trình. Tầng giao tiếp là nơi duy nhất nhận yêu cầu từ bên ngoài: giao diện lập trình được đặc tả trước [19], kênh cập nhật thời gian thực cho màn hình đang mở, và các cổng nhận tin do hãng vận chuyển và cổng thanh toán báo về. Mọi yêu cầu được kiểm theo đặc tả và xác thực người gọi trước khi tới module nghiệp vụ. Tầng nền tảng cung cấp những thứ mọi module dùng chung: dịch vụ điều phối quy trình nhiều bước Restate [22], cũng là nơi giao tin báo giữa các module; cơ sở dữ liệu PostgreSQL có tìm kiếm theo từ khóa và theo nghĩa; kho đối tượng Garage cho ảnh, video và tệp của trợ lý AI; cổng AI Bifrost [16] mà mọi lời gọi mô hình ngôn ngữ lớn (LLM) đi qua; dịch vụ chạy trợ lý AI; và giám sát vận hành.

#fig(
  [Kiến trúc tổng thể của hệ thống],
  spacing: (0mm, 5mm),
  band((0, 0), "KHÁCH", (
    [Ứng dụng Android], [Website], [Trang điều hành],
  ), rong: 150mm, name: <a-client>),
  band((0, 1), "GIAO TIẾP", (
    [Giao diện lập trình theo đặc tả], [Kênh cập nhật thời gian thực], [Nhận trạng thái vận đơn], [Nhận kết quả thanh toán],
  ), rong: 150mm,
    ghi: [Kiểm yêu cầu theo đặc tả, xác thực người gọi, giới hạn tần suất và kích thước yêu cầu.],
    name: <a-api>),
  band((0, 2), "MODULE NGHIỆP VỤ", (
    [Tài khoản], [Tin đăng], [Media], [Khám phá], [Hỗ trợ đăng tin], [Chợ Tốt],
    [Trò chuyện], [Giao dịch], [Vận chuyển], [Uy tín], [Đẩy tin], [Thanh toán],
    [Thông báo], [Hỗ trợ], [Góp ý], [Trang điều hành], [Trợ lý AI], [AI],
    [Màn hình], [Xóa dữ liệu], [Giám sát], [Tín hiệu ứng dụng],
  ), cot: 6, rong: 150mm, nen: headfill,
    ghi: [Module gọi nhau qua giao diện dịch vụ đã công bố; mỗi module chỉ dùng bảng dữ liệu của mình.],
    name: <a-svc>),
  band((0, 3), "NỀN TẢNG", (
    [Điều phối quy trình (Restate)], [Cơ sở dữ liệu (PostgreSQL)], [Kho đối tượng (Garage)],
    [Cổng AI (Bifrost)], [Dịch vụ trợ lý AI], [Giám sát (Prometheus, Loki)],
  ), cot: 3, rong: 150mm, name: <a-plat>),
  band((0, 4), "HỆ THỐNG BÊN NGOÀI", (
    [GHTK, GHN], [VNPay], [Nhà cung cấp mô hình], [Firebase, Google], [Email, đẩy thông báo], [Chợ Tốt, IndexNow],
  ), rong: 150mm,
    ghi: [Mọi lời gọi ra ngoài có thể lặp là một bước có ghi nhận của quy trình và mang mã của hệ thống, nên không bị làm hai lần khi thử lại.],
    name: <a-ext>),
  edge(<a-client>, <a-api>, "-|>", rel[yêu cầu của người dùng]),
  edge(<a-api>, <a-svc>, "-|>", rel[gọi chức năng nghiệp vụ]),
  edge(<a-svc>, <a-plat>, "-|>", rel[lưu dữ liệu, chạy quy trình, gửi tin báo, gọi mô hình]),
  edge(<a-plat>, <a-ext>, "-|>", rel[gọi đối tác trong một bước]),
)

Bảng 4.2 liệt kê chức năng và dữ liệu của 22 module. Không có module ví hay tài chính, vì nền tảng không giữ tiền giao dịch; khoản tiền duy nhất hệ thống thu là phí đẩy tin, do module thanh toán nhận qua cổng thanh toán theo từng lần mua (ADR-0006). Uy tín cũng không có bảng riêng: module màn hình đọc từng số liệu từ module đang giữ dữ liệu gốc.

#figure(
  kind: table,
  caption: [Các module của máy chủ],
  table(
    columns: (0.9fr, 2.3fr, 1.6fr),
    align: (left + horizon, left + horizon, left + horizon),
    table.header([Module], [Chức năng], [Dữ liệu quản lý]),
    [Tài khoản], [Đăng nhập bằng số điện thoại, Google, mã email; phiên đăng nhập, hồ sơ, sổ địa chỉ, chặn, theo dõi người bán, tạm khóa], [Tài khoản, định danh, phiên, địa chỉ],
    [Tin đăng], [Tin từ nháp tới đã bán, danh mục, tỉnh và phường/xã, chỉ mục tìm kiếm, vector của tin], [Tin, nháp, danh mục, xã],
    [Media], [Nhận ảnh và video tải lên, tạo ảnh công khai và ảnh thu nhỏ, hết hạn tệp thừa], [Tệp tải lên],
    [Khám phá], [Hiểu câu tìm, tìm kiếm lai, tin đã lưu, báo giảm giá, theo dõi tìm kiếm, ẩn tin, lịch sử tìm], [Cách đọc câu, tin đã lưu, câu theo dõi],
    [Hỗ trợ đăng tin], [AI đọc video hoặc ảnh thành bản nháp, soạn tin nhập từ Chợ Tốt, gợi ý giá], [Lượt đọc],
    [Chợ Tốt], [Liên kết trang cá nhân Chợ Tốt, nhập tin, kiểm tra định kỳ mỗi giờ], [Liên kết, tin đã nhập],
    [Trò chuyện], [Cuộc trò chuyện giữa hai người, tin nhắn, tìm trong hộp thư], [Cuộc trò chuyện, tin nhắn],
    [Giao dịch], [Trả giá, đơn COD, thời hạn của đơn, áp trạng thái hãng báo vào đơn], [Phiên trả giá, lượt trả giá, đơn],
    [Vận chuyển], [Liên kết tài khoản hãng của người bán, phí, vận đơn, trạng thái hãng báo], [Liên kết hãng, sự kiện vận đơn],
    [Uy tín], [Đánh giá hai chiều, báo cáo vi phạm, ca báo cáo, cảnh báo lừa đảo], [Đánh giá, báo cáo, cảnh báo],
    [Đẩy tin], [Gói đẩy tin, lượt mua, lượt đẩy tin hằng ngày], [Gói, lượt mua],
    [Thanh toán], [Một lần thanh toán cho mỗi lượt mua qua VNPay hoặc bản giả; nhận kết quả, hết hạn; không hoàn tiền], [Lần thanh toán],
    [Thông báo], [Thông báo trong ứng dụng, thông báo đẩy, email, cài đặt], [Thông báo, thiết bị],
    [Hỗ trợ], [Phiếu hỗ trợ, trả lời trong cuộc trò chuyện với hệ thống], [Phiếu],
    [Góp ý], [Ý kiến người dùng gửi mà không cần trả lời], [Góp ý, nhóm góp ý],
    [Trang điều hành], [Nhân viên, phiên đăng nhập, vai trò, nhật ký kiểm toán, giao diện lập trình của trang điều hành], [Nhân viên, phiên, nhật ký],
    [Trợ lý AI], [Cuộc trò chuyện và lượt hỏi của trợ lý AI, tệp, không gian làm việc, secrets, truy cập internet, cổng kiểm lệnh, yêu cầu duyệt, cài đặt AI và đồng bộ sang Bifrost], [Cuộc trò chuyện, lượt hỏi, yêu cầu duyệt, cài đặt AI],
    [AI], [Mô hình chạy trong máy chủ: nhận dạng tiếng nói, cắt khung hình video, vector ảnh], [Không có],
    [Màn hình], [Ghép dữ liệu của nhiều module cho một màn hình, như trang Uy tín], [Không có],
    [Xóa dữ liệu], [Xóa tài khoản theo yêu cầu; xóa tài khoản nhanh khi hết hạn (chỉ stack phát triển)], [Không có],
    [Giám sát], [Trả lời câu hỏi của quản trị viên về sức khỏe hệ thống từ số liệu và nhật ký], [Không có],
    [Tín hiệu ứng dụng], [Lỗi kịch bản, tốc độ trang và báo cáo khác từ ứng dụng thành số liệu, nhật ký], [Không có],
  ),
)

Các module chạy trong cùng một chương trình (ADR-0005). Chạy chung không làm mờ ranh giới: một module chỉ gọi module khác qua giao diện dịch vụ, không đọc thẳng bảng của nhau, báo thay đổi bằng tin báo mà không cần biết ai nghe, và một bài kiểm thử tự động từ chối mọi chỗ vượt ranh giới. Không module nào gọi module màn hình hay xóa dữ liệu; chỉ module màn hình gọi module thông báo, còn module thông báo nghe các module khác qua tin báo. Khi cần gọi theo chiều ngược, bên gọi truyền chính nó vào, như module giao dịch truyền mình cho module vận chuyển, nên không có hai module phụ thuộc lẫn nhau. Nhờ vậy, khi cần tách một module ra chạy riêng, chỉ phải đổi cách gọi từ gọi trong máy sang gọi qua mạng, nghiệp vụ giữ nguyên (AD-05).

Cùng chương trình đó chạy theo hai vai. Vai giao diện lập trình phục vụ yêu cầu và các quy trình, không nạp mô hình nào; vai AI chỉ phục vụ các mô hình của module AI và không mở cơ sở dữ liệu. Trên máy phát triển một tiến trình làm cả hai; trên cụm máy chủ vai AI là một bản triển khai riêng, nên bộ nhớ và thời gian khởi động của mô hình không làm chậm giao diện lập trình. Riêng trợ lý AI chạy trên một dịch vụ riêng trong mạng nội bộ (mục 4.7.1); dịch vụ này không kết nối tới máy chủ hay cơ sở dữ liệu.

== Phối hợp giữa các module

Các module phối hợp theo ba cách. Khi cần câu trả lời ngay, một module hỏi trực tiếp module kia, ví dụ module giao dịch hỏi module tin đăng giá niêm yết và trạng thái tin trước khi nhận một giá trả. Khi công việc gồm nhiều bước phải cùng xảy ra kể cả khi máy chủ sập, nó chạy thành một quy trình có ghi nhận tiến độ. Khi một thay đổi cần được nhiều nơi biết mà bên gây ra không cần chờ, nó được gửi đi dưới dạng tin báo.

=== Quy trình nhiều bước

Một thao tác ghi rồi gọi ra ngoài, như gửi email hay tạo vận đơn, hoặc phải chờ một thời hạn chạy thành một quy trình có ghi nhận tiến độ trên Restate (AD-01, ADR-0002). Các thao tác còn lại gọi thẳng cơ sở dữ liệu, nên việc xem dữ liệu và làm mới phiên đăng nhập vẫn chạy khi Restate tạm ngừng. Bảng 4.3 liệt kê các quy trình chính. Mỗi bước chỉ đọc, ghi dữ liệu hoặc gọi một dịch vụ bên ngoài, và kết quả của nó được ghi lại; mọi quyết định nghiệp vụ nằm giữa các bước, trên kết quả đã ghi. Nếu máy chủ sập, quy trình chạy lại từ đầu nhật ký, dùng lại kết quả đã có và đi đúng các quyết định cũ, nên người bán không nhận hai vận đơn, người dùng không nhận hai email mã OTP. Khi một bước bị từ chối vì lý do nghiệp vụ, chẳng hạn người mua đã đủ 3 đơn COD đang mở, quy trình trả lý do đó về như một kết quả thay vì thử lại một việc không thể thành công. Mã OTP và mã xác thực không bao giờ đi vào nhật ký tiến độ. Quy trình dài như AI đọc tin hay nhập tin Chợ Tốt trả lời ngay rằng đã nhận việc; ứng dụng đọc kết quả sau.

#figure(
  kind: table,
  caption: [Các quy trình nhiều bước có ghi nhận tiến độ],
  table(
    columns: (1.35fr, 0.85fr, 2.25fr),
    align: (left + horizon, left + horizon, left + horizon),
    table.header([Quy trình], [Module], [Việc thực hiện]),
    [Đăng nhập], [Tài khoản], [Tìm định danh hoặc tạo tài khoản ở lần đầu; trùng thì không ghi gì [6]],
    [Gửi mã email], [Tài khoản], [Kiểm hạn mức gửi, gửi mã sáu chữ số],
    [Đăng tin, sửa tin, mở bán], [Tin đăng], [Kiểm hạn mức số tin, chép ảnh vào tin, chuyển tin sang đang bán, báo IndexNow],
    [Nhúng tin], [Tin đăng], [Tạo vector văn bản và ảnh của tin; mỗi tin một lượt chạy tại một thời điểm],
    [Xử lý ảnh, dọn ảnh thừa], [Media], [Kiểm định dạng, thu nhỏ, bỏ thông tin kèm ảnh; xóa tệp không dùng sau 24 giờ],
    [AI đọc tin], [Hỗ trợ đăng tin], [Đọc video hoặc một ảnh thành bản nháp tin đăng trong 2 phút],
    [Nhập tin Chợ Tốt], [Chợ Tốt], [Soạn và đăng tin nhập; kiểm tra trang đã liên kết mỗi giờ],
    [Gửi, phát tin nhắn], [Trò chuyện], [Gửi tin nhắn, phát tới người nhận khi ảnh đính kèm xử lý xong],
    [Kiểm tra lừa đảo], [Uy tín], [Đọc 20 tin nhắn gần nhất của một cuộc trò chuyện, ghi cảnh báo],
    [Yêu cầu COD], [Giao dịch], [Kiểm hạn mức, tạo đơn chờ tạo đơn, hẹn 3 ngày cho người bán],
    [Tạo đơn gửi hàng], [Giao dịch], [Giữ chỗ tin, tạo vận đơn, lưu đơn, hủy yêu cầu COD khác],
    [Thời hạn của đơn], [Giao dịch], [Hủy khi người bán hay hãng quá 3 ngày; tự hoàn tất 3 ngày sau khi giao; hỏi lại hãng mỗi 2 giờ; xét thất lạc sau 30 ngày đang giao],
    [Nhận trạng thái vận đơn], [Vận chuyển, Giao dịch], [Lưu trạng thái hãng báo, bỏ bản trùng, chuyển trạng thái đơn đúng một lần],
    [Mở phiếu hỗ trợ], [Hỗ trợ], [Tạo phiếu và cuộc trò chuyện của phiếu],
    [Hết hạn thanh toán], [Thanh toán], [Sau 15 phút hỏi lại cổng thanh toán rồi ghi đã trả hoặc hết hạn],
    [Lượt đẩy tin hằng ngày], [Đẩy tin], [Mỗi 24 giờ đưa tin lên đầu danh sách tin mới; kết thúc gói khi hết ngày],
    [Quét theo dõi tìm kiếm], [Khám phá], [Mỗi 30 phút tìm tin mới khớp câu đã theo dõi],
    [Việc định kỳ của trợ lý AI], [Trợ lý AI], [Đóng lượt hỏi bị mất, xóa dữ liệu quá hạn, đồng bộ cài đặt AI sang Bifrost mỗi 5 phút],
  ),
)

=== Tin báo giữa các module

Khi một đơn COD hay một tin đăng đổi trạng thái, module gây ra thay đổi ghi tin báo vào một bảng của cơ sở dữ liệu trong cùng giao dịch với thay đổi đó, nên không có trường hợp đơn đã đổi mà module khác không biết (AD-04). Một bộ phận trong máy chủ đọc bảng này ngay sau mỗi lần ghi và mỗi giây một lần, chuyển từng tin báo cho Restate kèm mã của tin báo làm mã chống trùng; Restate gọi từng nơi nhận và thử lại riêng từng nơi cho tới khi thành công, nên một nơi nhận lỗi không chặn các nơi khác. Khi Restate tạm ngừng, tin báo nằm chờ trong bảng và được gửi khi Restate chạy lại, với khoảng chờ tăng dần tối đa một giờ. Hình 4.2 lấy ví dụ lúc người mua bấm đã nhận hàng.

#fig(
  [Luồng thông tin giữa các module khi một đơn hoàn tất],
  spacing: (9mm, 14mm),
  np((0, 0), [Người mua\ #text(size: 8.5pt)[bấm đã nhận hàng]], shape: rect, name: <f-hang>),
  ncore((1, 0), [Giao dịch\ #text(size: 8.5pt, weight: 400)[đơn chuyển hoàn tất]], shape: rect, name: <f-gd>),
  np((2, 0), [Tin đăng\ #text(size: 8.5pt)[tin đã bán, rời kết quả tìm\ ngay trong cùng lần ghi]], shape: rect, name: <f-tin>),
  np((0, 1), [Trò chuyện\ #text(size: 8.5pt)[tin nhắn giao dịch\ trong cuộc trò chuyện]], shape: rect, name: <f-ct>),
  np((1, 1), [Thông báo\ #text(size: 8.5pt)[báo bên kia\ đơn đã hoàn tất]], shape: rect, name: <f-tb>),
  np((2, 1), [Giao dịch\ #text(size: 8.5pt)[phiên khác trên tin: bỏ giá\ đang mở, hủy yêu cầu COD]], shape: rect, name: <f-gd2>),
  np((3, 1), [Chợ Tốt\ #text(size: 8.5pt)[nhắc người bán\ ẩn tin bên Chợ Tốt]], shape: rect, name: <f-cht>),
  edge(<f-hang>, <f-gd>, "-|>"),
  edge(<f-gd>, <f-tin>, "-|>", rel[bán tin]),
  edge(<f-gd>, <f-ct>, "-|>", stroke: (dash: "dashed"), label-side: right, rel[đơn đã đổi]),
  edge(<f-gd>, <f-tb>, "-|>", stroke: (dash: "dashed")),
  edge(<f-tin>, <f-gd2>, "-|>", stroke: (dash: "dashed"), label-side: right, rel[tin đã bán]),
  edge(<f-tin>, <f-cht>, "-|>", stroke: (dash: "dashed")),
  node((3, 0), align(left, text(size: 8pt)[
    #box(line(length: 9mm, stroke: 1.1pt + muted), baseline: -0.3em) bước trong quy trình\
    #box(line(length: 9mm, stroke: (paint: muted, thickness: 1.1pt, dash: "dashed")), baseline: -0.3em) tin báo
  ]), stroke: none, fill: none),
)

Tin báo chỉ nói điều gì đã xảy ra với đối tượng nào; nơi nhận tự hỏi lại trạng thái hiện tại của đối tượng đó qua giao diện dịch vụ của module nguồn. Vì vậy tin đến chậm, đến sai thứ tự hay đến hai lần đều cho cùng kết quả; nơi nhận ghi dữ liệu của mình với mã suy ra từ mã tin báo, nên lần giao thứ hai không ghi thêm gì. Theo cách này, module giao dịch bỏ giá đang mở và hủy yêu cầu COD khi tin bị sửa giá, ẩn, bán hay xóa; module trò chuyện đưa mỗi bước của phiên trả giá thành một tin nhắn giao dịch; module khám phá báo người đã lưu tin khi tin giảm giá và ghi tin mới cho các câu theo dõi; module uy tín chạy kiểm tra lừa đảo sau mỗi tin nhắn; module đẩy tin bắt đầu gói khi thanh toán thành công; module thông báo báo cho người dùng mọi thay đổi của phiên trả giá, đơn COD, đánh giá, phiếu hỗ trợ, gói đẩy tin và tin nhập từ Chợ Tốt; khi một tài khoản bị xóa, mỗi module tự xóa dữ liệu của tài khoản đó.

Màn hình đang mở trên ứng dụng và website được cập nhật qua một kết nối WebSocket. Mỗi tài khoản có một dãy sự kiện đánh số tăng dần; khi mất kết nối, ứng dụng nối lại kèm số cuối cùng đã nhận và nhận đúng phần đã lỡ, còn nếu phần đó đã quá 30 ngày thì máy chủ báo ứng dụng tải lại toàn bộ. Sự kiện chỉ nói tin nhắn, phiên trả giá, đơn COD hay thông báo nào vừa đổi, ứng dụng tự lấy dữ liệu mới, nên một sự kiện bị lỡ chỉ làm màn hình cập nhật chậm hơn chứ không hiển thị sai. Ứng dụng không giữ được kết nối thì đọc cùng dãy sự kiện qua giao diện lập trình thông thường.

== Thiết kế uy tín và cảnh báo lừa đảo

Hệ thống không phán xử từng vụ việc, nên thông tin giúp người dùng quyết định có giao dịch với một người hay không đi qua hai kênh: số liệu uy tín và cảnh báo trong cuộc trò chuyện. Uy tín là các số liệu hệ thống đã có sẵn, không có điểm hay bậc, và hạn mức như nhau cho mọi tài khoản (BR-TRS-05). Hình 4.3 cho thấy nguồn của từng số liệu và nơi nó hiện. Mỗi số liệu đến từ module đang giữ dữ liệu gốc và được module màn hình đọc khi trang được mở, nên không có bảng điểm riêng nào có thể lệch với dữ liệu thật. Một phần số liệu chỉ chủ tài khoản thấy ở trang Uy tín của bạn (UC-TRS-04), như số đơn COD giao không thành khi mua.

#fig(
  [Nguồn của các số liệu uy tín và nơi chúng hiện],
  spacing: (13mm, 3mm),
  np((0, 0), align(left, text(size: 9pt)[
    *Uy tín*\
    đánh giá khi bán, khi mua:\ #h(1em) số sao trung bình, số lượt
  ]), shape: rect, name: <r-dg>),
  np((0, 1), align(left, text(size: 9pt)[
    *Tin đăng*\
    số món đã bán; số tin đang bán
  ]), shape: rect, name: <r-tin>),
  np((0, 2), align(left, text(size: 9pt)[
    *Trò chuyện*\
    thời gian trả lời thường lệ;\
    tỉ lệ trả lời trong 24 giờ,\ #h(1em) từ 5 cuộc trò chuyện trong 90 ngày
  ]), shape: rect, name: <r-ct>),
  np((0, 3), align(left, text(size: 9pt)[
    *Giao dịch*\
    số đơn COD và số đơn giao không\ #h(1em) thành khi mua, trong 90 ngày;\
    số đơn COD đang mở
  ]), shape: rect, name: <r-gd>),
  np((0, 4), align(left, text(size: 9pt)[
    *Tài khoản*\
    ngày tham gia, số người theo dõi,\
    đã xác minh số điện thoại
  ]), shape: rect, name: <r-tk>),
  ncore((1.1, 2), [Màn hình\ #text(size: 8.5pt, weight: 400)[ghép số liệu\ khi trang được mở]], shape: rect, name: <r-man>),
  nr((2.2, 1), align(left, text(size: 9pt)[
    *Hồ sơ người bán, trang tin*\
    #text(size: 8pt)[(ai cũng xem)]\
    số sao, số món đã bán,\
    thời gian trả lời, ngày tham gia,\
    người theo dõi, đã xác minh\ #h(1em) số điện thoại
  ]), shape: rect, name: <r-pub>),
  nr((2.2, 3), align(left, text(size: 9pt)[
    *Uy tín của bạn*\
    #text(size: 8pt)[(chỉ chủ tài khoản)]\
    các số liệu trên, tỉ lệ trả lời,\
    đơn COD và đơn giao không thành;\
    hạn mức chung: 20 tin đang bán,\ #h(1em) 3 đơn COD đang mở khi mua
  ]), shape: rect, name: <r-own>),
  edge(<r-dg>, <r-man>, "-|>"),
  edge(<r-tin>, <r-man>, "-|>"),
  edge(<r-ct>, <r-man>, "-|>"),
  edge(<r-gd>, <r-man>, "-|>"),
  edge(<r-tk>, <r-man>, "-|>"),
  edge(<r-man>, <r-pub>, "-|>"),
  edge(<r-man>, <r-own>, "-|>"),
)

Đánh giá hai chiều được thiết kế để giảm đánh giá trả đũa (BR-TRS-04). Sau khi đơn hoàn tất hoặc giao không thành, mỗi bên có một đánh giá về bên kia; đơn mà hãng làm mất hàng thì không được đánh giá, vì đó không phải lỗi của bên nào. Một đánh giá chỉ hiện với người được đánh giá và người ngoài khi bên kia cũng đã đánh giá, hoặc khi đã qua 7 ngày kể từ lúc đơn đóng. Người viết chỉ sửa hay xóa được khi đánh giá còn ẩn; người được đánh giá trả lời được một lần, sau đó đánh giá khóa lại. Hồ sơ hiện hai điểm sao riêng, khi bán và khi mua, vì người bán và người mua chịu các rủi ro khác nhau.

Cảnh báo lừa đảo chạy sau mỗi tin nhắn có chữ trong cuộc trò chuyện giữa hai người dùng (BR-TRS-06); cuộc trò chuyện của phiếu hỗ trợ không được kiểm. Mỗi cuộc trò chuyện chỉ có một lượt kiểm chạy tại một thời điểm, bỏ qua nếu 20 tin nhắn gần nhất không đổi so với lần trước, và tối đa 50 lượt trong 24 giờ. Trước khi đưa cho bộ phát hiện, hệ thống thay số điện thoại, chuỗi 8 đến 19 chữ số như số tài khoản hay số thẻ, email và link (chỉ giữ tên miền) bằng ký hiệu giữ chỗ; số tiền có đơn vị được giữ. Bộ phát hiện chỉ chọn mã trong một danh sách dấu hiệu cố định, gồm bảy dấu hiệu trong tin nhắn và hai dữ kiện về tài khoản mới và giá thấp bất thường (Bảng 5.1). Cảnh báo chỉ hiện khi có ít nhất một dấu hiệu trong tin nhắn; hai dữ kiện chỉ đi kèm làm bằng chứng, và người bị nghi không bao giờ thấy cảnh báo về mình. Bộ phát hiện đứng sau một giao diện riêng: hiện nay là mô hình ngôn ngữ; mỗi lượt kiểm chỉ lưu mã tin nhắn đã đọc và các dấu hiệu, không lưu văn bản, nên sau này có thể thay bằng một mô hình được huấn luyện trên chính các kết quả đã lưu mà không đổi bảng dữ liệu, giao diện lập trình hay ứng dụng.

== Thiết kế dữ liệu

Mọi module lưu dữ liệu trong một cơ sở dữ liệu PostgreSQL có ParadeDB, cung cấp chỉ mục toàn văn và vector cho tìm kiếm; ảnh, video và tệp của trợ lý AI nằm trong kho đối tượng, cơ sở dữ liệu chỉ giữ khóa của chúng. Hình 4.4 là sơ đồ thực thể quan hệ mức khái niệm của phần mua bán, các thực thể được nhóm theo module quản lý bằng khung nét đứt. Quan hệ vượt khung chỉ là mã tham chiếu: module này ghi mã đối tượng của module kia chứ không đọc thẳng dữ liệu của nó.

#fig(
  [Sơ đồ thực thể quan hệ mức khái niệm, nhóm theo module],
  spacing: (13mm, 11mm),
  edge-stroke: 1pt + blue-s,
  label-wrapper: wlabel,
  label-size: 8pt,
  nent((0, 0), <e-addr>, [ĐỊA CHỈ]),
  nent((0, 1), <e-acc>, [TÀI KHOẢN]),
  nent((0, 2.2), <e-conv>, [CUỘC TRÒ CHUYỆN]),
  nent((0, 3.2), <e-msg>, [TIN NHẮN]),
  nent((-1, 2.2), <e-tick>, [PHIẾU HỖ TRỢ]),
  nent((1, 0), <e-cat>, [DANH MỤC]),
  nent((1, 1), <e-lst>, [TIN ĐĂNG]),
  nent((1, 2), <e-com>, [PHƯỜNG/XÃ]),
  nent((1, 3.2), <e-boost>, [LƯỢT MUA\ ĐẨY TIN]),
  nent((2, 4.6), <e-pay>, [LẦN THANH TOÁN]),
  nent((2, 0), <e-mv>, [LƯỢT TRẢ GIÁ]),
  nent((2, 1), <e-deal>, [PHIÊN TRẢ GIÁ]),
  nent((2, 2), <e-ord>, [ĐƠN COD]),
  nent((2, 3.2), <e-link>, [LIÊN KẾT HÃNG]),
  nent((3, 2), <e-rev>, [ĐÁNH GIÁ]),
  nent((-1, 3.5), <e-scam>, [CẢNH BÁO\ LỪA ĐẢO]),

  ngroup((<e-addr>, <e-acc>)), gtitle((0, -0.55), [tài khoản]),
  ngroup((<e-conv>, <e-msg>)), gtitle((0, 3.72), [trò chuyện]),
  ngroup((<e-tick>,)), gtitle((-1, 2.72), [hỗ trợ]),
  ngroup((<e-cat>, <e-lst>, <e-com>)), gtitle((1, -0.55), [tin đăng]),
  ngroup((<e-boost>,)), gtitle((1, 3.78), [đẩy tin]),
  ngroup((<e-pay>,)), gtitle((2, 5.12), [thanh toán]),
  ngroup((<e-mv>, <e-deal>, <e-ord>)), gtitle((2, -0.55), [giao dịch]),
  ngroup((<e-link>,)), gtitle((2, 3.72), [vận chuyển]),
  ngroup((<e-rev>,)), gtitle((3, 1.48), [uy tín]),
  ngroup((<e-scam>,)), gtitle((-1, 4.08), [uy tín]),

  edge(<e-acc>, <e-addr>, "1-n", [có]),
  edge(<e-acc>, <e-lst>, "1-n", [đăng bán]),
  edge(<e-acc>, <e-deal>, "1-n", bend: 32deg, label-pos: 0.8, [mua qua]),
  edge(<e-acc>, <e-conv>, "n-n", [tham gia]),
  edge(<e-conv>, <e-msg>, "1-n", [chứa]),
  edge(<e-tick>, <e-conv>, "1-1", [mở]),
  edge(<e-cat>, <e-lst>, "1-n", [phân loại]),
  edge(<e-com>, <e-lst>, "1-n", [vị trí]),
  edge(<e-lst>, <e-boost>, "1-n", bend: 50deg, label-pos: 0.62, [được đẩy]),
  edge(<e-boost>, <e-pay>, "1-1", [trả qua]),
  edge(<e-lst>, <e-deal>, "1-n", [được trả giá]),
  edge(<e-deal>, <e-mv>, "1-n", [ghi]),
  edge(<e-deal>, <e-ord>, "1-n", [sinh]),
  edge(<e-ord>, <e-link>, "n-1", [gửi qua]),
  edge(<e-ord>, <e-rev>, "1-n", [được]),
  edge(<e-conv>, <e-scam>, "1-1?", [có]),
)

Mỗi tin đăng có nhiều phiên trả giá nhưng mỗi người mua chỉ có một phiên trả giá trên một tin; mỗi phiên trả giá có thể sinh nhiều đơn theo thời gian, vì khi đơn giao không thành hoặc bị hủy, phiên trả giá trở về đang trả giá; mỗi đơn có tối đa hai đánh giá, một của mỗi bên. Mỗi lượt mua gói đẩy tin có đúng một lần thanh toán, và một tin chỉ có tối đa một gói đang chờ trả hoặc đang chạy. Một phiếu hỗ trợ là một cuộc trò chuyện loại hỗ trợ giữa người dùng và hệ thống, nên tin nhắn của phiếu dùng chung mọi chức năng của trò chuyện. Mỗi cuộc trò chuyện có tối đa một cảnh báo lừa đảo đang hiệu lực. Dữ liệu của trợ lý AI (cuộc trò chuyện, lượt hỏi, yêu cầu duyệt, tệp, không gian làm việc) thuộc module trợ lý AI và chỉ tham chiếu tới tài khoản hay phiếu hỗ trợ bằng mã. Bảng 4.4 tóm tắt dữ liệu chính của từng module cùng những quy tắc mà cơ sở dữ liệu trực tiếp bảo đảm bằng ràng buộc duy nhất hoặc ràng buộc kiểm tra, để luật nghiệp vụ đúng ngay cả khi có lỗi lập trình ở phía trên.

#figure(
  kind: table,
  caption: [Dữ liệu chính theo module và các quy tắc được bảo đảm],
  table(
    columns: (0.75fr, 1.45fr, 2.6fr),
    align: (left + horizon, left + horizon, left + horizon),
    table.header([Module], [Dữ liệu], [Quy tắc được bảo đảm]),
    [Tài khoản], [Tài khoản, định danh, phiên, địa chỉ], [Mỗi số điện thoại hoặc email chỉ gắn với một tài khoản; mỗi mã làm mới phiên chỉ dùng được một lần; tối đa 10 địa chỉ],
    [Tin đăng], [Tin đăng, nháp, danh mục, phường/xã], [Mỗi tin có 1 đến 10 ảnh; tin đang giữ chỗ phải ghi người mua; vị trí chỉ lưu đến 3.321 phường/xã sau sáp nhập 2025; chỉ mục tìm kiếm cập nhật cùng giao dịch ghi tin],
    [Khám phá], [Cách đọc câu, tin đã lưu, câu theo dõi], [Cách đọc câu lưu theo câu tìm, không gắn tài khoản, hết hạn sau 7 ngày],
    [Giao dịch], [Phiên trả giá, lượt trả giá, đơn COD], [Mỗi người mua một phiên trả giá trên một tin; mỗi phiên trả giá một đơn đang mở; mỗi tin một đơn đã gửi; đơn đã hủy phải có lý do],
    [Vận chuyển], [Liên kết hãng, sự kiện vận đơn], [Mỗi người bán tối đa một tài khoản mỗi hãng; khóa kết nối được mã hóa],
    [Trò chuyện], [Cuộc trò chuyện, tin nhắn], [Mỗi cặp người dùng chỉ có một cuộc trò chuyện; mỗi phiếu một cuộc trò chuyện riêng],
    [Uy tín], [Đánh giá, báo cáo, cảnh báo], [Mỗi bên tối đa một đánh giá trên một đơn và một câu trả lời trên một đánh giá],
    [Đẩy tin, thanh toán], [Lượt mua, lần thanh toán], [Mỗi tin tối đa một gói đang chờ trả hoặc đang chạy; kết quả cổng thanh toán báo về chỉ được ghi một lần],
    [Trang điều hành], [Nhân viên, phiên, nhật ký kiểm toán], [Email nhân viên không trùng; mọi thao tác ghi của nhân viên có dòng nhật ký trong cùng giao dịch],
    [Trợ lý AI], [Cuộc trò chuyện, lượt hỏi, yêu cầu duyệt], [Mỗi tài khoản hoặc phiếu một cuộc trò chuyện chung; mỗi cuộc trò chuyện tối đa một lượt đang chạy; mỗi yêu cầu duyệt chỉ được quyết một lần],
  ),
)

Một thay đổi được ghi thành một lô: dữ liệu, tin báo của nó, sự kiện cho kênh thời gian thực và, với thao tác của nhân viên, dòng nhật ký kiểm toán cùng được ghi hoặc cùng bị hủy. Khi hai thao tác cùng sửa một phiên trả giá, ví dụ người bán phản giá đúng lúc người mua chấp nhận giá cũ, chỉ lượt đến trước được ghi: mỗi dòng mang mã của lần ghi cuối, lượt ghi phải nêu mã nó đã đọc và chỉ được nhận khi mã đó chưa đổi. Lượt sau được báo phiên trả giá vừa thay đổi, ứng dụng hiện giá mới để người dùng quyết định lại (AD-03). Hạn mức trải trên nhiều dòng như số đơn COD đang mở hay số tin đang bán được đếm dưới một khóa theo tài khoản: người mua chưa có đơn nào đang mở mà gửi cùng lúc năm yêu cầu COD thì đúng ba yêu cầu được nhận.

== Thiết kế các luồng xử lý chính

Hình 4.5 là trình tự của UC-DEAL-04. Khi người bán tạo đơn gửi hàng, quy trình của module giao dịch kiểm đơn còn ở trạng thái chờ tạo đơn, người gọi là người bán và tin còn hợp lệ, rồi nhờ module tin đăng giữ tin cho người mua này trước khi gọi hãng. Module vận chuyển tạo vận đơn trên tài khoản hãng của chính người bán: thu hộ tiền hàng, đặt chế độ người nhận trả phí vận chuyển, cho xem hàng khi nhận, và dùng mã đơn của hệ thống làm mã tham chiếu tại hãng, nên lần thử lại tìm thấy vận đơn đã tạo thay vì tạo vận đơn thứ hai. Nếu hãng từ chối, tin được trả lại và người bán nhận lý do. Khi hãng nhận, đơn chuyển sang đã gửi cùng tin báo về bước này, và các yêu cầu COD khác trên cùng tin tự hủy với lý do đã gửi cho người khác (BR-DEAL-04). Quy trình hẹn 3 ngày cho hãng lấy hàng và bắt đầu hỏi lại hãng mỗi 2 giờ; người mua và những người bị hủy yêu cầu được module thông báo báo qua tin báo. Nếu máy chủ gặp sự cố giữa chừng, quy trình tiếp tục từ bước đã xong (NFR-DUR-01); người bán bấm lặp cùng mã yêu cầu chỉ nhận lại đơn đã tạo (NFR-IDEM-01).

#fig(
  [Sơ đồ trình tự UC-DEAL-04: người bán tạo đơn gửi hàng],
  spacing: (9mm, 4.2mm),
  np((0, 0), [:Người bán], shape: rect),
  ncore((1, 0), [Giao dịch], shape: rect),
  np((2, 0), [Tin đăng], shape: rect),
  np((3, 0), [Vận chuyển], shape: rect),
  np((4, 0), [Hãng vận chuyển], shape: rect),
  np((5, 0), [Thông báo], shape: rect),
  ..lifelines(6, y1: 33.8),
  msg(0, 1, 1.9, ml[1\. Tạo đơn gửi hàng]),
  durable(1, 3.9, text(size: 8.5pt)[2\. Kiểm đơn, người bán, tin]),
  msg(1, 2, 7.1, ml[3\. Giữ tin cho người mua này]),
  rmsg(2, 1, 9.1, ml[4\. Tin đang giữ chỗ]),
  msg(1, 3, 11.1, ml[5\. Tạo vận đơn trên tài khoản người bán]),
  msg(3, 4, 14.0, ml[6\. Tạo vận đơn: thu hộ,\ người nhận trả phí, cho xem hàng]),
  ..khung("alt", 0.55, 4.45, 15.9, 24.4),
  dkien(1.0, 16.3, text(size: 8pt)[hãng nhận]),
  rmsg(4, 3, 17.7, ml[7\. Mã vận đơn, phí]),
  rmsg(3, 1, 19.3, ml[8\. Vận đơn, phí]),
  ngan(0.55, 4.45, 20.2),
  dkien(1.05, 20.7, text(size: 8pt)[hãng từ chối]),
  rmsg(4, 3, 22.0, ml[7'. Lý do từ chối]),
  msg(1, 2, 23.8, ml[8'. Trả lại tin; báo lý do cho người bán]),
  durable(1, 27.8, text(size: 8.5pt)[9\. Lưu đơn đã gửi kèm tin báo;\ hủy yêu cầu COD khác; hẹn 3 ngày]),
  rmsg(1, 0, 31.0, ml[10\. Đơn đã gửi]),
  msg(1, 5, 32.8, ml[11\. Tin báo: đơn đã gửi, yêu cầu bị hủy]),
  nr((5.0, 28.4), text(size: 8pt)[Sự cố giữa chừng:\ chạy tiếp từ bước\ đã xong; cùng mã đơn\ nên không có\ vận đơn thứ hai], shape: rect),
)

Hình 4.6 là trình tự của UC-DSC-01 với người đã đăng nhập. Tìm kiếm chia cho hai module: module tin đăng giữ chỉ mục và chạy một truy vấn có cấu trúc, còn module khám phá biến câu người mua gõ thành truy vấn đó. Module khám phá tìm cách đọc đã lưu của câu này. Nếu chưa có và người này chưa dùng hết 200 lượt đọc trong ngày, nó gửi câu cho mô hình ngôn ngữ qua cổng AI một lần kèm lược đồ trả lời cố định; mô hình trả về các tín hiệu ưu tiên, một câu viết lại đúng chính tả cho vector văn bản và một mô tả hình dáng món hàng cho vector ảnh. Module khám phá đối chiếu từng tín hiệu với danh mục và địa giới thật, bỏ giá trị không khớp, rồi lưu cách đọc trong 7 ngày (BR-DSC-01). Khung alt thể hiện trần thời gian: mô hình lỗi hoặc quá 4 giây thì chỉ có câu gốc, không có chip, và các phụ kiện bị đẩy xuống cuối; khách chưa đăng nhập luôn đi nhánh này. Sau đó module tin đăng chạy tối đa bốn danh sách trong cùng một câu truy vấn, gồm tìm theo từ khóa BM25 [12], vector văn bản, vector ảnh và điểm cộng theo tín hiệu, rồi hợp nhất thứ hạng [5].

#fig(
  [Sơ đồ trình tự UC-DSC-01: tìm kiếm bằng câu tự nhiên],
  spacing: (11mm, 4.2mm),
  np((0, 0), [:Người mua], shape: rect),
  ncore((1, 0), [Khám phá], shape: rect),
  np((2, 0), [Cách đọc đã lưu], shape: rect),
  np((3, 0), [Mô hình ngôn ngữ\ #text(size: 8pt)[qua cổng AI]], shape: rect),
  np((4, 0), [Tin đăng], shape: rect),
  ..lifelines(5, y1: 34.4),
  msg(0, 1, 1.9, ml[1\. Câu nhu cầu, bộ lọc]),
  msg(1, 2, 3.7, ml[2\. Tìm cách đọc của câu]),
  rmsg(2, 1, 5.5, ml[3\. Chưa có]),
  ..khung("alt", 0.75, 3.45, 7.4, 22.6),
  dkien(1.45, 7.8, text(size: 8pt)[dưới 200 lượt/ngày, trong 4 s]),
  msg(1, 3, 9.6, ml[4\. Câu, lược đồ trả lời]),
  rmsg(3, 1, 12.4, ml[5\. Tín hiệu ưu tiên, câu viết lại,\ mô tả hình dáng]),
  step(1, 14.6, text(size: 8.5pt)[6\. Đối chiếu với danh mục,\ địa giới thật]),
  msg(1, 2, 18.0, ml[7\. Lưu 7 ngày]),
  ngan(0.75, 3.45, 19.0),
  dkien(1.45, 19.5, text(size: 8pt)[khách, hết lượt, quá 4 s hoặc lỗi]),
  step(1, 21.2, text(size: 8.5pt)[6'. Chỉ câu gốc, đẩy phụ kiện xuống]),
  msg(1, 4, 26.0, ml[8\. Cụm từ, bộ lọc, điểm cộng, vector]),
  step(4, 28.2, text(size: 8.5pt)[9\. BM25, vector văn bản,\ vector ảnh; hợp nhất]),
  rmsg(4, 1, 31.6, ml[10\. Tin đã xếp hạng]),
  rmsg(1, 0, 33.4, ml[11\. Tin, chip, câu diễn giải]),
)

== Thiết kế các chức năng AI

Hệ thống dùng hai loại mô hình. Mô hình từ xa, gồm mô hình ngôn ngữ và mô hình vector văn bản (mặc định là BGE-M3 [4]), chỉ được gọi qua cổng AI Bifrost; không chỗ nào trong máy chủ gọi thẳng nhà cung cấp (ADR-0004). Mô hình tự chạy gồm nhận dạng tiếng nói tiếng Việt, cắt khung hình video và mô hình vector ảnh SigLIP 2 [13], chạy trên CPU trong module AI. Mỗi mục đích gọi mô hình, gọi là một agent trong phần Cài đặt AI, có hạn mức chi tiêu theo tháng; mỗi phần mã dùng nó có khóa ảo riêng, chỉ được gọi đúng mô hình và các mô hình dự phòng đã chọn. Máy chủ tự ghi các agent, khóa, giá và hạn mức vào Bifrost từ phần Cài đặt AI của trang điều hành, mỗi 5 phút và ngay sau mỗi lần quản trị viên sửa, nên một chức năng dùng quá mức chỉ làm chính chức năng đó tạm ngừng (AD-07). Hệ thống dùng AI ở bảy chỗ, liệt kê trong Bảng 4.5. Mỗi chỗ có một quy tắc chặn rủi ro riêng, và ở chỗ nào AI lỗi hay hết hạn mức thì người dùng vẫn đi tiếp được.

#figure(
  kind: table,
  caption: [Các chức năng AI của hệ thống],
  table(
    columns: (1fr, 1.5fr, 1.5fr, 1.8fr),
    align: (left + horizon, left + horizon, left + horizon, left + horizon),
    table.header([Chức năng], [Đầu vào], [Đầu ra], [Giới hạn và khi lỗi]),
    [Đọc tin đăng], [Video (khung hình, tiếng nói) hoặc một ảnh], [Bản nháp tin: tiêu đề, mô tả, danh mục, ảnh], [Người bán sửa mọi ô; mỗi 24 giờ tối đa 30 video, 60 ảnh; 2 phút mỗi lượt; lỗi thì người bán tự điền],
    [Nhập tin Chợ Tốt], [Văn bản tin của người bán trên Chợ Tốt], [Tiêu đề, mô tả của tin nhập], [Bỏ số điện thoại khỏi mô tả; giá ngoài khoảng hợp lệ thì giữ nháp để người bán xem],
    [Gợi ý giá], [Bản nháp tin], [Khoảng giá từ tin tương tự đã bán hoặc đang bán], [Không lưu gì; mô hình vector lỗi thì bỏ phía so sánh đó],
    [Đọc câu tìm], [Câu của người mua đã đăng nhập], [Tín hiệu ưu tiên, câu diễn giải], [Giá trị phải khớp dữ liệu thật; 200 lượt mỗi ngày; quá 4 giây thì tìm bằng câu gốc],
    [Tìm bằng ảnh], [Ảnh người mua chụp], [Tin có ảnh gần nhất], [Chỉ người đã đăng nhập; mô hình lỗi thì báo tạm không tìm được],
    [Cảnh báo lừa đảo], [20 tin nhắn gần nhất đã che thông tin], [Danh sách mã dấu hiệu], [Chỉ cảnh báo, không chặn; người dùng tắt được; lỗi thì bỏ qua lượt kiểm],
    [Trợ lý AI], [Câu hỏi và tệp đính kèm của nhân viên], [Câu trả lời có bảng, sơ đồ, đồ thị; yêu cầu thay đổi], [Theo quyền được cấp và vai trò nhân viên; thay đổi chờ duyệt; 60 giây mỗi lượt; 100 USD mỗi tháng],
  ),
)

=== Trợ lý AI của trang điều hành

Trợ lý AI giúp nhân viên đọc một tài khoản, một phiếu hỗ trợ hay một cuộc trò chuyện riêng bằng câu hỏi thông thường (UC-MOD-08). Vòng lặp của nó theo kiểu suy luận rồi hành động [14]: mô hình đọc câu hỏi, chạy lệnh, đọc kết quả rồi chạy tiếp cho tới khi trả lời. Thiết kế có bốn phần, như Hình 4.7. Trang điều hành chỉ gọi máy chủ. Máy chủ giữ cuộc trò chuyện, mở lượt hỏi, cấp cho lượt một mã chỉ dùng được trong lượt đó, rồi giao lượt cho dịch vụ chạy trợ lý AI, một dịch vụ riêng trong mạng nội bộ (den). Dịch vụ này gọi mô hình qua cổng AI bằng khóa ảo của trợ lý AI và chạy các lệnh mô hình yêu cầu trong một hộp cách ly. Mọi diễn biến của lượt được truyền về máy chủ, máy chủ lưu lại và chuyển tiếp cho trang điều hành, nên đóng trang thì lượt vẫn chạy (NFR-PERF-02).

#fig(
  [Sơ đồ trình tự một lượt hỏi trợ lý AI có yêu cầu thay đổi],
  spacing: (16mm, 4.2mm),
  np((0, 0), [:Nhân viên\ #text(size: 8pt)[trang điều hành]], shape: rect),
  ncore((1, 0), [Máy chủ], shape: rect),
  np((2, 0), [Dịch vụ trợ lý AI\ #text(size: 8pt)[hộp cách ly]], shape: rect),
  np((3, 0), [Cổng AI], shape: rect),
  ..lifelines(4, y1: 39.4),
  msg(0, 1, 1.9, ml[1\. Câu hỏi, tệp đính kèm]),
  step(1, 4.3, text(size: 8.5pt)[2\. Kiểm quyền, mở lượt,\ cấp mã của lượt]),
  msg(1, 2, 8.8, ml[3\. Chỉ dẫn, lịch sử, công cụ,\ mô hình, hạn chót]),
  rmsg(1, 0, 10.6, ml[4\. Đã nhận (202)]),
  msg(2, 3, 12.4, ml[5\. Gọi mô hình]),
  rmsg(3, 2, 14.2, ml[6\. Lệnh cần chạy]),
  msg(2, 1, 16.0, ml[7\. Lệnh đọc dữ liệu]),
  rmsg(1, 2, 17.8, ml[8\. Kết quả theo quyền nhân viên]),
  msg(2, 1, 19.6, ml[9\. Lệnh thay đổi, như tạm khóa]),
  step(1, 21.6, text(size: 8.5pt)[10\. Lưu yêu cầu duyệt,\ không chạy]),
  rmsg(1, 2, 25.2, ml[11\. Đang chờ nhân viên duyệt]),
  rmsg(1, 0, 27.0, ml[12\. Thẻ duyệt, câu trả lời (luồng sự kiện)]),
  msg(0, 1, 28.8, ml[13\. Bấm Duyệt]),
  step(1, 31.4, text(size: 8.5pt)[14\. Kiểm quyền cả hai người;\ chạy yêu cầu dưới tên người\ duyệt, ghi nhật ký kiểm toán]),
  rmsg(1, 0, 35.6, ml[15\. Đã duyệt, kết quả]),
  msg(1, 2, 38.4, ml[16\. Kết quả cho lượt đang chạy\ hoặc lượt kế tiếp]),
)

Trợ lý AI chạm tới dữ liệu chỉ bằng một lệnh trong hộp cách ly, mỗi công cụ của lệnh là một chức năng của giao diện lập trình trang điều hành. Lệnh không giữ mã nào: nó gửi yêu cầu qua một cổng nội bộ của dịch vụ, dịch vụ chuyển cho máy chủ, và máy chủ thực hiện yêu cầu bằng mã của lượt, với quyền của nhân viên đã hỏi. Mỗi lời gọi qua năm lớp kiểm: mã của lượt còn hiệu lực; chức năng thuộc các quyền mà quản trị viên cấp cho trợ lý AI, như đọc phiếu hay tạm khóa tài khoản; yêu cầu đúng đặc tả; nhân viên còn hoạt động và vai trò cho phép, nên lượt của điều phối viên không thấy nhật ký kiểm toán hay giám sát; và cuối cùng là kiểm tra riêng của chức năng đó. Mọi chức năng không phải đọc đều trở thành yêu cầu duyệt thay vì chạy (AD-08). Yêu cầu được lưu nguyên như lúc sẽ chạy và hiện thành một thẻ trong cuộc trò chuyện. Khi một nhân viên bấm duyệt, hệ thống kiểm lại cả người trợ lý AI làm việc cho lẫn người duyệt, rồi chạy yêu cầu qua toàn bộ giao diện lập trình bằng phiên của người duyệt, nên nhật ký kiểm toán ghi tên người duyệt (BR-MOD-03). Kết quả duyệt, từ chối hay lỗi đến với trợ lý AI đúng một lần, như kết quả của lệnh đã yêu cầu. Một chỉ dẫn giấu trong tin nhắn của người dùng vì vậy chỉ có thể khiến trợ lý AI xin một thay đổi sai, và nhân viên đọc thẻ rồi từ chối.

Hộp cách ly không có mạng nào ngoài địa chỉ nội bộ của chính nó, có môi trường rỗng và không giữ khóa nào của hệ thống. Ngoài cổng lệnh, nó chỉ ra ngoài được qua một kho gói thư viện trong hệ thống, kho này từ chối các phiên bản phát hành trong 7 ngày gần nhất để chặn gói vừa bị chiếm hay giả tên; và, khi quản trị viên bật internet trong cài đặt, qua một proxy chỉ cho đi các tên miền đã liệt kê, hỏi nhân viên trong cuộc trò chuyện trước khi tới tên miền khác, và luôn từ chối địa chỉ nội bộ. Khóa mà nhân viên đưa cho cuộc trò chuyện (secrets) được mã hóa khi lưu, đến hộp cách ly thành biến môi trường của lệnh, và mọi chỗ giá trị của nó sắp tới mô hình đều bị thay bằng tên của khóa, nên mô hình không bao giờ đọc được giá trị. Mỗi cuộc trò chuyện có một không gian làm việc lưu trong kho đối tượng, giữ hai phiên bản mới nhất, tối đa 1 GB, và bị xóa sau 30 ngày không dùng; tệp nhân viên đính kèm được đưa vào đó trước khi mô hình đọc. Quản trị viên có thể cho trợ lý AI mở trợ lý phụ để đọc một phần việc dài; trợ lý phụ chỉ đọc, không có internet và không thay đổi gì.

Mỗi tài khoản hoặc phiếu hỗ trợ có một cuộc trò chuyện với trợ lý AI dùng chung cho mọi nhân viên, nên ca sau thấy ca trước đã hỏi gì; cuộc trò chuyện không gắn bản ghi nào chỉ người mở thấy. Câu trả lời viết bằng Markdown, có bảng, sơ đồ, đồ thị, thẻ trỏ tới bản ghi và nút trả lời nhanh. Một lượt có hạn chót theo cài đặt, từ 10 đến 300 giây, mặc định 60 giây; mỗi nhân viên gửi tối đa 30 câu hỏi một phút; lượt lặp lại cùng lệnh và cùng kết quả 3 bước liền thì dừng; lịch sử quá dài được mô hình tóm tắt rồi chạy tiếp; hết hạn mức tháng thì lượt dừng và ô hỏi khóa tới khi hạn mức được làm mới. Nhân viên tạm dừng, dừng hẳn, viết thêm để lái hướng hoặc cho lượt chạy tiếp. Mỗi lời gọi của trợ lý AI được ghi lại kèm lượt, chức năng và nhân viên đã hỏi trong 90 ngày; cuộc trò chuyện không hoạt động 180 ngày bị xóa, và khi người dùng xóa tài khoản, kết quả lệnh trong cuộc trò chuyện về tài khoản đó bị xóa trắng (NFR-PRIV-02).

== Chức năng cung cấp cho ứng dụng và bảo vệ người dùng

Mọi chức năng mà ứng dụng, website và trang điều hành gọi tới được mô tả trước trong một bản đặc tả chung [19], dùng làm căn cứ cho cả lập trình lẫn kiểm thử; trợ lý AI cũng dùng chính bản đặc tả này. Khi một thao tác bị từ chối, bên gọi luôn nhận được mã lỗi cụ thể để báo cho người dùng, ví dụ giá đã đổi, cần đăng nhập lại hoặc đã đủ 3 đơn COD đang mở, kèm mã tra cứu để đối chiếu nhật ký. Thao tác tạo dữ liệu mang mã yêu cầu, nên người dùng bấm hai lần hoặc mạng chập chờn khiến ứng dụng gửi lại thì kết quả vẫn chỉ là một (AD-02); thao tác còn lại tự chống trùng theo nội dung được ghi. Bảng 4.6 tóm tắt các nhóm chức năng tiêu biểu.

#figure(
  kind: table,
  caption: [Các nhóm chức năng tiêu biểu cung cấp cho ứng dụng],
  table(
    columns: (0.95fr, 2.6fr, 1.1fr, 0.95fr),
    align: (left + horizon, left + horizon, left + horizon, center + horizon),
    table.header([Nhóm], [Chức năng], [Người gọi], [Mã yêu cầu]),
    [Đăng nhập], [Gửi mã email; đăng nhập bằng số điện thoại, Google hoặc mã email; đăng nhập lại], [Khách], [Bắt buộc],
    [Tin đăng], [AI đọc tin; chép ảnh vào tin; đăng tin], [Người bán], [Bắt buộc],
    [Tin đăng], [Xin đường tải ảnh; gợi ý giá; sửa tin; nhập tin Chợ Tốt], [Người bán], [Không cần],
    [Tìm kiếm], [Tìm bằng câu, bằng ảnh, tin tương tự; lưu tin; theo dõi tìm kiếm], [Khách, người mua], [Không cần],
    [Trò chuyện], [Mở cuộc trò chuyện theo tin; gửi tin nhắn], [Người dùng], [Bắt buộc],
    [Giao dịch], [Trả giá, phản giá, chấp nhận, rút giá], [Hai bên], [Không cần],
    [Giao dịch], [Tạo đơn gửi hàng, bấm đã nhận hàng; gửi yêu cầu COD, hủy đơn], [Người mua, người bán], [Bắt buộc; tùy chọn],
    [Vận chuyển], [Liên kết hãng; xem phí; nhận trạng thái vận đơn từ hãng], [Người bán, hãng], [Không cần],
    [Đẩy tin], [Mua gói đẩy tin; xem gói; nhận kết quả từ cổng thanh toán], [Người bán, cổng], [Bắt buộc khi mua],
    [Uy tín], [Đánh giá, trả lời đánh giá; báo cáo vi phạm; tắt cảnh báo lừa đảo], [Người dùng], [Không cần],
    [Hỗ trợ], [Mở phiếu hỗ trợ; gửi góp ý], [Người dùng], [Bắt buộc],
    [Trang điều hành], [Trả lời phiếu; ca báo cáo, tạm khóa, ẩn tin; hỏi trợ lý AI; duyệt thay đổi], [Nhân viên], [Bắt buộc; tùy chọn],
    [Cập nhật], [Kênh cập nhật thời gian thực; đọc phần đã lỡ], [Người dùng], [Không cần],
  ),
)

Về đăng nhập (NFR-SEC-01), người dùng có ba cách: số điện thoại được xác minh qua Firebase, tài khoản Google, hoặc mã sáu chữ số gửi qua email. Lần đăng nhập đầu tiên tạo tài khoản, nên đăng ký và đăng nhập là một thao tác. Mã truy cập sống 15 phút và được làm mới tự động bằng mã làm mới; nếu một mã làm mới bị dùng lại, hệ thống coi phiên đã bị đánh cắp và thu hồi nó. Mã email có hạn mức gửi theo địa chỉ mạng và theo email. Người dùng xem được danh sách thiết bị đang đăng nhập, đăng xuất từng máy hoặc mọi máy khác; thao tác nhạy cảm như đăng xuất máy khác, thêm phương thức đăng nhập hay xóa tài khoản đòi người dùng vừa đăng nhập trong 15 phút gần nhất (BR-ACC-04). Trên stack phát triển có thêm tài khoản nhanh để thử bằng một lần bấm; tài khoản này không đọc tin bằng AI, không mua gói đẩy tin và tự xóa sau 30 ngày, còn môi trường production không có chức năng này.

Nhân viên dùng tài khoản tách hẳn khỏi tài khoản người dùng, với hai vai trò điều phối viên và quản trị viên; quản trị viên chỉ được tạo bằng công cụ dòng lệnh của máy chủ (BR-MOD-04). Nhân viên đăng nhập bằng email, mật khẩu và mã TOTP; sai 5 lần thì email bị khóa 15 phút, dù email đó có phải của nhân viên hay không. Phiên dài 8 giờ, không gia hạn, nằm trong cookie mà trang khác không gửi kèm được, và mọi yêu cầu còn phải mang một tiêu đề riêng của trang điều hành. Phiên, vai trò và trạng thái nhân viên được đọc lại ở mỗi yêu cầu, nên vô hiệu hóa hay đặt lại mật khẩu có tác dụng ngay. Các trang quản trị vận hành như Grafana, Restate hay Bifrost nằm sau đăng nhập của trang điều hành, mỗi trang có vai trò thấp nhất được mở. Mọi thao tác ghi của nhân viên lên dữ liệu người dùng đều được ghi vào nhật ký kiểm toán để quản trị viên tra cứu.

Về thanh toán (NFR-SEC-02), chỉ một thông báo kết quả có chữ ký đúng của cổng thanh toán, hoặc câu trả lời của cổng khi máy chủ hỏi lại, mới ghi một lần thanh toán là đã trả; trang kết quả mở trên trình duyệt không bao giờ tự ghi. Cổng báo một kết quả nhiều lần thì lần thanh toán chỉ đổi trạng thái một lần (NFR-IDEM-02). Mỗi lần thanh toán mang hạn 15 phút sang cổng để cổng từ chối trả muộn, và hệ thống không hoàn tiền trong mọi trường hợp: tiền đã về thì gói luôn bắt đầu (BR-LST-07).

Về quyền riêng tư (NFR-PRIV-01), ảnh tải lên được nén lại thành ảnh mới trước khi hiển thị nên mất thông tin vị trí chụp; vị trí tin đăng chỉ ghi tới phường/xã, hoặc một điểm đã làm mờ khi người bán cho dùng vị trí, nên người lạ không suy ra được nhà của người bán. Thông tin kết nối tới tài khoản hãng của người bán được mã hóa và không bao giờ trả ra ngoài, kể cả cho nhân viên; hệ thống không giữ mật khẩu tài khoản hãng. Theo BR-ACC-02, phản hồi khi gửi mã giống hệt nhau dù email đã có tài khoản hay chưa, và dữ liệu người dùng không được xem thì được báo là không tồn tại, nên không ai dò được một địa chỉ đã đăng ký hay một đơn COD có thật hay không. Khi người dùng xóa tài khoản, tài khoản cùng định danh, địa chỉ và phiên bị xóa trong một giao dịch, các module khác tự xóa phần của mình qua tin báo; tên trên đơn, đánh giá và tin nhắn cũ hiện là "đã xóa".
