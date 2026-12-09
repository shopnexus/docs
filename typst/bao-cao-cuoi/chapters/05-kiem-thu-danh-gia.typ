#import "../../common/tokens.typ": *

= Kiểm thử và đánh giá

Chương này trình bày cách nhóm kiểm thử hệ thống, các kịch bản nghiệp vụ trọng tâm, mức đáp ứng yêu cầu phi chức năng và kết quả đo chất lượng tìm kiếm. Mọi con số trong chương lấy từ lần chạy có lưu kết quả; chỗ nào chưa đo được thì ghi rõ.

== Phương pháp kiểm thử

=== Phạm vi và nguyên tắc lựa chọn

Kiểm thử tập trung vào nơi quy tắc nghiệp vụ sống và những tình huống dễ hỏng của một hệ thống phân tán: bước đã ghi rồi mới lỗi, yêu cầu bị gửi lại, hai người thao tác cùng lúc, hãng vận chuyển báo trùng hoặc báo muộn. Máy chủ không dùng bản giả lập cơ sở dữ liệu: mọi thứ chạm tới kho được kiểm trên PostgreSQL thật, mỗi kiểm thử dùng một bản sao riêng của cơ sở dữ liệu mẫu đã chạy migration, vì một bản giả lập phải chép lại hành vi của PostgreSQL và lại cần kiểm thử riêng. Mọi kiểm thử chạy song song theo mặc định, và trình kiểm tra mã bắt buộc điều đó.

Ở mức đầu-cuối, toàn bộ máy chủ chạy trong tiến trình kiểm thử và chỉ thế giới bên ngoài được thay: token Firebase và Google do bộ phát hành thử ký, email rơi vào hộp thư kiểm thử đọc được, Bifrost và các mô hình phía sau trả lời từ bản giả, module ai dùng mô hình giả, hãng vận chuyển và VNPay chạy chế độ giả lập, runtime den là bản giả. Mỗi phản hồi được đối chiếu với đặc tả OpenAPI, và khi mọi kiểm thử đạt, bộ chạy còn báo lỗi nếu có mã trạng thái đã khai trong đặc tả mà chưa kiểm thử nào gặp (NFR-API-01). Ở phía ứng dụng, nhóm ưu tiên kiểm thử logic trên JVM và ViewModel, chỉ dùng Robolectric cho một số thao tác giao diện, và không kiểm thử bằng ảnh chụp màn hình. @c5-muc tóm tắt các mức kiểm thử.

#figure(
  table(
    columns: (3.6cm, 1fr, 3.4cm),
    align: (left, left, left),
    table.header([Mức], [Nội dung và công cụ], [Quy mô]),
    [Đơn vị, repository, service], [Go test trên PostgreSQL thật; repository kiểm cả cơ chế ghi lạc quan; service dùng đồng hồ dừng], [517 tệp, 1.775 hàm kiểm thử (cả máy chủ)],
    [Luồng Restate], [Chạy trên Restate thử nghiệm; một bộ bọc kho cho một bước ghi xong rồi lỗi một lần để kiểm chạy lại không ghi trùng], [Trong số trên],
    [Đầu-cuối máy chủ], [Toàn bộ máy chủ, đối chiếu OpenAPI], [92 tệp, 226 kiểm thử],
    [Ứng dụng Android], [JUnit, ViewModel, Robolectric, Android Lint, detekt, ktlint], [`./gradlew check`],
    [Website, trang điều hành], [`astro check` và unit test; oxlint, kiểm kiểu, vitest], [Mỗi lần đẩy mã],
    [Tải], [k6 với bốn kịch bản người dùng và năm hình dạng tải], [Chạy tay],
    [Chất lượng tìm kiếm], [Bộ mẫu 46 câu trên 42 tin, mô hình thật], [Chạy tay],
  ),
  caption: [Các mức kiểm thử của hệ thống],
) <c5-muc>

=== Môi trường và cách thực hiện

Kiểm thử máy chủ chạy trên một stack riêng gồm PostgreSQL (ParadeDB), Restate và Garage, dữ liệu nằm trên tmpfs nên dừng stack là sạch, và kiểm thử từ chối chạy trên bất kỳ cơ sở dữ liệu nào khác. Lệnh `make test` dựng stack, chạy mọi kiểm thử với race detector rồi chạy golangci-lint. Trên CI, mỗi lần đẩy mã máy chủ chạy golangci-lint, `go vet`, govulncheck và sqlfluff, và image chỉ được dựng khi bước này đạt; bộ kiểm thử cần stack nên được chạy trước khi đẩy. Kho `clients` có job riêng cho website, trang điều hành và ứng dụng Android; kho gốc kiểm hợp đồng API giữa website và máy chủ, kiểm chart Helm khớp với Docker Compose, và mọi kho chạy chung một workflow bảo mật (actionlint, zizmor, gitleaks).

Lần chạy dùng cho báo cáo này thực hiện ngày 09/12/2026 trên nhánh chính của máy chủ. Chạy `go test -short` (bỏ các kiểm thử cần stack), cả 122 gói đều đạt. Bộ đầu-cuối đạt 224 trên 226 kiểm thử; hai kiểm thử lỗi (ảnh đại diện và đăng tin lên đang bán) cùng một nguyên nhân: khi tải ảnh công khai từ Garage của stack kiểm thử, kiểm thử nhận mã 403. Nhóm chưa xác định đây là lỗi cấu hình stack kiểm thử hay lỗi của mã. Vì bộ chạy có kiểm thử lỗi, bước đối chiếu độ phủ mã trạng thái OpenAPI ở cuối không chạy trong lần này.

== Các kịch bản nghiệp vụ trọng tâm

Mười kịch bản ở @c5-kich-ban đi theo vòng đời một giao dịch, từ đăng nhập tới đánh giá, cộng hai chức năng AI có rủi ro cao nhất. Mỗi kịch bản là một hoặc vài kiểm thử đầu-cuối gọi API thật như ứng dụng; cột cuối là kết quả lần chạy ngày 09/12/2026. Báo cáo vi phạm, tạm khóa tài khoản và đẩy tin qua VNPay giả lập cũng có kiểm thử đầu-cuối riêng và đều đạt.

#figure(
  {
    set text(size: 10pt)
    table(
      columns: (1.4cm, 1fr, 2.9cm, 2.4cm),
      inset: (x: 5pt, y: 5pt),
      align: (left, left, left, left),
      table.header([Mã], [Kịch bản và kết quả mong đợi], [Ca sử dụng], [Kết quả]),
      [KB-01], [Đăng ký rồi đăng nhập bằng số điện thoại; gửi lại cùng khóa idempotent nhận lại đúng phiên cũ; hai lần đăng ký cùng số cùng lúc chỉ tạo một tài khoản], [#box[UC-ACC-01]], [Đạt],
      [KB-02], [Đăng tin: tin qua xử lý ảnh rồi sang đang bán; gửi lại không tạo tin thứ hai; thiếu số điện thoại, vượt hạn mức, sai trường bị từ chối], [#box[UC-LST-01], #box[UC-LST-02]], [Đạt một phần (lỗi 403 khi đọc ảnh)],
      [KB-03], [AI đọc video hoặc ảnh thành bản nháp; chữ hiện dần qua SSE; video quá ngắn, không có món hàng trả lỗi đúng loại], [#box[UC-LST-01]], [Đạt (mô hình giả)],
      [KB-04], [Tìm bằng câu, bằng ảnh, tin tương tự; khách bị giới hạn tần suất; ảnh không nhúng được trả 503], [#box[UC-DSC-01], #box[UC-DSC-02]], [Đạt],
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

Hiệu năng được đo bằng một lượt kiểm thử tải k6 hình dạng stress trên stack dev ngày 26/11/2026: bốn kịch bản khách xem, thành viên xem, hai bên trả giá và nhắn tin, và ứng dụng giữ WebSocket, tải tăng dần tới 794 người dùng ảo. Stack dev chạy một bản sao máy chủ, mọi nút k3d chung một máy với k6. Lượt chạy dừng sau khoảng 16 phút, khi p95 của tuyến tin nhắn chạm 302 ms, vượt mục tiêu 300 ms. Trong toàn lượt, 46.627 yêu cầu không có yêu cầu nào lỗi và 45.368 phép kiểm đều đạt; p95 chung là 126 ms, màn hình tin đăng 13,5 ms, Trang chủ 291 ms, tìm kiếm của khách 103 ms. Tin trả giá tới WebSocket của người bán có p95 13 ms, tin nhắn 224 ms, và không kết nối nào bị rớt. Lượt chạy không đo tìm kiếm có mô hình đọc câu, vì mỗi lượt như vậy là một lần gọi mô hình trả phí.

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
      [#box[NFR-IDEM-02]], [IPN lặp của VNPay giả lập chỉ đổi trạng thái thanh toán một lần], [Đạt],
      [#box[NFR-CONC-01]], [Kiểm thử ghi lạc quan ở repository; đăng ký cùng lúc; hạn mức dưới khóa], [Đạt],
      [#box[NFR-MSG-01]], [Kiểm thử bộ phát sự kiện; sự kiện ghi cùng giao dịch với thay đổi], [Đạt],
      [#box[NFR-PERF-01]], [k6 stress: xem dữ liệu p95 dưới 300 ms; tìm kiếm có câu đã đọc chưa đo dưới tải], [Đạt một phần],
      [#box[NFR-SEC-01]], [Kiểm thử phiên: refresh token dùng lại thu hồi phiên; hạn mức gửi OTP], [Đạt],
      [#box[NFR-SEC-02]], [IPN sai chữ ký và trang kết quả không ghi thanh toán (VNPay giả lập)], [Đạt],
      [#box[NFR-PRIV-01]], [Kiểm thử media xóa EXIF; che dữ liệu cá nhân trong nhật ký; niêm phong token hãng], [Đạt],
      [#box[NFR-OBS-01]], [Kiểm thử middleware và telemetry gắn `Trace-Id` vào phản hồi và lỗi], [Đạt],
      [#box[NFR-PERF-02]], [Kiểm thử dừng, tiếp tục và kết thúc lượt của trợ lý AI với runtime giả], [Đạt (runtime giả)],
      [#box[NFR-PRIV-02]], [Có trong mã (ghi lượt đọc, xóa phần trích khi xóa tài khoản); chưa có kiểm thử tự động riêng], [Chưa kiểm],
      [#box[NFR-API-01]], [Đối chiếu OpenAPI trên mọi phản hồi đầu-cuối; bước độ phủ không chạy ở lần 09/12], [Đạt một phần],
      [#box[NFR-ARCH-01]], [Kiểm thử từ chối import trái lớp hoặc trái ranh giới module], [Đạt],
      [#box[NFR-UX-01]], [minSdk 31, kiểm tra không dùng màu thô; kiểm website ở bề rộng 390 px], [Đạt theo cấu hình],
    )
  },
  caption: [Đối chiếu yêu cầu phi chức năng],
) <c5-nfr>

== Đánh giá chất lượng tìm kiếm

=== Bộ dữ liệu và độ đo

Bộ mẫu gồm 42 tin đăng thuộc tám nhóm danh mục (điện thoại, laptop, xe, thời trang, nội thất, gia dụng, đồ trẻ em, thể thao), mỗi tin có tiêu đề, mô tả, thông số và một ảnh do nhóm sinh bằng mô hình tạo ảnh. Trên đó có 46 câu truy vấn, mỗi câu ghi sẵn các tin đúng: 30 câu chữ (viết tắt và sai chính tả như "ip13 pm", "samsum s22"; không dấu như "tai nghe chong on sony"; đồng nghĩa như "xe đạp trẻ em"; mô tả ngoại hình như "xe máy màu đỏ"; và tên gọi thường), 10 câu tìm bằng ảnh chụp lại món hàng, và 6 câu tin tương tự. Bộ chạy đăng các tin qua module catalog thật, chờ chúng được nhúng, rồi chạy từng câu qua module discovery với mô hình thật. Độ đo là recall\@10 (tỉ lệ tin đúng nằm trong 10 kết quả đầu) và nDCG\@10 (thưởng cho tin đúng đứng cao).

=== Kết quả thực nghiệm

Lần đo có lưu bảng kết quả đầy đủ là ngày 10/11/2026, trước khi cổng mô hình chuyển sang Bifrost (@c5-tim-kiem). Theo ghi chép của nhóm, các lần chạy lại ngày 23/11/2026 với bốn mô hình đọc câu khác nhau đều cho recall\@10 bằng 1,0, nhưng không lưu nDCG, nên báo cáo không đưa số nDCG của các lần đó.

#figure(
  table(
    columns: (1fr, auto, auto, auto),
    align: (left, center, center, center),
    table.header([Loại truy vấn], [Số câu], [recall\@10], [nDCG\@10]),
    [Câu chữ], [30], [1,000], [0,946],
    [Tìm bằng ảnh], [10], [1,000], [1,000],
    [Tin tương tự], [6], [1,000], [1,000],
    [Tất cả], [46], [1,000], [0,965],
  ),
  caption: [Kết quả đo chất lượng tìm kiếm ngày 10/11/2026],
  placement: auto,
) <c5-tim-kiem>

Mọi tin đúng đều nằm trong 10 kết quả đầu. nDCG của câu chữ thấp hơn 1 ở bốn câu, nơi tin đúng đứng thứ hai hoặc thứ ba sau một món cùng loại: "xe đạp trẻ em" và "xe đạp đua" xếp sau một xe đạp khác, "xe máy màu đỏ" xếp sau một xe máy khác, và "may tinh xach tay choi game" (không dấu) đứng thứ ba với nDCG 0,50.

=== Nhận xét và hạn chế

Kết quả cho thấy tìm kiếm lai xử lý được những dạng câu khó mà tìm theo từ khóa đơn thuần bỏ sót, như câu không dấu, gõ sai, đồng nghĩa và mô tả ngoại hình, và tìm bằng ảnh tìm đúng món hàng từ một ảnh chụp khác. Tuy vậy bộ mẫu đã bão hòa: recall\@10 bằng 1 với mọi mô hình đã thử, nên nó không phân biệt được mô hình nào tốt hơn và không dùng được để chọn mô hình hay chỉnh trọng số. Bộ mẫu còn nhỏ, do chính nhóm soạn, ảnh là ảnh sinh, và mỗi câu chỉ có một đến hai tin đúng trong 42 tin, dễ hơn nhiều so với kho tin thật. Hệ thống chưa có dữ liệu truy cập thật để đánh giá. Mỗi phản hồi tìm kiếm đã mang một `search_id` mà ứng dụng gửi lại kèm lượt hiển thị và lượt bấm, nên khi có người dùng thật có thể đo tỉ lệ bấm theo từng truy vấn; trước đó cần một bộ mẫu khó hơn, nhiều tin gây nhiễu hơn và có đánh giá độ liên quan của người.
