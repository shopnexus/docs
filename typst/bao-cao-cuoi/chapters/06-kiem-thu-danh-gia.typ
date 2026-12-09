#import "../../common/tokens.typ": *

= KIỂM THỬ VÀ ĐÁNH GIÁ

Chương này trình bày cách nhóm kiểm chứng hệ thống theo các kịch bản nghiệp vụ. Mỗi kịch bản xuất phát từ một ca sử dụng hoặc một quy tắc nghiệp vụ ở Chương 3 và trả lời một câu hỏi cụ thể: khi người dùng, hãng vận chuyển, cổng thanh toán hay chính máy chủ gặp tình huống xấu, bên nào có thể bị thiệt và hệ thống có giữ đúng cam kết với bên đó không. Các phần sau trình bày cách đo tải và kết quả đo chất lượng tìm kiếm.

== Phương pháp kiểm thử

Kịch bản kiểm thử được chọn theo rủi ro nghiệp vụ. Nhóm ưu tiên bốn loại tình huống: một thao tác của người dùng bị thực hiện hai lần và sinh ra hai đơn, hai vận đơn hay hai lần ghi nhận thanh toán; máy chủ dừng giữa một quy trình nhiều bước và để tin, đơn, phiên trả giá lệch nhau; nhiều thao tác cùng lúc vượt qua một hạn mức như số đơn COD đang mở hay số lần nhập sai mã; và một thời hạn như 3 ngày của đơn không được thực thi.

Ở dịch vụ nền, kiểm thử chia theo lớp như Bảng 6.1. Dịch vụ nền không dùng bản giả trong bộ nhớ cho cơ sở dữ liệu: mọi kiểm thử chạm tới dữ liệu đều chạy trên PostgreSQL thật, và mỗi kiểm thử nhận một bản sao riêng của một cơ sở dữ liệu mẫu đã chạy migration nên không ảnh hưởng lẫn nhau. Bộ kiểm thử dùng một cụm container riêng gồm PostgreSQL, Restate và Garage, tách khỏi môi trường phát triển; PostgreSQL và Garage giữ dữ liệu trong bộ nhớ tạm nên dừng cụm là sạch dữ liệu, và bộ kiểm thử từ chối sao chép hay xóa bất kỳ cơ sở dữ liệu nào ngoài cơ sở dữ liệu kiểm thử. Mọi kiểm thử và kiểm thử con chạy song song, bộ lint bắt buộc điều đó; kiểm thử nào đổi trạng thái chung của tiến trình, như biến môi trường, phải chạy riêng và ghi rõ lý do. Lệnh kiểm thử của kho dịch vụ nền dựng cụm, chạy toàn bộ kiểm thử với bộ phát hiện tranh chấp dữ liệu (race detector), rồi chạy golangci-lint, gồm cả go vet và kiểm tra định dạng. Tại thời điểm viết báo cáo, các module có khoảng 1.500 hàm kiểm thử và bộ đầu-cuối có hơn 200 hàm.

#figure(
  kind: table,
  caption: [Các lớp kiểm thử của hệ thống],
  table(
    columns: (auto, 1fr, auto),
    align: (left + top, left + top, left + top),
    table.header([*Lớp*], [*Cách kiểm thử*], [*Khi chạy*]),
    [Thực thể], [Kiểm thử đơn vị không cần cơ sở dữ liệu; luật nghiệp vụ nằm ở lớp này], [Lệnh kiểm thử],
    [Kho dữ liệu], [Trên PostgreSQL, gồm cả kiểm tra ghi lạc quan: bản ghi cũ bị từ chối, lưu lặp cùng một thay đổi vẫn thành công], [Lệnh kiểm thử],
    [Dịch vụ], [Trên PostgreSQL qua kho thật của module, đồng hồ đứng yên; bọc kho khi cần tạo xung đột hay lỗi], [Lệnh kiểm thử],
    [Quy trình Restate], [Trên Restate của cụm kiểm thử, đồng hồ chỉnh tay; bộ tiêm lỗi cho một bước ghi xong rồi báo lỗi], [Lệnh kiểm thử],
    [Đầu-cuối], [Toàn bộ máy chủ chạy trong tiến trình kiểm thử, bên ngoài thay bằng bản giả; phản hồi đối chiếu đặc tả OpenAPI], [Lệnh kiểm thử],
    [Tải], [k6 đóng vai người dùng trên một máy chủ đang chạy, đạt hay không theo ngưỡng độ trễ], [Chạy tay],
    [Chất lượng AI], [Bộ mẫu tìm kiếm và gợi ý danh mục chạy với mô hình thật], [Chạy tay],
    [Trợ lý AI (den)], [Kiểm thử đơn vị, ca đầu-cuối, phát lại bộ kịch bản; kịch bản với mô hình thật], [CI; chạy tay],
    [Ứng dụng Android], [Kiểm thử đơn vị và ViewModel, ít kiểm thử giao diện Robolectric, lint; kiểm thử trực tiếp với môi trường dev], [CI; chạy tay],
    [Website, trang điều hành], [astro check và kiểm thử đơn vị; oxlint, kiểm tra kiểu và vitest], [CI],
  ),
)

Đồng hồ trong môi trường kiểm thử đứng yên hoặc chỉnh tay được, nhờ đó các thời hạn 3 ngày của đơn, 30 ngày theo dõi vận đơn, 7 ngày của đánh giá hay 24 giờ của ảnh được kiểm mà không phải chờ. Một quy trình nhiều bước phải chịu được trường hợp một bước đã ghi xong rồi mới báo lỗi: một lớp bọc kho làm bước đó ghi xong rồi báo lỗi một lần, Restate chạy lại bước, và kiểm thử xác nhận không dòng nào bị ghi hai lần, không tin nào bị đếm hai lần và thao tác bù trừ chạy nhiều nhất một lần.

Kiểm thử đầu-cuối chạy máy chủ thật, chỉ thay phần bên ngoài: mã xác minh số điện thoại và Google do bộ ký giả cấp; email rơi vào một hộp thư mà kiểm thử đọc được, thông báo đẩy được một bộ gửi giả giữ lại; cổng AI và các mô hình phía sau (đọc câu tìm, nhúng văn bản, đọc tin, kiểm tra lừa đảo) trả lời từ bản giả, các mô hình chạy trong máy chủ cũng là bản giả nên không phải nạp tệp mô hình; Chợ Tốt, runtime của trợ lý AI và Prometheus, Loki mà phần giám sát truy vấn đều là bản giả; GHTK, GHN và VNPay chạy ở chế độ giả lập theo định dạng tài liệu của hãng [17], [18]. Mọi lời gọi đi qua một hàm chung đối chiếu phản hồi, kể cả mã trạng thái, với đặc tả OpenAPI. Cuối lượt chạy, nếu một mã trạng thái đặc tả đã khai cho một thao tác mà chưa lần nào xuất hiện thì lượt chạy thất bại, nên mỗi lỗi đã khai đều có kiểm thử. Kiểm thử ghi mã ca sử dụng, luồng hay yêu cầu mà nó kiểm ngay trên đầu hàm (ví dụ UC-DEAL-04 E7, NFR-CONC-01), và công cụ truy vết của kho gốc kiểm tra mọi mã được nhắc trong code, kiểm thử, đặc tả API và tài liệu đều có trong danh mục yêu cầu.

Trợ lý AI của trang điều hành chạy trên den, một runtime agent riêng. Phía máy chủ, bộ đầu-cuối thay den bằng một bản giả nói đúng giao thức của nó để kiểm cuộc trò chuyện, điều khiển lượt chạy, phê duyệt thay đổi, tệp đính kèm, truy cập internet có hỏi, secrets, thu gọn lịch sử và giới hạn số câu hỏi. Phía den, CI chạy go vet và toàn bộ kiểm thử với bộ phát hiện tranh chấp trong hộp cát bubblewrap thật, gồm các ca đầu-cuối và phần phát lại bộ kịch bản đánh giá bằng lời giải mẫu; bộ kịch bản với mô hình thật được chạy tay khi cần so sánh mô hình.

Ở ứng dụng Android, lệnh kiểm tra chạy kiểm thử đơn vị cho luật nghiệp vụ và tầng ViewModel của từng màn hình, một số ít kiểm thử giao diện bằng Robolectric cho thao tác chạm, Android Lint, detekt, ktlint, một kiểm tra không màn hình nào dùng màu thô và một kiểm tra bản dựng thật không gắn bản giả nào. Ngoài ra có các lớp kiểm thử trực tiếp, chỉ chạy khi bật bằng biến môi trường, gọi dịch vụ nền của môi trường dev bằng hai tài khoản mẫu, một người bán và một người mua, đi qua nhắn tin, trả giá, đơn COD, đăng tin, tài khoản và thông báo; tài khoản tạm dùng cho thao tác như đăng xuất thiết bị khác hay xóa tài khoản được xóa ngay khi lượt chạy kết thúc. Website chạy astro check và kiểm thử đơn vị; mỗi trang còn được rà bằng trình duyệt ở bề rộng máy tính và điện thoại, cả khi chưa và đã đăng nhập, theo các quy tắc về khả năng truy cập và hiệu năng của Astro. Trang điều hành chạy oxlint, kiểm tra kiểu và vitest.

CI chạy trên GitHub Actions, và image của mỗi thành phần chỉ được dựng khi bước kiểm tra của nó đạt. Ở dịch vụ nền, CI chạy golangci-lint, go vet, govulncheck và sqlfluff trên các migration mới; bộ kiểm thử cần cụm kiểm thử nên được chạy trên máy trước khi đẩy code, không chạy trong CI. Ở kho ứng dụng khách, mỗi lần đẩy chạm vào website, trang điều hành hay ứng dụng Android chạy job tương ứng như trên; Android Lint chỉ chạy trong lượt hằng ngày khi ứng dụng có thay đổi, và một job khác kiểm tra mã client API sinh ra khớp đặc tả OpenAPI của máy chủ. Mọi kho chạy chung một workflow bảo mật: actionlint và zizmor rà các workflow, gitleaks rà bí mật trong các commit mới. Kho gốc thêm hai kiểm tra liên kho: kiểu dữ liệu sinh ra của website khớp đặc tả OpenAPI ở đúng commit đang ghim, và kiểm tra hạ tầng dựng chart cho từng stack, chạy unit test của chart và xác nhận Compose với chart không lệch nhau. Công cụ truy vết yêu cầu và kiểm tra thuật ngữ được chạy tay.

== Các kịch bản nghiệp vụ trọng tâm

Bảng 6.2 và Bảng 6.3 đặc tả hai kịch bản khó nhất: việc tạo vận đơn bị gửi lặp hoặc tranh với lệnh hủy, và việc đoán mã OTP hay dùng một mã ở nhiều lượt cùng lúc. Các kịch bản còn lại được tóm tắt ở Bảng 6.4.

#tcspec(
  "TC-01", "Tạo vận đơn bị gửi lặp hoặc tranh với lệnh hủy",
  [Mục tiêu], [Xác nhận việc tạo vận đơn không sinh vận đơn thừa và không để tin, đơn, phiên trả giá lệch nhau khi ứng dụng gửi lặp, khi có một lần chạm thứ hai, hoặc khi người mua hủy đúng lúc],
  [Truy vết], [UC-DEAL-04 (A1, E7), BR-DEAL-04; FR-DEAL-03; NFR-IDEM-01, NFR-CONC-01],
  [Tiền điều kiện], [Người mua A và người mua B cùng có đơn chờ tạo đơn trên một tin đang bán; người bán đã liên kết hãng giả lập và lưu một địa chỉ lấy hàng; hãng giả lập đếm số vận đơn bị hủy],
  [Các bước], [
    1. Người bán tạo vận đơn cho A bằng địa chỉ lấy hàng đã lưu, kèm một khóa chống trùng; sau đó xóa địa chỉ ấy rồi gửi lại đúng yêu cầu với cùng khóa.
    2. Trên một đơn khác, cho một lần chạm với khóa riêng gửi hàng ngay trước lần lưu của yêu cầu đang chạy.
    3. Trên một đơn khác nữa, cho người mua hủy đơn ngay trước lần lưu của yêu cầu tạo vận đơn.
    4. Kiểm tra trạng thái đơn, tin, các sự kiện của tin, yêu cầu của B và số vận đơn bị hủy ở hãng.
  ],
  [Kết quả mong đợi], [Bước 1: lần gửi lại nhận đúng đơn, mã vận đơn và nơi lấy hàng của lần đầu, không có vận đơn thứ hai; đơn của A ở trạng thái đã gửi, tin chuyển sang đang giữ chỗ cho đơn đó; yêu cầu của B bị hủy với lý do "đã gửi cho người khác". Bước 2: tin vẫn giữ chỗ cho đúng đơn đã gửi. Bước 3: yêu cầu tạo vận đơn nhận lỗi phiên vừa thay đổi; đơn ở trạng thái đã hủy do người mua; tin về đang bán sau đúng một lần giữ chỗ và một lần trả lại; vận đơn vừa tạo bị hủy đúng một lần trên tài khoản hãng],
)

#tcspec(
  "TC-02", "Đoán mã OTP và dùng một mã ở nhiều lượt cùng lúc",
  [Mục tiêu], [Xác nhận kẻ gian không đoán được quá giới hạn số lần nhập sai, một mã chỉ được dùng một lần dù nhiều lượt gửi cùng lúc, và đăng ký đồng thời không tạo hai tài khoản cho một số điện thoại],
  [Truy vết], [UC-ACC-01 (E6, E7, E10), UC-ACC-02 (A2), BR-ACC-05; FR-ACC-01; NFR-CONC-01, NFR-SEC-01],
  [Tiền điều kiện], [Một mã OTP gửi qua email đang còn hiệu lực; mã đúng đọc được từ hộp thư giả],
  [Các bước], [
    1. Nhập sai mã một lần, rồi nhập sai thêm cho đủ 5 lần; sau đó nhập mã đúng.
    2. Xin một mã mới cho một tài khoản đang đăng nhập và gửi cùng lúc 8 lượt xác nhận đăng nhập lại, cùng mang mã đúng đó.
    3. Gửi cùng lúc 16 lượt đăng nhập lần đầu với cùng một số điện thoại chưa có tài khoản.
    4. Đọc lại trạng thái của mã và số tài khoản đang giữ số điện thoại.
  ],
  [Kết quả mong đợi], [Bước 1: lần sai đầu nhận lỗi mã sai kèm số lần còn lại là 4; lần sai thứ 5 khóa mã; mã đúng gửi sau đó cũng bị từ chối vì mã đã khóa. Bước 2: đúng một lượt thành công, các lượt khác nhận lời nhắn "thử lại" hoặc báo mã hết hạn. Bước 3: mỗi lượt hoặc thành công hoặc nhận "thử lại", và số điện thoại chỉ thuộc đúng một tài khoản],
)

// Cột truy vết: mỗi mã giữ trên một dòng, không ngắt ở dấu gạch nối.
#let tv(s) = s.split(", ").map(x => box(x)).join(", ")

#figure(
  kind: table,
  caption: [Tóm tắt các kịch bản TC-03 đến TC-20],
  table(
    columns: (auto, 1fr, 4.2cm),
    align: (left + top, left + top, left + top),
    table.header([*Mã*], [*Kịch bản và kết quả mong đợi*], [*Truy vết*]),
    [TC-03], [Một bước ghi xong rồi báo lỗi khi đăng nhập lần đầu và khi đăng tin; Restate chạy lại bước, chỉ có một tài khoản và một phương thức đăng nhập, tin vẫn lên đang bán], tv("UC-ACC-01, UC-LST-01, NFR-DUR-01"),
    [TC-04], [Ứng dụng gửi lại yêu cầu COD và lệnh hủy đơn với cùng khóa; người mua nhận đúng kết quả lần đầu, chỉ có một đơn; yêu cầu thứ hai với khóa khác bị từ chối], tv("UC-DEAL-03, UC-DEAL-06, NFR-IDEM-01"),
    [TC-05], [Hãng báo một bước cũ hơn bước đã lưu, ví dụ "chờ lấy hàng" đến sau "đang vận chuyển", hoặc báo lặp; đơn không lùi trạng thái và không đổi trạng thái hai lần], tv("UC-DEAL-05 A1, FR-DEAL-04, NFR-IDEM-01"),
    [TC-06], [Người bán phản giá đúng lúc người mua rút giá đề nghị cũ; thao tác đến sau được báo phiên trả giá vừa thay đổi, giá phản của người bán giữ nguyên], tv("UC-DEAL-02 E8, NFR-CONC-01"),
    [TC-07], [Người mua đang có 2 đơn mở gửi cùng lúc 2 yêu cầu COD trên 2 tin; đúng một yêu cầu được nhận. Khi đã đủ 3 đơn, cả hai lượt gửi cùng lúc đều bị từ chối vì vượt hạn mức], tv("UC-DEAL-03 E3, BR-DEAL-06, NFR-CONC-01"),
    [TC-08], [Người bán không gửi hàng trong 3 ngày; đơn tự hủy, tin tiếp tục bán], tv("UC-DEAL-06 A1, BR-DEAL-07"),
    [TC-09], [Hãng chưa lấy hàng 3 ngày sau khi gửi; hệ thống hỏi lại hãng trước, hàng vẫn chưa được lấy thì hủy đơn, trả tin về đang bán rồi mới hủy vận đơn trên tài khoản hãng], tv("UC-DEAL-06 A2, BR-DEAL-07"),
    [TC-10], [Hãng báo đã giao mà người mua không bấm đã nhận; sau 3 ngày đơn tự hoàn tất, tin chuyển sang đã bán], tv("UC-DEAL-05 A4, BR-DEAL-11"),
    [TC-11], [Người mua từ chối nhận, hãng báo hoàn hàng; đơn giao không thành, tin về đang bán, số đơn giao không thành trên trang Uy tín của bạn của người mua tăng một; báo "đã giao" đến trễ sau đó không đổi đơn], tv("UC-DEAL-05 E2, UC-TRS-04, BR-DEAL-08"),
    [TC-12], [Hãng làm mất hàng sau khi lấy, hoặc 30 ngày sau khi lấy không còn biết vận đơn; đơn giao không thành với vận đơn thất lạc, tin chuyển sang ẩn, đơn không tính vào số đơn giao không thành của người mua và không bên nào đánh giá được], tv("UC-DEAL-05 E4, UC-TRS-01 E5, BR-DEAL-11"),
    [TC-13], [Tin nhắn đòi đặt cọc và rủ sang Zalo; cảnh báo hiện cho người nhận, người bị nghi không thấy. Người dùng tắt cảnh báo, sau đó có tin xin mã OTP; cảnh báo hiện lại], tv("UC-DEAL-01 A6, FR-TRS-04, BR-TRS-06"),
    [TC-14], [Người bán đánh giá người mua trước; đánh giá ẩn với người mua cho đến khi người mua đánh giá lại hoặc qua 7 ngày; sau câu trả lời, đánh giá không sửa hay xóa được], tv("UC-TRS-01, BR-TRS-04"),
    [TC-15], [Mô hình đọc câu tìm lỗi hoặc treo; người mua vẫn nhận kết quả theo câu gốc, không có chip. Khách tìm kiếm không gọi mô hình], tv("UC-DSC-01, FR-DSC-01, NFR-PERF-01"),
    [TC-16], [Người dùng chặn một người bán, hoặc bị người bán chặn; tin của người bán đó không còn trong tìm kiếm, duyệt danh mục và danh sách gần bạn của người dùng], tv("UC-DSC-02 A2, BR-DSC-02, BR-ACC-01"),
    [TC-17], [Người bán tải ảnh có thông tin EXIF như tọa độ và máy chụp; ảnh và ảnh thu nhỏ trên tin không còn thông tin nào trong số đó], tv("UC-SHR-01, FR-SHR-01, NFR-PRIV-01"),
    [TC-18], [VNPay gửi lại IPN của một lần thanh toán đã ghi; hệ thống không ghi lần hai. IPN bị sửa số tiền hoặc không có chữ ký bị từ chối; trang kết quả mang chữ ký sai không ghi gì và không mở ứng dụng], tv("UC-LST-03 E9, NFR-IDEM-02, NFR-SEC-02"),
    [TC-19], [Trợ lý AI đề nghị một thay đổi; thay đổi chờ duyệt, chạy với quyền của người duyệt. Khi nhân viên mà trợ lý làm thay đã bị khóa, việc duyệt bị từ chối và thay đổi vẫn chờ], tv("UC-MOD-08 A4, E9, BR-MOD-03"),
    [TC-20], [Lệnh của trợ lý AI gọi tới một máy chủ ngoài danh sách cho phép; lệnh chờ trong khi nhân viên được hỏi trong cuộc trò chuyện. Cho phép thì kết nối đi tiếp và các lượt sau không hỏi lại; từ chối thì trợ lý đọc được lý do], tv("UC-MOD-08, FR-MOD-03"),
  ),
)

== Đối chiếu yêu cầu phi chức năng

Bảng 6.5 đối chiếu từng yêu cầu phi chức năng ở Chương 3 với cách kiểm chứng.

#figure(
  kind: table,
  caption: [Đối chiếu yêu cầu phi chức năng],
  table(
    columns: (auto, 1fr),
    align: (left + top, left + top),
    table.header([*Mã*], [*Cách kiểm chứng*]),
    [NFR-DUR-01], [Làm một bước báo lỗi sau khi đã ghi trong các quy trình đăng nhập, xác nhận đăng nhập lại và đăng tin; quy trình phải chạy tiếp mà không ghi hai dòng. Bước gửi mã OTP chạy lại vẫn gửi đúng mã cũ và không tốn thêm hạn mức; lưu lặp cùng một thay đổi của đơn chỉ ghi một lần (TC-03)],
    [NFR-IDEM-01], [Gửi lại yêu cầu COD, lệnh hủy và lệnh tạo vận đơn với cùng khóa; hãng giả lập báo trùng và báo sai thứ tự (TC-01, TC-04, TC-05)],
    [NFR-IDEM-02], [VNPay báo lại một kết quả đã ghi; một lần mua chỉ mở một lần thanh toán (TC-18)],
    [NFR-CONC-01], [Cho nhiều thao tác chạy cùng lúc trên một phiên trả giá, trên hạn mức đơn COD, trên một mã OTP và trên một số điện thoại đăng ký lần đầu (TC-02, TC-06, TC-07); kho dữ liệu của mọi module có kiểm thử ghi lạc quan],
    [NFR-MSG-01], [Sự kiện được ghi cùng giao dịch với thay đổi dữ liệu, giao dịch hủy thì sự kiện cũng mất; khi Restate không nhận, sự kiện nằm lại trong bảng và được chuyển khi Restate chạy lại; sự kiện gửi lại sau sự cố chỉ tới mỗi nơi nhận một lần],
    [NFR-PERF-01], [Ngưỡng của kiểm thử tải (mục 6.4); mô hình đọc câu lỗi hoặc treo thì tìm bằng câu gốc (TC-15). Lượt tìm có câu đã đọc chưa được đo bằng k6 vì mỗi lượt là một lời gọi mô hình trả phí],
    [NFR-SEC-01], [Dùng lại mã làm mới hoặc cho hai lượt làm mới tranh nhau thì phiên bị thu hồi; vượt hạn mức gửi mã; so câu trả lời cho email đã có và chưa có tài khoản (TC-02)],
    [NFR-SEC-02], [IPN sai chữ ký hoặc bị sửa số tiền bị từ chối; trang kết quả trên trình duyệt không tự ghi thanh toán (TC-18)],
    [NFR-PRIV-01], [Ảnh không còn EXIF (TC-17); tin chỉ lưu phường/xã hoặc điểm đã làm mờ; khóa kết nối tài khoản hãng của người bán được lưu ở dạng mã hóa],
    [NFR-OBS-01], [Đặc tả buộc mỗi phản hồi lỗi mang mã tra cứu trùng với header Trace-Id, nên bộ đầu-cuối kiểm được qua việc đối chiếu đặc tả; tra mã đó trên màn hình quan trắc ra đúng yêu cầu gây lỗi],
    [NFR-PERF-02], [Bản giả của runtime trợ lý kết thúc lượt đúng thời hạn máy chủ cấp; nhân viên bấm Tiếp tục để chạy lại lượt cuối từ phần đã làm],
    [NFR-PRIV-02], [Dòng nhật ký trả cho trợ lý AI được che dữ liệu cá nhân và khóa bí mật; mỗi lần trợ lý đọc dữ liệu cá nhân có một dòng ghi nhân viên đã hỏi, và các dòng này được xóa khi quá hạn giữ],
    [NFR-API-01], [Mọi phản hồi trong kiểm thử đầu-cuối được đối chiếu với đặc tả; mọi mã trạng thái đã khai trong đặc tả phải xuất hiện ít nhất một lần],
    [NFR-ARCH-01], [Một kiểm thử đọc import của toàn bộ mã nguồn và chặn mọi import vào phần bên trong của module khác hay ngược chiều các lớp],
    [NFR-UX-01], [Ứng dụng đặt phiên bản tối thiểu là Android 12; lệnh kiểm tra chặn màn hình dùng màu thô ngoài bảng màu của giao diện, để giao diện tối luôn đúng; cỡ chữ lớn và vùng chạm được rà bằng tay; mọi trang website được rà ở bề rộng điện thoại],
  ),
)

== Kiểm thử tải

Kiểm thử tải dùng k6 với bốn kịch bản. Khách xem Trang chủ, tìm theo từ hoặc theo danh mục kèm bộ lọc, lật tới năm trang, mở tin và tin tương tự. Thành viên đã đăng nhập xem Trang chủ, duyệt danh mục, đánh dấu đã xem, đôi khi lưu tin hay mở hộp thư. Kịch bản giao dịch cho người mua mở phiên trả giá trên tin dành cho kiểm thử tải, trả giá và nhắn tin, người bán đọc và trả lời, đồng thời đo thời gian kết nối trực tiếp của người bán nhận được lượt trả giá và tin nhắn. Kịch bản cuối giữ các kết nối WebSocket mở như ứng dụng đang mở. Ba kịch bản đầu bắt đầu lượt ghé theo một tốc độ cố định, bất kể lượt trước đã xong chưa, giống cách người dùng thật đến: khi máy chủ chậm đi, các lượt dồn lại thay vì tải giảm xuống.

Năm hồ sơ tải trả lời năm câu hỏi: smoke kiểm tra kịch bản và hệ thống chạy được; load giữ mức mục tiêu 20 phút; stress tăng từng bậc tới 3 lần mức mục tiêu để tìm điểm gãy và thứ gãy trước; spike tăng vọt trong 30 giây; soak giữ mức mục tiêu 4 giờ để tìm rò rỉ bộ nhớ, bảng hay kết nối. Một lượt chạy đạt khi thỏa mọi ngưỡng ghi trong mã nguồn: dưới 1% yêu cầu lỗi; độ trễ p95 của kịch bản khách dưới 300 ms, của thành viên và giao dịch dưới 500 ms; riêng tìm kiếm dưới 500 ms, màn hình Trang chủ dưới 300 ms, màn hình tin dưới 200 ms; thời gian người bán nhận được lượt trả giá và tin nhắn dưới 1 giây ở p95. Không kịch bản nào gọi mô hình trả phí: tìm kiếm của khách chỉ dùng BM25, thành viên không tìm theo từ, và kịch bản giao dịch chỉ chạy khi máy chủ tắt kiểm tra lừa đảo. Trong lúc chạy, nhóm theo dõi hàng bão hòa tài nguyên trên bảng điều khiển của máy chủ để biết tài nguyên nào đầy trước, và có thể ghi lại các câu truy vấn tốn thời gian cơ sở dữ liệu nhất. Báo cáo không nêu số đo tải cụ thể: cụm dev chỉ có một nút, k6 chạy chung máy với hệ thống nên kết quả thấp hơn khi chạy trên máy riêng; muốn tin một kết quả cho số tin lớn hơn còn phải nạp thêm dữ liệu và chạy lại stress.

== Đánh giá chất lượng tìm kiếm

Nhóm đo chất lượng tìm kiếm trên một bộ mẫu gồm 42 tin đăng có ảnh và 46 câu tìm có gán sẵn các tin liên quan: 30 câu chữ, 10 lượt tìm bằng ảnh và 6 lượt tìm tin tương tự. Lượt chạy dùng đúng các mô hình của hệ thống: mô hình đọc câu và BGE-M3 cho văn bản, gọi qua cổng AI, và SigLIP 2 cho ảnh. Độ đo là tỉ lệ tin liên quan có trong 10 kết quả đầu (recall\@10) và nDCG\@10, độ đo thưởng cho việc đặt tin liên quan ở thứ hạng cao. Lượt đo in điểm của từng câu và không bao giờ thất bại vì điểm thấp, vì mục đích của nó là chỉnh trọng số trộn các danh sách và ngưỡng tương đồng. Bảng 6.6 là kết quả với các trọng số ban đầu.

#figure(
  kind: table,
  caption: [Chất lượng tìm kiếm trên bộ mẫu 46 câu],
  table(
    columns: (1.6fr, 0.8fr, 0.9fr, 0.9fr),
    align: (left, center, center, center),
    table.header([*Loại tìm*], [*Số câu*], [*recall\@10*], [*nDCG\@10*]),
    [Câu chữ], [30], [1,000], [0,946],
    [Bằng ảnh], [10], [1,000], [1,000],
    [Tin tương tự], [6], [1,000], [1,000],
    [Tất cả], [46], [1,000], [0,965],
  ),
)

Bộ mẫu nhỏ nên recall\@10 dễ đạt tối đa, và vì vậy bộ mẫu này cũng không đủ khó để chọn giữa các mô hình đọc câu; con số đáng chú ý hơn là nDCG\@10 của câu chữ, cho thấy có câu mà tin đúng không đứng đầu. Hai độ đo này cũng không phạt tin không liên quan xếp sau tin đúng: tìm bằng ảnh một đôi giày trắng vẫn kéo theo tai nghe và máy giặt ở cuối trang. Bước tiếp theo là thêm một độ đo độ chính xác, nâng ngưỡng tương đồng tối thiểu của danh sách theo nghĩa và theo ảnh, và mở rộng bộ câu sang câu nhiều điều kiện, câu có phủ định và câu cần vị trí.

Gợi ý danh mục khi đăng tin, do mô hình nhúng văn bản đoán từ nội dung bản nháp, được đo trên 86 tin của bộ mẫu và bộ dữ liệu trình diễn. Trong 77 tin không thuộc một danh mục con Khác, hệ thống đoán đúng danh mục con của 71 tin khi dùng cả tiêu đề và mô tả, và 69 tin khi chỉ dùng tiêu đề.

Với phần AI đọc câu tìm, thiết kế bảo đảm kết quả không kém tìm theo câu gốc: câu gốc luôn được giữ làm một cụm từ tìm, mô hình chỉ thêm điều kiện ưu tiên, và khi mô hình lỗi hay quá 4 giây thì kết quả chính là kết quả tìm theo câu gốc. Khi mô hình đọc sai một điều kiện, người dùng thấy ngay trên chip và tắt được mà không phải gõ lại câu; lượt tìm lại dùng câu trả lời đã lưu trong bộ nhớ đệm nên không gọi mô hình lần nữa.
