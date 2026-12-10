#import "../../common/tokens.typ": *

= Kiểm thử và đánh giá

Chương này trình bày cách nhóm kiểm thử hệ thống, các kịch bản nghiệp vụ trọng tâm, mức đáp ứng yêu cầu phi chức năng và kết quả đo chất lượng tìm kiếm. Mọi con số trong chương lấy từ lần chạy có lưu kết quả; chỗ nào chưa đo được thì ghi rõ.

== Phương pháp kiểm thử

=== Phạm vi và nguyên tắc lựa chọn

Kiểm thử tập trung vào nơi quy tắc nghiệp vụ sống và những tình huống dễ hỏng của một hệ thống phân tán: bước đã ghi rồi mới lỗi, yêu cầu bị gửi lại, hai người thao tác cùng lúc, hãng vận chuyển báo trùng hoặc báo muộn. Máy chủ không dùng bản giả lập cơ sở dữ liệu: mọi thứ chạm tới kho được kiểm trên PostgreSQL thật, mỗi kiểm thử dùng một bản sao riêng của một cơ sở dữ liệu mẫu, vì một bản giả lập phải chép lại hành vi của PostgreSQL và lại cần kiểm thử riêng. Mọi kiểm thử chạy song song.

Ở mức đầu-cuối, toàn bộ máy chủ chạy trong tiến trình kiểm thử và chỉ thế giới bên ngoài được thay: token Firebase và Google do bộ phát hành thử ký, email rơi vào hộp thư kiểm thử đọc được, Bifrost và các mô hình phía sau trả lời từ bản giả, module ai dùng mô hình giả, hãng vận chuyển và VNPay chạy chế độ giả lập, runtime den là bản giả. Mỗi phản hồi được đối chiếu với đặc tả OpenAPI, và khi mọi kiểm thử đạt, bộ chạy còn báo lỗi nếu có trường hợp lỗi đã khai trong đặc tả mà chưa kiểm thử nào gặp (NFR-API-01). Ở phía ứng dụng, nhóm ưu tiên kiểm thử logic trên JVM và ViewModel, chỉ dùng Robolectric cho một số thao tác giao diện, và không kiểm thử bằng ảnh chụp màn hình. @c5-muc tóm tắt các mức kiểm thử.

#figure(
  table(
    columns: (3.6cm, 1fr, 3.4cm),
    align: (left, left, left),
    table.header([Mức], [Nội dung], [Thời điểm chạy]),
    [Quy tắc nghiệp vụ và dữ liệu], [Kiểm trên PostgreSQL thật, gồm cả ghi lạc quan; thời gian được cố định để kiểm hạn], [Trước khi đẩy mã],
    [Luồng Restate], [Cho một bước ghi xong rồi lỗi để kiểm chạy lại không ghi trùng], [Trước khi đẩy mã],
    [Đầu-cuối máy chủ], [Toàn bộ máy chủ, đối chiếu OpenAPI], [Trước khi đẩy mã],
    [Ứng dụng Android], [Logic, ViewModel, một số thao tác giao diện, kiểm tra mã tĩnh], [Mỗi lần đẩy mã],
    [Website, trang điều hành], [Kiểm kiểu, kiểm thử đơn vị, kiểm tra mã tĩnh], [Mỗi lần đẩy mã],
    [Tải], [k6 với các kịch bản người dùng và hình dạng tải khác nhau], [Chạy tay],
    [Chất lượng tìm kiếm], [Bộ mẫu câu truy vấn có đáp án, mô hình thật], [Chạy tay],
  ),
  caption: [Các mức kiểm thử của hệ thống],
) <c5-muc>

=== Môi trường và cách thực hiện

Kiểm thử máy chủ chạy trên một stack riêng gồm PostgreSQL (ParadeDB), Restate và Garage, dữ liệu nằm trong bộ nhớ nên dừng stack là sạch, và kiểm thử từ chối chạy trên bất kỳ cơ sở dữ liệu nào khác. Bộ kiểm thử chạy cùng bộ dò tranh chấp dữ liệu và kiểm tra mã tĩnh. Trên CI, mỗi lần đẩy mã máy chủ được kiểm tra tĩnh và quét lỗ hổng thư viện, và image chỉ được dựng khi bước này đạt; bộ kiểm thử cần stack nên được chạy trước khi đẩy. Website, trang điều hành và ứng dụng Android có bước kiểm riêng; CI còn kiểm hợp đồng API giữa website và máy chủ, kiểm cấu hình cụm khớp với Docker Compose, và quét lộ bí mật trên mọi kho.

Lần chạy dùng cho báo cáo này thực hiện ngày 09/12/2026 trên nhánh chính của máy chủ. Các kiểm thử quy tắc nghiệp vụ, luồng và bộ đầu-cuối đều đạt, kể cả bước đối chiếu mọi phản hồi đã khai báo trong đặc tả OpenAPI.

== Các kịch bản nghiệp vụ trọng tâm

Các kịch bản ở @c5-kich-ban đi theo vòng đời một giao dịch, từ đăng nhập tới đánh giá, cộng hai chức năng AI có rủi ro cao nhất. Mỗi kịch bản gọi API thật như ứng dụng; cột cuối là kết quả lần chạy ngày 09/12/2026. Báo cáo vi phạm, tạm khóa tài khoản và đẩy tin qua VNPay giả lập cũng có kiểm thử đầu-cuối riêng và đều đạt.

#figure(
  {
    set text(size: 10pt)
    table(
      columns: (1.4cm, 1fr, 2.9cm, 2.4cm),
      inset: (x: 5pt, y: 5pt),
      align: (left, left, left, left),
      table.header([Mã], [Kịch bản và kết quả mong đợi], [Ca sử dụng], [Kết quả]),
      [KB-01], [Đăng ký rồi đăng nhập bằng số điện thoại; gửi lại cùng idempotency key nhận lại đúng phiên cũ; hai lần đăng ký cùng số cùng lúc chỉ tạo một tài khoản], [#box[UC-ACC-01]], [Đạt],
      [KB-02], [Đăng tin: tin qua xử lý ảnh rồi sang đang bán; gửi lại không tạo tin thứ hai; thiếu số điện thoại, vượt hạn mức, sai trường bị từ chối], [#box[UC-LST-01], #box[UC-LST-02]], [Đạt],
      [KB-03], [AI đọc video hoặc ảnh thành bản nháp; chữ hiện dần; video quá ngắn, không có món hàng trả lỗi đúng loại], [#box[UC-LST-01]], [Đạt (mô hình giả)],
      [KB-04], [Tìm bằng câu, bằng ảnh, tin tương tự; khách bị giới hạn tần suất; ảnh không nhúng được báo lỗi tạm thời], [#box[UC-DSC-01], #box[UC-DSC-02]], [Đạt],
      [KB-05], [Trả giá tới chốt giá; tin đổi giá hoặc bị ẩn thì giá đang mở bị rút; nước đi sai lượt bị từ chối], [#box[UC-DEAL-02]], [Đạt],
      [KB-06], [Yêu cầu COD, tạo vận đơn, người mua xác nhận nhận hàng, tin thành đã bán; gửi lại yêu cầu COD và hủy cùng khóa không tạo đơn thứ hai], [#box[UC-DEAL-03], #box[UC-DEAL-04], #box[UC-DEAL-05]], [Đạt],
      [KB-07], [Hãng báo đã giao thì hẹn giờ tự hoàn tất đơn; hãng báo hoàn thì đơn giao không thành và tin mở bán lại], [#box[UC-DEAL-05]], [Đạt],
      [KB-08], [Đánh giá hai chiều ẩn tới khi cả hai viết; sửa sau khi hiện bị khóa; đánh dấu hữu ích], [#box[UC-TRS-01], #box[UC-TRS-05]], [Đạt],
      [KB-09], [Tin nhắn đòi chuyển cọc ngoài ứng dụng sinh cảnh báo lừa đảo cho người nhận, người gửi không thấy], [#box[UC-DEAL-01]], [Đạt (mô hình giả)],
      [KB-10], [Trợ lý AI đề xuất tạm khóa tài khoản; thay đổi chỉ chạy khi nhân viên có quyền duyệt; vai trò thiếu quyền bị từ chối], [#box[UC-MOD-08]], [Đạt (runtime giả)],
    )
  },
  caption: [Các kịch bản nghiệp vụ trọng tâm và kết quả],
) <c5-kich-ban>

== Đối chiếu yêu cầu phi chức năng

Hiệu năng được đo bằng một lượt kiểm thử tải k6 hình dạng stress trên stack dev ngày 09/12/2026: bốn kịch bản khách xem, thành viên xem, hai bên trả giá và nhắn tin, và ứng dụng giữ WebSocket, tải tăng dần theo từng bậc của mức đỉnh, tới 787 người dùng ảo. Stack dev chạy một bản sao máy chủ, mọi nút k3d chung một máy với k6. Lượt đo trước đó cùng ngày dừng ngay ở bậc đầu vì Trang chủ và tìm kiếm mất khoảng nửa giây mỗi lần; truy vấn được sửa để đọc theo chỉ mục rồi đo lại. Lượt đo lại chạy khoảng 15 phút, tới bậc 2,5 lần mức đỉnh, thì dừng vì một lần triển khai bản máy chủ mới giữa chừng làm đóng các WebSocket của bản cũ; tới lúc đó mọi ngưỡng về độ trễ và lỗi đều đạt. Trong toàn lượt, 42.819 yêu cầu không có yêu cầu nào lỗi và mọi phép kiểm đều đạt; p95 chung là 100 ms, Trang chủ 43 ms, màn hình tin đăng 12 ms, tìm kiếm của khách 145 ms, tin nhắn 59 ms. Tin trả giá tới WebSocket của người bán có p95 12 ms, tin nhắn 44 ms, và không lượt trả giá nào bị lỡ. Cơ sở dữ liệu dùng khoảng 1,5 lõi ở bậc cao nhất nên máy chưa bão hòa, tức điểm gãy thật nằm trên mức đã đo. Lượt chạy không đo tìm kiếm có mô hình đọc câu, vì mỗi lượt như vậy là một lần gọi mô hình trả phí.

#figure(
  {
    set text(size: 10pt)
    table(
      columns: (3.1cm, 1fr, 2.4cm),
      inset: (x: 5pt, y: 5pt),
      align: (left, left, left),
      table.header([Mã], [Cách kiểm], [Kết quả]),
      [#box[NFR-DUR-01]], [Kiểm thử luồng Restate với bước ghi xong rồi lỗi: không trùng dòng, không gửi trùng email], [Đạt],
      [#box[NFR-IDEM-01]], [Kiểm thử đầu-cuối gửi lại cùng khóa (đăng nhập, đăng tin, COD, hủy); báo cáo trùng của hãng], [Đạt],
      [#box[NFR-IDEM-02]], [Thông báo thanh toán lặp của VNPay giả lập chỉ đổi trạng thái một lần], [Đạt],
      [#box[NFR-CONC-01]], [Kiểm thử ghi lạc quan; đăng ký cùng lúc; hạn mức dưới khóa], [Đạt],
      [#box[NFR-MSG-01]], [Kiểm thử bộ phát sự kiện; sự kiện ghi cùng database transaction với thay đổi], [Đạt],
      [#box[NFR-PERF-01]], [k6 stress tới 2,5 lần mức đỉnh: xem dữ liệu p95 dưới 300 ms; tìm kiếm có câu đã đọc chưa đo dưới tải], [Đạt một phần],
      [#box[NFR-SEC-01]], [Kiểm thử phiên: refresh token dùng lại thu hồi phiên; hạn mức gửi OTP], [Đạt],
      [#box[NFR-SEC-02]], [Thông báo sai chữ ký và trang kết quả không ghi thanh toán (VNPay giả lập)], [Đạt],
      [#box[NFR-PRIV-01]], [Kiểm thử xóa siêu dữ liệu ảnh; che dữ liệu cá nhân trong nhật ký; niêm phong token hãng], [Đạt],
      [#box[NFR-OBS-01]], [Kiểm thử gắn mã vết vào phản hồi và lỗi], [Đạt],
      [#box[NFR-PERF-02]], [Kiểm thử dừng, tiếp tục và kết thúc lượt của trợ lý AI với runtime giả], [Đạt (runtime giả)],
      [#box[NFR-PRIV-02]], [Có trong mã (ghi lượt đọc, xóa phần trích khi xóa tài khoản); chưa có kiểm thử tự động riêng], [Chưa kiểm],
      [#box[NFR-API-01]], [Đối chiếu OpenAPI trên mọi phản hồi đầu-cuối; bước độ phủ chưa chạy ở lần 09/12], [Đạt một phần],
      [#box[NFR-ARCH-01]], [Kiểm thử từ chối phụ thuộc trái lớp hoặc trái ranh giới module], [Đạt],
      [#box[NFR-UX-01]], [Android 12 trở lên, kiểm tra không dùng màu thô; kiểm website ở bề rộng điện thoại], [Đạt theo cấu hình],
    )
  },
  caption: [Đối chiếu yêu cầu phi chức năng],
) <c5-nfr>

== Đánh giá chất lượng tìm kiếm

=== Bộ dữ liệu và độ đo

Bộ mẫu gồm 42 tin đăng thuộc tám nhóm danh mục (điện thoại, laptop, xe, thời trang, nội thất, gia dụng, đồ trẻ em, thể thao), mỗi tin có tiêu đề, mô tả, thông số và một ảnh do nhóm sinh bằng mô hình tạo ảnh. Trên đó có 46 câu truy vấn, mỗi câu ghi sẵn các tin đúng: 30 câu chữ (viết tắt và sai chính tả như "ip13 pm", "samsum s22"; không dấu như "tai nghe chong on sony"; đồng nghĩa như "xe đạp trẻ em"; mô tả ngoại hình như "xe máy màu đỏ"; và tên gọi thường), 10 câu tìm bằng ảnh chụp lại món hàng, và 6 câu tin tương tự. Bộ chạy đăng các tin qua luồng đăng tin thật, chờ chúng được nhúng, rồi chạy từng câu qua tìm kiếm với mô hình thật. Độ đo là recall\@10 (tỉ lệ tin đúng nằm trong 10 kết quả đầu) và nDCG\@10 (thưởng cho tin đúng đứng cao).

=== Kết quả thực nghiệm

Bộ mẫu được chạy hai lần ngày 09/12/2026 trên mã nguồn hiện tại, gọi mô hình qua cổng Bifrost như hệ thống thật (@c5-tim-kiem). Lần thứ nhất có đủ các bước: Gemini 3.6 Flash đọc câu, BGE-M3 nhúng văn bản và SigLIP 2 nhúng ảnh. Lần thứ hai bỏ bước mô hình đọc câu, đúng như khi mô hình lỗi hoặc quá chậm: hệ thống tìm bằng chính chữ của câu, vẫn kết hợp BM25 với vector. So sánh hai lần cho thấy phần đóng góp của bước đọc câu.

#figure(
  table(
    columns: (1fr, auto, auto, auto, auto, auto),
    align: (left, center, center, center, center, center),
    table.header(
      table.cell(rowspan: 2)[Loại truy vấn], table.cell(rowspan: 2)[Số câu],
      table.cell(colspan: 2)[Có mô hình đọc câu], table.cell(colspan: 2)[Chỉ chữ của câu],
      [recall\@10], [nDCG\@10], [recall\@10], [nDCG\@10],
    ),
    [Câu chữ], [30], [1,000], [1,000], [0,933], [0,875],
    [Tìm bằng ảnh], [10], [1,000], [1,000], [1,000], [1,000],
    [Tin tương tự], [6], [1,000], [1,000], [1,000], [1,000],
    [Tất cả], [46], [1,000], [1,000], [0,957], [0,919],
  ),
  caption: [Kết quả đo chất lượng tìm kiếm ngày 09/12/2026],
  placement: auto,
) <c5-tim-kiem>

Có mô hình đọc câu, mọi tin đúng đều đứng đầu kết quả. Khi chỉ dùng chữ của câu, tìm bằng ảnh và tin tương tự không đổi vì không cần đọc câu, nhưng câu chữ trượt hai câu: câu viết tắt kiểu "ip13 pm" trả về ốp lưng iPhone 13 thay cho chiếc iPhone 13 Pro Max, và câu đồng nghĩa "máy tính chơi game" không đưa được chiếc laptop gaming vào 10 kết quả đầu. Vài câu khác có tin đúng nhưng đứng sau món cùng loại, như đồng hồ thông minh, đồ chơi lắp ghép và xe tay ga màu đỏ. Mỗi lần mô hình đọc câu mất khoảng 1,3 đến 2,7 giây, trong giới hạn 4 giây.

=== Nhận xét và hạn chế

Kết quả cho thấy tìm kiếm lai xử lý được những dạng câu khó mà tìm theo từ khóa đơn thuần bỏ sót, như câu không dấu, gõ sai, đồng nghĩa và mô tả ngoại hình, và tìm bằng ảnh tìm đúng món hàng từ một ảnh chụp khác. Bước đọc câu chính là phần xử lý câu viết tắt và câu đồng nghĩa xa với chữ trong tin; khi mô hình lỗi, tìm kiếm vẫn chạy nhưng kém đi ở đúng những câu đó. Tuy vậy, khi có mô hình bộ mẫu đã bão hòa nên không phân biệt được mô hình nào tốt hơn. Bộ mẫu còn nhỏ, do chính nhóm soạn, ảnh là ảnh sinh, và mỗi câu chỉ có một đến hai tin đúng trong 42 tin, dễ hơn nhiều so với kho tin thật. Hệ thống chưa có dữ liệu truy cập thật để đánh giá. Mỗi phản hồi tìm kiếm đã mang một mã lượt tìm mà ứng dụng gửi lại kèm lượt hiển thị và lượt bấm, nên khi có người dùng thật có thể đo tỉ lệ bấm theo từng truy vấn; trước đó cần một bộ mẫu khó hơn, nhiều tin gây nhiễu hơn và có đánh giá độ liên quan của người.
