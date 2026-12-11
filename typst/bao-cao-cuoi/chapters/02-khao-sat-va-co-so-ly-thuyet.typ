#import "../../common/tokens.typ": *

= KHẢO SÁT VÀ CƠ SỞ LÝ THUYẾT

== Khảo sát hiện trạng

=== Các nền tảng mua bán đồ cũ hiện có

Chợ Tốt là nền tảng rao vặt lâu năm tại Việt Nam. Người bán đăng tin theo danh mục và khu vực. Người mua tìm kiếm tin đăng, sau đó liên hệ với người bán qua tin nhắn hoặc điện thoại. Phần lớn giao dịch do hai bên tự thỏa thuận, thông qua gặp mặt trực tiếp hoặc người bán gửi hàng và người mua chuyển khoản. Nguồn thu của nền tảng chủ yếu đến từ các dịch vụ trả phí giúp tin đăng hiển thị nổi bật. Ưu điểm của Chợ Tốt là số lượng tin đăng lớn và quy trình đăng tin nhanh. Tuy nhiên, nền tảng không tham gia vào quá trình giao nhận và thanh toán nên người dùng tự chịu rủi ro khi chuyển khoản trước hoặc nhận hàng không đúng mô tả.

Facebook Marketplace và các nhóm mua bán trên Facebook cho phép người dùng đăng bán hàng hóa bằng tài khoản cá nhân và trao đổi qua Messenger. Người dùng không cần cài đặt thêm ứng dụng, đồng thời người mua có thể xem trang cá nhân của người bán. Tuy nhiên, thông tin tin đăng ít được tổ chức theo cấu trúc nên khó tìm kiếm theo tình trạng hoặc mức giá. Tài khoản mới dễ được tạo và giao dịch tại Việt Nam diễn ra hoàn toàn ngoài nền tảng. Các hình thức lừa đảo như yêu cầu đặt cọc, gửi liên kết lạ hoặc giả danh hãng vận chuyển thường xuyên xuất hiện trên kênh này.

Shopee và các sàn thương mại điện tử tương tự như Lazada, TikTok Shop chủ yếu hướng đến mô hình B2C nhưng vẫn cho phép cá nhân mở gian hàng. Sàn điều phối vận chuyển và giữ tiền của người mua cho đến khi người mua xác nhận đã nhận hàng. Khi có tranh chấp, sàn xem xét yêu cầu trả hàng và hoàn tiền. Cách tổ chức này tạo được niềm tin nhưng đòi hỏi tư cách pháp lý để giữ tiền và bộ phận xử lý khiếu nại có quy mô lớn. Quy trình đăng bán được thiết kế cho hàng mới với nhiều đơn vị tồn kho nên ít phù hợp với việc bán một món đồ cũ duy nhất có thể được người mua trả giá.

=== So sánh và định hướng của đề tài

#figure(
  table(
    columns: (2.6cm, 1fr, 1fr, 1fr, 1.15fr),
    align: (left, left, left, left, left),
    table.header([Tiêu chí], [Chợ Tốt], [Facebook Marketplace], [Shopee], [Hệ thống của đề tài]),
    [Mô hình], [Rao vặt], [Rao vặt trên mạng xã hội], [Sàn thương mại điện tử, chủ yếu B2C], [C2C, hàng mới và đã qua sử dụng],
    [Trả giá], [Tự do qua tin nhắn], [Tự do qua Messenger], [Theo giá niêm yết], [Trả giá có cấu trúc trong cuộc trò chuyện],
    [Giao nhận và thanh toán], [Hai bên tự quyết định], [Hai bên tự quyết định], [Sàn điều phối và giữ tiền], [COD đồng kiểm qua tài khoản hãng vận chuyển của người bán. Hệ thống không giữ tiền],
    [Tranh chấp], [Người dùng tự giải quyết], [Người dùng tự giải quyết], [Sàn xem xét yêu cầu trả hàng, hoàn tiền], [Không phân xử. Người mua từ chối nhận hàng thay cho việc hoàn tiền],
    [Uy tín], [Đánh giá người bán], [Trang cá nhân, đánh giá], [Đánh giá sản phẩm và gian hàng], [Số liệu quan sát được, đánh giá hai chiều],
    [Nguồn thu], [Dịch vụ tin nổi bật], [Không thu phí trên giao dịch], [Phí trên mỗi đơn hàng], [Chỉ thu phí đẩy tin],
  ),
  caption: [So sánh mô hình hoạt động của các nền tảng mua bán giữa cá nhân],
) <c2-so-sanh>

Từ kết quả khảo sát, đề tài kế thừa các ưu điểm của mô hình rao vặt gồm đăng tin nhanh, trả giá trực tiếp và không thu phí trên đơn hàng, đồng thời không lựa chọn mô hình giữ tiền. Người mua kiểm tra hàng trước khi thanh toán, mọi vấn đề phát sinh sau giao dịch do hai bên tự thỏa thuận và giải quyết với nhau.

== Mô hình nghiệp vụ

=== Mô hình C2C

Hệ thống hỗ trợ giao dịch giữa các cá nhân, trong đó một tài khoản có thể tham gia cả vai trò mua và bán. Mô hình được xây dựng trên hai ràng buộc: hệ thống không giữ tiền của người dùng và không phân xử từng vụ việc (ADR-0001). Các quy tắc nghiệp vụ còn lại được xác định từ hai ràng buộc này. Phương thức giao dịch là giao hàng thu tiền hộ (COD) có đồng kiểm.

Ngoài người mua và người bán, mô hình còn có hãng vận chuyển (GHTK, GHN) cung cấp thông tin giao nhận và nhân viên gồm điều phối viên, quản trị viên. Nhân viên chịu trách nhiệm xử lý các trường hợp thuộc danh mục hàng cấm hoặc hàng giả, lừa đảo có tổ chức, yêu cầu của cơ quan chức năng và phiếu hỗ trợ. Hệ thống không thu phí trên đơn hàng, chỉ thu phí đẩy tin thông qua gói người bán theo tháng và lượt đẩy tin mua lẻ.

=== Giao hàng thu tiền hộ và đồng kiểm

Giao dịch bắt đầu từ một phiên trả giá gắn với tin đăng. Người mua có thể mua ngay theo giá niêm yết hoặc đưa ra mức giá đề nghị, sau đó hai bên trao đổi các mức giá cho đến khi chốt giá. Việc chốt giá không đồng nghĩa với giữ hàng nên nhiều người mua có thể cùng chốt giá trên một tin đăng. Sau đó, người mua gửi yêu cầu COD kèm địa chỉ nhận hàng. Người bán đã liên kết tài khoản GHTK hoặc GHN của mình với hệ thống. Khi người bán thực hiện thao tác gửi hàng, hệ thống tạo vận đơn trên tài khoản đó, thiết lập người nhận thanh toán phí vận chuyển, giữ tin đăng cho người mua tương ứng và hủy các đơn đang chờ của những người mua khác.

#fig(
  [Đường đi của kiện hàng và tiền trong giao dịch COD đồng kiểm],
  spacing: (34mm, 18mm),
  np((0, 0), [Người mua]),
  np((1, 0), [Hệ thống]),
  np((2, 0), [Người bán]),
  naction((0, 1), [Kiểm hàng khi nhận]),
  nr((1, 1), [Hãng vận chuyển \ #text(size: 8pt)[(tài khoản người bán)]]),
  edge((0, 0), (1, 0), "-|>", rel[yêu cầu COD]),
  edge((2, 0), (1, 0), "-|>", rel[gửi hàng]),
  edge((1, 0), (1, 1), "-|>", rel[tạo vận đơn], label-side: right),
  edge((1, 1), (1, 0), "-|>", rel[báo trạng thái], bend: -45deg, stroke: (dash: "dashed")),
  edge((0, 0), (0, 1), "-", rel[xem hàng], stroke: (dash: "dotted")),
  edge((1, 1), (0, 1), "-|>", rel[giao kiện], bend: 25deg),
  edge((0, 1), (1, 1), "-|>", rel[trả tiền hàng + phí, \ hoặc từ chối nhận], bend: 25deg),
  edge((1, 1), (2, 0), "-|>", rel[tiền COD hoặc \ kiện hoàn về], label-pos: 0.68, label-side: right),
) <c2-cod>

@c2-cod mô tả quá trình giao nhận và thanh toán trong giao dịch COD đồng kiểm. Hãng vận chuyển lấy hàng và cập nhật trạng thái về hệ thống. Khi nhận hàng, người mua mở kiện để kiểm tra: nếu hàng đúng mô tả, người mua thanh toán tiền hàng và phí vận chuyển cho nhân viên giao hàng. Nếu không đúng mô tả, người mua từ chối nhận và kiện hàng được chuyển về người bán. Sau khi người mua đã thanh toán, mọi vấn đề phát sinh do người mua và người bán tự giải quyết. Tiền thu hộ COD được hãng vận chuyển chuyển cho người bán theo điều khoản áp dụng đối với tài khoản của người bán.

=== Cơ chế uy tín và đánh giá

Uy tín trên nền tảng được thể hiện bằng các dữ kiện mà người dùng có thể xem trước khi giao dịch. Trên tin đăng và trang người bán, người mua có thể xem số sao trung bình, số lượt đánh giá ở vai trò người bán, số món đã bán và thời gian người bán thường phản hồi.

Trong cuộc trò chuyện, hệ thống phân tích tin nhắn để phát hiện các dấu hiệu lừa đảo thường gặp như yêu cầu thanh toán trước, chuyển trao đổi ra ngoài nền tảng, yêu cầu cung cấp mã OTP, giả danh ngân hàng hoặc hãng vận chuyển, gửi biên lai giả và hối thúc đối phương. Hệ thống không áp dụng chế tài tự động. Nhân viên chỉ thực hiện thao tác xử lý khi có báo cáo vi phạm, thông qua việc ẩn tin đăng hoặc tạm khóa tài khoản.

=== Mô tả tổng quan hệ thống

Hệ thống phục vụ mua bán hàng mới và hàng đã qua sử dụng giữa các cá nhân. Người dùng có thể đăng tin bán hàng, tìm kiếm tin đăng, trao đổi, trả giá, tạo đơn COD có đồng kiểm và theo dõi giao nhận. Các chức năng AI hỗ trợ người dùng chuẩn bị nội dung tin đăng, diễn giải nhu cầu tìm kiếm và nhận biết dấu hiệu lừa đảo trong cuộc trò chuyện. Đối với nhân viên, hệ thống cung cấp trợ lý AI để tra cứu hồ sơ, tổng hợp thông tin và đề xuất hướng xử lý yêu cầu.

Người mua và người bán sử dụng ứng dụng Android hoặc website, còn điều phối viên và quản trị viên làm việc trên trang điều hành riêng. Các ứng dụng cùng truy cập HTTP API do máy chủ Go cung cấp. Máy chủ được tổ chức thành các module nghiệp vụ gồm tài khoản, tin đăng, trả giá và đơn COD, vận chuyển, trò chuyện, uy tín, tìm kiếm, đẩy tin, thanh toán, thông báo và hỗ trợ.

Trong khuôn khổ đề tài, nhóm tập trung thực hiện các nội dung chính sau:

- Xây dựng các chức năng đăng và quản lý tin, tìm kiếm, trò chuyện, trả giá, tạo đơn COD, theo dõi giao nhận và đánh giá sau giao dịch.
- Phát triển ứng dụng Android và website dành cho người mua, người bán, đồng thời xây dựng trang điều hành dành cho điều phối viên và quản trị viên.
- Tích hợp Firebase để xác minh số điện thoại và kết nối GHTK, GHN để hỗ trợ vận chuyển trên tài khoản của người bán [17][18].
- Tích hợp AI để tự động điền thông tin tin đăng từ video, ảnh hoặc liên kết, hỗ trợ người bán chuẩn bị nội dung đăng bán.
- Xây dựng tìm kiếm bằng ngôn ngữ tự nhiên và hình ảnh, kết hợp tìm kiếm từ khóa với tìm kiếm ngữ nghĩa để hỗ trợ người dùng tìm tin phù hợp.
- Phân tích nội dung cuộc trò chuyện để cảnh báo các dấu hiệu lừa đảo, cung cấp thêm thông tin tham khảo cho người dùng trước khi giao dịch.
- Tích hợp trợ lý AI hỗ trợ nhân viên đọc hồ sơ, tổng hợp thông tin và đề xuất hướng xử lý có dẫn chiếu dữ liệu. Trợ lý chỉ truy cập dữ liệu trong phạm vi được cấp quyền, các đề xuất thay đổi dữ liệu phải được nhân viên phê duyệt trước khi thực hiện.
- Cung cấp dịch vụ đẩy tin thông qua gói người bán theo tháng hoặc lượt đẩy tin mua lẻ, thanh toán qua SePay.
- Xây dựng API dùng chung cho các ứng dụng và tổ chức các module theo ranh giới trách nhiệm, làm cơ sở phát triển và kiểm thử các luồng nghiệp vụ.

Trong phạm vi đồ án, tích hợp vận chuyển được kiểm thử bằng dịch vụ giả lập xây dựng theo tài liệu API của GHTK và GHN. Việc ký hợp đồng chính thức và vận hành tích hợp trên hệ thống thực tế của hãng không thuộc phạm vi thực hiện.


== Cơ sở lý thuyết

=== Kiến trúc module hóa và ranh giới dữ liệu

Kiến trúc microservice phân chia hệ thống thành các dịch vụ nhỏ có thể triển khai độc lập. Mỗi dịch vụ sở hữu dữ liệu riêng theo nguyên lý Database-per-Service và chỉ giao tiếp thông qua API hoặc sự kiện [10][11]. Cách tổ chức này xác định rõ ranh giới giữa các dịch vụ, cho phép từng dịch vụ thay đổi và mở rộng độc lập. Tuy nhiên, các lời gọi giữa dịch vụ trở thành lời gọi qua mạng, những thay đổi liên quan đến nhiều dịch vụ trở thành giao dịch phân tán và chi phí vận hành tăng theo số lượng dịch vụ [8]. Kiến trúc module hóa trong một ứng dụng nguyên khối (modular monolith) giữ các ranh giới tương tự nhưng vận hành trong cùng một tiến trình. Ranh giới giữa các module được bảo đảm bằng quy tắc trong mã nguồn, chưa phải ranh giới giao tiếp qua mạng.

Máy chủ của đề tài được tổ chức theo hướng này (ADR-0005). Mỗi module sở hữu dữ liệu riêng và công bố một hợp đồng dịch vụ. Các module khác chỉ tương tác thông qua hợp đồng đó, không trực tiếp đọc hoặc ghi dữ liệu của nhau. Khi có thay đổi, module phát sự kiện mà không cần biết các bên đăng ký nhận. Cơ chế kiểm tra tự động ngăn chặn mọi vi phạm ranh giới. Nhờ đó, một module có thể được tách ra vận hành độc lập mà vẫn giữ nguyên hợp đồng dịch vụ.

#pagebreak()
=== Mô hình giao tiếp hướng sự kiện

Trong mô hình hướng sự kiện, khi có một thay đổi xảy ra, bên phát công bố một sự kiện để mô tả thay đổi đó. Những bên quan tâm sẽ đăng ký nhận loại sự kiện tương ứng và tự xử lý phần việc của mình. Bên phát không cần biết ai đang nhận, nên khi cần thêm một bên xử lý mới, bên phát không phải sửa gì [8][11]. Bù lại, bên nhận phải xử lý được cả sự kiện đến chậm, sai thứ tự hoặc bị gửi lặp.

Trong hệ thống này, mỗi sự kiện cho biết một thay đổi đã xảy ra, ví dụ tin đăng đã bán hoặc đơn hàng đổi trạng thái, và chỉ chứa mã định danh của đối tượng thay đổi. Khi nhận sự kiện, bên nhận đọc trạng thái hiện tại qua dịch vụ của module nguồn. Vì vậy, thứ tự và số lần nhận sự kiện không làm thay đổi kết quả xử lý. Chẳng hạn, khi một tin đăng bị ẩn hoặc đã bán, module trả giá tự động hủy các đơn đang chờ trên tin đó, còn module thông báo gửi thông báo đẩy. Module tin đăng không gọi trực tiếp hai module này.

=== Transactional Outbox và tính idempotent

Khi một module ghi dữ liệu vào cơ sở dữ liệu rồi mới gửi sự kiện đến message broker, sự cố giữa hai bước có thể làm mất sự kiện hoặc dẫn đến việc gửi sự kiện cho một thay đổi chưa được lưu. Mẫu thiết kế Transactional Outbox giải quyết vấn đề này bằng cách ghi sự kiện vào một bảng trong cùng giao dịch cơ sở dữ liệu với thay đổi nghiệp vụ. Hai thao tác ghi cùng thành công hoặc cùng bị hủy. Sau đó, một tiến trình chuyển tiếp đọc bảng sự kiện và gửi đi [11]. Việc chuyển tiếp chỉ bảo đảm sự kiện được gửi ít nhất một lần nên bên nhận phải có tính idempotent: xử lý cùng một thông điệp hai lần cho kết quả như khi xử lý một lần [7].

#fig(
  [Sự kiện đi từ một lần ghi đến các module lắng nghe],
  spacing: (24mm, 14mm),
  np((0, 0), [Module ghi \ thay đổi], name: <m>),
  nstore((1, 0), [Bảng sự kiện \ #text(size: 8pt)[(outbox)]], name: <t>),
  np((2, 0), [Event bus], name: <b>),
  np((2, 1), [Restate], name: <r>),
  np((1, 1), [Các module lắng nghe \ #text(size: 8pt)[trả giá, thông báo, ...]], name: <l>),
  edge(<m>, <t>, "-|>", rel[ghi sự kiện cùng \ database transaction]),
  edge(<b>, <t>, "-|>", rel[đọc dòng chờ khi \ commit, mỗi giây]),
  edge(<b>, <r>, "-|>", rel[giao sự kiện, \ ít nhất một lần], label-side: left),
  edge(<r>, <l>, "-|>", rel[gọi handler, thử lại \ riêng từng module]),
) <c2-outbox>


=== Saga Pattern

Saga tổ chức một thao tác kéo dài qua nhiều module thành chuỗi giao dịch cơ sở dữ liệu cục bộ. Mỗi bước có một thao tác bù trừ để hoàn tác khi các bước tiếp theo thất bại [6]. Saga có thể được phối hợp theo hình thức biên đạo (choreography), trong đó các bên phản ứng với sự kiện của nhau, hoặc điều phối tập trung (orchestration), trong đó một bộ điều phối lần lượt gọi từng bên [11]. Saga không bảo đảm tính cô lập như giao dịch cơ sở dữ liệu nên thiết kế phải chấp nhận các trạng thái trung gian có thể được quan sát.

Luồng gửi hàng được tổ chức thành Saga theo hình thức điều phối tập trung, do module trả giá phụ trách. Các bước gồm giữ tin tại module tin đăng, tạo vận đơn tại module vận chuyển, lưu đơn ở trạng thái đã gửi và hủy các đơn đang chờ khác trên cùng tin. Khi hãng từ chối tạo vận đơn, thao tác bù trừ đưa tin về trạng thái đang bán. Nếu một thao tác hủy đồng thời được ghi nhận trước bước lưu đơn, quy trình giải phóng tin đang giữ và hủy vận đơn vừa tạo. Khi hết thời hạn lấy hàng, hệ thống thực hiện chuỗi bù trừ tương tự: hủy đơn, giải phóng tin và hủy vận đơn tại hãng. Do Saga được thực thi dưới dạng quy trình bền vững (durable workflow), các bước bù trừ cũng không bị bỏ dở khi máy chủ gặp sự cố.

#fig(
  [Luồng gửi hàng và các thao tác bù trừ theo Saga],
  spacing: (18mm, 24mm),
  naction((0, 0), text("1. Giữ tin đăng"), name: <saga-giu>),
  naction((1, 0), text("2. Tạo vận đơn"), name: <saga-tao>),
  naction((2, 0), align(center)[#text("3. Lưu đơn đã gửi") \ và hủy đơn chờ khác], name: <saga-luu>),
  naction((0, 1), [Giải phóng tin \ về trạng thái đang bán], name: <saga-mo>),
  naction((2, 1), [Hủy vận đơn \ đã tạo], name: <saga-huy>),
  edge(<saga-giu>, <saga-tao>, "-|>"),
  edge(<saga-tao>, <saga-luu>, "-|>", rel[tạo thành công]),
  edge(<saga-tao>, <saga-mo>, "-|>", rel[tạo vận đơn bị từ chối], stroke: (dash: "dashed")),
  edge(<saga-luu>, <saga-huy>, "-|>", rel[có yêu cầu hủy \ trước khi lưu đơn], label-side: right, stroke: (dash: "dashed")),
  edge(<saga-huy>, <saga-mo>, "-|>", rel[bù trừ các bước đã hoàn tất], stroke: (dash: "dashed")),
) <c2-saga>

Trong hình, mũi tên nét liền biểu diễn luồng thực hiện chính, còn mũi tên nét đứt biểu diễn luồng bù trừ.


=== Durable Execution

Durable Execution (thực thi bền vững) ghi kết quả từng bước vào nhật ký để quy trình có thể phục hồi sau sự cố mà không thực hiện lại các bước đã hoàn tất [3]. Restate [22] cung cấp cơ chế này, đồng thời quản lý việc thử lại, bộ hẹn giờ bền vững và thực thi tuần tự theo khóa.

Hệ thống áp dụng Restate cho các quy trình nhiều bước như đăng nhập, đăng tin, xử lý đơn COD, phân tích video, nhập tin và chuyển tiếp sự kiện (ADR-0002). Bộ hẹn giờ quản lý các mốc ba ngày để hủy hoặc hoàn tất đơn, đồng thời kiểm tra lại trạng thái trước khi xử lý. Việc lưu thời gian và sử dụng mã bản ghi ổn định giúp tránh tạo dữ liệu trùng khi thực thi lại. Các chức năng đọc dữ liệu và làm mới phiên vẫn hoạt động khi Restate ngừng.

#fig(
  [Khôi phục quy trình theo mô hình thực thi bền vững],
  spacing: (16mm, 24mm),
  naction((0, 0), align(center)[#text("Bước 1: thực hiện") \ Lưu kết quả vào nhật ký], name: <durable-b1>),
  naction((1, 0), align(center)[#text("Bước 2: thực hiện") \ Lưu kết quả vào nhật ký], name: <durable-b2>),
  nt((2, 0), align(center)[Tiến trình dừng \ trước bước 3], name: <durable-loi>),
  naction((0, 1), align(center)[#text("Chạy lại bước 1") \ Dùng kết quả đã lưu], name: <durable-r1>),
  naction((1, 1), align(center)[#text("Chạy lại bước 2") \ Dùng kết quả đã lưu], name: <durable-r2>),
  naction((2, 1), align(center)[#text("Bước 3: thực hiện") \ Lưu kết quả vào nhật ký], name: <durable-b3>),
  edge(<durable-b1>, <durable-b2>, "-|>"),
  edge(<durable-b2>, <durable-loi>, "-|>"),
  edge(<durable-loi>, <durable-r1>, "-|>", box(fill: white, inset: (x: 3pt, y: 2pt), rel[thực thi lại quy trình]), label-side: right, stroke: (dash: "dashed")),
  edge(<durable-r1>, <durable-r2>, "-|>", rel[đọc nhật ký], stroke: (dash: "dashed")),
  edge(<durable-r2>, <durable-b3>, "-|>", rel[tiếp tục bước chưa hoàn tất]),
) <c2-durable>


=== WebSocket và Server-Sent Events

WebSocket: Là giao thức duy trì kết nối hai chiều giữa ứng dụng khách và máy chủ sau bước nâng cấp kết nối HTTP. Hai bên có thể chủ động gửi dữ liệu trên cùng một kết nối, phù hợp với các chức năng cần trao đổi thông tin theo thời gian thực.

  Trong hệ thống, ứng dụng và website sử dụng WebSocket để nhận cập nhật về tin nhắn mới, lượt trả giá và thông báo. Ở chiều ngược lại, ứng dụng gửi trạng thái đang nhập tin nhắn đến máy chủ. Mỗi tài khoản có một nhật ký cập nhật với số thứ tự liên tục, được ghi trong cùng giao dịch cơ sở dữ liệu với thay đổi nghiệp vụ. Khi kết nối bị gián đoạn, ứng dụng gửi số thứ tự cuối đã nhận để máy chủ cung cấp các cập nhật còn thiếu, bảo đảm không mất hoặc trùng cập nhật. Nội dung cập nhật chỉ chứa mã định danh, ứng dụng tải lại dữ liệu qua API để cập nhật màn hình đang hiển thị.

Server-Sent Events (SSE): Là cơ chế truyền dữ liệu một chiều từ máy chủ đến ứng dụng khách thông qua một phản hồi HTTP được duy trì mở. Cơ chế này phù hợp khi chỉ máy chủ cần gửi dữ liệu liên tục, không yêu cầu kênh trao đổi hai chiều như WebSocket. Trình duyệt hỗ trợ tự động kết nối lại khi gián đoạn. Việc tiếp tục từ sự kiện cuối đã nhận cần có mã sự kiện và cơ chế cung cấp lại dữ liệu tương ứng ở máy chủ.

  Trong hệ thống, SSE được sử dụng để hiển thị từng phần kết quả phân tích video thành tin đăng và nội dung trả lời của trợ lý AI trên trang điều hành. Người dùng có thể theo dõi nội dung trong quá trình xử lý thay vì chờ toàn bộ kết quả hoàn tất.

=== LLM, Hybrid Search và Image Search

Tìm kiếm theo từ khóa xếp hạng tài liệu dựa trên tần suất xuất hiện của từ có điều chỉnh theo độ dài tài liệu, tiêu biểu là BM25 [12]. Phương pháp này cho kết quả chính xác với tên riêng và mã máy nhưng có thể bỏ sót khi người dùng diễn đạt bằng những từ khác với nội dung tin đăng. Tìm kiếm ngữ nghĩa bổ sung cho phương pháp này bằng cách biểu diễn truy vấn và tài liệu thành các vector trong cùng một không gian, sau đó tìm các vector gần nhất theo độ tương đồng cosine. Chỉ mục đồ thị HNSW hỗ trợ tìm kiếm gần đúng nhanh trên tập dữ liệu lớn [9].

Tìm kiếm bằng ảnh (Image Search) sử dụng hình ảnh làm đầu vào để truy xuất các tin đăng có nội dung tương đồng. Các mô hình như SigLIP 2 [13] biểu diễn ảnh và văn bản trong cùng một không gian vector, cho phép tìm kiếm bằng ảnh cũng như đối chiếu mô tả ngoại hình với ảnh tin đăng.

Tìm kiếm lai (Hybrid Search) kết hợp các nhánh tìm kiếm nhằm tận dụng khả năng khớp từ khóa và nhận diện sự tương đồng về ngữ nghĩa, hình ảnh. Các nhánh được thực hiện song song, sau đó hợp nhất danh sách kết quả bằng Reciprocal Rank Fusion (RRF) [5]. Với trọng số riêng cho từng nhánh, điểm hợp nhất của tài liệu $d$ được tính như sau:

#math.equation(
  block: true,
  numbering: "(1)",
  $ "RRF"(d) = sum_(i in I(d)) frac(w_i, k + "rank"_i(d)) $,
) <c2-rrf>

Trong đó, $I(d)$ là tập các nhánh tìm kiếm có chứa tài liệu $d$, $w_i$ là trọng số của nhánh thứ $i$, $"rank"_i(d)$ là thứ hạng của tài liệu trong danh sách kết quả của nhánh đó, bắt đầu từ 1. Tham số $k$ điều chỉnh mức chênh lệch đóng góp giữa các thứ hạng. Khi các trọng số đều bằng 1, công thức trở về dạng RRF không trọng số. Do sử dụng thứ hạng thay vì điểm tương đồng trực tiếp, RRF không yêu cầu chuẩn hóa các thang điểm khác nhau giữa các bộ xếp hạng.

Trong hệ thống, tìm kiếm BM25 được thực hiện bằng ParadeDB [20], còn tìm kiếm vector sử dụng pgvector [21]. Cả hai được tích hợp ngay trong PostgreSQL nên tin đăng có thể được tìm thấy ngay khi giao dịch ghi dữ liệu hoàn tất. Vector văn bản được tạo bằng BGE-M3 [4], một mô hình đa ngôn ngữ phù hợp với tiếng Việt. Vector ảnh được tạo bằng SigLIP 2.

Đối với người dùng đã đăng nhập, mô hình ngôn ngữ lớn (LLM) diễn giải câu tìm kiếm theo một cấu trúc cố định. Kết quả gồm các tín hiệu về danh mục, khoảng giá, tình trạng và khu vực, cùng câu viết lại có dấu để tạo vector văn bản và mô tả ngoại hình để tạo vector ảnh. Mỗi tín hiệu được đối chiếu với dữ liệu thực tế rồi hiển thị thành một thẻ điều kiện (chip) mà người dùng có thể tắt. Mô hình chỉ đọc câu tìm kiếm, không thực hiện hành động thay người dùng. Khi mô hình gặp lỗi hoặc phản hồi chậm, hệ thống tìm kiếm bằng BM25 trên nguyên văn nội dung người dùng nhập.

Mọi lời gọi mô hình từ xa đều đi qua cổng AI Bifrost [16]. Cổng này cấp khóa ảo, ngân sách và mô hình dự phòng cho từng thành phần gọi (ADR-0004).

=== Trợ lý AI và môi trường thực thi agent

Agent dựa trên LLM hoạt động theo vòng lặp: mô hình suy luận, lựa chọn công cụ, đọc kết quả rồi quyết định bước tiếp theo cho đến khi có thể trả lời [14]. Khi công cụ có khả năng thay đổi dữ liệu thực tế có thể dẫn đến rủi ro: chỉ dẫn ẩn trong dữ liệu người dùng (prompt injection) khiến mô hình xử lý sai, mô hình thực hiện thao tác không thể đảo ngược và khóa bí mật bị đưa vào ngữ cảnh của mô hình. Các biện pháp giảm thiểu rủi ro thường được sử dụng gồm thực thi lệnh trong môi trường cách ly (sandbox), cấp quyền tối thiểu và yêu cầu con người phê duyệt trước mọi thay đổi.

Trợ lý AI trên trang điều hành tuân thủ các nguyên tắc này (ADR-0003). Vòng lặp của mô hình được thực thi trên den [23], một môi trường thực thi (runtime) riêng trong mạng nội bộ. Mỗi lượt thực thi diễn ra trong một sandbox cách ly, không được truy cập mạng bên ngoài trừ khi quản trị viên cho phép. Runtime không có cơ sở dữ liệu và không lưu giữ khóa bí mật. Mọi lệnh do trợ lý gọi đều được chuyển về máy chủ để thực thi với quyền của nhân viên đã đặt câu hỏi. Một lệnh chỉ được thực thi khi trợ lý được cấp năng lực tương ứng và vai trò của nhân viên cho phép. Mọi thay đổi do trợ lý đề xuất, chẳng hạn tạm khóa tài khoản, đều được chuyển thành yêu cầu phê duyệt. Thao tác chỉ được thực hiện sau khi nhân viên phê duyệt và được ghi vào nhật ký kiểm toán dưới tên người phê duyệt.

== Công nghệ sử dụng

@c2-cong-nghe liệt kê các công nghệ chính theo từng thành phần và vai trò tương ứng trong hệ thống.

#figure(
  table(
    columns: (3.7cm, 1.1fr, 1.8fr),
    align: (left, left, left),
    table.header([Thành phần], [Công nghệ], [Vai trò trong hệ thống]),
    [Backend], [Go, OpenAPI [19]], [Máy chủ tổ chức các module nghiệp vụ, cung cấp API dùng chung cho ứng dụng và đẩy cập nhật thời gian thực qua WebSocket],
    [Cơ sở dữ liệu], [PostgreSQL, ParadeDB, pgvector], [Lưu dữ liệu của các module, thực hiện tìm kiếm từ khóa và ngữ nghĩa ngay trong cơ sở dữ liệu],
    [Thực thi bền vững], [Restate], [Duy trì việc thực thi các quy trình nhiều bước như đơn COD sau sự cố, quản lý thời hạn và chuyển tiếp sự kiện giữa các module],
    [Lưu trữ tệp], [Garage], [Lưu ảnh, video của tin đăng và tệp trên hệ thống],
    [AI Gateway], [Bifrost], [Cung cấp cổng trung gian gọi mô hình ngôn ngữ lớn (LLM), hỗ trợ kiểm soát ngân sách sử dụng và tự động chuyển sang mô hình dự phòng khi mô hình chính gặp sự cố.],
    [Embedding Model], [BGE-M3, SigLIP 2], [Tạo vector từ văn bản và ảnh phục vụ tìm kiếm],
    [Agent Runtime], [den], [Thực thi vòng lặp xử lý của trợ lý AI trong môi trường sandbox, cách ly khỏi dữ liệu và khóa bí mật của hệ thống],
    [Ứng dụng Android], [Kotlin, Jetpack Compose], [Xây dựng ứng dụng cho người mua và người bán theo hướng dẫn kiến trúc Android [15]],
    [Website], [Astro, React], [Hỗ trợ xem tin đăng, tìm kiếm và giao dịch trên trình duyệt],
    [Trang điều hành], [React], [Cung cấp công cụ làm việc cho nhân viên và giao diện trò chuyện với trợ lý AI],
    [Dịch vụ bên ngoài], [Firebase, Đăng nhập Google, GHTK, GHN, SePay, Chợ Tốt], [Xác minh số điện thoại, đăng nhập, gửi thông báo đẩy, vận chuyển, thu phí đẩy tin và nhập tin đăng],
    [Triển khai], [Docker Compose, k3s, Argo CD], [Vận hành toàn bộ hệ thống trên một máy hoặc trên cụm, cập nhật cụm theo GitOps],
    [Giám sát], [OpenTelemetry, Grafana], [Thu thập nhật ký, số liệu và dấu vết, cung cấp bảng giám sát],
  ),
  caption: [Công nghệ sử dụng theo thành phần],
) <c2-cong-nghe>
