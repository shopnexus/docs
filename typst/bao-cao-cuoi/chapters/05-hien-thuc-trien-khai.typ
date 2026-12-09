#import "../../common/tokens.typ": *

// Ảnh chụp website, cùng kiểu chú thích với anh-mobile
#let anh-web(cap, tep, rong: 100%) = figure(
  box(stroke: 0.6pt + hairline, image("../../common/assets/web/" + tep, width: rong)),
  caption: cap,
  kind: image,
)

= HIỆN THỰC VÀ TRIỂN KHAI

Chương này trình bày hệ thống đã hiện thực theo từng module nghiệp vụ: người dùng làm gì, hệ thống kiểm những quy tắc nào và mỗi bên được bảo vệ ra sao. Thứ tự các mục đi theo vòng đời của một món hàng, từ lúc người bán tạo tài khoản, đăng tin, người mua tìm thấy, hai bên trò chuyện và trả giá, hàng được giao qua hãng vận chuyển, cho tới đánh giá, hỗ trợ và vận hành. Mọi chức năng chạy trên cùng một máy chủ cho cả ứng dụng Android, website và trang điều hành. Hai mục cuối mô tả các ứng dụng khách, nền tảng kỹ thuật, cách triển khai trên Docker Compose và cụm k3s, quy trình tích hợp và phát hành liên tục, và cách giám sát hệ thống.

== Module tài khoản

Người dùng đăng nhập bằng một trong ba cách (UC-ACC-01, Hình 5.1): số điện thoại được xác minh qua Firebase bằng mã SMS hoặc trực tiếp từ SIM, tài khoản Google, hoặc mã OTP sáu chữ số gửi qua email. Mã email có hiệu lực 5 phút và cho đoán sai tối đa 5 lần; mã mới thay mã cũ. Ở lần đăng nhập đầu tiên, tài khoản được tạo tự động, nên đăng ký và đăng nhập là một thao tác. Một tài khoản giữ tối đa một số điện thoại và một email, mỗi số hoặc email chỉ thuộc một tài khoản, và hệ thống không gộp tài khoản (BR-ACC-05); người đăng nhập bằng một cách thêm được cách còn lại sau (UC-ACC-08). Phản hồi khi xin mã email giống hệt nhau dù email đã có tài khoản hay chưa (BR-ACC-02), nên kẻ gian không dò được danh sách người dùng của hệ thống.

#anh-web([Đăng nhập trên website bằng Google, số điện thoại hoặc email], "signin.png")

Một tài khoản dùng chung cho cả mua và bán, không có vai trò người bán riêng. Người chỉ xem, tìm và trả lời tin nhắn không phải khai số điện thoại. Số điện thoại đã xác minh là điều kiện để đăng tin, mở phiên trả giá, mở cuộc trò chuyện, cho AI đọc tin, mang tin từ Chợ Tốt sang và mua gói đẩy tin (BR-ACC-03); ứng dụng hỏi thêm số khi người dùng bắt đầu một việc như vậy. Hệ thống không xác minh danh tính bằng giấy tờ: hãng vận chuyển đã kiểm danh tính người bán khi mở tài khoản cho họ. Trên stack phát triển, website có thêm nút tạo tài khoản dùng thử bằng một lần bấm, để người chấm và nhóm thử nhanh mà không cần số điện thoại thật. Tài khoản dùng thử có tên và số điện thoại sinh ngẫu nhiên, không đăng nhập lại được bằng cách khác, mỗi địa chỉ mạng tạo tối đa 20 tài khoản trong 24 giờ và cả stack tối đa 200 tài khoản mỗi ngày; tài khoản này không được cho AI đọc tin, xem gợi ý giá, liên kết Chợ Tốt hay mua gói đẩy tin, và bị xóa sau 30 ngày. Stack chính thức không có chức năng này.

Trong mục thiết bị đang đăng nhập (UC-ACC-02), người dùng đăng xuất từng thiết bị hoặc mọi thiết bị khác, máy đang dùng giữ đăng nhập. Đăng xuất mọi thiết bị khác, thêm cách đăng nhập và xóa tài khoản đòi người dùng vừa đăng nhập trong 15 phút gần nhất (BR-ACC-04). Hồ sơ (UC-ACC-06) gồm tên hiển thị từ 1 đến 50 ký tự, phần giới thiệu tới 200 ký tự và ảnh đại diện; người bán bật được chế độ vắng mặt tối đa 30 ngày, trong thời gian đó người mua không trả giá, không chấp nhận giá và không yêu cầu COD được, còn các đơn đã đặt vẫn đi tiếp. Sổ địa chỉ (UC-ACC-07) giữ tối đa 10 địa chỉ, mỗi địa chỉ chọn theo danh mục 34 tỉnh và 3.321 phường/xã sau sáp nhập năm 2025, kèm loại nhà riêng, cơ quan hoặc khác; loại địa chỉ được chuyển cho hãng làm ghi chú, ví dụ địa chỉ cơ quan chỉ nhận hàng trong giờ hành chính.

Người dùng chặn được một tài khoản khác (UC-ACC-05). Việc chặn có hiệu lực hai chiều: hai bên không nhắn tin, không mở cuộc trò chuyện, không theo dõi nhau và không mở phiên trả giá trên tin của nhau (BR-ACC-01), và tin của người kia không còn hiện trong tìm kiếm và Trang chủ (BR-DSC-02). Người dùng xóa được tài khoản của mình (UC-ACC-09) khi không còn đơn nào đang chờ gửi hoặc đang giao ở cả hai vai và tài khoản không đang bị tạm khóa, để không ai thoát một lần tạm khóa bằng cách rời đi. Khi xóa, hồ sơ chỉ còn một bản ghi không tên để đơn, đánh giá và tin nhắn cũ vẫn trỏ được tới; mỗi module tự dọn dữ liệu của người đó, từ tin chưa bán, tin đã lưu, tìm kiếm theo dõi tới tài khoản hãng đã liên kết.

== Module đăng tin với AI điền giúp

Đăng tin (UC-LST-01) bắt đầu từ món đồ, không bắt đầu từ biểu mẫu. Người bán có hai cách để AI viết giúp. Cách thứ nhất là quay một đoạn video dài từ 3 đến 35 giây, xoay món đồ và nói về nó; hệ thống cắt tối đa 8 khung hình rõ nhất, lấy lời nói đã được điện thoại chuyển thành chữ hoặc tự nhận dạng tiếng nói tiếng Việt, rồi mô hình ngôn ngữ lớn (LLM) đọc cả hai để viết tiêu đề và mô tả. Cách thứ hai là chụp ảnh; AI đọc ảnh bìa và viết theo những gì ảnh cho thấy. Hệ thống đoán danh mục từ tiêu đề và mô tả, còn tình trạng, thông số và giá để người bán tự điền. Mô tả chỉ nhắc lại điều người bán đã nói hoặc ảnh đã cho thấy, không tự nêu nhãn hiệu. Mỗi lượt đọc có tối đa 2 phút; mô hình lỗi hay quá hạn thì lượt đọc báo lý do và người bán thử lại. Mỗi người có tối đa 30 lượt đọc video và 60 lượt đọc ảnh trong 24 giờ. Người bán sửa mọi ô trước khi đăng; không tin nào được đăng mà không qua tay họ.

Người đã bán trên Chợ Tốt mang tin sang theo UC-LST-04. Người bán đặt một mã do hệ thống cấp, có hiệu lực 30 phút, vào phần giới thiệu của trang cá nhân Chợ Tốt để chứng minh trang là của mình; hệ thống chỉ đọc trang đó, không ghi gì lên Chợ Tốt. Người bán chọn tới 20 tin mỗi lần để nhập; AI viết lại tiêu đề và mô tả từ nội dung tin, bỏ các số điện thoại còn sót trong mô tả, ảnh được chép về kho của hệ thống và tin được đăng qua đúng các quy tắc của tin thường. Sau khi liên kết, hệ thống kiểm trang Chợ Tốt mỗi giờ để tự nhập tin mới, đổi giá theo Chợ Tốt, ẩn bản sao khi tin gốc không còn, và nhắc người bán ẩn tin trên Chợ Tốt khi món đã bán ở đây.

Tin không có phần khai vết và AI không chỉ ra vết nào trên hàng (BR-LST-01). Mỗi người đánh giá một vết xước hay vết ố trên đồ cũ một khác, nên vết do mô hình nêu ra không phải dữ kiện chắc chắn, và nó dễ thành cớ để người mua khiếu nại khiến người bán rời hệ thống. Tình trạng thật của món hàng do người mua tự xem khi đồng kiểm tại cửa (BR-DEAL-02).

Bước "Giá" cho người bán thấy thị trường của món đồ. Hệ thống so bản nháp với các tin cùng danh mục và tình trạng, đã bán trong 180 ngày hoặc đang bán và đăng trong 90 ngày, theo cả vector văn bản lẫn vector ảnh. Người bán thấy tối đa 12 tin giống nhất kèm khoảng cách, số tìm kiếm theo dõi của người mua sẽ khớp với món này, và hai mức gợi ý khi có đủ dữ liệu. "Giá thị trường" là giá giữa của khoảng giá các tin tương tự, kèm số ngày bán thường gặp; "Bán nhanh" là giá giữa của các tin bán được ít nhất nhanh như vậy, chỉ hiện khi thấp hơn giá thị trường. Khoảng giá cần từ 5 tin trở lên, gợi ý cần từ 3 lượt bán trở lên. Nháp tin đăng lưu trên máy chủ, tối đa 20 nháp, nháp không sửa trong 30 ngày thì bị xóa, nên người bán bắt đầu trên điện thoại và đăng tiếp trên website được.

Trước khi tin được lưu, hệ thống kiểm các giới hạn của BR-LST-03: tiêu đề 1 đến 70 ký tự, giá nguyên đồng từ 10.000 đến 1.000.000.000, mô tả không quá 1.500 ký tự, từ 1 đến 10 ảnh với ảnh đầu là ảnh bìa, tối đa 20 thông số và đủ các thông số danh mục yêu cầu. Vị trí của tin theo phường/xã; khi người bán cho phép dùng định vị, tọa độ được dời ngẫu nhiên rồi làm tròn theo ô khoảng 1 km trước khi lưu và không bao giờ trả ra ngoài. Tài khoản đang bị tạm khóa không đăng hay sửa tin được, và mỗi người có tối đa 20 tin đang xử lý, đang bán, đang ẩn, bị từ chối hoặc đang giữ chỗ (BR-LST-02). Sau khi bấm Đăng, tin ở trạng thái đang xử lý: hệ thống kiểm định dạng ảnh theo nội dung tệp, từ chối ảnh quá 40 megapixel, xoay ảnh theo hướng chụp, tạo bản lớn tối đa 1.600 px và bản thu nhỏ 400 px. Việc mã hóa lại xóa toàn bộ thông tin kèm theo ảnh, kể cả tọa độ do điện thoại ghi vào, và ảnh gốc bị xóa ngay sau đó. Mọi ảnh xử lý xong thì tin chuyển sang đang bán và được lập chỉ mục cho tìm kiếm; có ảnh hỏng thì tin bị từ chối và người bán được báo để thay ảnh. Ảnh đã tải lên mà không gắn vào tin nào sau 24 giờ bị xóa.

Ở mục Tin của bạn (UC-LST-02), người bán sửa nội dung, đổi giá, ẩn hoặc hiện lại tin, đánh dấu đã bán khi món được bán ngoài ứng dụng, đăng lại một tin cũ với ảnh được chép sang bản nháp mới, hoặc xóa tin. Mỗi tin hiện lượt xem tổng và trong 7 ngày, số người đã hỏi và số lượt lưu, cùng đơn người bán cần xử lý. Một lần hạ giá từ 5% trở lên trong 7 ngày gần nhất hiện cho người mua kèm giá cũ gạch ngang. Tin đang giữ chỗ cho một đơn thì không sửa, ẩn hay xóa được, để người mua đang chờ hàng không thấy món của mình đổi mô tả giữa chừng. Tin bị nhân viên ẩn thì người bán không tự hiện lại được.

Đẩy tin (UC-LST-03) là khoản tiền duy nhất hệ thống thu, và chỉ thu của người bán. Gói 3 ngày giá 15.000 đ, gói 7 ngày giá 29.000 đ (BR-LST-04); tin lên đầu các danh sách xếp theo tin mới ngay khi thanh toán xong, rồi mỗi 24 giờ một lần cho tới hết gói, kèm nhãn "Được đẩy". Thẻ tin vẫn giữ giờ đăng cũ, và một lượt đẩy không phải tin mới nên không báo cho người đang theo dõi tìm kiếm hay theo dõi người bán. Chỉ người bán mua được gói cho tin đang bán của mình, mỗi tin có tối đa một gói đang chạy hoặc chờ thanh toán (BR-LST-05). Người bán trả qua trang của cổng VNPay, một lần cho mỗi lần mua; hệ thống không có ví hay số dư (ADR-0006). Gói chỉ bắt đầu khi VNPay báo đã thanh toán bằng thông báo có chữ ký hoặc khi máy chủ hỏi lại VNPay, không bao giờ dựa vào trang kết quả trình duyệt quay về (NFR-SEC-02); lần mua chưa trả sau 15 phút thì hết hạn. Hệ thống không hoàn tiền gói trong mọi trường hợp (BR-LST-07), và ngày tin bị ẩn hay đang giữ chỗ vẫn tính vào gói (BR-LST-06). Gói được mua trên ứng dụng Android; website hiện trạng thái gói của từng tin. Trên stack phát triển, trang thanh toán là bản giả lập do máy chủ dựng; stack chính thức tắt thanh toán cho tới khi có hợp đồng với VNPay. Gói người bán trả theo tháng đã có thiết kế nhưng chưa xây dựng.

== Module tìm kiếm và khám phá

Người mua gõ một câu như cách nhờ người quen, ví dụ "xe đạp cũ dưới 3 triệu" (UC-DSC-01). Với người đã đăng nhập, mô hình ngôn ngữ đọc câu một lần và đổi thành các tín hiệu ưu tiên như danh mục, giá, tình trạng, nơi bán và độ mới; mỗi tín hiệu được đối chiếu với dữ liệu thật rồi hiện thành một chip, như "Xe đạp" và "Dưới 3 tr" (BR-DSC-01). Khi AI hiểu sai, người mua tắt chip đó và kết quả cập nhật ngay, không phải gõ lại câu và không phải chờ AI chạy lại. Cách đọc của một câu được lưu 7 ngày, nên người khác tìm cùng câu không phải chờ mô hình. Mô hình lỗi hoặc quá 4 giây, hay người đó đã dùng hết 200 lượt mô hình trong ngày, thì hệ thống tìm bằng nguyên câu gốc, chỉ không có chip. Khách chưa đăng nhập tìm bằng từ khóa của câu, không qua mô hình và không có chip; trang đầu hiện các chip của một câu giống hệt đã có người tìm, ở dạng khóa bên nút đăng nhập. Mỗi địa chỉ mạng của khách tìm tối đa 2 câu mỗi giây.

Kết quả được ghép từ các danh sách trên các tin đang bán: khớp từ khóa theo BM25 [12], tìm theo nghĩa bằng vector văn bản BGE-M3 [4], so ảnh bằng vector SigLIP 2 [13], và một danh sách xếp theo điểm ưu tiên. Để phần so ảnh dùng được, mô hình viết thêm một mô tả ngắn về hình dáng món đồ từ câu tìm. Các danh sách được hợp nhất theo thứ hạng có trọng số [5]. Chỉ mục giữ tiêu đề, mô tả và thông số ở cả dạng có dấu lẫn dạng bỏ dấu, nên "xe dap" vẫn tìm thấy "Xe đạp"; nhờ so theo nghĩa, câu "xe đi làm" vẫn tìm thấy tin ghi "xe đạp thành phố". Khi chỉ có từ khóa, các danh mục phụ kiện thiết bị bị đẩy xuống trừ khi câu tìm nhắc tới phụ kiện, để câu "iphone 12" không hiện ốp lưng trước điện thoại. Tin đang giữ chỗ, đã bán, đang ẩn, đã xóa, tin người mua đã ẩn khỏi kết quả và tin của người có chặn với mình theo cả hai chiều không xuất hiện trong kết quả (BR-DSC-02).

Cùng cơ chế đó cho thêm hai cách tìm. Người mua đã đăng nhập tìm được bằng một tấm ảnh chụp món đồ. Trang chi tiết tin có mục tin tương tự, dựa trên văn bản, ảnh, danh mục và khoảng giá ±30% của tin đang xem. Ngoài ô tìm kiếm, người mua duyệt danh mục và lọc theo giá, tình trạng, nơi bán và khoảng cách (UC-DSC-02), và ẩn những tin không muốn thấy lại. Trang chủ (UC-DSC-05) có ba nguồn tin. "Quanh bạn" xếp các tin trong bán kính 50 km theo vòng khoảng cách và độ mới. "Dành cho bạn" lấy tín hiệu 30 ngày gần nhất, mỗi lượt lưu tính 3 điểm, mỗi câu tìm 2 điểm, mỗi tin đã xem 1 điểm, rồi xen tin mới của tối đa 5 danh mục con nặng điểm nhất với tin mới nói chung; khách hoặc người chưa có tín hiệu thấy tin mới nhất. "Vì bạn đã xem gần đây" gợi ý tối đa 10 tin chưa xem trong danh mục con người mua vừa duyệt nhiều nhất.

Người mua không phải tìm lại mỗi ngày. Một câu tìm được theo dõi (UC-DSC-06) giữ cả bộ lọc và một phường/xã; cứ 30 phút hệ thống quét các tin vừa lên sàn, đếm và báo số tin mới khớp, người mua tắt chuông được mà vẫn giữ số đếm. Mỗi tài khoản theo dõi tối đa 20 câu tìm. Tin đã lưu (UC-DSC-03), tối đa 500 tin, có mức giá báo, mặc định là giá lúc lưu; mỗi khi người bán hạ giá xuống một mức thấp mới dưới mức đó thì người mua nhận thông báo. Người mua theo dõi được tới 1.000 người bán để biết khi họ đăng tin mới. Trang người bán (UC-DSC-04) hiện số sao khi bán và khi mua, số món đã bán, người bán thường trả lời nhanh cỡ nào, số điện thoại đã xác minh hay chưa (không hiện số), ngày tham gia, lần hoạt động gần nhất, số người theo dõi và các tin đang bán. Hình 5.2 là kết quả tìm trên website, Hình 5.3 là chi tiết một tin.

#anh-web([Kết quả tìm kiếm bằng câu tự nhiên trên website], "search.png")

#anh-web([Chi tiết tin đăng trên website], "listing.png")

== Module trò chuyện, trả giá và cảnh báo lừa đảo

Mọi trao đổi giữa hai bên diễn ra trong cuộc trò chuyện (UC-DEAL-01). Một cuộc trò chuyện bắt đầu từ một tin đang bán của người khác, và mỗi cặp người dùng chỉ có một cuộc trò chuyện chung, trong đó hiện mọi phiên trả giá giữa hai người theo cả hai chiều. Tin nhắn dài tới 1.000 ký tự, kèm tối đa 4 ảnh, đến tức thời; hai bên thấy "đang nhập…" và mốc đã đọc, trích lại một tin nhắn cụ thể khi trả lời, và link tin đăng hay trang người bán hiện thành thẻ có ảnh và giá. Tin nhắn đã gửi không sửa hay xóa được. Người dùng lưu trữ, bỏ qua hoặc đánh dấu chưa đọc một cuộc trò chuyện, và dùng các câu trả lời nhanh soạn sẵn. Hộp thư tìm được theo tên người, tên tin và nội dung tin nhắn, không cần gõ dấu. Mỗi bước của phiên trả giá và của đơn hiện thành một tin nhắn hệ thống trong cuộc trò chuyện, và tạo một thông báo cho bên kia (UC-SHR-03).

Trả giá (UC-DEAL-02) theo BR-DEAL-03. Giá là bội số của 1.000 đ. Người mua chỉ đưa giá khi tin cho phép trả giá; giá người mua trả không thấp hơn nửa giá niêm yết, làm tròn lên 1.000 đ, và phải thấp hơn giá niêm yết hoặc giá người bán vừa phản lại; giá phản của người bán phải cao hơn giá trả và thấp hơn giá niêm yết. Tại mỗi thời điểm chỉ có một giá đang mở, và giá mở không tự hết hạn. Ứng dụng hiện sẵn khoảng giá hợp lệ do máy chủ tính trên thanh chọn giá, nên người dùng hiếm khi gặp lỗi từ chối. Khi bên kia chấp nhận, thao tác chấp nhận mang theo đúng mức giá người đó đã thấy; nếu giá vừa thay đổi thì lời chấp nhận bị từ chối và người dùng được hiện giá mới. Người mua cũng có thể bấm "Mua ngay" để chốt giá niêm yết và gửi yêu cầu COD trong cùng một bước. Khi người bán đổi giá, tắt trả giá, ẩn, xóa hoặc bán tin, giá đang mở trên tin đó tự được rút.

Sau mỗi tin nhắn có chữ trong cuộc trò chuyện giữa hai người dùng, hệ thống kiểm tra 20 tin nhắn có chữ gần nhất để tìm dấu hiệu lừa đảo (FR-TRS-04), tối đa 50 lần mỗi cuộc trò chuyện trong 24 giờ. Số điện thoại, dãy số dài như số tài khoản hay số thẻ, email và link được che trước khi AI đọc, còn số tiền được giữ lại (BR-TRS-06). Bảng 5.1 là danh sách dấu hiệu mà bộ phát hiện được chọn. Một cảnh báo cần ít nhất một dấu hiệu trong tin nhắn; hai dấu hiệu từ dữ kiện chỉ đi kèm, nên một tài khoản mới tạo không tự bị cảnh báo. Khi có cảnh báo, hộp thư gắn nhãn "Nghi lừa đảo" cho cuộc trò chuyện và màn hình trò chuyện hiện một dải cảnh báo, chạm vào thì liệt kê các dấu hiệu. Người bị nghi không bao giờ thấy cảnh báo về mình. Người dùng tắt được cảnh báo; nó chỉ hiện lại khi xuất hiện một dấu hiệu mới. Từ cảnh báo, người dùng chặn và báo cáo người kia trong một lần bấm. Lần kiểm chỉ lưu mã tin nhắn và các dấu hiệu, không lưu nội dung.

#figure(
  kind: table,
  caption: [Các dấu hiệu lừa đảo trong trò chuyện],
  table(
    columns: (1fr, 2.6fr),
    align: (left + top, left + top),
    table.header([*Nguồn*], [*Dấu hiệu hiện cho người dùng*]),
    [Tin nhắn], [Đòi chuyển tiền hoặc đặt cọc trước],
    [Tin nhắn], [Rủ chuyển sang Zalo, Telegram, Facebook],
    [Tin nhắn], [Gửi link lạ, giả trang thanh toán hoặc giao hàng],
    [Tin nhắn], [Xin mã OTP, mật khẩu hoặc thông tin thẻ],
    [Tin nhắn], [Mạo danh hệ thống, ngân hàng hoặc hãng vận chuyển],
    [Tin nhắn], [Gửi biên lai giả hoặc bảo "chuyển dư, hoàn lại giúp"],
    [Tin nhắn], [Hối thúc, ép quyết định ngay],
    [Dữ kiện (chỉ đi kèm)], [Tài khoản mới tạo dưới 7 ngày],
    [Dữ kiện (chỉ đi kèm)], [Giá thấp hơn giá giữa của tin tương tự từ 30% trở lên, khi có ít nhất 5 tin để so],
  ),
)

Hình 5.4 là luồng trên ứng dụng: người mua trả giá bằng thanh chọn giá (a), hai bên chốt giá và người mua chọn giao COD (b), và hộp thư với một cuộc trò chuyện bị gắn cảnh báo (c).

#anh-mobile(
  [Trả giá, chốt giá và cảnh báo lừa đảo trên ứng dụng],
  ("chat-offering.png", "chat-agreed-cod.png", "inbox-scam.png"),
  nhan: ("Trả giá", "Chốt giá, chọn COD", "Cảnh báo lừa đảo"),
  cao: 9cm,
)

== Module đơn COD và kết nối hãng vận chuyển

Chốt giá không giữ hàng (BR-DEAL-04). Nhiều người mua có thể cùng chốt một tin và cùng gửi yêu cầu COD (UC-DEAL-03) bằng "Mua ngay" hoặc "Chọn giao COD", kèm một địa chỉ trong sổ địa chỉ; người bán chọn gửi cho ai. Mỗi người mua có tối đa 3 đơn COD đang chờ gửi hoặc đang giao (BR-DEAL-06), nên một tài khoản mới không thể đặt hàng loạt rồi từ chối nhận. Đơn mang mã dạng SN-100001 và ở trạng thái chờ người bán gửi; người bán có 3 ngày để gửi hàng, quá hạn thì đơn tự hủy. Đơn chép lại địa chỉ người nhận, nên người mua sửa sổ địa chỉ sau đó không làm đổi đơn.

Hệ thống kết nối trực tiếp với Giao Hàng Tiết Kiệm [18] và Giao Hàng Nhanh [17] trên tài khoản của chính người bán. Người bán liên kết hãng một lần ở mục Thiết lập giao COD (UC-ACC-04, Hình 5.5), mỗi hãng tối đa một tài khoản, và lưu một địa chỉ lấy hàng kèm số điện thoại liên hệ. Với GHTK, người bán nhập email và mật khẩu tài khoản của hãng; hệ thống đổi ngay thành mã kết nối của cửa hàng và không lưu mật khẩu. Với GHN có hai cách: nhập mã kết nối và mã cửa hàng lấy từ trang quản lý của hãng, hệ thống kiểm với GHN trước khi lưu; hoặc nhập số điện thoại và mã GHN nhắn tới, khi đó GHN tạo hay dùng lại một cửa hàng của số đó với hệ thống là nhân viên của cửa hàng. Mã kết nối được mã hóa bằng khóa riêng, không bao giờ trả ra ngoài hay ghi vào nhật ký (NFR-PRIV-01). Tiền thu hộ do hãng chuyển thẳng cho người bán theo tài khoản của họ ở hãng, không đi qua hệ thống (BR-DEAL-01), và vận đơn nằm trên tài khoản của người bán nên hệ thống cũng không thu phí vận chuyển. Người bán gỡ liên kết, hay đổi sang cửa hàng khác ở cùng hãng, chỉ khi không còn đơn đang giao ở hãng đó.

#anh-web([Thiết lập giao COD trên website], "cod.png")

Người bán tạo vận đơn (UC-DEAL-04) ngay trong ứng dụng; hệ thống không nhận mã vận đơn nhập tay. Người bán chọn hãng, dịch vụ tiêu chuẩn hoặc nhanh (GHN luôn dùng dịch vụ tiêu chuẩn), khối lượng tới 20 kg và cách giao hàng cho hãng: shipper đến lấy, hoặc, riêng với GHTK, mang ra bưu cục. Điểm lấy hàng là một điểm của hãng trên tài khoản người bán, một địa chỉ trong sổ địa chỉ, hoặc địa chỉ lấy hàng đã lưu. Người bán xem trước phí thật do hãng báo. Vận đơn thu hộ đúng giá đã chốt, đặt chế độ người nhận trả phí vận chuyển và cho xem hàng (với GHN là cho xem, không cho thử); ghi chú cho shipper theo loại địa chỉ của người mua. Mã đơn của hệ thống được dùng làm mã đơn phía hãng, nên một lần tạo lại sau sự cố tìm thấy đúng vận đơn đã tạo. Người bán dùng hãng khác thì gửi phiếu "Xin thêm hãng".

Ngay khi người bán gửi, đơn chuyển sang đã gửi, tin chuyển sang đang giữ chỗ và mọi yêu cầu COD khác trên tin đó tự hủy với lý do "Người bán đã gửi cho người khác"; người mua bị hủy được báo ngay để tìm món khác. Quy trình gửi hàng gồm nhiều bước liên tiếp: kiểm đơn và tin, giữ chỗ tin, tạo vận đơn trên tài khoản hãng của người bán, lưu đơn, hủy các yêu cầu còn lại, hẹn giờ chờ lấy hàng và lịch hỏi hãng. Mỗi bước được ghi lại khi hoàn tất, nên nếu máy chủ dừng giữa chừng thì quy trình chạy tiếp từ bước đã xong, không gọi hãng lần thứ hai (NFR-DUR-01). Hãng từ chối thì tin được trả lại; nếu đơn đã bị hủy trước khi kịp lưu thì tin được trả lại và vận đơn vừa tạo bị hủy trên hãng.

Sau khi gửi, mọi diễn biến do hãng báo về (UC-DEAL-05); không bên nào phải chụp hay nộp bằng chứng. Hãng báo tức thời khi có thay đổi, và hệ thống hỏi lại hãng mỗi 2 giờ cho mọi đơn đang giao, phòng khi hãng báo sót. Hãng có thể gửi một trạng thái nhiều lần hoặc không theo thứ tự; báo trùng chỉ được giữ một lần, báo cũ hơn không làm đơn lùi trạng thái (NFR-IDEM-01). Các bước trung gian như đang trung chuyển, giao không được một lần hay ảnh giao hàng chỉ dùng để hiện lộ trình kiện hàng; phí vận chuyển hiện cho hai bên ngay khi hãng báo. Bảng 5.2 là cách quy đổi trạng thái của GHTK và các thời hạn tự động (BR-DEAL-07, BR-DEAL-11).

#figure(
  kind: table,
  caption: [Trạng thái hãng báo, thời hạn và hệ quả với đơn],
  table(
    columns: (1.4fr, 1fr, 0.9fr, 1.7fr),
    align: left + top,
    table.header([*Sự kiện*], [*Mã GHTK*], [*Đơn*], [*Hệ quả*]),
    [Chờ lấy hàng, lấy không được], [1, 2, 12, 7, 8], [Đã gửi], [Hẹn 3 ngày; hết hạn mà hãng vẫn chưa lấy thì đơn bị hủy, vận đơn bị hủy trên hãng, tin mở bán lại],
    [Đã lấy hàng, đang giao, giao không được một lần], [3, 4, 9, 10], [Đã gửi], [Ghi vào lộ trình; hãng giao lại; từ đây không hủy được; hẹn 30 ngày để hỏi lại hãng],
    [Hãng báo đã giao], [5, 6], [Đã gửi], [Hẹn 3 ngày tự hoàn tất],
    [Người mua bấm đã nhận, hoặc hết 3 ngày], [], [Hoàn tất], [Tin và phiên trả giá chuyển sang đã bán, hai bên được mời đánh giá],
    [Đang hoàn, đã hoàn], [20, 11, 21], [Giao không thành], [Tin về đang bán; người mua không mất tiền, hãng tính phí hai chiều vào tài khoản người bán; hai bên được mời đánh giá],
    [Hủy hoặc thất lạc sau khi đã lấy; quá 30 ngày hãng không còn biết vận đơn], [-1, 13], [Giao không thành (thất lạc)], [Lỗi của hãng: không tính cho bên nào, không đánh giá; tin chuyển sang ẩn để người bán tự hiện lại; hai bên được báo, người bán đòi bồi thường với hãng],
  ),
)

Trạng thái của GHN được quy về cùng các bước chung đó. Lúc shipper đến, người mua mở hàng xem trước rồi mới trả tiền hàng cùng phí vận chuyển (BR-DEAL-05); ứng dụng không gợi ý cần kiểm gì (BR-DEAL-02). Sau khi trả tiền, hệ thống không có cơ chế đòi lại; mục Trợ giúp ghi rõ điều này (BR-DEAL-09). Nếu hàng không đúng, người mua từ chối nhận: hàng quay về người bán, người mua không mất đồng nào và tin trở về đang bán (BR-DEAL-08). Người mua hoặc người bán hủy được đơn khi người bán chưa gửi (UC-DEAL-06, BR-DEAL-07); sau khi gửi thì không bên nào hủy được.

Phần kết nối hãng được viết theo tài liệu API của GHTK [18] và GHN [17], gồm liên kết tài khoản, báo phí, tạo, đọc, hủy vận đơn và nhận trạng thái. Phần này được kiểm thử với một hãng giả lập trả lời đúng định dạng tài liệu đó; trên stack phát triển, hai hãng chạy ở chế độ giả lập, và một điểm cuối dành riêng cho môi trường này đẩy kiện hàng giả qua từng bước như hãng báo. Stack chính thức tắt hai hãng cho tới khi có hợp đồng đối tác: ký hợp đồng và kết nối với hệ thống thật của hãng nằm ngoài phạm vi đồ án.

== Module đánh giá, uy tín, hỗ trợ và thông báo

Sau khi đơn hoàn tất hoặc giao không thành, người mua đánh giá người bán và người bán đánh giá người mua, mỗi người một lần (UC-TRS-01, BR-TRS-04); đơn thất lạc là lỗi của hãng nên không mở đánh giá. Một đánh giá gồm 1 đến 5 sao, lời đánh giá không quá 500 ký tự, tối đa 4 ảnh và các thẻ chọn sẵn theo vai, như "đúng mô tả", "trả lời nhanh", "đóng gói kỹ" cho người bán. Đánh giá ẩn cho đến khi bên kia cũng đánh giá, hoặc 7 ngày sau khi đơn đóng, để không bên nào viết để đáp lại bên kia. Người viết sửa hoặc xóa được khi đánh giá còn ẩn và chưa quá 7 ngày từ lần gửi đầu. Người được đánh giá trả lời được một lần, khi đánh giá đã hiện, và câu trả lời khóa đánh giá lại. Người khác đánh dấu được một đánh giá là hữu ích (UC-TRS-05).

Trang "Uy tín của bạn" (UC-TRS-04, Hình 5.6) hiện các số liệu hệ thống đang giữ, không có điểm hay bậc (BR-TRS-05): số sao trung bình khi bán và khi mua cùng số lượt đánh giá, số món đã bán, ngày tham gia, số người theo dõi, tỉ lệ trả lời tin nhắn trong 24 giờ (chỉ tính khi có từ 5 cuộc trò chuyện trong 90 ngày), số đơn COD và số đơn giao không thành của mình khi mua trong 90 ngày (đơn thất lạc không tính là giao không thành), cùng hạn mức đang dùng. Một cuộc trò chuyện được tính khi người khác mở nó về một tin của mình, hoặc có một phiên trả giá mà mình là người bán, với tin nhắn đầu trong 90 ngày; nó được tính là trả lời kịp khi mình trả lời trong 24 giờ. Hạn mức như nhau cho mọi tài khoản: 20 tin đang đăng và 3 đơn COD đang mở.

#anh-web([Trang Uy tín của bạn trên website], "rep.png")

Người dùng liên hệ với hệ thống qua phiếu hỗ trợ (UC-MOD-09, Hình 5.7), gồm ba loại: "Báo chưa nhận hàng" gắn với một đơn đang giao hoặc vừa tự hoàn tất trong 7 ngày, mỗi đơn một phiếu; "Xin thêm hãng" khi người bán dùng hãng vận chuyển hệ thống chưa kết nối; và "Yêu cầu khác". Mỗi người gửi tối đa 10 phiếu trong 24 giờ. Mỗi phiếu là một cuộc trò chuyện riêng giữa người dùng và tài khoản hệ thống ShopNexus, có ảnh, mốc đã đọc và thông báo như trò chuyện thường; phiếu đã xử lý mở lại khi người dùng nhắn tiếp. Người dùng tìm các phiếu của mình ở mục Trợ giúp, không lẫn vào hộp thư. Góp ý (UC-MOD-11) là kênh riêng, không cần trả lời: người dùng chọn mức hài lòng, loại lỗi, ý tưởng hay lời khen, viết tới 1.000 ký tự và gửi tối đa 3 ảnh chụp màn hình, tối đa 20 góp ý trong 24 giờ; khi nhân viên chuyển góp ý sang đang làm hay đã phát hành, người gửi nhận thông báo đẩy. Người dùng còn báo cáo được một tin đăng hoặc một người vi phạm (UC-MOD-01), chọn lý do hàng cấm, hàng giả, lừa đảo hoặc khác, ghi chú tới 500 ký tự và đính kèm cuộc trò chuyện với người đó; mỗi người có một báo cáo đang mở cho mỗi đối tượng, rút lại được và theo dõi được báo cáo đã xử lý hay chưa.

#anh-web([Gửi phiếu hỗ trợ trên website], "support.png")

Thông báo (UC-SHR-03) hiện trong danh sách của ứng dụng, được đẩy tới điện thoại và tới trình duyệt qua Firebase Cloud Messaging, và gửi email cho thông báo về đơn và về việc tạm khóa tài khoản. Người dùng có sáu công tắc riêng cho tin nhắn, trả giá, đơn COD, giảm giá, người đang theo dõi và đánh giá, một công tắc cho email về đơn, cùng giờ yên lặng mặc định từ 22:00 đến 07:00 theo giờ Việt Nam. Công tắc tắt chỉ chặn thông báo đẩy, thông báo vẫn nằm trong danh sách; thông báo đẩy rơi vào giờ yên lặng bị bỏ chứ không gửi sau (BR-SHR-01). Thông báo đẩy của tin nhắn không lặp lại trong danh sách thông báo, vì hộp thư đã liệt kê tin nhắn. Mỗi người có tối đa một thông báo chưa đọc về một thứ, như một giao dịch hay một tìm kiếm theo dõi, và thông báo không cập nhật trong 90 ngày bị xóa (BR-SHR-02).

== Module trang điều hành và trợ lý AI

Nhân viên chỉ xử lý những việc hai bên không tự giải quyết được (BR-MOD-01): phiếu hỗ trợ, hàng cấm và hàng giả bị báo cáo, lừa đảo có dấu hiệu tổ chức, và yêu cầu hợp lệ từ cơ quan có thẩm quyền. Giá cả và tình trạng hàng là việc giữa hai bên. Trang điều hành là một website riêng, dùng tài khoản nhân viên riêng, không phải tài khoản người dùng có thêm vai trò. Ở hàng đợi Hỗ trợ, nhân viên mở phiếu ngay trên cuộc trò chuyện của người dùng và trả lời dưới tên chung ShopNexus; hệ thống ghi lại nhân viên nào đã trả lời. Các báo cáo về một người gộp thành một ca báo cáo (UC-MOD-02); nhân viên đọc ca rồi bác bỏ vì không vi phạm, hoặc xử lý bằng cách ẩn tin (người bán không tự hiện lại được) hay tạm khóa tài khoản kèm lý do và ngày hết hạn nếu có, và mở lại được một ca đã đóng. Không có chế tài tự động. Tài khoản bị tạm khóa vẫn đăng nhập được nhưng ứng dụng và website chỉ hiện lý do, thời hạn, nút liên hệ hỗ trợ và nút đăng xuất; tài khoản không đăng tin, không nhắn tin, không trả giá và không yêu cầu COD được, nhưng vẫn rút giá, từ chối, hủy đơn và nhắn trong phiếu hỗ trợ được (BR-MOD-02). Nhân viên cũng gộp các góp ý trùng, đặt trạng thái và trả lời góp ý.

Nhân viên đăng nhập (UC-MOD-10) bằng email, mật khẩu từ 12 đến 128 ký tự và mã TOTP; một cấu hình của máy chủ bỏ được bước TOTP, và các stack hiện tại đang bỏ bước này. Sai 5 lần thì email đó không đăng nhập được trong 15 phút, phiên dài 8 giờ và không tự gia hạn, giữ trong cookie mà mã trên trình duyệt không đọc được. Quản trị viên làm được mọi việc của điều phối viên, thêm việc tạo, khóa, mở khóa và đặt lại mật khẩu hay TOTP cho điều phối viên (UC-MOD-04); quản trị viên chỉ được tạo bằng công cụ dòng lệnh của máy chủ (BR-MOD-04). Mỗi thao tác thay đổi dữ liệu của nhân viên được ghi vào nhật ký kiểm toán cùng lúc với chính thay đổi đó (UC-SHR-02); quản trị viên tra cứu nhật ký theo nhân viên, loại thao tác và thời gian (UC-MOD-05). Quản trị viên chỉnh phần cài đặt AI (UC-MOD-12): mô hình và mô hình dự phòng của từng chức năng gọi AI, giá theo token, thẻ năng lực, ngân sách tháng và giới hạn số lượt gọi mỗi phút; máy chủ ghi chính sách đó vào cổng Bifrost [16] ngay khi đổi và kiểm lại mỗi 5 phút. Nhân viên mở các bảng giám sát vận hành ngay từ trang điều hành mà không phải đăng nhập lại; mỗi bảng có vai trò tối thiểu được mở, mặc định Grafana cho điều phối viên và các bảng còn lại cho quản trị viên.

Trang điều hành có một trợ lý AI (UC-MOD-08). Nhân viên mở một tài khoản, một phiếu hỗ trợ hoặc một cuộc trò chuyện riêng rồi hỏi bằng lời thường, kèm tệp nếu cần. Trợ lý chạy trên den, một dịch vụ riêng trong mạng nội bộ của cụm (ADR-0003): mỗi lượt hỏi chạy trong một môi trường cô lập (sandbox) có bash, Python và Node, và đọc dữ liệu qua công cụ dòng lệnh `shopnexus` gọi giao diện lập trình của trang điều hành với tư cách người hỏi. Một lượt chỉ gọi được thao tác khi trợ lý được cấp năng lực tương ứng và vai trò của người hỏi cho phép. Trợ lý trả lời bằng văn bản, bảng, sơ đồ, biểu đồ và nút trả lời nhanh, phía trên là danh sách các lệnh nó đã chạy. Trợ lý không tự thay đổi gì (BR-MOD-03): mỗi thay đổi nó đề xuất, như tạm khóa một tài khoản hay trả lời một phiếu, hiện thành một thẻ có nút Duyệt và Từ chối; chỉ khi một nhân viên có quyền bấm Duyệt thì yêu cầu mới chạy, dưới tên người duyệt và vào nhật ký kiểm toán. Cuộc trò chuyện gắn với một tài khoản hay một phiếu được mọi nhân viên dùng chung, nên ca sau thấy ca trước đã hỏi gì; cuộc trò chuyện riêng chỉ người tạo thấy. Quản trị viên còn hỏi trợ lý vì sao hệ thống chậm hay ai đang gọi dồn dập (UC-MOD-13); trợ lý đọc số liệu và nhật ký qua máy chủ, mỗi truy vấn trong giới hạn 24 giờ, 500 dòng nhật ký, 100 chuỗi số liệu và 15 giây, và số điện thoại, email trong nhật ký được che (ADR-0007).

Nhân viên điều khiển lượt chạy: tạm dừng, dừng hẳn, gõ thêm chỉ dẫn khi trợ lý đang làm, và chạy tiếp một lượt đã dừng. Một lượt hỏi dài mặc định 60 giây (quản trị viên đặt từ 10 đến 300 giây); quá hạn thì lượt dừng, giữ phần đã làm, và nhân viên bấm Tiếp tục để chạy tiếp (NFR-PERF-02). Đóng trang thì lượt vẫn chạy trên máy chủ. Lịch sử dài được tự tóm tắt trước khi vượt cửa sổ ngữ cảnh của mô hình; nhân viên cũng tự yêu cầu tóm tắt, hoặc hỏi một câu bên lề không thêm vào cuộc trò chuyện. Mỗi lượt gửi được tối đa 10 tệp, tổng 64 MB. Trợ lý không có internet trừ khi quản trị viên bật cho nó và liệt kê các máy chủ được vào; máy chủ khác thì nhân viên được hỏi ngay trong cuộc trò chuyện để cho phép một lần, cho phép trong cuộc trò chuyện hoặc từ chối. Khóa bí mật nhân viên giao cho một cuộc trò chuyện đến được các lệnh của trợ lý nhưng không bao giờ đến mô hình. Chi phí của trợ lý có hạn mức mặc định 100 USD mỗi tháng do Bifrost giữ, quản trị viên đổi được; hết hạn mức thì trợ lý ngừng trả lời đến đầu tháng sau, các chức năng khác của trang điều hành vẫn dùng được. Cuộc trò chuyện không hoạt động 180 ngày bị xóa cùng mọi tệp của nó (NFR-PRIV-02). Việc trợ lý tự đọc phiếu mới, để sẵn đề xuất xử lý ca báo cáo và soạn sẵn câu trả lời cho người dùng (UC-MOD-06, UC-MOD-07) mới ở mức dự kiến, chưa được xây dựng.

== Website và ứng dụng Android

Website (Hình 5.8) có các chức năng chính như ứng dụng: xem và tìm tin, lưu tin, theo dõi tìm kiếm, trò chuyện tức thời, đăng tin với AI điền giúp, liên kết Chợ Tốt, đơn COD, đánh giá, phiếu hỗ trợ, góp ý và tài khoản; riêng việc mua gói đẩy tin làm trên ứng dụng. Trang được dựng ở phía máy chủ của website bằng Astro; máy chủ này đứng giữa trình duyệt và máy chủ ShopNexus, giữ mã truy cập và mã làm mới trong cookie mà mã chạy trên trình duyệt không đọc được, và tự làm mới phiên khi hết hạn. Kết nối thời gian thực cho tin nhắn cũng đi qua máy chủ của website. Website nhận thông báo đẩy trên trình duyệt, dùng được ở bề rộng điện thoại, và có cả tiếng Việt lẫn tiếng Anh. Trên stack phát triển, khách thấy thêm nút tạo tài khoản dùng thử ở Trang chủ và trang Đăng nhập.

#anh-web([Trang chủ website khi chưa đăng nhập, với các tab Gợi ý, Gần bạn, Mới nhất], "home.png")

Ứng dụng Android viết bằng Kotlin và Jetpack Compose, chạy từ Android 12, có giao diện tối, hỗ trợ cỡ chữ 130% và vùng chạm tối thiểu 48 dp (NFR-UX-01), có tiếng Việt và tiếng Anh. Bản phát hành không còn dữ liệu giả lập: một bước kiểm tra tự động khi đóng gói báo lỗi nếu bản chạy thật còn gắn tới phần dữ liệu giả. Phần gọi máy chủ của ứng dụng và kiểu dữ liệu của website được sinh từ bản đặc tả OpenAPI [19] chung, và một bước kiểm tra trong CI báo khi chúng lệch với đặc tả trên nhánh chính, nên các ứng dụng và máy chủ không lệch nhau về tên trường hay mã lỗi. Ứng dụng nhớ số thứ tự của cập nhật cuối cùng đã nhận, nên khi mất mạng hay máy chủ khởi động lại, nó nối lại và nhận đủ phần đã lỡ; ứng dụng tự làm mới phiên, và mỗi thao tác ghi mang một khóa chống lặp, nên bấm lại một nút khi mạng chập chờn không tạo hai yêu cầu (NFR-IDEM-01).

== Nền tảng và triển khai

=== Nền tảng kỹ thuật

Máy chủ viết bằng Go, là một khối gồm các module tách biệt ở Chương 4 (ADR-0005); cùng một tệp chạy được ở vai trò đầy đủ, vai trò giao diện lập trình hoặc vai trò mô hình. Dữ liệu nằm trong PostgreSQL 18 với pg_search của ParadeDB [20] cho tìm theo từ khóa và pgvector [21] cho tìm theo nghĩa. Các quy trình nhiều bước như đăng nhập, đăng tin, gửi hàng, đọc tin bằng AI, thanh toán gói đẩy tin và các thời hạn của đơn chạy trên Restate [22] (ADR-0002), công cụ ghi lại kết quả từng bước để quy trình chạy tiếp sau sự cố; Restate cũng chuyển sự kiện giữa các module, sự kiện được ghi cùng giao dịch với thay đổi dữ liệu (NFR-MSG-01). Ảnh, video, tệp và không gian làm việc của trợ lý AI lưu trong Garage, kho lưu trữ đối tượng tương thích S3; ứng dụng tải tệp thẳng lên kho bằng đường dẫn ký sẵn, và website lấy ảnh ở các cỡ khác qua imgproxy có bộ nhớ đệm. Mô hình nhận dạng tiếng nói tiếng Việt, mô hình vector ảnh SigLIP 2 và phần cắt khung hình video chạy trên bộ xử lý trong module ai, ở cụm là một bản triển khai riêng để các tiến trình giao diện lập trình không nạp mô hình. Mọi lời gọi tới mô hình ngôn ngữ và mô hình vector văn bản đi qua Bifrost [16] (ADR-0004): mỗi chức năng gọi AI có một khóa riêng chỉ gọi được mô hình của nó, mỗi chức năng có ngân sách tháng, và Bifrost thử mô hình dự phòng khi mô hình chính lỗi. Trợ lý AI của trang điều hành chạy trên den, image `ghcr.io/den-agent/den` dựng ngoài dự án; máy chủ dùng den qua thư viện Go cùng phiên bản, và các gói npm, PyPI, Go mà trợ lý cài đi qua một proxy giữ lại các phiên bản mới phát hành dưới 7 ngày.

=== Docker Compose và cụm k3s

Trên máy phát triển, tệp Docker Compose của repo gốc chạy toàn bộ hệ thống ở ba hồ sơ dev, prod và test, mỗi hồ sơ có mạng, PostgreSQL, Restate, Garage và dữ liệu riêng. Hồ sơ dev gắn mã nguồn vào container và tự nạp lại khi lưu; hồ sơ prod dựng đúng các image mà cụm chạy; hồ sơ test chạy bộ kiểm thử của máy chủ. Một Caddy định tuyến theo tên miền dưới `shopnexus.localhost` giống lớp vào của cụm. Compose và Helm chart của cụm đọc chung các tệp cấu hình trong `infra/stack/env`, nên một thiết lập giống nhau ở mọi nơi chỉ viết một lần; chỉ những gì khác nhau, như địa chỉ, hãng vận chuyển giả lập, trang VNPay giả lập và email ghi ra nhật ký, mới nằm trong tệp Compose.

Hệ thống thật chạy trên một cụm k3s dựng bằng k3d trên máy chủ Linux của nhóm: một nút điều khiển và ba nút thực thi, trong đó một nút ưu tiên cho các thành phần có trạng thái và hai nút cho ứng dụng. Cụm chạy hai stack ở hai namespace, dev tại `dev.shopnexus.id.vn` và prod tại `shopnexus.id.vn`; mỗi stack có PostgreSQL (qua CloudNativePG), cụm Restate (qua restate-operator), Garage, Bifrost và Grafana riêng, và NetworkPolicy không mở đường nào giữa hai stack. Mỗi stack phục vụ website tại tên miền chính cùng các tên miền con `api.`, `media.`, `docs.` và `console.`. Bảng 5.3 là các thành phần của một stack. Stack prod chưa có bản phát hành đầu tiên, nên hiện stack dev cũng trả lời ở tên miền chính. Ở prod, hai hãng vận chuyển và VNPay tắt cho tới khi có hợp đồng, trợ lý AI của trang điều hành cũng tắt; máy chủ từ chối khởi động ở chế độ prod nếu còn bật hãng hay cổng thanh toán giả lập, thiếu khóa của Restate, hoặc email và thông báo đẩy chỉ ghi ra nhật ký.

#figure(
  kind: table,
  caption: [Các thành phần của một stack trên cụm],
  table(
    columns: (1.1fr, 2.4fr, 0.9fr, 0.9fr),
    align: left + top,
    table.header([*Thành phần*], [*Vai trò*], [*dev*], [*prod*]),
    [server], [Giao diện lập trình và mọi module, không nạp mô hình], [1], [3],
    [server-ai], [Module ai: nhận dạng tiếng nói, vector ảnh, khung hình video], [1, không có SigLIP 2], [1],
    [agent], [Dịch vụ den chạy trợ lý AI và môi trường cô lập], [1], [tắt],
    [website, console, docs], [Website, trang điều hành, trang tài liệu], [1 mỗi loại], [2, 2, 1],
    [postgres], [PostgreSQL 18 với ParadeDB, qua CloudNativePG], [1 bản], [2 bản],
    [restate], [Cụm Restate điều phối quy trình và sự kiện], [1 nút], [3 nút],
    [garage], [Kho lưu trữ đối tượng], [1], [1],
    [bifrost], [Cổng gọi mô hình AI], [1], [1],
    [lgtm], [Grafana với Loki, Tempo, Prometheus], [1], [1],
    [imgproxy], [Đổi cỡ ảnh cho website, kèm bộ nhớ đệm], [1], [1],
  ),
)

Khóa bí mật của mỗi stack được mã hóa bằng Sealed Secrets rồi mới đưa vào git; chỉ bộ điều khiển trong cụm giải mã được. Cấu trúc cơ sở dữ liệu được cập nhật bởi một Job chạy trước khi phiên bản máy chủ mới thay phiên bản cũ, và máy chủ từ chối khởi động khi còn bản cập nhật cấu trúc chưa áp dụng. Hiện chưa có cơ chế sao lưu tự động cho PostgreSQL, Garage và Restate; các nút của cụm là container trên cùng một máy nên dùng chung một ổ đĩa.

=== Tích hợp và phát hành liên tục

Mỗi repo chạy GitHub Actions khi có mã mới. Với máy chủ, một bước kiểm tra chạy golangci-lint, `go vet`, govulncheck và sqlfluff trên các tệp cập nhật cấu trúc mới; image chỉ được dựng khi bước này qua. Với website là `astro check` và kiểm thử đơn vị; với trang điều hành là oxlint, kiểm tra kiểu và vitest; với ứng dụng Android là bộ kiểm tra của Gradle, thêm Android Lint chạy hằng ngày. Mọi repo chạy chung một quy trình bảo mật gồm actionlint, zizmor và gitleaks. Repo gốc kiểm thêm sự khớp giữa kiểu dữ liệu của website và đặc tả OpenAPI của máy chủ, và chạy `infra/check.sh` để dựng thử chart cho từng stack và kiểm Compose với chart không đặt một khóa ở hai nơi.

Image được đẩy lên GitHub Container Registry với thẻ `main` và thẻ theo mã commit. Hình 5.9 là đường đi từ một lần đẩy mã tới hai stack. Với dev, Argo CD Image Updater theo dõi digest của thẻ `main` và Argo CD đồng bộ chart vào namespace dev, nên mỗi thay đổi đã qua kiểm tra lên dev sau vài phút. Với prod, quy trình Release của repo gốc tìm image ứng với commit mà mỗi submodule đang trỏ tới, gắn thẻ phiên bản X.Y.Z, ghi digest của từng image vào tệp giá trị của prod và đánh thẻ vX.Y.Z cho repo gốc; stack prod dựng chart tại đúng thẻ đó, nên biết chính xác prod đang chạy bộ phiên bản nào và quay lui được về một bản trước. Phiên bản den được ghim bằng tay cho mọi stack và phải khớp phiên bản trong `go.mod` của máy chủ. CI không bao giờ kết nối vào cụm: Argo CD kéo mọi thay đổi từ git và tự sửa lại khi cụm lệch khỏi git.

#fig(
  [Từ một lần đẩy mã tới hai stack trên cụm],
  spacing: (16mm, 9mm),
  np((0, 0), [Đẩy mã lên nhánh main\ của repo thành phần], name: <c-push>),
  np((1, 0), [GitHub Actions:\ kiểm tra rồi dựng image], name: <c-ci>),
  np((2, 0), [GHCR: thẻ main\ và thẻ theo commit], name: <c-reg>),
  np((2, 1), [Argo CD Image Updater\ theo digest của main], name: <c-iu>),
  np((0, 1), [Release của repo gốc: gắn thẻ\ X.Y.Z cho image có sẵn,\ ghi digest, đánh thẻ vX.Y.Z], name: <c-rel>),
  ncore((1, 2), [Argo CD], name: <c-argo>),
  nt((0, 3), [Stack dev], name: <c-dev>),
  nt((2, 3), [Stack prod], name: <c-prod>),
  edge(<c-push>, <c-ci>, "-|>"),
  edge(<c-ci>, <c-reg>, "-|>"),
  edge(<c-reg>, <c-iu>, "-|>"),
  edge(<c-reg>, <c-rel>, "-|>"),
  edge(<c-iu>, <c-argo>, "-|>", rel[ghi thẻ image]),
  edge(<c-rel>, <c-argo>, "-|>", rel[thẻ git vX.Y.Z]),
  edge(<c-argo>, <c-dev>, "-|>", rel[đồng bộ chart]),
  edge(<c-argo>, <c-prod>, "-|>", rel[đồng bộ chart]),
)

=== Giám sát

Mỗi stack có một Grafana với Loki, Tempo và Prometheus phía sau. Máy chủ gửi nhật ký, vết và số liệu qua OTLP; dịch vụ den gửi vết của nó vào cùng Tempo, nên một câu hỏi cho trợ lý AI được theo vết xuyên qua các lời gọi mô hình và các lệnh. Mọi yêu cầu đều được ghi vết (NFR-OBS-01); mỗi phản hồi mang tiêu đề Trace-Id, và phản hồi lỗi lặp lại mã này, để nhóm phát triển tìm đúng vết và các dòng nhật ký của yêu cầu đó. Nhật ký không chứa mật khẩu, mã OTP hay mã truy cập, còn số điện thoại và email được che. Số liệu gồm thời gian xử lý theo từng đường dẫn, các lời gọi ra ngoài, từng bước của Restate, kết nối cơ sở dữ liệu, các bộ đếm nghiệp vụ như số lần đăng nhập và mã OTP đã gửi, và số bản ghi hiện có của từng module như số tin theo trạng thái hay số đơn theo trạng thái. Website và ứng dụng gửi lỗi trình duyệt, tốc độ tải trang và thời gian gọi máy chủ về máy chủ, và máy chủ đổi chúng thành số liệu; ứng dụng gửi lỗi đóng ứng dụng tới Crashlytics.

Các bảng giám sát gồm Server (tài nguyên, đường dẫn chậm hay lỗi, câu lệnh SQL chậm), Marketplace (tin đang bán, đơn đang giao, việc chờ nhân viên, tỉ lệ từ tìm kiếm tới bán), Users (người đang trực tuyến, lưu lượng của bot), Clients (tốc độ tải trang, lỗi trình duyệt, vị trí kết quả được bấm), cùng Platform và Pods đọc Prometheus của cụm. Cảnh báo bật khi hơn 2% yêu cầu lỗi 5xx trong 5 phút, p95 vượt 2 giây trong 10 phút, máy chủ ngừng gửi số liệu, một mã làm mới bị dùng lại hay có nhiều lần đăng nhập sai; cụm thêm cảnh báo khi một tên miền công khai không truy cập được, chứng chỉ TLS sắp hết hạn, nút gần đầy bộ nhớ hay ổ đĩa, hay một chức năng AI hết ngân sách tháng. Stack dev gửi cảnh báo tới một nhóm Telegram.

Để kiểm thử trên khối lượng giống thật, nhóm nạp dữ liệu thử bằng các gói dữ liệu: gói demo gồm 12 người dùng và 44 tin đăng đi kèm mã nguồn máy chủ, và gói vn-catalog khoảng 110.000 tin đăng có ảnh trải đều các danh mục. Lệnh nạp đi qua chính các quy tắc của máy chủ thay vì ghi thẳng vào bảng: mỗi người đăng ký bằng số điện thoại, mỗi ảnh được xử lý như ảnh tải lên, mỗi món đã bán thành một phiên trả giá đã chốt và một đơn COD đã giao, nên dữ liệu thử trông như dữ liệu dùng thật.
