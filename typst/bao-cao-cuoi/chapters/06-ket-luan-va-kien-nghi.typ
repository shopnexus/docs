#import "../../common/tokens.typ": *
#import "../../common/req.typ": *

// Số liệu đọc thẳng từ registry để không lệch khi danh mục đổi.
#let _song(xs) = xs.filter(x => x.at("status", default: "") != "retired")
#let _uc = _song(req.uc)
#let _uc-xong = _uc.filter(x => x.at("status", default: "") == "done").len()
#let _uc-cho = _uc.filter(x => x.at("status", default: "") == "planned").map(x => x.id)

= KẾT LUẬN VÀ KIẾN NGHỊ

== Kết quả đạt được của đề tài

=== Về mặt mô hình nghiệp vụ và giải pháp giao dịch

Đề tài đã xây dựng một mô hình mua bán C2C không giữ tiền giao dịch. Giao dịch duy nhất trong ứng dụng là đơn COD có đồng kiểm, tạo trên tài khoản GHTK hoặc GHN của chính người bán; người mua xem hàng rồi mới trả, từ chối nhận là cách hoàn tiền thật sự. Hệ thống không có ví, không escrow, không hoàn tiền; khoản thu duy nhất là phí đẩy tin qua VNPay. Uy tín là các số liệu quan sát được, cùng một hạn mức cho mọi tài khoản, và nhân viên chỉ xử lý bốn loại việc nên khối lượng không tăng theo số đơn. Danh mục yêu cầu có #_uc.len() ca sử dụng, #_song(req.fr).len() yêu cầu chức năng, #_song(req.br).len() quy tắc nghiệp vụ và #req.adr.len() quyết định kiến trúc; #_uc-xong ca sử dụng đã được hiện thực.

=== Về mặt kiến trúc phần mềm và sản phẩm hệ thống

Máy chủ Go là một khối gồm 22 module chia theo ranh giới dịch vụ. Mỗi module giữ bảng của mình, gọi module khác qua hợp đồng dịch vụ và nhận sự kiện qua bảng outbox; các quy trình nhiều bước như gửi hàng, theo dõi đơn hay đẩy tin chạy bền trên Restate. Khả năng tách module đã được kiểm chứng: trên cụm, module ai (nhận dạng giọng nói, vector ảnh, cắt khung hình video) chạy thành một triển khai riêng từ cùng một tệp chạy. Tìm kiếm kết hợp BM25 trên ParadeDB với vector văn bản và vector ảnh trong pgvector. Mọi lời gọi mô hình đi qua cổng Bifrost với khóa và ngân sách riêng cho từng mục đích. Trợ lý AI của trang điều hành chạy trên runtime den trong sandbox, mọi lệnh quay về máy chủ và mọi thay đổi chờ nhân viên duyệt. Ba ứng dụng hoàn chỉnh gồm Android (Kotlin, Compose), website (Astro) và trang điều hành (React), có tiếng Việt và tiếng Anh. Hệ thống triển khai bằng Docker Compose và trên cụm k3s qua Argo CD, giám sát bằng OpenTelemetry và Grafana LGTM.

=== Về mặt thực nghiệm và kiểm thử

Kiểm thử chạy trên Postgres, Restate và Garage thật, không dùng bản giả cho cơ sở dữ liệu. Các quy trình bền được kiểm tra cả khi một bước ghi xong rồi lỗi. Bộ kiểm thử đầu-cuối đối chiếu mọi phản hồi với đặc tả OpenAPI và báo lỗi nếu một mã trạng thái đã khai báo chưa từng được kiểm. Nhóm còn chạy kiểm thử tải bằng k6 theo hành vi khách, người dùng và hai bên trả giá, và đo chất lượng tìm kiếm bằng recall\@10, nDCG\@10 (Chương 5).

== Những hạn chế của hệ thống

=== Hạn chế về tích hợp và phạm vi tính năng

Cấu hình prod hiện tắt kết nối GHTK, GHN, cổng VNPay và trợ lý AI, nên chưa bán được gói đẩy tin và người bán chưa liên kết được hãng ở đó. Bản đang chạy công khai là môi trường phát triển: hai hãng và VNPay chạy bản giả lập dựng từ tài liệu API, còn việc chạy với hệ thống thật của hãng nằm ngoài phạm vi đề tài. Hai ca sử dụng còn ở trạng thái dự kiến là #_uc-cho.join(" và "): trợ lý AI tự đọc ca báo cáo hoặc phiếu hỗ trợ ở nền và soạn sẵn đề xuất; hiện nhân viên phải hỏi trợ lý AI và tự thao tác. Hệ thống chỉ có ứng dụng Android, chỉ hỗ trợ hai hãng, và việc gửi thông báo cho người theo dõi chạy trong một quy trình, chưa chia nhỏ cho người bán có hàng chục nghìn người theo dõi.

=== Hạn chế về mô hình AI và chi phí vận hành

Mỗi tin nhắn có chữ trong cuộc trò chuyện giữa hai người là một lời gọi mô hình trả phí để kiểm tra lừa đảo, và mỗi câu tìm kiếm mới của người đã đăng nhập cũng gọi mô hình. Bộ đệm bảy ngày và trần 200 lượt mỗi người mỗi ngày giới hạn chi phí, nhưng ngân sách chỉ đặt theo từng mục đích, chưa theo từng người. Bộ phân loại lừa đảo là mô hình ngôn ngữ dùng chung, chưa được huấn luyện trên dữ liệu của hệ thống. Các mô hình tự chạy trong máy chủ nặng khoảng 5 GB, riêng SigLIP 2 chiếm 4 đến 5 GB bộ nhớ; máy của môi trường phát triển không đủ chỗ cho SigLIP 2 nên tìm kiếm bằng ảnh đang tắt ở đó. Bộ truy vấn mẫu để đo tìm kiếm còn nhỏ và đã gần bão hòa, chưa đủ để so sánh các mô hình với nhau.

== Kiến nghị và hướng phát triển

=== Hoàn thiện các tính năng của nền tảng

Trước hết, nhóm kiến nghị phát hành bản prod đầu tiên: bật trợ lý AI khi cụm prod có sandbox cần thiết, và bật VNPay ở chế độ thật để bán gói đẩy tin. Tiếp theo là hiện thực #_uc-cho.join(" và ") trên nền trợ lý AI hiện có, dọn ảnh của tin nhắn và đánh giá như đã làm với tin đăng, và mở rộng bộ truy vấn mẫu với các câu khó hơn để chọn được mô hình đọc truy vấn.

=== Hướng phát triển dài hạn

Về kiến trúc, khi tải tăng, các module chịu tải riêng như tìm kiếm hay trò chuyện thời gian thực có thể tách thành dịch vụ riêng theo cách module ai đã tách, vì ranh giới dữ liệu và hợp đồng đã có sẵn. Về AI, các lần kiểm tra lừa đảo đã lưu cùng lượt bỏ qua cảnh báo và báo cáo vi phạm tạo thành dữ liệu để huấn luyện một mô hình phân loại riêng, rẻ hơn và sát hơn. Về sản phẩm, hệ thống có thể thêm ứng dụng iOS, gói dịch vụ cho người bán qua module thanh toán sẵn có, và chia nhỏ việc gửi thông báo cho người bán có nhiều người theo dõi.
