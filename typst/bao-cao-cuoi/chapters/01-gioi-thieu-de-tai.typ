#import "../../common/tokens.typ": *
#import "../../common/info.typ" as info

= GIỚI THIỆU ĐỀ TÀI

Chương này trình bày lý do nhóm chọn đề tài, các mục tiêu đặt ra, đối tượng và phạm vi của hệ thống, cùng phương pháp nhóm dùng để phân tích, xây dựng và kiểm chứng hệ thống.

== Lý do chọn đề tài

Mua bán đồ cũ và hàng cá nhân qua mạng đã thành thói quen của nhiều người Việt Nam, chủ yếu qua các trang rao vặt và nhóm mạng xã hội. Cách giao dịch phổ biến vẫn là thủ công: người mua chuyển khoản trước cho một người lạ, hoặc hai bên tự hẹn gặp, tự gửi hàng. Người mua không biết hàng có đúng mô tả, người bán không biết người mua có nhận hàng. Các kiểu lừa đảo quen thuộc như đòi đặt cọc, gửi đường link thanh toán giả hay dụ chuyển giao dịch sang ứng dụng khác đều dựa vào chính khoảng trống niềm tin này.

Các nền tảng hiện có giải quyết vấn đề theo hai cách. Sàn thương mại điện tử lớn giữ tiền của người mua cho tới khi giao xong. Cách này cần giấy phép trung gian thanh toán, và cần một bộ phận phân xử khiếu nại có quy mô tăng theo số đơn. Trang rao vặt thì chỉ kết nối thông tin và để hai bên tự lo phần giao dịch. Giữa hai cách đó có một con đường người Việt đã quen: giao hàng thu tiền hộ (COD) có đồng kiểm, tức người mua mở hàng xem trước rồi mới trả tiền cho shipper. Nếu hệ thống tạo vận đơn COD trên tài khoản hãng vận chuyển của chính người bán, tiền đi thẳng từ hãng tới người bán, hệ thống không phải giữ tiền và không phải phân xử từng vụ. Phần niềm tin còn lại có thể dựa trên dữ kiện hãng báo về và số liệu hành vi mà ai cũng xem được.

Ở phía người mua, nhu cầu tìm kiếm thường được nói bằng câu tự nhiên, chẳng hạn "iPhone cũ pin còn tốt dưới tám triệu ở Thủ Đức". Tìm theo từ khóa thuần túy không hiểu được giá, nơi chốn hay tình trạng trong câu. Mô hình ngôn ngữ lớn (LLM) kết hợp tìm kiếm lai giữa từ khóa và ngữ nghĩa [4][5][12] cho phép đọc câu hỏi thành bộ lọc và tìm cả những tin không trùng chữ. AI cũng giảm công sức của người bán khi đăng tin, và giúp phát hiện sớm dấu hiệu lừa đảo trong cuộc trò chuyện.

Về kỹ thuật, một hệ thống mua bán gồm nhiều nghiệp vụ có vòng đời riêng: tài khoản, tin đăng, trả giá, đơn COD, vận chuyển, uy tín, tìm kiếm. Chia hệ thống theo ranh giới dịch vụ giúp mỗi nghiệp vụ giữ dữ liệu và quy tắc của mình, và có thể tách ra chạy riêng khi tải đòi hỏi [10][11]. Đó là lý do nhóm chọn đề tài "#info.de-tai".

== Mục tiêu của đề tài

Mục tiêu tổng quát là xây dựng một hệ thống mua bán C2C giữa các cá nhân, cho cả hàng mới và hàng đã qua sử dụng, trong đó hai bên tin nhau được mà hệ thống không giữ tiền giao dịch. Các mục tiêu cụ thể gồm:

- Xây dựng mô hình nghiệp vụ dựa trên một đường giao dịch duy nhất là đơn COD có đồng kiểm qua tài khoản GHTK hoặc GHN của người bán. Hệ thống không có ví, không escrow, không hoàn tiền; khoản tiền duy nhất hệ thống thu là phí đẩy tin qua cổng thanh toán VNPay.
- Xây dựng cơ chế uy tín bằng số liệu quan sát được (đánh giá hai chiều, số món đã bán, tốc độ trả lời) thay cho phân xử từng vụ. Nhân viên chỉ xử lý hàng cấm, hàng giả, lừa đảo có tổ chức, yêu cầu của cơ quan chức năng và phiếu hỗ trợ.
- Thiết kế máy chủ theo kiến trúc module hóa theo ranh giới dịch vụ: mỗi module giữ dữ liệu của mình, giao tiếp qua hợp đồng dịch vụ và sự kiện, các quy trình nhiều bước chạy bền vững qua sự cố, và mỗi module có thể tách thành dịch vụ riêng.
- Tích hợp AI vào bốn chỗ: điền tin đăng từ ảnh hoặc video, tìm kiếm bằng câu tự nhiên và bằng ảnh, cảnh báo dấu hiệu lừa đảo trong cuộc trò chuyện, và trợ lý AI hỗ trợ nhân viên trên trang điều hành. Trợ lý AI chỉ đề xuất, mọi thay đổi phải được nhân viên duyệt.
- Xây dựng ba ứng dụng: ứng dụng Android và website cho người mua, người bán; trang điều hành cho điều phối viên và quản trị viên.
- Triển khai hệ thống chạy được cả trên một máy bằng Docker Compose lẫn trên cụm Kubernetes, có giám sát, và kiểm chứng bằng kiểm thử theo kịch bản nghiệp vụ.

== Đối tượng và phạm vi đề tài

Đối tượng nghiên cứu là quy trình mua bán giữa các cá nhân trên mạng tại Việt Nam, các tác nhân tham gia (khách, người mua, người bán, hãng vận chuyển, điều phối viên, quản trị viên, dịch vụ AI) và các quy tắc nghiệp vụ giúp hai bên tin nhau khi hệ thống không giữ tiền. Về kỹ thuật, đối tượng là cách tổ chức một hệ thống module hóa có quy trình bền, tìm kiếm lai và trợ lý AI chạy trong môi trường cách ly.

Phạm vi của đề tài được tóm tắt ở @c1-pham-vi. Những phần ngoài phạm vi là quyết định có chủ ý: chúng mâu thuẫn với mô hình không giữ tiền, hoặc không cần thiết khi người mua chỉ trả tiền sau khi đã xem hàng.

#figure(
  table(
    columns: (auto, 1fr, 1fr),
    align: (left, left, left),
    [Khía cạnh], [Trong phạm vi], [Ngoài phạm vi],
    [Giao dịch], [Trả giá trong cuộc trò chuyện, đơn COD đồng kiểm, hủy trước khi gửi, đánh giá sau giao], [Escrow, ví, hoàn tiền; phân xử tranh chấp giữa hai bên],
    [Định danh], [Đăng nhập bằng số điện thoại, Google hoặc email; số điện thoại xác minh khi đăng tin, mở đơn], [Xác minh danh tính điện tử (eKYC), vì hãng vận chuyển đã xác minh người bán khi mở tài khoản],
    [Vận chuyển], [Tạo, theo dõi, hủy vận đơn trên tài khoản GHTK, GHN của người bán, dựng theo tài liệu API của hãng [17][18]], [Ký hợp đồng với hãng và chạy với hệ thống thật của hãng; hãng khác; giao hàng quốc tế],
    [Thanh toán], [Phí đẩy tin qua VNPay, trả theo từng lần mua], [Thu phí trên từng đơn; gian hàng doanh nghiệp],
    [AI], [Điền tin đăng, đọc câu tìm kiếm, tìm bằng ảnh, cảnh báo lừa đảo, trợ lý AI của trang điều hành], [Tự động xử phạt; trợ lý AI tự thay đổi dữ liệu],
    [Ứng dụng], [Máy chủ, ứng dụng Android, website, trang điều hành; tiếng Việt và tiếng Anh], [Ứng dụng iOS],
  ),
  caption: [Phạm vi của đề tài],
) <c1-pham-vi>

== Phương pháp nghiên cứu

Nhóm thực hiện đề tài theo các bước sau.

- Khảo sát: tìm hiểu cách người dùng đang mua bán trên các nền tảng rao vặt, mạng xã hội và sàn thương mại điện tử, các rủi ro chính của mỗi bên, khung pháp lý về thương mại điện tử và bảo vệ người tiêu dùng [1][2], và tài liệu API của hai hãng vận chuyển.
- Mô hình hóa nghiệp vụ: dùng UML với sơ đồ ca sử dụng, sơ đồ hoạt động, sơ đồ trạng thái và sơ đồ trình tự. Mọi ca sử dụng, yêu cầu chức năng, quy tắc nghiệp vụ, yêu cầu phi chức năng và quyết định kiến trúc (ADR) được ghi có mã trong một danh mục duy nhất. Bảng và đặc tả trong báo cáo, trang tài liệu hệ thống và chú thích trong mã nguồn cùng trỏ về danh mục này, và một công cụ kiểm tra tự động báo mã thiếu hoặc lệch.
- Thiết kế theo hợp đồng: giao diện lập trình của máy chủ được viết bằng OpenAPI [19] trước khi hiện thực; mã gọi API của các ứng dụng được sinh từ đặc tả đó. Giao diện được dựng bản mẫu trước khi viết mã.
- Phát triển lặp: công việc chia thành ba giai đoạn, mỗi giai đoạn bốn tuần và kết thúc bằng một phiên bản chạy được. Sau mỗi giai đoạn, nhóm đối chiếu mô hình nghiệp vụ với hệ thống thật và rút gọn những phần không cần thiết.
- Kiểm chứng: kiểm thử tự động trên cơ sở dữ liệu thật, kiểm thử đầu-cuối đối chiếu từng phản hồi với đặc tả OpenAPI, kiểm thử tải theo hành vi người dùng, và đo chất lượng tìm kiếm trên bộ truy vấn mẫu bằng recall\@10 và nDCG\@10. Kết quả được trình bày ở Chương 5.
