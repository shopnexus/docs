#import "../../../common/tokens.typ": *

= KẾT LUẬN VÀ KIẾN NGHỊ

== Kết quả đạt được của đề tài

=== Về mặt mô hình nghiệp vụ và giải pháp giao dịch

Đề tài đã hoàn thành việc đề xuất và kiểm chứng thành công tính khả thi của mô hình giao dịch thương mại điện tử C2C dành riêng cho hàng đã qua sử dụng, vận hành dựa trên hai ràng buộc nền tảng: hệ thống không giữ tiền trung gian và không can thiệp phân xử từng vụ việc.

Toàn bộ các giao dịch trên hệ thống được tổ chức thông qua hình thức duy nhất là giao hàng thu tiền hộ (COD) có đồng kiểm tại cửa, kết nối trực tiếp với tài khoản vận chuyển của người bán tại các hãng vận chuyển đối tác (GHTK, GHN). Người mua chỉ thanh toán tiền sau khi đã trực tiếp mở kiện hàng kiểm tra thực tế; tiền thu hộ được hãng vận chuyển đối soát và chuyển thẳng vào tài khoản ngân hàng của người bán.

Hệ thống đã giải quyết thành công bài toán niềm tin giữa hai bên không quen biết bằng hệ thống quy tắc minh bạch và các dữ kiện hoạt động quan sát được (tỷ lệ phản hồi tin nhắn trong 24 giờ, số đơn giao không thành, đánh giá hai chiều sau giao dịch). Mô hình này giúp loại bỏ hoàn toàn nhu cầu duy trì một bộ phận vận hành xử lý khiếu nại cồng kềnh, vốn là gánh nặng chi phí của các sàn thương mại điện tử truyền thống.

Bên cạnh đó, mô hình nghiệp vụ đã được tinh giản và tối ưu hóa chặt chẽ so với thiết kế ban đầu: loại bỏ cơ chế tích lũy điểm và phân cấp bậc uy tín, loại bỏ quy trình xác minh danh tính eKYC phức tạp, và lược bỏ bước khai vết khuyết tật thủ công (BR-LST-01). Các quyết định điều chỉnh này bảo đảm hệ thống vận hành gọn nhẹ, bám sát hành vi giao dịch thực tế của người dùng đồ cũ.

=== Về mặt kiến trúc phần mềm và sản phẩm hệ thống

Về mặt sản phẩm phần mềm, đề tài đã hoàn thiện toàn diện các thành phần cấu thành hệ thống ShopNexus:
- Hệ thống dịch vụ nền backend xây dựng theo kiến trúc microservices bằng ngôn ngữ Go, phân chia độc lập theo từng phân hệ nghiệp vụ, sử dụng hệ quản trị cơ sở dữ liệu PostgreSQL 18 kết hợp với ParadeDB (`pg_search`) cho tìm kiếm từ khóa BM25 và `pgvector` [17] cho tìm kiếm tương đồng vector HNSW.
- Ứng dụng di động Android phát triển bằng ngôn ngữ Kotlin và Jetpack Compose, đã loại bỏ hoàn toàn 100% dữ liệu giả lập (mock data), đồng bộ mã nguồn client tự động từ đặc tả OpenAPI [16]; ứng dụng Web Client xây dựng theo kiến trúc Server-Side Rendering (SSR) bảo vệ phiên đăng nhập qua HTTP-only cookies.
- Trang điều hành (Console) chuyên biệt cho đội ngũ nhân sự vận hành, tích hợp trợ lý AI đồng hành hỗ trợ tra cứu hồ sơ, phân tích chứng cứ và đề xuất phương án xử lý theo cơ chế Human-in-the-loop.
- Toàn bộ chu trình mua bán từ khâu người bán quay video đăng tin với AI điền thông tin, gợi ý giá thị trường, tìm kiếm lai (Hybrid Search kết hợp RRF [5], BGE-M3 [4], SigLIP 2), trò chuyện thời gian thực có cảnh báo lừa đảo (FR-TRS-04), thương lượng bậc thang (BR-DEAL-03) đến tạo đơn COD và đánh giá hai bên (BR-TRS-04) đều đã vận hành trơn tru trên dữ liệu thật.
- Ứng dụng mô hình thực thi bền bỉ (Durable Execution) thông qua Restate [18], bảo đảm các quy trình nghiệp vụ nhiều bước không bị thất thoát trạng thái và không gọi tạo vận đơn lặp lại khi xảy ra sự cố hạ tầng máy chủ (đáp ứng NFR-DUR-01 và NFR-IDEM-01).

=== Về mặt thực nghiệm và kiểm thử độ tin cậy

Hệ thống đã hoàn thành kiểm thử trọn vẹn các quy trình nghiệp vụ chính theo kịch bản thực tế, bao gồm cả các tình huống sự cố mạng và thao tác đồng thời. Kiểm thử tích hợp đối tác vận chuyển được thực hiện thông qua hệ thống máy chủ giả lập (Mock Carrier API) mô phỏng chính xác đặc tả OpenAPI của GHTK [15] và GHN [14], kiểm chứng toàn diện khả năng phục hồi trạng thái sau lỗi, bảo đảm tính lũy đẳng và xử lý chuẩn xác các mốc thời hạn tự động của đơn hàng.

== Những hạn chế của hệ thống

=== Hạn chế về tích hợp và phạm vi tính năng

Mặc dù đã đạt được các mục tiêu kỹ thuật cốt lõi đề ra, hệ thống vẫn tồn tại một số hạn chế nhất định:
- Phạm vi tích hợp đối tác vận chuyển hiện tại mới chỉ kết nối hai đơn vị GHTK và GHN; người bán có thói quen sử dụng các đơn vị vận chuyển khác phải gửi yêu cầu bổ sung hoặc chuyển đổi nhà cung cấp.
- Cơ chế chế tài tự động theo tỷ lệ giao không thành chưa được áp dụng trực tiếp; hệ thống hiện dừng lại ở việc công khai các số liệu thống kê khách quan trên hồ sơ uy tín và khống chế hạn mức tối đa 3 đơn COD mở đồng thời (BR-DEAL-06).
- Chức năng đẩy tin và các gói dịch vụ dành cho người bán (nguồn doanh thu của nền tảng) đã hoàn thành thiết kế nhưng chưa được phát hành chính thức trên phiên bản triển khai hiện tại.
- Ứng dụng di động mới chỉ hoàn thiện trên hệ điều hành Android, chưa phát triển phiên bản dành cho iOS.

=== Hạn chế về mô hình AI và chi phí vận hành

- Bộ mẫu câu truy vấn đánh giá chất lượng tìm kiếm còn ở quy mô thử nghiệm nhỏ (46 truy vấn trên 42 tin mẫu), chưa tiến hành đo đạc định lượng độ chính xác toàn diện trên tập dữ liệu người dùng thực tế quy mô lớn.
- Mô hình ngôn ngữ lớn (LLM) tuy mang lại độ linh hoạt cao nhưng phát sinh chi phí suy luận và độ trễ nhất định trên mỗi lượt gọi, đòi hỏi hệ thống phải khống chế bằng bộ đệm (cache) và thiết lập hạn ngạch ngân sách ngày (khống chế 20 USD/ngày cho trang điều hành).
- Do tài liệu API của GHN chưa công bố cơ chế đăng ký nhận trạng thái tự động qua webhook, hệ thống phải duy trì giải pháp kết hợp tiến trình quét định kỳ (polling) mỗi 2 giờ để cập nhật hành trình kiện hàng.

== Kiến nghị và hướng phát triển

=== Hoàn thiện và nâng cấp các tính năng của nền tảng

Nhằm đưa hệ thống vào ứng dụng thực tiễn và hoàn thiện mô hình vận hành, các hướng hoàn thiện tính năng ưu tiên bao gồm:
- Kích hoạt và triển khai thực tế tính năng đẩy tin cùng các gói dịch vụ người bán, hoàn thiện mô hình tạo lập doanh thu bền vững cho nền tảng.
- Khi có tập dữ liệu giao dịch thực tế đủ lớn, nhóm kiến nghị thiết lập ngưỡng chế tài tự động đối với các tài khoản có tỷ lệ giao không thành bất thường, góp phần răn đe các hành vi thiếu trách nhiệm.
- Mở rộng tập truy vấn tìm kiếm đã gán nhãn, tiến hành đo lường định lượng các chỉ số độ chính xác (Precision\@K, MAP) để tối ưu hóa trọng số hợp nhất của giải thuật Reciprocal Rank Fusion (RRF).
- Phát triển phiên bản ứng dụng di động cho hệ điều hành iOS nhằm mở rộng tệp người dùng tiếp cận nền tảng.

=== Hướng phát triển dài hạn

Về định hướng nghiên cứu và phát triển lâu dài, hệ thống có thể mở rộng theo các hướng sau:
- Tận dụng tập dữ liệu dấu hiệu lừa đảo và tin rác đã được ghi nhận và gắn nhãn trong quá trình vận hành để huấn luyện mô hình học máy chuyên biệt (Domain-specific Classifier), giúp giảm thiểu đáng kể chi phí điện toán và rút ngắn độ trễ phát hiện so với việc sử dụng mô hình ngôn ngữ lớn tổng quát.
- Mở rộng liên kết API với các đơn vị vận chuyển mới có hỗ trợ tài khoản người bán cá nhân (chẳng hạn như SPX Express hoặc Viettel Post), mang lại nhiều lựa chọn linh hoạt hơn cho người bán và người mua.
- Nghiên cứu tích hợp cơ chế thanh toán tạm giữ (Escrow) thông qua các cổng trung gian thanh toán được cấp phép chính thức, phục vụ riêng cho phân khúc hàng hóa có giá trị cao như một luồng giao dịch song song bên cạnh phương thức COD đồng kiểm truyền thống.
