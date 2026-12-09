#import "../../common/tokens.typ": *

= Hiện thực và triển khai hệ thống

Chương này trình bày cách thiết kế ở chương 3 được hiện thực thành mã nguồn và đưa vào vận hành: các dịch vụ nền mà máy chủ dựa vào, cách từng module nghiệp vụ giữ quy tắc của mình, bốn chỗ dùng AI, việc nối với hãng vận chuyển, và ba giao diện cho người dùng và nhân viên.

== Môi trường và công nghệ hiện thực

=== Hạ tầng dịch vụ nền và cơ sở dữ liệu

Máy chủ viết bằng Go, biên dịch thành một tệp chạy duy nhất gồm nhiều module nghiệp vụ (ADR-0005). Mỗi module chia lớp theo một chiều: lớp nhận yêu cầu và sự kiện, lớp dịch vụ là hợp đồng của module với mỗi ca sử dụng là một thao tác, lớp đọc ghi dữ liệu, và lớp thực thể cùng quy tắc nghiệp vụ. Module chỉ gọi module khác qua hợp đồng dịch vụ và không bao giờ đọc dữ liệu của module khác; một kiểm thử tự động từ chối mọi phụ thuộc trái quy tắc này. Nhờ vậy một module có thể tách sang tiến trình riêng sau một lời gọi mạng cùng hợp đồng mà không sửa nghiệp vụ [10][11]. Đó là cách đề tài hiện thực hướng microservice: ranh giới dịch vụ có từ đầu, còn việc tách tiến trình chỉ làm khi tải hoặc tổ chức đòi hỏi.

Toàn bộ dữ liệu nằm trong một PostgreSQL 18 có phần mở rộng ParadeDB (chỉ mục BM25 nằm trong giao dịch) và pgvector (vector của tin đăng và ảnh, chỉ mục HNSW [9][20][21]). Máy chủ từ chối khởi động khi lược đồ cơ sở dữ liệu chưa được cập nhật. Ảnh và video nằm trong Garage, kho đối tượng có API tương thích S3: ứng dụng tải thẳng lên bằng URL ký sẵn, máy chủ xử lý mỗi lần tải thành ảnh công khai và ảnh thu nhỏ, còn website lấy ảnh đúng cỡ qua một dịch vụ đổi cỡ ảnh. Thay đổi cho ứng dụng đang mở đi qua một WebSocket: mỗi tài khoản có một nhật ký cập nhật đánh số liên tục, ghi cùng giao dịch với thay đổi, nên kết nối lại tiếp đúng chỗ đã dừng. Luồng chữ của AI khi đọc tin đăng thì đi qua Server-Sent Events.

=== Dịch vụ điều phối thực thi bền bỉ

Restate [22] chạy những ca sử dụng có nhiều bước phải hoàn tất sau sự cố, như ghi dữ liệu rồi gửi email, hay giữ chỗ tin rồi tạo vận đơn ở hãng (ADR-0002). Những ca còn lại là lời gọi thường thẳng vào PostgreSQL, nên khi Restate ngừng thì việc đọc dữ liệu và làm mới phiên vẫn chạy. Mỗi bước của một luồng chỉ đọc ghi kho hoặc gọi dịch vụ ngoài và được Restate ghi vào nhật ký; mọi quyết định nghiệp vụ nằm giữa các bước, trên giá trị nhật ký đã giữ, nên khi chạy lại sau sự cố luồng đưa ra đúng quyết định cũ [3]. Đồng hồ được đọc một lần qua nhật ký và mã định danh được sinh trước bước chèn, nên một lần chèn bị thử lại rơi vào đúng dòng cũ.

Tính idempotent không dựa vào khóa của Restate mà dựa vào dữ liệu: lần chèn đầu tiên của luồng giữ khóa idempotent của người gọi, nên yêu cầu gửi lại tìm thấy dòng đó và trả đúng kết quả lần đầu [7]. Từ chối nghiệp vụ, như hết hạn mức hay tài khoản bị tạm khóa, trả về dưới dạng dữ liệu để ứng dụng nhận đủ chi tiết lỗi. Các bộ hẹn giờ của đơn COD là lời gọi trễ của Restate. Restate còn chuyển sự kiện giữa các module: thay đổi và sự kiện được ghi trong cùng một giao dịch (transactional outbox), một bộ phát trong máy chủ đọc các sự kiện này và giao cho Restate với mã sự kiện làm khóa chống trùng, rồi Restate gọi từng module đăng ký và thử lại riêng từng module [8]. Việc định kỳ được gửi kèm khóa theo chu kỳ để chỉ chạy một lần dù có nhiều bản sao máy chủ.

=== Cấu hình xử lý trí tuệ nhân tạo và AI Gateway

Máy chủ dùng hai loại mô hình (ADR-0004). Mô hình từ xa, gồm các mô hình ngôn ngữ lớn (LLM) và mô hình nhúng văn bản bge-m3 [4], chỉ được gọi qua Bifrost [16], cổng AI của mỗi môi trường. Mỗi mục đích gọi mô hình là một agent (đọc câu tìm kiếm, nhúng văn bản, đọc tin đăng, kiểm tra lừa đảo, trợ lý AI của trang điều hành), mỗi agent có ngân sách tháng và các mô hình dự phòng; mỗi phần mã gọi agent có một khóa ảo với hạn mức theo phút. Chính sách này nằm trong cơ sở dữ liệu của máy chủ và được quản trị viên sửa trên trang điều hành; một bộ đối soát định kỳ ghi chính sách sang Bifrost. Khóa không nằm trong git hay cơ sở dữ liệu: máy chủ đọc chúng từ Bifrost vào bộ nhớ.

Mô hình tự chạy nằm trong module AI: chuyển giọng nói tiếng Việt thành chữ, cắt khung hình sắc nét từ video, và vector ảnh SigLIP 2 [13]. Cùng một tệp chạy có thể chạy đủ mọi phần (cho Docker Compose), chỉ phục vụ HTTP mà không nạp mô hình, hoặc chỉ chạy module AI. Các module gọi module AI qua Restate nên không cần biết nó chạy ở đâu. Khi mô hình lỗi hoặc hết ngân sách, mỗi chức năng có đường lùi riêng: tìm kiếm dùng câu gốc, tin đăng chưa nhúng được thử lại sau, kiểm tra lừa đảo bỏ qua lượt đó. Kiểm tra sẵn sàng của máy chủ không phụ thuộc mô hình hay hãng vận chuyển.

=== Triển khai và giám sát

Hệ thống chạy theo hai cách đọc chung một cấu hình. Docker Compose dựng các môi trường dev, prod và test trên một máy, mỗi môi trường có cơ sở dữ liệu, Restate và Garage riêng. Môi trường thật là một cụm k3s chạy hai stack dev và prod tách biệt (@c4-trien-khai). Mỗi lần đẩy mã lên nhánh chính, GitHub Actions kiểm tra rồi dựng image, và Argo CD đưa image mới vào stack dev. Stack prod chỉ chạy một bản phát hành có gắn thẻ của kho gốc. Máy chủ từ chối khởi động ở chế độ prod nếu còn bật hãng vận chuyển giả lập, cổng thanh toán giả lập hay số điện thoại thử nghiệm; hiện prod chưa bật hãng vận chuyển, VNPay và trợ lý AI.

#figure(
  table(
    columns: (auto, 1fr, auto, auto),
    align: (left, left, center, center),
    table.header([Thành phần], [Vai trò], [dev], [prod]),
    [Máy chủ], [Phục vụ HTTP và các luồng Restate], [1], [3],
    [Máy chủ AI], [Chạy các mô hình tự chạy], [1], [1],
    [PostgreSQL], [Cơ sở dữ liệu có ParadeDB], [1], [2],
    [Restate], [Điều phối thực thi bền bỉ], [1 nút], [3 nút],
    [Garage], [Kho ảnh, video, tệp của trợ lý AI], [1], [1],
    [Bifrost], [Cổng AI tới nhà cung cấp mô hình], [1], [1],
    [den], [Runtime của trợ lý AI, có sandbox], [1], [tắt],
    [Giao diện web], [Website, trang điều hành, trang tài liệu], [1], [2 / 2 / 1],
    [Grafana LGTM], [Nhật ký, vết và số đo], [1], [1],
  ),
  caption: [Các thành phần của một stack trên cụm k3s và số bản sao],
  placement: auto,
) <c4-trien-khai>

Giám sát dùng OpenTelemetry. Máy chủ gửi nhật ký, vết và số đo tới Grafana LGTM của stack. Mỗi phản hồi và mỗi thông báo lỗi mang mã vết của yêu cầu, nên từ một lỗi người dùng báo có thể tìm ngay vết yêu cầu trong Tempo và các dòng nhật ký trong Loki. Số điện thoại và email bị che trong nhật ký; mật khẩu, mã OTP và token không bao giờ được ghi. Runtime của trợ lý AI gửi vết vào cùng Tempo, nên một câu hỏi của nhân viên được theo dõi liền qua các lần gọi mô hình và lệnh.

== Hiện thực các module nghiệp vụ cốt lõi

=== Module tài khoản và định danh

Người dùng đăng nhập, hoặc tự đăng ký ở lần đầu, bằng một trong ba bằng chứng: token Firebase chứng minh số điện thoại, token Google chứng minh email, hoặc mã OTP sáu chữ số máy chủ gửi qua email. Phần HTTP kiểm token và chỉ chuyển địa chỉ đã chứng minh vào luồng Restate, vì nhật ký của Restate đọc được qua API quản trị. Phiên đăng nhập gồm access token JWT ngắn hạn, kiểm mà không cần đọc cơ sở dữ liệu, và refresh token chỉ lưu dạng băm, đổi mới mỗi lần dùng; một refresh token cũ bị dùng lại làm thu hồi cả phiên. Mã OTP có hạn mức gửi và số lần đoán, và câu trả lời như nhau dù email đã có tài khoản hay chưa.

Đăng tin, mở trả giá, mở cuộc trò chuyện, nhờ AI đọc tin và mua gói đẩy tin đều đòi tài khoản có số điện thoại (BR-ACC-03); không có bước xác minh danh tính riêng vì hãng vận chuyển đã xác minh người bán khi mở tài khoản cho họ. Khi xóa tài khoản, tài khoản đang có đơn COD mở hoặc đang bị tạm khóa thì không xóa được; khi xóa, dòng tài khoản ở lại làm bia mộ không tên, hệ thống phát sự kiện tài khoản đã xóa, và mỗi module tự dọn dữ liệu của mình. Nhân viên đăng nhập trang điều hành bằng một luồng riêng (mục 4.5.3).

=== Module đăng tin và quản lý tin đăng

Bản nháp tin đăng lưu trên máy chủ để các thiết bị khác của người bán cùng thấy, sống 30 ngày kể từ lần ghi cuối. Đăng tin là một luồng bền: kiểm tài khoản, số điện thoại, hạn mức tin đang hoạt động và các trường bắt buộc (giá, ảnh, thông số của danh mục con), lưu tin ở trạng thái đang xử lý, gắn ảnh, rồi chờ xử lý xong từng ảnh mới chuyển sang đang bán hoặc bị từ chối. Một khóa theo người bán ngăn hai lần đăng cùng lúc cùng chiếm chỗ cuối của hạn mức. Tin đăng không khai vết hay lỗi của món hàng (BR-LST-01); tình trạng, thông số và ảnh mô tả món hàng, còn người mua xem tận tay khi đồng kiểm.

Mỗi danh mục con khai các thông số bắt buộc. Vị trí của tin là phường/xã theo địa giới sau sắp xếp năm 2025; tọa độ GPS người bán gửi bị làm nhòe ngay rồi mới lưu. Module giao dịch giữ chỗ tin cho một đơn khi hàng đang đi, và bán tin khi đơn hoàn tất; nhân viên có thể ẩn và giữ một tin vi phạm. Mỗi thay đổi phát một sự kiện (tin được đăng, tin đã bán...), để tìm kiếm, thông báo và việc báo công cụ tìm kiếm phản ứng mà module tin đăng không cần biết ai nghe.

=== Module trao đổi và trả giá

Hai người dùng có đúng một cuộc trò chuyện, dùng chung cho mọi tin đăng và phiên trả giá giữa họ. Mỗi lần gửi tin nhắn là một luồng bền giữ khóa idempotent, nên một lần bấm gửi lại chỉ tạo một tin nhắn. Khi tin nhắn được gửi, cùng một giao dịch dời tin nhắn cuối của cuộc trò chuyện, ghi sự kiện tin nhắn mới và ghi cập nhật vào luồng WebSocket của hai bên. Mỗi lượt trả giá và mỗi bước của đơn COD được module trò chuyện đọc từ sự kiện của giao dịch và chèn thành tin nhắn hệ thống, nên cuộc trò chuyện kể lại cả phiên trả giá.

Một người mua có một phiên trả giá trên một tin đăng; phiên giữ tối đa một mức giá đang mở, là giá đề nghị của người mua hoặc phản giá của người bán. Số tiền là bội của 1.000 đồng, giá đề nghị ít nhất bằng nửa giá niêm yết; phạm vi hợp lệ do máy chủ tính và gửi kèm để quy tắc chỉ nằm ở một chỗ. Chấp nhận giá và yêu cầu COD mang theo mức giá người dùng đã thấy; giá đã đổi thì máy chủ từ chối. Hai người thao tác cùng lúc thì lần lưu thua bị từ chối và ứng dụng đọc lại phiên (NFR-CONC-01). Khi tin bị sửa giá, ẩn, bán hay xóa, một tiến trình nền cập nhật các phiên trả giá trên tin đó.

=== Module đánh giá và hồ sơ uy tín

Sau khi đơn hoàn tất hoặc giao không thành, hai bên đánh giá nhau từ 1 đến 5 sao, kèm nhãn và ảnh; đơn mà hãng làm mất hàng thì không đánh giá vì lỗi không thuộc bên nào. Đánh giá ẩn cho tới khi bên kia cũng viết hoặc 7 ngày sau khi đơn đóng, để không bên nào trả đũa theo số sao của bên kia; khi đã hiện thì không sửa được, và người được đánh giá trả lời một lần. Uy tín không có điểm hay bậc (BR-TRS-05): hệ thống ghép các số liệu đã có thành hồ sơ, gồm điểm trung bình theo vai trò, số món đã bán, tỉ lệ và thời gian trả lời tin nhắn, số đơn COD và số đơn giao không thành trong 90 ngày, cùng hạn mức của tài khoản (@c4-anh-uy-tin). Báo cáo vi phạm về cùng một tài khoản gom thành một ca báo cáo; chỉ nhân viên quyết định ẩn tin hay tạm khóa tài khoản, và mọi thao tác ghi vào nhật ký kiểm toán trong cùng giao dịch.

#figure(
  assets("web/rep.png", width: 12cm),
  caption: [Trang uy tín của người dùng trên website: số liệu quan sát được và hạn mức],
  kind: image,
) <c4-anh-uy-tin>

== Hiện thực tích hợp trí tuệ nhân tạo

=== Hỗ trợ tạo tin đăng đa phương thức bằng AI

Người bán quay một video ngắn hoặc chụp một ảnh, ứng dụng gửi lên và nhận ngay trạng thái đang đọc; một luồng Restate làm phần còn lại. Với video, module AI chọn vài khung hình sắc nét và chuyển lời nói thành chữ, trừ khi điện thoại đã gửi sẵn bản chép lời; mô hình ngôn ngữ nhận các khung hình và lời nói rồi trả tiêu đề, mô tả và việc có món hàng hay không. Chữ hiện dần trên ứng dụng qua Server-Sent Events. Danh mục được đoán bằng vector của tiêu đề và mô tả. Mỗi bước mô hình được thử lại trong thời hạn; mô tả chỉ nói lại điều người bán đã nói hoặc ảnh cho thấy, không tự thêm nhãn hiệu.

Kết quả chỉ là bản nháp: người bán kiểm tra rồi đăng bằng luồng đăng tin thường, nên AI không bao giờ tự đăng tin. Bước định giá là chức năng riêng: máy chủ lấy các tin giống nhất theo vector văn bản và ảnh, cùng danh mục và tình trạng, đã bán gần đây hoặc đang bán, rồi tính khoảng giá theo tứ phân vị, trong đó tin đã bán nặng gấp đôi. Người bán đang có tin trên Chợ Tốt có thể liên kết trang cá nhân và mang tin sang; mô hình điền phần còn thiếu cho từng tin nhập.

=== Hệ thống tìm kiếm lai và diễn giải ngôn ngữ tự nhiên

Với người đã đăng nhập, câu tìm kiếm được gửi cho mô hình ngôn ngữ qua Bifrost với lược đồ kết quả chặt. Mô hình chỉ trả tín hiệu: cụm từ, danh mục, khoảng giá, tình trạng, nơi chốn, độ mới, kèm câu viết lại đúng chính tả tiếng Việt cho vector văn bản và một mô tả ngoại hình bằng tiếng Anh cho vector ảnh. Mỗi giá trị được đối chiếu với dữ liệu thật (cây danh mục, tên tỉnh và phường/xã) hoặc bị bỏ, rồi thành một thẻ ưu tiên người dùng tắt được (BR-DSC-01); thẻ đẩy tin hợp ý lên trước chứ không loại tin, lọc cứng vẫn do bộ lọc bên cạnh đảm nhận. Câu trả lời được lưu đệm; mô hình chậm hoặc lỗi thì hệ thống tìm bằng chính câu gốc. Khách chưa đăng nhập chỉ tìm bằng BM25 trên câu gốc, để chi phí mô hình đi theo tài khoản.

Truy vấn chạy tối đa bốn danh sách trong một lần đọc cơ sở dữ liệu: BM25 trên các cụm từ [12], vector văn bản, vector ảnh, và danh sách xếp theo điểm ưu tiên (danh mục, giá, khoảng cách, độ mới). Các danh sách được trộn bằng reciprocal rank fusion có trọng số [5]. Chỉ mục giữ tiêu đề, mô tả và thông số hai lần, có dấu và bỏ dấu, nên "xe dap" vẫn tìm ra "Xe đạp". Cùng cơ chế phục vụ tìm bằng ảnh (chỉ danh sách vector ảnh) và xem tin tương tự. Mô hình nhúng nào lỗi thì danh sách của nó bị bỏ, và tìm kiếm lùi về BM25.

=== Bộ lọc phát hiện và cảnh báo rủi ro lừa đảo

Module tin cậy nghe sự kiện tin nhắn mới của các cuộc trò chuyện giữa hai người dùng và chạy một lượt kiểm tra cho mỗi cuộc trò chuyện tại một thời điểm. Lượt kiểm lấy các tin nhắn gần nhất, che email, liên kết (chỉ giữ tên miền), số điện thoại và dãy số giống số tài khoản, rồi nhờ mô hình phân loại theo bảy dấu hiệu cố định: đòi chuyển tiền trước, kéo sang ứng dụng khác, liên kết đáng ngờ, xin thông tin nhạy cảm, mạo danh, ảnh chuyển khoản giả và hối thúc. Máy chủ thêm hai dấu hiệu tự tính: tài khoản dưới 7 ngày tuổi và giá thấp hơn trung vị tin tương tự từ 30% trở lên.

Cảnh báo chỉ hiện khi có ít nhất một dấu hiệu từ tin nhắn, chỉ người được cảnh báo thấy, và lời giải thích do máy chủ viết sẵn chứ không do mô hình sinh. Người dùng bỏ qua được cảnh báo; nó chỉ quay lại khi có dấu hiệu mới. Số lượt kiểm mỗi cuộc trò chuyện có hạn mức, và hệ thống lưu mã tin nhắn và dấu hiệu chứ không lưu nội dung. Cảnh báo không kèm chế tài tự động nào.

=== Trợ lý AI hỗ trợ nhân viên

Trợ lý AI của trang điều hành chạy trên den, một runtime riêng: máy chủ mở mỗi lượt hỏi và giao cho runtime, runtime gọi mô hình qua Bifrost theo vòng suy luận và hành động [14], và chạy lệnh của mô hình trong một sandbox. Trợ lý đọc và thao tác dữ liệu bằng một công cụ dòng lệnh; mỗi lời gọi được runtime chuyển ngược về máy chủ, và máy chủ chạy nó trên API của trang điều hành với token của lượt, dưới danh nghĩa nhân viên đã hỏi. Một lời gọi chỉ được phép khi agent giữ quyền tương ứng và vai trò của nhân viên cũng được dùng thao tác đó. Runtime không kết nối cơ sở dữ liệu, không giữ khóa, và chỉ ra Internet khi quản trị viên bật cho các tên miền được duyệt.

Trợ lý không tự thay đổi gì (BR-MOD-03). Mỗi thao tác ghi nó gọi, như tạm khóa tài khoản hay trả lời phiếu hỗ trợ, được lưu thành một yêu cầu phê duyệt hiện dạng thẻ trong cuộc trò chuyện (@c4-anh-tro-ly); khi nhân viên duyệt, máy chủ mới chạy yêu cầu dưới tên người duyệt và ghi vào nhật ký kiểm toán. Một lượt có hạn 60 giây; quá hạn thì dừng, giữ phần đã làm, và nhân viên bấm Tiếp tục. Kết quả chảy về trang điều hành qua Server-Sent Events, nên đóng trang không làm dừng lượt.

#figure(
  assets("console/agent-turn.png", width: 13cm),
  caption: [Một lượt hỏi trợ lý AI trên trang điều hành: các lệnh đã chạy và thay đổi chờ nhân viên duyệt],
  kind: image,
) <c4-anh-tro-ly>

== Hiện thực tích hợp hãng vận chuyển và quy trình COD

=== Ràng buộc nghiệp vụ giao dịch COD đồng kiểm

Đơn COD đi qua các trạng thái chờ tạo đơn, đã gửi, hoàn tất, giao không thành và đã hủy. Người mua yêu cầu COD với mức giá đã thấy và một địa chỉ trong sổ địa chỉ; đơn chép lại địa chỉ, và mỗi người mua có tối đa 3 đơn đang mở, đếm dưới khóa trên người mua để hai yêu cầu cùng lúc không cùng lọt qua (BR-DEAL-06). Người bán có 3 ngày để tạo vận đơn, hãng có 3 ngày để lấy hàng, và 3 ngày sau khi hãng báo đã giao mà người mua chưa xác nhận thì hệ thống tự hoàn tất đơn. Sau khi gửi hàng, người bán không còn thao tác nào trên đơn: chỉ báo cáo của hãng và người mua làm đơn đổi trạng thái.

Nền tảng không giữ tiền (BR-DEAL-05). Vận đơn thu hộ đúng giá món hàng, người nhận trả phí vận chuyển, và ở GHN vận đơn được đánh dấu cho xem hàng không thử (BR-DEAL-02). Hãng thu tiền của người mua và trả thẳng cho người bán. Người mua từ chối tại cửa thì hãng hoàn hàng, đơn thành giao không thành và tin mở bán lại; hãng làm mất hàng thì đơn giao không thành, không tính vào số liệu của bên nào, và tin chuyển sang ẩn.

=== Kết nối kỹ thuật với GHTK và GHN

Mỗi người bán liên kết tài khoản sẵn có của mình ở GHTK hoặc GHN, mỗi hãng một tài khoản: GHTK bằng email và mật khẩu, đổi ngay lấy token của cửa hàng; GHN bằng token kèm mã cửa hàng, hoặc bằng số điện thoại và mã OTP qua API đối tác, khi đó hệ thống làm nhân viên của cửa hàng GHN [17][18]. Token được niêm phong bằng khóa riêng và không bao giờ trả ra hay ghi nhật ký (NFR-PRIV-01). Mỗi stack chạy từng hãng ở chế độ thật, giả lập hoặc tắt. Do hợp đồng với hãng nằm ngoài phạm vi đề tài, dev chạy bản giả lập dựng theo tài liệu API của hai hãng, còn prod tắt cả hai.

#figure(
  grid(
    columns: (auto, auto), column-gutter: 6mm, align: bottom,
    stack(spacing: 4pt, assets("web/cod.png", height: 6.4cm), text(size: 8pt, fill: muted)[(a) Thiết lập giao COD trên website]),
    stack(spacing: 4pt, assets("mobile/order-ship-to-create.png", height: 6.4cm), text(size: 8pt, fill: muted)[(b) Tạo vận đơn]),
  ),
  caption: [Người bán liên kết hãng vận chuyển và tạo vận đơn trên tài khoản của chính mình],
  kind: image,
) <c4-anh-cod>

Báo cáo của hãng về theo hai đường (FR-DEAL-04). Webhook có bí mật trong đường dẫn và luôn báo đã nhận khi bí mật đúng để hãng không gửi lại vô hạn. Bên cạnh đó, máy chủ hỏi hãng định kỳ khi đơn đang gửi. Mọi sự kiện hãng báo được lưu theo mã vận đơn và lọc trùng dưới khóa của kiện hàng, rồi mỗi trạng thái riêng của hãng được ánh xạ về năm trạng thái vận chuyển chung: chờ lấy, đang giao, đã giao, giao không thành và thất lạc.

=== Điều phối quy trình gửi hàng bền bỉ và đồng bộ hành trình

Tạo vận đơn là luồng có nhiều chỗ hỏng nhất, nên được viết như một saga có bù trừ [6]. Luồng kiểm đơn và tin, giữ chỗ tin, tạo vận đơn trên tài khoản người bán, lưu đơn sang đã gửi, hủy các đơn đang chờ khác trên cùng tin, rồi bật hẹn giờ lấy hàng và việc hỏi hãng định kỳ. Mã đơn của hệ thống được dùng làm mã tham chiếu ở hãng, nên một lần tạo bị thử lại tìm thấy vận đơn cũ thay vì tạo vận đơn thứ hai. Hãng từ chối thì luồng trả lại chỗ giữ tin; lần lưu thua một lần hủy cùng lúc thì luồng trả chỗ và hủy vận đơn ở hãng; người bán gỡ liên kết hãng giữa chừng thì lần lưu bị từ chối và tin được trả lại.

Mọi báo cáo của hãng, dù từ webhook hay từ lần hỏi định kỳ, đi qua một điểm vào duy nhất. Báo cáo không mới hơn báo cáo đã lưu thì không đổi gì, nên webhook đến muộn không làm trạng thái lùi lại; báo cáo trùng không làm đơn đổi trạng thái hai lần (NFR-IDEM-01). Báo đã giao bật hẹn giờ tự hoàn tất; báo hoàn hàng làm đơn giao không thành và trả tin về đang bán; hàng nằm ở trạng thái đang giao quá 30 ngày thì hệ thống hỏi lại hãng để phát hiện thất lạc. Mỗi hẹn giờ khi chạy đọc lại đơn và không làm gì nếu đơn đã sang bước khác.

== Hiện thực giao diện người dùng và trang điều hành

=== Ứng dụng di động Android

Ứng dụng viết bằng Kotlin và Jetpack Compose với Material 3, theo kiến trúc nhiều module mà Android khuyến nghị [15]: các module nền (mạng, dữ liệu, design system, điều hướng) và mỗi tính năng như đăng tin, tìm kiếm, hộp thư, đơn COD một module. Mã gọi API được sinh từ đặc tả OpenAPI [19] của máy chủ, và CI báo lỗi khi mã sinh lệch đặc tả. Mỗi màn hình đọc dữ liệu bằng một lời gọi do máy chủ ghép sẵn từ nhiều module, và tải lại khi WebSocket báo có thay đổi liên quan. Ứng dụng chạy từ Android 12 trở lên, có giao diện tối, tiếng Việt và tiếng Anh.

#anh-mobile(
  [Một số màn hình của ứng dụng Android],
  ("home.png", "results.png", "chat-offering.png"),
  nhan: ("Trang chủ", "Tìm bằng câu tự nhiên", "Trả giá trong trò chuyện"),
  cao: 9.6cm,
) <c4-anh-mobile>

=== Ứng dụng Web Client

Website viết bằng Astro, kết xuất trên máy chủ Node, có các đảo React cho phần tương tác. Website đóng vai trò backend-for-frontend: access token và refresh token nằm trong cookie HttpOnly mà trình duyệt không đọc được, website tự làm mới token khi hết hạn, và kiểu dữ liệu gọi API được sinh từ cùng đặc tả OpenAPI. Trang tin đăng có địa chỉ thân thiện gồm tiêu đề bỏ dấu và một mã băm, máy chủ cung cấp sitemap theo tin, người bán, danh mục và khu vực, và báo IndexNow mỗi khi một tin công khai thay đổi. Website có cùng các luồng mua bán với ứng dụng: tìm kiếm, trả giá, yêu cầu COD, thiết lập giao COD, uy tín và phiếu hỗ trợ (@c4-anh-web).

#figure(
  grid(
    columns: (1fr, 1fr), column-gutter: 4mm,
    stack(spacing: 4pt, assets("web/listing.png", width: 100%), align(center, text(size: 8pt, fill: muted)[(a) Trang tin đăng])),
    stack(spacing: 4pt, assets("web/search.png", width: 100%), align(center, text(size: 8pt, fill: muted)[(b) Tìm bằng câu tự nhiên])),
  ),
  caption: [Website cho người mua và người bán],
  kind: image,
) <c4-anh-web>

=== Trang điều hành

Trang điều hành là ứng dụng React. Có hai vai trò: điều phối viên xử lý phiếu hỗ trợ, ca báo cáo, góp ý và tài khoản; quản trị viên làm thêm việc quản lý điều phối viên, đọc nhật ký kiểm toán và cài đặt AI (agent, mô hình, giá, ngân sách). Nhân viên đăng nhập bằng email, mật khẩu và mã TOTP; bước TOTP tắt được bằng cấu hình và các stack hiện đang tắt. Phiên là cookie HttpOnly sống 8 giờ và không gia hạn. Mỗi bản ghi (tài khoản, phiếu hỗ trợ, ca báo cáo) có một cuộc trò chuyện dùng chung với trợ lý AI để ca sau thấy ca trước đã hỏi gì. Các bảng điều khiển vận hành (Grafana, Restate, Bifrost, Garage, Argo CD) nằm sau lớp đăng nhập của trang điều hành, mở bằng vé dùng một lần, và mỗi bảng có vai trò tối thiểu do quản trị viên đặt.
