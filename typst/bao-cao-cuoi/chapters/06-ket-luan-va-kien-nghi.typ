#import "../../common/tokens.typ": *
#import "../../common/req.typ": *

// Số liệu đọc thẳng từ registry để không lệch khi danh mục đổi.
#let _song(xs) = xs.filter(x => x.at("status", default: "") != "retired")
#let _uc = _song(req.uc)
#let _uc-cho = _uc.filter(x => x.at("status", default: "") == "planned").map(x => x.id)

= KẾT LUẬN VÀ KIẾN NGHỊ

== Kết quả đạt được của đề tài

=== Về mặt mô hình nghiệp vụ và giải pháp giao dịch

- Xây dựng mô hình mua bán giữa các cá nhân (C2C), trong đó hệ thống không giữ tiền giao dịch và không phân xử từng vụ việc giữa người mua và người bán.
- Tổ chức giao dịch theo hình thức COD có đồng kiểm, sử dụng tài khoản GHTK hoặc GHN của người bán để tạo vận đơn. Người mua được kiểm tra hàng trước khi thanh toán và có thể từ chối nhận nếu hàng không phù hợp, thay vì thanh toán trước rồi yêu cầu hoàn tiền qua nền tảng.
- Xác định ranh giới thanh toán của hệ thống: không cung cấp ví, dịch vụ tạm giữ tiền (escrow) hoặc chức năng hoàn tiền hàng. Nguồn thu của nền tảng là phí đẩy tin qua SePay, cho phép người bán mua gói dịch vụ theo tháng hoặc mua lượt đẩy tin lẻ.
- Xây dựng cơ chế uy tín dựa trên các số liệu hoạt động quan sát được và áp dụng hạn mức giao dịch thống nhất cho các tài khoản. Phạm vi xử lý của nhân viên được giới hạn theo các nhóm công việc đã xác định, thay vì tiếp nhận phân xử từng giao dịch.

=== Về mặt kiến trúc phần mềm và sản phẩm hệ thống

- Xây dựng máy chủ bằng Go theo kiến trúc module hóa trong một ứng dụng nguyên khối. Mỗi module quản lý dữ liệu riêng, tương tác thông qua hợp đồng dịch vụ và tiếp nhận sự kiện qua cơ chế Outbox.
- Áp dụng Restate để chạy các quy trình nhiều bước dưới dạng durable workflow, gồm gửi hàng, theo dõi đơn và đẩy tin. Khả năng tách module thành dịch vụ độc lập đã được kiểm chứng thông qua việc triển khai module AI thành một dịch vụ riêng trên cụm.
- Tích hợp tìm kiếm lai, kết hợp tìm kiếm từ khóa BM25 trên ParadeDB với tìm kiếm vector văn bản và hình ảnh bằng pgvector.
- Tổ chức các lời gọi mô hình qua cổng Bifrost, sử dụng khóa truy cập và ngân sách riêng cho từng mục đích. Trợ lý AI trên trang điều hành được thực thi bằng den trong môi trường sandbox. Các lệnh được chuyển về máy chủ để thực hiện và mọi đề xuất thay đổi dữ liệu đều cần nhân viên phê duyệt.
- Hoàn thiện ba ứng dụng gồm ứng dụng Android sử dụng Kotlin và Jetpack Compose, website sử dụng Astro và trang điều hành sử dụng React. Các ứng dụng hỗ trợ tiếng Việt và tiếng Anh.
- Thiết lập môi trường triển khai bằng Docker Compose và cụm k3s, quản lý triển khai qua Argo CD, đồng thời tích hợp giám sát bằng OpenTelemetry và Grafana LGTM.

=== Về mặt thực nghiệm và kiểm thử

- Thực hiện kiểm thử quy tắc nghiệp vụ và dữ liệu trên PostgreSQL thực tế. Các dịch vụ bên ngoài được thay thế bằng thành phần giả lập trong kiểm thử đầu cuối để kiểm soát đầu vào và đối chiếu kết quả.
- Kiểm tra khả năng phục hồi của các durable workflow khi lỗi phát sinh sau bước ghi dữ liệu, nhằm xác nhận việc thực thi lại không tạo dữ liệu trùng lặp.
- Xây dựng bộ kiểm thử đầu cuối đối chiếu phản hồi với đặc tả OpenAPI, đồng thời có cơ chế phát hiện các phản hồi đã khai báo nhưng chưa được kiểm thử.
- Thực hiện kiểm thử tải bằng k6 theo hành vi của khách, thành viên và các bên tham gia trả giá. Phạm vi đo, kết quả và giới hạn của lượt kiểm thử được trình bày tại Chương 5.
- Đánh giá chất lượng tìm kiếm bằng Recall\@10 và nDCG\@10, so sánh kết quả khi có bước diễn giải truy vấn bằng mô hình với khi sử dụng nguyên văn truy vấn.

== Những hạn chế của hệ thống

=== Hạn chế về tích hợp và phạm vi tính năng

- Phiên bản đang được truy cập công khai thuộc môi trường phát triển, sử dụng dịch vụ giả lập GHTK, GHN và SePay được xây dựng theo tài liệu API. Việc vận hành tích hợp với hệ thống thực tế của hãng vận chuyển không thuộc phạm vi đề tài.
- Ứng dụng di động mới hỗ trợ Android, chưa có phiên bản iOS. Phạm vi tích hợp vận chuyển giới hạn ở GHTK và GHN.
- Việc gửi thông báo đến người theo dõi được thực hiện trong một quy trình, chưa được chia nhỏ để phục vụ trường hợp người bán có hàng chục nghìn người theo dõi.

=== Hạn chế về mô hình AI và chi phí vận hành

- Mỗi tin nhắn văn bản trong cuộc trò chuyện giữa hai người dùng phát sinh một lời gọi mô hình trả phí để kiểm tra dấu hiệu lừa đảo. Mỗi truy vấn tìm kiếm mới của người dùng đã đăng nhập cũng cần gọi mô hình để diễn giải nội dung.
- Bộ đệm và giới hạn số lượt gọi hằng ngày cho từng người dùng giúp kiểm soát chi phí. Tuy nhiên, ngân sách mới được phân bổ theo mục đích sử dụng, chưa được quản lý riêng theo từng người dùng.
- Chức năng phát hiện lừa đảo sử dụng mô hình ngôn ngữ tổng quát, chưa có mô hình phân loại chuyên biệt được huấn luyện trên dữ liệu của hệ thống.
- Các mô hình tự triển khai yêu cầu dung lượng bộ nhớ lớn, như SigLIP 2 sử dụng khoảng 4 đến 5 GB chưa phù hợp để triển khai liên tục trong hệ thống quy mô hiện tại.
- Bộ truy vấn đánh giá tìm kiếm còn nhỏ và kết quả đã gần đạt mức tối đa, chưa đủ khả năng phân biệt chất lượng giữa các mô hình.

== Kiến nghị và hướng phát triển

=== Hoàn thiện các tính năng của nền tảng

- Bổ sung cơ chế dọn dẹp ảnh của tin nhắn và đánh giá, tương tự cơ chế đã áp dụng đối với ảnh tin đăng.
- Mở rộng bộ truy vấn đánh giá bằng các trường hợp khó hơn, tạo cơ sở so sánh và lựa chọn mô hình diễn giải truy vấn phù hợp.

=== Hướng phát triển dài hạn

- Về kiến trúc, xem xét tách các module có nhu cầu chịu tải riêng, như tìm kiếm hoặc trò chuyện thời gian thực, thành dịch vụ độc lập khi tải tăng.
- Về AI, khai thác kết quả kiểm tra lừa đảo đã lưu, hành vi bỏ qua cảnh báo và báo cáo vi phạm để xây dựng dữ liệu huấn luyện cho mô hình phân loại chuyên biệt. Hướng phát triển này nhằm giảm chi phí suy luận và tăng mức độ phù hợp với dữ liệu của hệ thống.
- Về sản phẩm, phát triển ứng dụng iOS và mở rộng các gói dịch vụ cho người bán trên cơ sở module thanh toán hiện có.
