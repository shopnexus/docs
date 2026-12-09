#import "../../common/tokens.typ": *

= KHẢO SÁT VÀ CƠ SỞ LÝ THUYẾT

Chương này khảo sát các nền tảng mua bán giữa cá nhân đang phổ biến, từ đó đề xuất mô hình nghiệp vụ của hệ thống. Phần cơ sở lý thuyết trình bày các kỹ thuật mà kiến trúc dựa vào, mỗi kỹ thuật kèm cách hệ thống áp dụng. Cuối chương là bảng công nghệ sử dụng.

== Khảo sát hiện trạng

=== Các nền tảng mua bán đồ cũ hiện có

Chợ Tốt là nền tảng rao vặt lâu năm tại Việt Nam. Người bán đăng tin theo danh mục và khu vực, người mua tìm tin rồi nhắn tin hoặc gọi điện cho người bán. Phần lớn giao dịch do hai bên tự thỏa thuận: gặp mặt trao tay, hoặc người bán gửi hàng và người mua chuyển khoản. Nền tảng thu tiền chủ yếu từ các dịch vụ trả phí giúp tin hiển thị nổi bật. Ưu điểm là lượng tin lớn và đăng tin nhanh; hạn chế là nền tảng đứng ngoài phần giao nhận và thanh toán, nên rủi ro chuyển khoản trước hay hàng không đúng mô tả do người dùng tự chịu.

Facebook Marketplace và các nhóm mua bán trên Facebook cho phép người dùng đăng món hàng bằng tài khoản cá nhân và trao đổi qua Messenger. Người dùng không cần cài thêm ứng dụng và người mua xem được trang cá nhân của người bán. Tuy vậy, tin đăng ít cấu trúc nên khó tìm theo tình trạng hay mức giá, tài khoản mới dễ tạo, và tại Việt Nam giao dịch diễn ra hoàn toàn ngoài nền tảng. Các kiểu lừa đảo như đòi đặt cọc, gửi đường link lạ hay giả làm hãng vận chuyển xuất hiện thường xuyên ở kênh này.

Shopee, cùng các sàn thương mại điện tử tương tự như Lazada hay TikTok Shop, hướng chủ yếu đến mô hình B2C nhưng vẫn cho cá nhân mở gian hàng. Sàn điều phối vận chuyển và giữ tiền của người mua cho đến khi người mua xác nhận đã nhận hàng; khi có tranh chấp, sàn xét yêu cầu trả hàng và hoàn tiền. Cách làm này tạo được niềm tin, nhưng đòi hỏi tư cách pháp lý để giữ tiền, một bộ phận xử lý khiếu nại tăng theo số đơn, và vì thế sàn thu phí trên từng đơn. Quy trình đăng bán được thiết kế cho hàng mới có nhiều đơn vị, ít phù hợp với một món đồ cũ duy nhất có giá trả được.

=== So sánh và định hướng của đề tài

@c2-so-sanh tóm tắt khác biệt giữa ba nhóm nền tảng và hướng đề tài chọn. Bảng chỉ so sánh ở mức mô hình hoạt động, không đánh giá quy mô hay số liệu kinh doanh.

#figure(
  table(
    columns: (2.6cm, 1fr, 1fr, 1fr, 1.15fr),
    align: (left, left, left, left, left),
    table.header([Tiêu chí], [Chợ Tốt], [Facebook Marketplace], [Shopee], [Hệ thống của đề tài]),
    [Mô hình], [Rao vặt C2C], [Rao vặt trên mạng xã hội], [Sàn TMĐT, chủ yếu B2C], [C2C, hàng mới và đã qua sử dụng],
    [Trả giá], [Qua tin nhắn, tự do], [Qua Messenger, tự do], [Theo giá niêm yết], [Trả giá có cấu trúc trong cuộc trò chuyện],
    [Giao nhận và tiền], [Hai bên tự lo], [Hai bên tự lo], [Sàn điều phối và giữ tiền], [COD đồng kiểm qua tài khoản hãng của người bán, hệ thống không giữ tiền],
    [Tranh chấp], [Người dùng tự giải quyết], [Người dùng tự giải quyết], [Sàn xét trả hàng, hoàn tiền], [Không phân xử; từ chối nhận tại cửa thay cho hoàn tiền],
    [Uy tín], [Đánh giá người bán], [Trang cá nhân, đánh giá], [Đánh giá sản phẩm và gian hàng], [Số liệu quan sát được, đánh giá hai chiều],
    [Nguồn thu], [Dịch vụ tin nổi bật], [Không thu trên giao dịch], [Phí trên mỗi đơn], [Chỉ phí đẩy tin],
  ),
  caption: [So sánh mô hình hoạt động của các nền tảng mua bán giữa cá nhân],
) <c2-so-sanh>

Từ khảo sát, đề tài giữ ưu điểm của rao vặt (đăng nhanh, trả giá trực tiếp, không phí trên đơn) và lấp khoảng trống ở phần giao nhận mà không đi theo hướng giữ tiền của sàn. Niềm tin được dựng từ ba thứ: người mua xem hàng trước khi trả tiền, dữ kiện giao nhận do hãng vận chuyển báo về, và số liệu uy tín tính từ các giao dịch đó. Hoạt động này vẫn nằm trong khuôn khổ Luật Thương mại điện tử [2] và Luật Bảo vệ quyền lợi người tiêu dùng [1], nhưng vì hệ thống không nhận tiền hàng, phần nghĩa vụ liên quan đến thanh toán và hoàn tiền thuộc về hai bên giao dịch và hãng vận chuyển.

== Mô hình nghiệp vụ

=== Mô hình C2C

Hệ thống là nơi các cá nhân mua bán với nhau; một tài khoản vừa có thể mua vừa có thể bán. Mô hình dựa trên hai ràng buộc: hệ thống không giữ tiền của ai và không phân xử từng vụ việc (ADR-0001). Các quy tắc còn lại suy ra từ hai ràng buộc này. Chỉ có một cách mua trong ứng dụng là COD có đồng kiểm; người mua không trả gì trong ứng dụng nên hệ thống không bao giờ phải hoàn tiền. Bán hàng chỉ cần số điện thoại đã xác minh, vì hãng vận chuyển đã kiểm tra danh tính người bán khi mở tài khoản cho họ.

Ngoài người mua và người bán, mô hình có hãng vận chuyển (GHTK, GHN) là nguồn dữ kiện giao nhận, và nhân viên gồm điều phối viên, quản trị viên. Nhân viên chỉ xử lý bốn loại việc: hàng cấm hoặc hàng giả, lừa đảo có tổ chức, yêu cầu của cơ quan chức năng và phiếu hỗ trợ; khối lượng việc vì vậy không tăng theo số đơn. Hệ thống không thu phí trên đơn. Khoản tiền duy nhất hệ thống thu là phí đẩy tin, người bán trả qua VNPay cho từng lần mua, không có ví và không hoàn tiền (ADR-0006).

=== Giao hàng thu tiền hộ và đồng kiểm

Giao dịch bắt đầu bằng một phiên trả giá trên một tin đăng: người mua mua ngay theo giá niêm yết, hoặc đưa giá đề nghị và người bán phản giá cho đến khi chốt giá. Chốt giá không giữ hàng, nên nhiều người mua có thể cùng chốt giá trên một tin. Người mua sau đó gửi yêu cầu COD kèm địa chỉ nhận. Người bán đã liên kết tài khoản GHTK hoặc GHN của mình một lần; khi người bán bấm gửi hàng, hệ thống tạo vận đơn trên chính tài khoản đó, đặt người nhận trả phí vận chuyển, giữ tin cho người mua này và hủy các đơn đang chờ của người mua khác.

#fig(
  [Đường đi của kiện hàng và tiền trong giao dịch COD đồng kiểm],
  spacing: (34mm, 18mm),
  np((0, 0), [Người mua]),
  ncore((1, 0), [Hệ thống]),
  np((2, 0), [Người bán]),
  nt((0, 1), [Đồng kiểm tại cửa]),
  np((1, 1), [Hãng vận chuyển \ #text(size: 8pt)[(tài khoản người bán)]]),
  edge((0, 0), (1, 0), "-|>", rel[yêu cầu COD]),
  edge((2, 0), (1, 0), "-|>", rel[gửi hàng]),
  edge((1, 0), (1, 1), "-|>", rel[tạo vận đơn], label-side: right),
  edge((1, 1), (1, 0), "-|>", rel[báo trạng thái], bend: -45deg, stroke: (dash: "dashed")),
  edge((0, 0), (0, 1), "-", rel[xem hàng], stroke: (dash: "dotted")),
  edge((1, 1), (0, 1), "-|>", rel[giao kiện], bend: 25deg),
  edge((0, 1), (1, 1), "-|>", rel[trả tiền hàng + phí, \ hoặc từ chối nhận], bend: 25deg),
  edge((1, 1), (2, 0), "-|>", rel[tiền COD hoặc \ kiện hoàn về], label-pos: 0.68, label-side: right),
) <c2-cod>

Như @c2-cod, hãng vận chuyển lấy hàng và báo từng bước về hệ thống. Tại cửa, người mua mở kiện xem hàng: đúng thì trả shipper tiền hàng cùng phí vận chuyển, không đúng thì từ chối nhận và không mất tiền, kiện quay về người bán. Từ chối nhận chính là cơ chế hoàn tiền thực sự. Sau khi người mua đã trả tiền, hệ thống không có cách đòi lại, và ứng dụng nói rõ điều này trước khi trả. Tiền COD do hãng chuyển cho người bán theo điều khoản tài khoản của người bán; hệ thống không chạm vào tiền hàng lẫn phí vận chuyển.

Đơn hoàn tất khi người mua xác nhận đã nhận hàng, hoặc tự hoàn tất sau ba ngày kể từ khi hãng báo đã giao. Kiện bị từ chối hoặc hoàn về làm đơn thất bại và tin được bán lại. Kiện thất lạc sau khi lấy hàng là lỗi của hãng, không tính cho bên nào. Hai bên được hủy đơn cho đến khi người bán gửi hàng; sau đó không bên nào hủy được. Khi người mua từ chối nhận, người bán chịu phí vận chuyển hai chiều, nên mỗi người mua chỉ có tối đa ba đơn COD đang mở để giới hạn rủi ro này cho người bán.

=== Cơ chế uy tín và đánh giá

Vì hệ thống không phân xử, uy tín là các dữ kiện người dùng xem được trước khi giao dịch, không có điểm, bậc hay huy hiệu để kiếm hoặc mua. Trên tin đăng và trang người bán, người mua thấy số sao trung bình và số đánh giá ở vai trò người bán, số món đã bán, thời gian người bán thường trả lời và việc số điện thoại đã được xác minh. Trang cá nhân hiển thị thêm đánh giá ở vai trò người mua; người mua tự xem được số đơn COD và số đơn thất bại của mình trong 90 ngày gần nhất. Mọi tài khoản có chung một hạn mức, gói trả phí không nâng được hạn mức hay thay đổi những gì người khác thấy.

Sau khi đơn hoàn tất hoặc thất bại, hai bên đánh giá lẫn nhau một lần. Đánh giá được ẩn cho đến khi cả hai đã viết hoặc hết bảy ngày, để không bên nào viết theo số sao của bên kia; người được đánh giá trả lời đánh giá một lần. Trong cuộc trò chuyện, hệ thống đọc tin nhắn tìm các dấu hiệu lừa đảo thường gặp (đòi trả tiền trước, kéo ra ngoài ứng dụng, xin mã OTP, giả danh ngân hàng hay hãng vận chuyển, gửi biên lai giả, hối thúc) và hiện cảnh báo lừa đảo cho người nhận, không cho người bị cảnh báo. Không có chế tài tự động: nhân viên chỉ hành động theo báo cáo vi phạm, bằng cách ẩn tin hoặc tạm khóa tài khoản. Hệ thống không giữ tiền nên chế tài chỉ lấy đi quyền, không phạt tiền.

=== Mô tả tổng quan hệ thống

Hệ thống gồm ba ứng dụng khách và một máy chủ. Ứng dụng Android và website dành cho người mua, người bán; trang điều hành là ứng dụng web cho nhân viên. Cả ba gọi chung một HTTP API do máy chủ Go cung cấp. Máy chủ chia thành các module nghiệp vụ như tài khoản, tin đăng, trả giá và đơn COD, vận chuyển, trò chuyện, uy tín, tìm kiếm, đẩy tin, thanh toán, thông báo và hỗ trợ. Hệ thống tích hợp Firebase để xác minh số điện thoại, GHTK và GHN cho vận chuyển [17][18], VNPay cho phí đẩy tin, và Chợ Tốt để người bán chuyển tin đã có sang.

AI được dùng ở bốn chỗ: điền tin đăng từ video, ảnh hoặc đường link; hiểu câu tìm kiếm tự nhiên; cảnh báo lừa đảo trong cuộc trò chuyện; và trợ lý AI giúp nhân viên đọc hồ sơ, đề xuất thao tác. Trong phạm vi đồ án, hãng vận chuyển chạy bằng bản giả lập dựng từ tài liệu API của hãng; việc ký hợp đồng với hãng nằm ngoài phạm vi.

== Cơ sở lý thuyết

=== Kiến trúc module hóa và ranh giới dữ liệu

Kiến trúc microservice chia hệ thống thành các dịch vụ nhỏ triển khai độc lập, mỗi dịch vụ sở hữu dữ liệu của mình (database-per-service) và chỉ giao tiếp qua API hoặc sự kiện [10][11]. Lợi ích là ranh giới rõ, mỗi dịch vụ thay đổi và mở rộng riêng. Cái giá là mọi lời gọi thành lời gọi mạng, mọi thay đổi chạm nhiều dịch vụ thành giao dịch phân tán, và chi phí vận hành tăng theo số dịch vụ [8]. Kiến trúc module hóa (modular monolith) giữ cùng các ranh giới đó nhưng chạy trong một tiến trình: ranh giới là quy tắc trong mã, chưa phải ranh giới mạng.

Máy chủ của đề tài theo hướng này (ADR-0005). Mỗi module sở hữu các bảng của mình và đưa ra một service làm hợp đồng. Module khác chỉ gọi qua hợp đồng đó, không đọc hay ghi bảng của module khác, và một module công bố thay đổi bằng sự kiện mà không cần biết ai lắng nghe; một bài kiểm thử chặn mọi import vi phạm. Nhờ vậy một module có thể tách ra chạy riêng phía sau một client mạng có cùng hợp đồng; module AI đã được tách như thế thành một deployment riêng trên cụm. Với nhóm ba người trong mười hai tuần, cách này giữ được giao dịch cục bộ trên một PostgreSQL mà vẫn để ngỏ đường tách dịch vụ, đúng tinh thần kiến trúc microservice của đề tài.

=== Mô hình giao tiếp hướng sự kiện

Trong mô hình hướng sự kiện, bên phát công bố một sự kiện mô tả điều đã xảy ra, các bên quan tâm đăng ký loại sự kiện đó và tự phản ứng. Bên phát không biết bên nhận, nên thêm một phản ứng mới không phải sửa bên phát [8][11]. Đổi lại, bên nhận phải chịu được sự kiện đến trễ, sai thứ tự hoặc lặp lại.

Sự kiện của hệ thống được đặt tên dạng `aggregate.past_tense`, ví dụ `listing.sold` hay `deal.moved`, và chỉ mang mã của đối tượng đã đổi. Bên nhận đọc trạng thái hiện tại qua service của module nguồn, nên thứ tự hay số lần nhận không làm đổi kết quả. Ví dụ, khi tin bị ẩn hoặc đã bán, module trả giá tự hủy các đơn đang chờ trên tin đó, còn module thông báo gửi thông báo đẩy; module tin đăng không gọi trực tiếp module nào trong hai module này.

=== Transactional Outbox và tính idempotent

Nếu một module ghi cơ sở dữ liệu rồi mới gửi sự kiện sang message broker, sự cố giữa hai bước có thể làm mất sự kiện hoặc gửi sự kiện cho một thay đổi chưa từng được lưu. Mẫu Transactional Outbox giải quyết bằng cách ghi sự kiện vào một bảng trong cùng giao dịch với thay đổi, rồi một tiến trình chuyển tiếp đọc bảng đó và gửi đi [11]. Việc chuyển tiếp chỉ bảo đảm ít nhất một lần, nên bên nhận phải idempotent: xử lý một thông điệp hai lần cho cùng kết quả như một lần [7].

#fig(
  [Sự kiện đi từ một lần ghi đến các module lắng nghe],
  spacing: (26mm, 14mm),
  np((0, 0), [Module ghi \ thay đổi]),
  ng((1, 0), [Một giao dịch: \ bảng nghiệp vụ + `events`]),
  np((2, 0), [Event bus]),
  nt((2, 1), [Restate \ #text(size: 8pt)[khóa = mã sự kiện]]),
  np((1, 1), [Các module lắng nghe \ #text(size: 8pt)[trả giá, thông báo, ...]]),
  edge((0, 0), (1, 0), "-|>", rel[cùng commit]),
  edge((1, 0), (2, 0), "-|>", rel[báo khi commit, \ quét mỗi giây]),
  edge((2, 0), (2, 1), "-|>", rel[ít nhất một lần], label-side: left),
  edge((2, 1), (1, 1), "-|>", rel[thử lại riêng \ từng module]),
) <c2-outbox>

Hệ thống dùng bảng `events` trong PostgreSQL làm outbox; vì mọi bên nhận đều là module của cùng máy chủ, không cần broker riêng (@c2-outbox). Event bus thức dậy khi có commit và quét định kỳ mỗi giây, chuyển từng sự kiện sang Restate với mã sự kiện làm khóa idempotency; Restate gọi từng bên nhận và thử lại riêng cho đến khi thành công. Bên nhận sinh mã bản ghi của mình từ mã sự kiện nên lần nhận thứ hai không ghi thêm gì. Phía ứng dụng khách, các thao tác có thể tạo bản ghi trùng mang tiêu đề `Idempotency-Key`; khóa trở thành khóa yêu cầu của bản ghi được tạo, nên một lần bấm lại sau khi mất kết nối nhận đúng kết quả của lần đầu.

=== Saga Pattern

Saga chia một giao dịch dài thành chuỗi giao dịch cục bộ, mỗi bước có một bước bù trừ để hoàn tác khi các bước sau thất bại [6]. Saga có thể điều phối theo kiểu biên đạo (các bên phản ứng với sự kiện của nhau) hoặc theo kiểu nhạc trưởng (một bộ điều phối gọi lần lượt từng bên) [11]. Saga không có tính cô lập như giao dịch cơ sở dữ liệu, nên thiết kế phải chấp nhận trạng thái trung gian nhìn thấy được.

Luồng gửi hàng là một saga kiểu nhạc trưởng do module trả giá điều phối: giữ tin ở module tin đăng, tạo vận đơn ở module vận chuyển, lưu đơn sang trạng thái đã gửi, rồi hủy các đơn đang chờ khác trên tin. Khi hãng từ chối tạo vận đơn, bước bù trừ trả tin về trạng thái bán. Khi việc lưu đơn thua một thao tác hủy diễn ra cùng lúc, luồng nhả tin và hủy vận đơn vừa tạo. Hết hạn lấy hàng cũng chạy chuỗi bù trừ tương tự: hủy đơn, nhả tin, rồi hủy kiện ở hãng. Vì saga chạy như một quy trình bền, chính các bước bù trừ cũng không bị bỏ dở khi máy chủ gặp sự cố.

=== Durable Execution

Durable Execution cho phép viết một quy trình nhiều bước như một hàm bình thường, còn nền tảng thực thi ghi kết quả từng bước vào nhật ký. Khi tiến trình chết giữa chừng, hàm được chạy lại từ đầu nhưng các bước đã xong lấy kết quả từ nhật ký thay vì làm lại [3]. Điều kiện là phần quyết định phải tất định: mọi tác dụng phụ nằm trong bước, mọi quyết định nghiệp vụ dựa trên giá trị đã ghi trong nhật ký. Restate [22] hiện thực mô hình này bên cạnh ứng dụng: nó gọi các handler của máy chủ, giữ nhật ký, thử lại bước lỗi, cung cấp hẹn giờ bền và bảo đảm mỗi khóa chỉ có một lượt chạy tại một thời điểm.

Hệ thống chỉ đưa lên Restate những ca sử dụng có nhiều bước buộc phải hoàn tất sau sự cố (ADR-0002): đăng nhập, đăng tin, các bước của đơn COD, đọc video thành tin đăng, nhập tin từ Chợ Tốt, cùng việc chuyển sự kiện. Các ca còn lại là lời gọi thường, nên khi Restate ngừng, việc đọc dữ liệu và làm mới phiên đăng nhập vẫn chạy. Các hạn của đơn COD là hẹn giờ bền: người bán không gửi trong ba ngày thì đơn bị hủy, hãng không lấy hàng trong ba ngày thì đơn và vận đơn bị hủy, đơn đã giao tự hoàn tất sau ba ngày. Mỗi hẹn giờ khi chạy đọc lại đơn và không làm gì nếu đơn đã chuyển trạng thái. Đồng hồ được đọc một lần qua nhật ký, mã bản ghi được sinh trước bước ghi, nên một bước chạy lại ghi trúng bản ghi cũ thay vì tạo bản mới.

=== WebSocket và Server-Sent Events

WebSocket mở một kết nối hai chiều lâu dài sau một yêu cầu HTTP nâng cấp, phù hợp khi cả hai phía cùng gửi dữ liệu. Server-Sent Events (SSE) là luồng một chiều từ máy chủ trên một phản hồi HTTP thường; trình duyệt tự kết nối lại và gửi `Last-Event-ID` để tiếp tục từ sự kiện cuối đã nhận. SSE đơn giản hơn khi chỉ máy chủ có dữ liệu cần đẩy.

Ứng dụng và website giữ một WebSocket để biết tài khoản có gì thay đổi: tin nhắn mới, lượt trả giá, thông báo. Mỗi tài khoản có một nhật ký cập nhật với số thứ tự liên tục, ghi trong cùng giao dịch với thay đổi; khi kết nối lại, ứng dụng gửi số thứ tự cuối đã thấy và nhận đúng phần còn thiếu, không mất, không trùng. Cập nhật chỉ mang mã, ứng dụng tự tải lại màn hình đang xem; chiều ngược lại mang trạng thái đang gõ. SSE được dùng ở hai chỗ cần hiện chữ khi mô hình đang viết: luồng đọc video thành tin đăng, và lượt trả lời của trợ lý AI trên trang điều hành. Ứng dụng đã đóng nhận thông báo đẩy qua Firebase Cloud Messaging.

=== LLM, Hybrid Search và Image Search

Tìm kiếm theo từ khóa xếp hạng tài liệu theo tần suất từ có điều chỉnh độ dài, tiêu biểu là BM25 [12]; cách này chính xác với tên riêng, mã máy nhưng bỏ sót khi người dùng diễn đạt khác chữ trong tin. Tìm kiếm ngữ nghĩa biểu diễn câu hỏi và tài liệu thành vector trong cùng một không gian, rồi tìm lân cận gần nhất theo độ tương đồng cosine; chỉ mục đồ thị HNSW cho phép tìm gần đúng nhanh trên tập lớn [9]. Mô hình ảnh và văn bản dùng chung không gian như SigLIP 2 [13] cho phép tìm bằng ảnh và so khớp mô tả ngoại hình với ảnh tin đăng. Hybrid search chạy song song nhiều danh sách rồi hợp nhất bằng Reciprocal Rank Fusion: mỗi tài liệu nhận tổng các trọng số chia cho $k + "hạng"$ trong từng danh sách, với $k = 60$ [5]. RRF chỉ dùng thứ hạng nên không phải cân chỉnh thang điểm khác nhau giữa các bộ xếp hạng.

Hệ thống chạy BM25 bằng ParadeDB [20] và vector bằng pgvector [21] ngay trong PostgreSQL, nên tin đăng tìm được ngay khi giao dịch ghi xong. Vector văn bản dùng BGE-M3 [4], mô hình đa ngôn ngữ phù hợp tiếng Việt; vector ảnh dùng SigLIP 2. Với người đã đăng nhập, một LLM đọc câu tìm kiếm theo lược đồ JSON chặt và trả về các tín hiệu như danh mục, khoảng giá, tình trạng, khu vực, cùng một câu viết lại có dấu cho vector văn bản và một mô tả ngoại hình cho vector ảnh. Mỗi tín hiệu được đối chiếu với dữ liệu thật rồi thành một chip người dùng tắt được; mô hình chỉ đọc câu hỏi, không hành động thay người dùng. Khi mô hình lỗi hoặc chậm, hệ thống tìm bằng BM25 trên đúng chữ người dùng gõ. Mọi lời gọi mô hình từ xa đi qua cổng AI Bifrost [16], nơi cấp khóa ảo, ngân sách và mô hình dự phòng cho từng nơi gọi (ADR-0004).

=== Trợ lý AI và môi trường thực thi agent

Một agent dựa trên LLM chạy theo vòng lặp: mô hình suy luận, chọn một công cụ, đọc kết quả rồi quyết định bước tiếp theo, cho đến khi trả lời được [14]. Khi công cụ có thể thay đổi dữ liệu thật, vòng lặp này mang ba rủi ro: lệnh ẩn trong dữ liệu người dùng (prompt injection) lái mô hình làm sai, mô hình thực hiện thao tác không đảo ngược được, và khóa bí mật lọt vào ngữ cảnh của mô hình. Cách giảm rủi ro thông dụng là chạy lệnh trong sandbox, cấp quyền tối thiểu và đặt con người duyệt trước mọi thay đổi.

Trợ lý AI của trang điều hành theo đúng các nguyên tắc đó (ADR-0003). Vòng lặp mô hình chạy trên den, một runtime riêng trong mạng nội bộ; mỗi lượt chạy trong một sandbox bubblewrap có không gian tiến trình và mạng riêng, không có mạng ra ngoài trừ khi quản trị viên cho phép. Runtime không có cơ sở dữ liệu và không giữ khóa: mọi lệnh trợ lý gọi đều quay về máy chủ, máy chủ chạy lệnh trên API của trang điều hành bằng token của lượt, với quyền của chính nhân viên đã hỏi. Một lệnh chỉ chạy được khi trợ lý được cấp năng lực tương ứng và vai trò của nhân viên cho phép. Mọi thay đổi trợ lý đề xuất, như tạm khóa một tài khoản, trở thành một yêu cầu phê duyệt; chỉ khi nhân viên duyệt, thao tác mới chạy và được ghi vào nhật ký kiểm toán dưới tên người duyệt.

== Công nghệ sử dụng

@c2-cong-nghe liệt kê các công nghệ chính theo từng thành phần, đối chiếu với tệp khai báo phụ thuộc và cấu hình triển khai của mã nguồn.

#figure(
  table(
    columns: (3cm, 1.25fr, 1.6fr),
    align: (left, left, left),
    table.header([Thành phần], [Công nghệ], [Vai trò trong hệ thống]),
    [Máy chủ], [Go, pgx, Restate Go SDK, coder/websocket, kin-openapi], [HTTP API mô tả bằng OpenAPI [19], WebSocket, các module nghiệp vụ và quy trình bền],
    [Cơ sở dữ liệu], [PostgreSQL với ParadeDB và pgvector], [Bảng của mọi module, chỉ mục BM25 và chỉ mục vector HNSW],
    [Quy trình bền], [Restate], [Durable Execution, hẹn giờ, chuyển sự kiện từ outbox],
    [Lưu trữ đối tượng], [Garage (S3 API), imgproxy, nginx], [Ảnh, video, tệp của trợ lý AI; đổi cỡ ảnh cho website kèm bộ đệm],
    [AI], [Bifrost, BGE-M3, SigLIP 2, ONNX Runtime, sherpa-onnx, ffmpeg], [Cổng gọi LLM và vector văn bản; vector ảnh, nhận dạng tiếng nói, cắt khung hình video chạy trong module AI],
    [Trợ lý AI], [den, bubblewrap], [Runtime vòng lặp mô hình và sandbox thực thi lệnh],
    [Ứng dụng Android], [Kotlin, Jetpack Compose, Material 3, Navigation 3, Hilt, Ktor, Coil, CameraX, Fabrikt], [Ứng dụng cho người mua và người bán theo hướng dẫn kiến trúc Android [15]; mã client sinh từ OpenAPI],
    [Website], [Astro (kết xuất phía máy chủ), React, Tailwind CSS, openapi-fetch], [Trang tin đăng, tìm kiếm, giao dịch trên trình duyệt],
    [Trang điều hành], [React, Vite, React Router, TanStack Query, Tailwind CSS, Mermaid, Vega-Lite], [Công cụ của nhân viên, hiển thị sơ đồ và biểu đồ trong câu trả lời của trợ lý AI],
    [Dịch vụ bên ngoài], [Firebase Authentication, Đăng nhập Google, Firebase Cloud Messaging, GHTK, GHN, VNPay, Chợ Tốt], [Xác minh số điện thoại, đăng nhập, thông báo đẩy, vận chuyển, thu phí đẩy tin, nhập tin],
    [Triển khai], [Docker Compose, k3s, Helm, Argo CD, Traefik, Sealed Secrets, Caddy], [Chạy cục bộ và trên cụm theo GitOps, định tuyến, quản lý bí mật],
    [Giám sát], [OpenTelemetry, Grafana LGTM], [Thu nhật ký, số đo và vết; bảng giám sát],
  ),
  caption: [Công nghệ sử dụng theo thành phần],
) <c2-cong-nghe>
