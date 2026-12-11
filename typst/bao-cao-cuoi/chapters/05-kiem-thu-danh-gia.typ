#import "../../common/tokens.typ": *

= Kiểm thử và đánh giá

== Phương pháp kiểm thử

=== Phạm vi và nguyên tắc lựa chọn

Hoạt động kiểm thử tập trung vào các thành phần thực thi quy tắc nghiệp vụ và những tình huống lỗi thường gặp trong hệ thống phân tán. Các tình huống được xem xét gồm lỗi phát sinh sau khi dữ liệu đã được ghi, yêu cầu được gửi lại, nhiều người dùng thao tác đồng thời và hãng vận chuyển gửi trạng thái trùng lặp hoặc chậm trễ. Các ca kiểm thử có truy cập dữ liệu đều sử dụng PostgreSQL thực tế thay vì cơ sở dữ liệu giả lập. Mỗi ca kiểm thử sử dụng một bản sao riêng của cơ sở dữ liệu mẫu, cho phép các ca kiểm thử chạy song song mà không ảnh hưởng đến nhau. Cách tổ chức này tránh việc phải tái hiện hành vi của PostgreSQL trong một bản giả lập rồi tiếp tục kiểm chứng bản giả lập đó.

Ở mức kiểm thử đầu cuối, toàn bộ máy chủ được khởi chạy trong tiến trình kiểm thử, còn các dịch vụ bên ngoài được thay thế bằng thành phần phục vụ kiểm thử. Token Firebase và Google được ký bởi bộ phát hành dùng cho kiểm thử, email được chuyển đến hộp thư có thể truy xuất để đối chiếu. Bifrost, các mô hình phía sau và module AI sử dụng phản hồi giả lập. Hãng vận chuyển, SePay và môi trường thực thi tác nhân AI (den) cũng được giả lập. Mỗi phản hồi của máy chủ được đối chiếu với đặc tả OpenAPI. Sau khi các kiểm thử đạt, bộ chạy tiếp tục kiểm tra độ phủ và báo lỗi nếu còn trường hợp lỗi đã khai báo trong đặc tả nhưng chưa được kiểm thử nào thực hiện (NFR-API-01). Đối với ứng dụng Android, nhóm ưu tiên kiểm thử logic trên JVM và ViewModel, chỉ sử dụng Robolectric cho một số thao tác giao diện và không sử dụng kiểm thử bằng ảnh chụp màn hình. @c5-muc tóm tắt các mức kiểm thử của hệ thống.

#figure(
  table(
    columns: (3.6cm, 1fr, 3.4cm),
    align: (left, left, left),
    table.header([Mức], [Nội dung], [Thời điểm chạy]),
    [Quy tắc nghiệp vụ và dữ liệu], [Kiểm thử trên PostgreSQL thật, gồm cả cơ chế khóa lạc quan (optimistic locking) khi nhiều thao tác cùng cập nhật một bản ghi. Đồng hồ hệ thống được cố định để kiểm tra chính xác các mốc thời hạn.], [Trước khi đẩy mã],
    [Luồng Restate], [Chủ động gây lỗi sau bước ghi dữ liệu để kiểm tra việc thực thi lại không tạo dữ liệu trùng], [Trước khi đẩy mã],
    [Đầu cuối máy chủ], [Kiểm thử toàn bộ máy chủ và đối chiếu phản hồi với OpenAPI], [Trước khi đẩy mã],
    [Ứng dụng Android], [Kiểm thử logic, ViewModel, một số thao tác giao diện và kiểm tra mã tĩnh], [Mỗi lần đẩy mã],
    [Website, trang điều hành], [Kiểm tra kiểu dữ liệu, kiểm thử đơn vị và kiểm tra mã tĩnh], [Mỗi lần đẩy mã],
    [Tải], [Sử dụng k6 với các kịch bản người dùng và mô hình tải khác nhau], [Chạy thủ công],
    [Chất lượng tìm kiếm], [Sử dụng bộ truy vấn có đáp án tham chiếu và mô hình thực tế], [Chạy thủ công],
  ),
  caption: [Các mức kiểm thử của hệ thống],
) <c5-muc>

=== Môi trường và cách thực hiện

Kiểm thử máy chủ được thực hiện trên một môi trường riêng gồm PostgreSQL (ParadeDB), Restate và Garage. Dữ liệu được lưu trong bộ nhớ và được xóa khi môi trường dừng hoạt động. Bộ kiểm thử từ chối chạy trên cơ sở dữ liệu ngoài môi trường này. Quá trình kiểm thử được thực hiện cùng với bộ dò tranh chấp dữ liệu và công cụ kiểm tra mã tĩnh. Trên hệ thống tích hợp liên tục (CI), mỗi lần đẩy mã máy chủ đều kích hoạt bước kiểm tra mã tĩnh và quét lỗ hổng thư viện. Bản đóng gói của ứng dụng chỉ được phát hành khi các bước này đạt yêu cầu. Do cần môi trường dịch vụ riêng, bộ kiểm thử máy chủ được chạy trước khi đẩy mã. Website, trang điều hành và ứng dụng Android có các bước kiểm tra riêng. Ngoài ra, CI còn kiểm tra hợp đồng API giữa website và máy chủ, đối chiếu cấu hình cụm với Docker Compose và quét thông tin nhạy cảm bị lộ trên tất cả kho mã nguồn.

Lần chạy được sử dụng trong báo cáo thực hiện trên nhánh chính của máy chủ. Các kiểm thử quy tắc nghiệp vụ, luồng thực thi và kiểm thử đầu cuối đều đạt, bao gồm bước đối chiếu mọi phản hồi đã khai báo trong đặc tả OpenAPI.

== Các kịch bản nghiệp vụ trọng tâm

Các kịch bản trong @c5-kich-ban được xây dựng theo vòng đời giao dịch, từ đăng nhập đến đánh giá sau giao dịch, đồng thời bao gồm hai chức năng AI có mức rủi ro cao nhất. Mỗi kịch bản gọi API thực tế theo cách ứng dụng tương tác với máy chủ. Các chức năng báo cáo vi phạm, tạm khóa tài khoản và thanh toán đẩy tin qua SePay giả lập cũng có kiểm thử đầu cuối riêng và đều đạt.

#figure(
  {
    set text(size: 10pt)
    table(
      columns: (1.4cm, 1fr, 2.9cm, 2.4cm),
      inset: (x: 5pt, y: 5pt),
      align: (left, left, left, left),
      table.header([Mã], [Kịch bản và kết quả mong đợi], [Ca sử dụng], [Kết quả]),
      [KB-01], [Đăng ký và đăng nhập bằng số điện thoại. Gửi lại yêu cầu với cùng khóa idempotency trả về đúng phiên đã tạo. Hai yêu cầu đăng ký đồng thời với cùng số điện thoại chỉ tạo một tài khoản], [#box[UC-ACC-01]], [Đạt],
      [KB-02], [Tin đăng chuyển sang trạng thái đang bán sau khi xử lý ảnh. Gửi lại yêu cầu không tạo thêm tin. Yêu cầu thiếu số điện thoại, vượt hạn mức hoặc có trường dữ liệu không hợp lệ bị từ chối], [#box[UC-LST-01], #box[UC-LST-02]], [Đạt],
      [KB-03], [AI phân tích video hoặc ảnh để tạo bản nháp và hiển thị nội dung từng phần. Video quá ngắn hoặc không có món hàng trả về đúng loại lỗi], [#box[UC-LST-01]], [Đạt (mô hình giả)],
      [KB-04], [Tìm kiếm bằng câu truy vấn, hình ảnh và tin tương tự. Khách bị giới hạn tần suất truy cập. Khi không thể tạo vector ảnh, hệ thống trả về lỗi tạm thời], [#box[UC-DSC-01], #box[UC-DSC-02]], [Đạt],
      [KB-05], [Trả giá đến khi chốt giá. Các đề nghị giá đang mở được rút khi tin thay đổi giá hoặc bị ẩn. Thao tác trả giá không đúng lượt bị từ chối], [#box[UC-DEAL-02]], [Đạt],
      [KB-06], [Tạo yêu cầu COD và vận đơn. Khi người mua xác nhận nhận hàng, tin chuyển sang trạng thái đã bán. Gửi lại yêu cầu COD và yêu cầu hủy với cùng khóa tương ứng không tạo thêm đơn], [#box[UC-DEAL-03], #box[UC-DEAL-04], #box[UC-DEAL-05]], [Đạt],
      [KB-07], [Trạng thái đã giao từ hãng vận chuyển kích hoạt bộ hẹn giờ tự hoàn tất đơn. Khi hãng báo hoàn hàng, đơn chuyển sang trạng thái giao không thành và tin được mở bán lại], [#box[UC-DEAL-05]], [Đạt],
      [KB-08], [Đánh giá hai chiều được ẩn cho đến khi cả hai bên gửi đánh giá. Sau khi công khai, đánh giá không được chỉnh sửa. Người dùng có thể đánh dấu đánh giá hữu ích], [#box[UC-TRS-01], #box[UC-TRS-05]], [Đạt],
      [KB-09], [Tin nhắn yêu cầu chuyển tiền đặt cọc ngoài ứng dụng tạo cảnh báo lừa đảo cho người nhận. Người gửi không nhìn thấy cảnh báo], [#box[UC-DEAL-01]], [Đạt (mô hình giả)],
      [KB-10], [Trợ lý AI đề xuất tạm khóa tài khoản. Thao tác chỉ được thực hiện sau khi nhân viên có quyền phê duyệt chấp thuận. Vai trò không đủ quyền bị từ chối], [#box[UC-MOD-08]], [Đạt (runtime giả)],
    )
  },
  caption: [Các kịch bản nghiệp vụ trọng tâm và kết quả],
) <c5-kich-ban>

== Đối chiếu yêu cầu phi chức năng

Hiệu năng được đánh giá bằng kiểm thử tải k6 theo mô hình stress trên môi trường phát triển. Bốn kịch bản gồm khách xem nội dung, thành viên xem nội dung, hai bên trả giá và nhắn tin, cùng ứng dụng duy trì kết nối WebSocket. Tải được tăng theo từng bậc so với mức đỉnh, đạt tối đa 787 người dùng ảo. Môi trường sử dụng một bản sao máy chủ, các nút k3d và công cụ k6 cùng chạy trên một máy.

Lần đo đầu tiên trong ngày dừng ở bậc tải đầu do các yêu cầu trang chủ và tìm kiếm mất khoảng nửa giây mỗi lượt. Sau khi điều chỉnh truy vấn để truy xuất theo chỉ mục, nhóm thực hiện đo lại. Lần đo thứ hai kéo dài khoảng 15 phút và đạt mức tải gấp 2,5 lần mức đỉnh. Lượt chạy dừng do việc triển khai phiên bản máy chủ mới trong quá trình đo làm đóng các kết nối WebSocket của phiên bản cũ. Tại thời điểm đó, tất cả ngưỡng độ trễ và tỷ lệ lỗi đều đạt yêu cầu.

Trong toàn bộ lượt đo, 42.819 yêu cầu được thực hiện mà không ghi nhận yêu cầu lỗi, đồng thời tất cả phép kiểm đều đạt. Độ trễ p95 chung là 100 ms. Theo từng nhóm thao tác, p95 của trang chủ là 43 ms, màn hình tin đăng là 12 ms, tìm kiếm của khách là 145 ms và tin nhắn là 59 ms. Độ trễ p95 để thông tin trả giá đến WebSocket của người bán là 12 ms, còn tin nhắn là 44 ms. Không ghi nhận lượt trả giá nào bị bỏ lỡ. Ở bậc tải cao nhất, cơ sở dữ liệu sử dụng khoảng 1,5 core CPU và máy chưa đạt trạng thái bão hòa, cho thấy điểm giới hạn tải thực tế nằm ngoài mức đã đo. Lượt chạy chưa đánh giá tìm kiếm có bước diễn giải truy vấn bằng mô hình do mỗi lượt phát sinh một lời gọi mô hình trả phí.

#figure(
  {
    set text(size: 10pt)
    table(
      columns: (3.1cm, 1fr, 2.4cm),
      inset: (x: 5pt, y: 5pt),
      align: (left, left, left),
      table.header([Mã], [Cách kiểm], [Kết quả]),
      [#box[NFR-DUR-01]], [Gây lỗi sau bước ghi dữ liệu trong luồng Restate để kiểm tra việc thực thi lại không tạo bản ghi hoặc gửi email trùng], [Đạt],
      [#box[NFR-IDEM-01]], [Gửi lại yêu cầu với cùng khóa trong các luồng đăng nhập, đăng tin, COD và hủy. Kiểm tra thông báo trạng thái trùng từ hãng vận chuyển], [Đạt],
      [#box[NFR-IDEM-02]], [Gửi lặp thông báo thanh toán từ SePay giả lập và kiểm tra trạng thái chỉ thay đổi một lần], [Đạt],
      [#box[NFR-CONC-01]], [Kiểm tra cơ chế ghi lạc quan, đăng ký đồng thời và kiểm soát hạn mức bằng khóa], [Đạt],
      [#box[NFR-MSG-01]], [Kiểm thử bộ phát sự kiện và việc ghi sự kiện trong cùng giao dịch cơ sở dữ liệu với thay đổi nghiệp vụ], [Đạt],
      [#box[NFR-PERF-01]], [Kiểm thử k6 stress đến 2,5 lần mức đỉnh, p95 của thao tác xem dữ liệu dưới 300 ms. Chưa đo dưới tải đối với tìm kiếm có bước diễn giải truy vấn], [Đạt một phần],
      [#box[NFR-SEC-01]], [Kiểm tra việc thu hồi phiên khi refresh token bị sử dụng lại và giới hạn số lần gửi OTP], [Đạt],
      [#box[NFR-SEC-02]], [Kiểm tra thông báo sai chữ ký và bảo đảm trang kết quả không ghi nhận thanh toán với SePay giả lập], [Đạt],
      [#box[NFR-PRIV-01]], [Kiểm tra việc xóa siêu dữ liệu ảnh, che dữ liệu cá nhân trong nhật ký và niêm phong token hãng vận chuyển], [Đạt],
      [#box[NFR-OBS-01]], [Kiểm tra việc gắn mã truy vết vào phản hồi và thông báo lỗi], [Đạt],
      [#box[NFR-PERF-02]], [Kiểm tra việc dừng, tiếp tục và kết thúc lượt thực thi của trợ lý AI bằng runtime giả lập], [Đạt (runtime giả)],
      [#box[NFR-PRIV-02]], [Đã hiện thực việc ghi nhận lượt đọc và xóa phần trích khi xóa tài khoản, nhưng chưa có kiểm thử tự động riêng], [Chưa kiểm],
      [#box[NFR-API-01]], [Đối chiếu mọi phản hồi đầu cuối với OpenAPI. Bước kiểm tra độ phủ chưa được chạy trong lần kiểm thử ngày 09/12], [Đạt một phần],
      [#box[NFR-ARCH-01]], [Kiểm tra việc từ chối các phụ thuộc trái lớp hoặc vi phạm ranh giới module], [Đạt],
      [#box[NFR-UX-01]], [Cấu hình hỗ trợ Android 12 trở lên, kiểm tra không sử dụng màu thô và kiểm tra website ở chiều rộng màn hình điện thoại], [Đạt theo cấu hình],
    )
  },
  caption: [Đối chiếu yêu cầu phi chức năng],
) <c5-nfr>

== Đánh giá chất lượng tìm kiếm

=== Bộ dữ liệu và độ đo

Bộ dữ liệu thử nghiệm gồm 42 tin đăng thuộc tám nhóm danh mục: điện thoại, laptop, xe, thời trang, nội thất, gia dụng, đồ trẻ em và thể thao. Mỗi tin có tiêu đề, mô tả, thông số và một ảnh do nhóm tạo bằng mô hình sinh ảnh. Trên bộ dữ liệu này, nhóm xây dựng 46 truy vấn có xác định trước các tin phù hợp. Trong đó, 30 truy vấn văn bản bao gồm các dạng viết tắt và sai chính tả như "ip13 pm", "samsum s22", không dấu như "tai nghe chong on sony", đồng nghĩa như "xe đạp trẻ em", mô tả ngoại hình như "xe máy màu đỏ" và tên gọi thông thường. Các truy vấn còn lại gồm 10 truy vấn bằng ảnh chụp lại món hàng và 6 truy vấn tìm tin tương tự.

Bộ chạy đưa các tin vào hệ thống thông qua luồng đăng tin thực tế, chờ hoàn tất quá trình tạo vector, sau đó thực hiện từng truy vấn với mô hình thực tế. Hai độ đo được sử dụng là Recall\@10, thể hiện tỷ lệ tin phù hợp xuất hiện trong 10 kết quả đầu, và nDCG\@10, đánh giá chất lượng xếp hạng với điểm số cao hơn khi tin phù hợp xuất hiện ở vị trí đầu.

=== Kết quả thực nghiệm

Bộ truy vấn được chạy hai lần trên phiên bản mã nguồn hiện tại, sử dụng mô hình thông qua cổng Bifrost như khi hệ thống hoạt động thực tế (@c5-tim-kiem).
- Lần thứ nhất thực hiện đầy đủ các bước, gồm Gemini 3.6 Flash diễn giải truy vấn, BGE-M3 tạo vector văn bản và SigLIP 2 tạo vector ảnh.
- Lần thứ hai bỏ bước diễn giải truy vấn, tương ứng với cơ chế dự phòng khi mô hình gặp lỗi hoặc phản hồi quá chậm. Trong trường hợp này, hệ thống sử dụng nguyên văn truy vấn và vẫn kết hợp BM25 với tìm kiếm vector. Việc so sánh hai lần chạy giúp đánh giá đóng góp của bước diễn giải truy vấn.

#figure(
  table(
    columns: (1fr, auto, auto, auto, auto, auto),
    align: (left, center, center, center, center, center),
    table.header(
      table.cell(rowspan: 2)[Loại truy vấn], table.cell(rowspan: 2)[Số câu],
      table.cell(colspan: 2)[Có diễn giải truy vấn], table.cell(colspan: 2)[Dùng nguyên văn truy vấn],
      [Recall\@10], [nDCG\@10], [Recall\@10], [nDCG\@10],
    ),
    [Văn bản], [30], [1,000], [1,000], [0,933], [0,875],
    [Tìm bằng ảnh], [10], [1,000], [1,000], [1,000], [1,000],
    [Tin tương tự], [6], [1,000], [1,000], [1,000], [1,000],
    [Tất cả], [46], [1,000], [1,000], [0,957], [0,919],
  ),
  caption: [Kết quả đo chất lượng tìm kiếm],
  placement: auto,
) <c5-tim-kiem>

Khi có bước diễn giải truy vấn, tất cả tin phù hợp đều được xếp ở đầu danh sách kết quả. Khi sử dụng nguyên văn truy vấn, kết quả tìm kiếm bằng ảnh và tìm tin tương tự không thay đổi do không sử dụng bước diễn giải. Tuy nhiên, có hai truy vấn văn bản không tìm được tin mong đợi. Truy vấn viết tắt "ip13 pm" trả về ốp lưng iPhone 13 thay vì iPhone 13 Pro Max, còn truy vấn đồng nghĩa "máy tính chơi game" không đưa được laptop gaming vào 10 kết quả đầu. Một số truy vấn khác vẫn tìm được tin phù hợp nhưng xếp sau các món cùng loại, chẳng hạn đồng hồ thông minh, đồ chơi lắp ghép và xe tay ga màu đỏ. Mỗi lượt diễn giải truy vấn mất khoảng 1,3 đến 2,7 giây, nằm trong giới hạn 4 giây.

=== Nhận xét và hạn chế

Trong phạm vi bộ dữ liệu thử nghiệm, tìm kiếm lai xử lý được các dạng truy vấn khó đối với tìm kiếm từ khóa đơn thuần, gồm truy vấn không dấu, sai chính tả, đồng nghĩa và mô tả ngoại hình. Tìm kiếm bằng ảnh cũng xác định được món hàng từ một ảnh chụp khác. Bước diễn giải truy vấn đóng góp vào việc xử lý các cách viết tắt và cách diễn đạt đồng nghĩa khác biệt với nội dung tin đăng. Khi mô hình gặp lỗi, hệ thống vẫn duy trì được chức năng tìm kiếm nhưng chất lượng giảm ở những dạng truy vấn này.

Tuy nhiên, kết quả khi có bước diễn giải đã đạt mức tối đa trên bộ mẫu nên chưa đủ để phân biệt chất lượng giữa các mô hình. Bộ dữ liệu còn nhỏ, do nhóm tự xây dựng và sử dụng ảnh sinh. Mỗi truy vấn chỉ có một đến hai tin phù hợp trong tổng số 42 tin, do đó mức độ khó thấp hơn đáng kể so với kho tin thực tế. Hệ thống cũng chưa có dữ liệu truy cập thực tế để đánh giá hành vi tìm kiếm của người dùng.

Mỗi phản hồi tìm kiếm đã có mã định danh lượt tìm kiếm để ứng dụng gửi lại cùng sự kiện hiển thị và nhấp vào tin. Cơ chế này tạo cơ sở đo tỷ lệ nhấp theo từng truy vấn khi có người dùng thực tế. Trước đó, cần mở rộng bộ dữ liệu đánh giá với các truy vấn khó hơn, bổ sung nhiều tin gây nhiễu và có sự đánh giá mức độ liên quan của con người.
