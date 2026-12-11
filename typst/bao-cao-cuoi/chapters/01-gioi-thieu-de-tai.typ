#import "../../common/tokens.typ": *
#import "../../common/info.typ" as info

= GIỚI THIỆU ĐỀ TÀI

== Lý do chọn đề tài

Việc mua bán hàng đã qua sử dụng giúp kéo dài vòng đời món hàng, hạn chế lãng phí và tạo điều kiện để người mua tiếp cận hàng hóa với chi phí phù hợp. Đối với người bán, đây là cách tận dụng giá trị còn lại của những vật dụng không còn nhu cầu sử dụng. Tuy nhiên, giao dịch hàng cũ giữa các cá nhân có những đặc thù khác với hoạt động bán lẻ thông thường. Mỗi món hàng có thể khác nhau về mức độ sử dụng, phụ kiện, lịch sử sửa chữa và tình trạng thực tế, ngay cả khi cùng tên gọi hoặc mẫu mã. Vì vậy, người mua cần nhiều thông tin hơn để so sánh và lựa chọn, còn người bán cần cách trình bày thông tin món hàng rõ ràng và tiếp cận người mua thuận tiện.

Khi việc mua bán diễn ra qua các tin đăng và tin nhắn rời rạc, thông tin về món hàng, mức giá đã thỏa thuận và tiến độ giao nhận khó được theo dõi đồng nhất. Người mua sẽ phải liên hệ nhiều người bán để làm rõ thông tin, người bán cũng khó quản lý khi nhiều người cùng quan tâm đến một món hàng. Việc tổ chức các bước đăng tin, tìm kiếm, trao đổi, trả giá và đặt hàng trong một hệ thống chung có thể giúp các bên theo dõi giao dịch thuận tiện hơn. Đồng thời, lịch sử trao đổi, trạng thái đơn và đánh giá sau giao dịch cung cấp thêm cơ sở tham khảo cho những lần mua bán tiếp theo.

Khi xử lý phiếu hỗ trợ hoặc báo cáo vi phạm, nhân viên cần đối chiếu thông tin tài khoản, tin đăng, đơn COD và lịch sử trao đổi. Việc tra cứu thủ công có thể tốn thời gian và bỏ sót chi tiết. Trợ lý AI có thể hỗ trợ truy xuất, tổng hợp thông tin và đề xuất hướng xử lý kèm dẫn chứng đến các bản ghi liên quan. Trợ lý AI chỉ khai thác dữ liệu trong phạm vi quyền truy cập được cho phép. Việc kiểm tra đề xuất và thực hiện thao tác quản lý vẫn do nhân viên phụ trách quyết định.

Từ những vấn đề trên, nhóm lựa chọn đề tài “#info.de-tai”. Kết hợp nghiên cứu kiến trúc phần mềm và ứng dụng trợ lý AI, đề tài hướng đến xây dựng hệ thống mua bán giữa các cá nhân, hỗ trợ cả hàng mới và hàng đã qua sử dụng. Trong đó, nhu cầu giao dịch hàng đã qua sử dụng là trọng tâm khảo sát để xác định các chức năng giúp người dùng tiếp cận thông tin rõ ràng, theo dõi giao dịch thuận tiện, nâng cao trải nghiệm người sử dụng.


== Mục tiêu của đề tài

Mục tiêu tổng quát của đề tài là xây dựng hệ thống mua bán giữa các cá nhân theo mô hình C2C, phục vụ cả hàng mới và hàng đã qua sử dụng. Hệ thống kết hợp giao dịch COD có đồng kiểm với các chức năng hỗ trợ bằng AI, đồng thời được tổ chức theo ranh giới nghiệp vụ để thuận tiện phát triển, triển khai và mở rộng.

#pagebreak()
Trên cơ sở đó, đề tài xác định các mục tiêu cụ thể như sau:

- Xây dựng mô hình giao dịch COD đồng kiểm: Tích hợp tài khoản GHTK, GHN của người bán vào nền tảng để hỗ trợ giao hàng thu tiền hộ có đồng kiểm.
- Xây dựng chức năng thu phí đẩy tin: Cho phép người bán mua gói dịch vụ theo tháng hoặc mua lượt đẩy tin lẻ để đưa tin đăng lên đầu danh sách và kết quả tìm kiếm, giúp tin tiếp cận nhiều người mua hơn.
- Xây dựng cơ chế uy tín và quản lý hoạt động: Thể hiện uy tín người dùng thông qua các số liệu quan sát được như đánh giá hai chiều, số món đã bán và tỉ lệ phản hồi. Phạm vi xử lý của nhân viên giới hạn ở hàng cấm, hàng giả, lừa đảo có tổ chức, yêu cầu của cơ quan chức năng và phiếu hỗ trợ.
- Thiết kế kiến trúc dịch vụ nền: Tổ chức máy chủ theo hướng mô-đun hóa dựa trên ranh giới dịch vụ. Mỗi mô-đun quản lý dữ liệu riêng và giao tiếp thông qua hợp đồng dịch vụ, sự kiện. Các quy trình nghiệp vụ nhiều bước có thể tiếp tục thực thi sau sự cố.
- Tích hợp AI vào các chức năng của hệ thống: Hỗ trợ tự động điền tin đăng từ ảnh hoặc video, tìm kiếm bằng ngôn ngữ tự nhiên và hình ảnh, cảnh báo dấu hiệu lừa đảo trong cuộc trò chuyện, đồng thời cung cấp trợ lý AI cho nhân viên trên trang điều hành.
- Xây dựng giao diện trên các nền tảng: Phát triển ứng dụng Android và website dành cho người mua, người bán. Xây dựng trang điều hành riêng cho điều phối viên và quản trị viên.
- Triển khai và kiểm chứng hệ thống: Tổ chức môi trường triển khai trên một máy bằng Docker Compose và trên cụm Kubernetes, tích hợp giám sát và kiểm chứng thông qua các kịch bản nghiệp vụ.


== Đối tượng và phạm vi đề tài

Đối tượng nghiên cứu của đề tài là quy trình mua bán hàng hóa giữa các cá nhân qua mạng tại Việt Nam, trong đó giao dịch được thực hiện theo hình thức giao hàng thu tiền hộ (COD) có đồng kiểm. Về mặt kỹ thuật, đề tài nghiên cứu cách tổ chức hệ thống theo hướng mô-đun hóa để hỗ trợ quy trình này, tập trung vào điều phối quy trình nhiều bước theo mô hình thực thi bền vững (Durable Execution), tìm kiếm lai và trợ lý AI.

Các tác nhân trong phạm vi hệ thống gồm khách, người mua, người bán, hãng vận chuyển (GHTK, GHN), điều phối viên và quản trị viên. 

#figure(
  table(
    columns: (auto, 1fr, 1fr),
    align: (left, left, left),
    [Khía cạnh], [Trong phạm vi], [Ngoài phạm vi],
    [Giao dịch], [Trả giá trong cuộc trò chuyện, tạo đơn COD đồng kiểm, hủy đơn trước khi gửi hàng, đánh giá sau giao dịch.], [Giữ tiền, ví và hoàn tiền, phân xử tranh chấp giữa hai bên.],
    [Xác thực tài khoản], [Đăng nhập bằng số điện thoại, Google hoặc email. Yêu cầu xác minh số điện thoại khi đăng tin.], [Xây dựng quy trình xác minh danh tính điện tử (eKYC) riêng trên nền tảng.],
    [Vận chuyển], [Tạo, theo dõi và hủy vận đơn trên tài khoản GHTK, GHN của người bán. Kiểm thử tích hợp bằng dịch vụ giả lập xây dựng theo tài liệu API của hãng [17][18].], [Ký hợp đồng và vận hành tích hợp trên hệ thống thực tế của hãng, giao hàng quốc tế.],
    [Thanh toán dịch vụ], [Thanh toán qua SePay khi mua gói dịch vụ đẩy tin theo tháng hoặc mua lượt đẩy tin lẻ.], [Thanh toán tiền hàng trên nền tảng và thu phí trên từng đơn COD.],
    [AI], [Hỗ trợ điền tin đăng, diễn giải câu tìm kiếm, tìm kiếm bằng ảnh, cảnh báo lừa đảo và trợ lý AI trên trang điều hành. Các đề xuất thay đổi dữ liệu của trợ lý chỉ được thực hiện sau khi nhân viên phê duyệt.], [Tự động quyết định xử phạt hoặc thay đổi dữ liệu khi chưa có phê duyệt của nhân viên.],
  ),
  caption: [Phạm vi của đề tài],
) <c1-pham-vi>

== Phương pháp nghiên cứu

Nhóm kết hợp khảo sát, mô hình hóa nghiệp vụ, thiết kế theo hợp đồng, phát triển theo vòng lặp và kiểm chứng thực nghiệm. Các phương pháp được thực hiện từ bước xác định nhu cầu đến thiết kế, hiện thực và đánh giá hệ thống, cụ thể như sau:

- Khảo sát hiện trạng và nghiên cứu tài liệu: Tìm hiểu cách người dùng giao dịch trên các nền tảng rao vặt, mạng xã hội và sàn thương mại điện tử, xác định những rủi ro chính đối với người mua và người bán. Đồng thời, nghiên cứu khung pháp lý về thương mại điện tử, bảo vệ người tiêu dùng [1][2] và tài liệu API của hai hãng vận chuyển.
- Mô hình hóa nghiệp vụ: Sử dụng UML để mô tả tác nhân, chức năng, luồng xử lý, trạng thái và tương tác giữa các thành phần thông qua sơ đồ ca sử dụng, hoạt động, trạng thái và trình tự. Các mô hình là cơ sở phân tích luồng nghiệp vụ chính và các trường hợp ngoại lệ trước khi hiện thực. Các ca sử dụng, yêu cầu chức năng, quy tắc nghiệp vụ, yêu cầu phi chức năng và quyết định kiến trúc (ADR) được định danh thống nhất giữa báo cáo, tài liệu hệ thống và mã nguồn. 
- Thiết kế theo hợp đồng: Đặc tả giao diện lập trình ứng dụng (API) bằng OpenAPI [19] trước khi hiện thực, làm cơ sở giao tiếp chung cho các ứng dụng. Giao diện người dùng được xây dựng bản mẫu trước khi phát triển mã nguồn.
- Kiểm thử và đánh giá: Thực hiện kiểm thử tự động trên cơ sở dữ liệu thực tế, kiểm thử đầu cuối bằng cách đối chiếu từng phản hồi với đặc tả OpenAPI và kiểm thử tải theo hành vi người dùng. Chất lượng tìm kiếm được đánh giá trên bộ truy vấn mẫu bằng hai độ đo Recall\@10 và nDCG\@10.
