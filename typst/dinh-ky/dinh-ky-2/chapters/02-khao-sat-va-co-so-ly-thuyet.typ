#import "../../../common/tokens.typ": *

= KHẢO SÁT VÀ CƠ SỞ LÝ THUYẾT
== Khảo sát hiện trạng

=== Các nền tảng mua bán đồ cũ hiện có

- Chợ Tốt: Hệ thống này tổ chức thông tin theo hình thức tin đăng với ảnh, mô tả và các nhóm danh mục. Phạm vi hàng hóa đa dạng, trong đó có những món hàng đã qua sử dụng như đồ điện tử, phương tiện và đồ dùng cá nhân. Cách tổ chức theo danh mục và khu vực giúp người bán giới thiệu món hàng, đồng thời tạo điểm tiếp cận cho người mua có nhu cầu tương ứng.

- Facebook Marketplace: Là 1 dịch vụ được tích hợp vào ứng dụng Facebook cung cấp không gian xem và đăng các món hàng, với thông tin như ảnh, giá và địa điểm. Cho phép khám phá hàng hóa theo danh mục và vị trí địa lý gần với người dùng. Hệ thống này được thiết kế để người mua tương tác trực tiếp với người bán và đề nghị mức giá trực tiếp qua một nền tảng chung, qua đó thể hiện cách tiếp cận kết nối trực tiếp các cá nhân.

// Facebook Marketplace là trường hợp tham khảo cho việc kết hợp tin đăng với trao đổi giữa người mua và người bán. Tuy nhiên, tài liệu giới thiệu không đủ để khẳng định chính sách thanh toán và giao nhận hiện hành tại Việt Nam. Do tính năng có thể khác theo thị trường và thời điểm, phần so sánh chỉ sử dụng các đặc điểm có căn cứ công khai, không mặc định mọi tài khoản đều có cùng chức năng. TODO:. ..

=== So sánh và định hướng của đề tài

Hai nền tảng trên cho thấy tin đăng, phân loại hàng hóa và khả năng kết nối người mua với người bán là những thành phần cơ bản của giao dịch hàng đã qua sử dụng. Hệ thống kế thừa các nhu cầu này, đồng thời lựa chọn phạm vi nghiên cứu tập trung vào sự liên kết giữa các bước giao dịch và khả năng hỗ trợ khai thác thông tin.

#figure(
  table(
    columns: (1fr, 1.6fr, 1.8fr),
    align: left,
    table.header([Tiêu chí], [Đặc điểm tham khảo], [Định hướng của đề tài]),
    [Thông tin món hàng], [Tin đăng có ảnh, mô tả, giá và phân loại hàng hóa.], [Tổ chức dữ liệu tin đăng phù hợp với đặc thù từng món hàng đã qua sử dụng.],
    [Tiếp cận tin đăng], [Khám phá theo danh mục và khu vực; người mua xem thông tin trước khi liên hệ.], [Nghiên cứu tìm kiếm từ khóa kết hợp ngữ nghĩa và diễn giải nhu cầu bằng ngôn ngữ tự nhiên.],
    [Trao đổi và giao dịch], [Kết nối người mua với người bán trong trên cùng một nền tảng.], [Hỗ trợ kết nối, giao tiếp, trả giá, đặt hàng, vận chuyển, đánh giá và xử lý phiếu hỗ trợ trong một quy trình xuyên suốt, được tích hợp trên cùng một hệ thống.],
    [Thông tin sau giao dịch], [ Đánh giá người bán và lịch sử giao dịch là cơ sở để người mua tham khảo trước khi quyết định mua hàng.], [Gắn đánh giá và thông tin uy tín với lịch sử giao dịch của hệ thống.],
    [Hỗ trợ sử dụng và vận hành], [Tài liệu công khai chưa đủ để đánh giá công cụ nội bộ của các nền tảng.], [Nghiên cứu trợ lý AI (AI agent), LLM để hỗ trợ nhân viên và người dùng tìm kiếm bằng ngôn ngữ tự nhiên.],
  ),
  caption: [Đối chiếu các đặc điểm tham khảo và định hướng của hệ thống],
)

== Mô hình nghiệp vụ

=== Mô hình C2C

C2C (Consumer to Consumer) là mô hình giao dịch giữa các cá nhân thông qua một nền tảng trung gian. Người bán cung cấp thông tin món hàng và tiếp nhận đề nghị mua; người mua tìm kiếm, trao đổi và quyết định giao dịch. Khác với mô hình doanh nghiệp bán hàng cho người tiêu dùng, nguồn hàng trong C2C đến từ nhiều cá nhân, có mức độ chuẩn hóa thông tin và tần suất bán khác nhau. Một người có thể đồng thời mua và bán mà không cần hai loại tài khoản riêng.

Đối với hàng đã qua sử dụng, mỗi món hàng thường có đặc điểm riêng về tình trạng, phụ kiện và lịch sử sử dụng. Tin đăng vì vậy cần thể hiện không chỉ tên và giá mà còn ảnh, mô tả và thông số liên quan. Quy trình mua bán cũng có thể bao gồm bước hỏi thêm thông tin và trả giá trước khi đặt hàng. Hệ thống cần liên kết phiên trao đổi với tin đăng và đơn để các bên theo dõi được nội dung đã thỏa thuận.

Trong hệ thống, tin đăng, phiên trả giá và đơn COD được xem là các đối tượng có vòng đời riêng. Việc đồng ý một mức giá chưa đồng nghĩa với giữ hàng cho người mua. Khi nhiều người quan tâm đến cùng một món hàng, hệ thống cần kiểm soát thời điểm giữ tin và xử lý các yêu cầu cạnh tranh để tránh đưa cùng một món hàng vào nhiều giao dịch giao nhận đồng thời. Sự phân biệt này là cơ sở thiết kế trạng thái và kiểm soát thao tác đồng thời trong các chương sau.

=== Giao hàng thu tiền hộ và đồng kiểm

Giao hàng thu tiền hộ (Cash on Delivery - COD) là hình thức hãng vận chuyển thu tiền của người nhận khi giao hàng, sau đó đối soát và chuyển tiền theo thỏa thuận dịch vụ với người gửi. COD liên quan đến cả luồng giao nhận và luồng thu hộ; trạng thái giao thành công cần được phân biệt với thời điểm tiền được đối soát về tài khoản người bán.

Đồng kiểm là việc kiểm tra hàng khi nhận, trước khi quyết định thanh toán, trong phạm vi chính sách của hãng vận chuyển. Nội dung được kiểm tra, khả năng mở kiện hoặc thử hàng phụ thuộc vào loại hàng và cấu hình dịch vụ. Do đó, không thể mặc định rằng đồng kiểm cho phép kiểm tra đầy đủ mọi chức năng hoặc loại bỏ hoàn toàn rủi ro của hàng đã qua sử dụng.

Luồng nghiệp vụ cơ bản gồm xác nhận thông tin người nhận, tạo đơn, tạo vận đơn, bàn giao cho hãng vận chuyển, theo dõi quá trình giao hàng và ghi nhận kết quả. Các thao tác vận chuyển gắn với tài khoản bên thứ 3 của người bán; tiền thu hộ được hãng chuyển trực tiếp về người bán theo thỏa thuận tương ứng. Khi tích hợp API, hệ thống cần đối chiếu mã vận đơn, lưu thông tin liên kết và quy đổi trạng thái của từng hãng về trạng thái nghiệp vụ thống nhất.

=== Cơ chế uy tín và đánh giá

Trong giao dịch C2C, uy tín cung cấp thêm thông tin để cân nhắc trước khi mua bán. Cơ chế đánh giá cho phép người tham gia phản ánh trải nghiệm sau giao dịch, còn lịch sử hoạt động cung cấp các dấu hiệu như số giao dịch, mức độ phản hồi và tình trạng giao nhận giúp người mua có cái nhìn khách quan hơn trong giao dịch.

Đánh giá cần tham chiếu với giao dịch đủ điều kiện để hạn chế đánh giá không có căn cứ. Hệ thống cũng cần quy định người được đánh giá, thời điểm hiển thị, khả năng trả lời và giới hạn chỉnh sửa.

=== Mô tả tổng quan hệ thống

Hệ thống thương mại điện tử phục vụ mua bán hàng đã qua sử dụng giữa các cá nhân. Người dùng có thể đăng tin bán hàng kèm ảnh, mô tả và giá; tìm kiếm tin đăng theo danh mục, tình trạng, mức giá và khu vực; trao đổi, trả giá, tạo đơn COD và theo dõi giao nhận. Hệ thống ứng dụng tìm kiếm thông minh bằng LLM để hỗ trợ tìm kiếm bằng ngôn ngữ tự nhiên, đồng thời cung cấp trợ lý AI hỗ trợ nhân viên tra cứu và tổng hợp thông tin khi xử lý yêu cầu.

Hệ thống phân quyền cho ba nhóm: Quản trị viên, điều phối viên và người dùng. Người dùng có thể vừa là người mua và vừa là người bán, quản lý tin đăng, trao đổi, theo dõi đơn COD, đánh giá sau giao dịch và gửi phiếu hỗ trợ. Điều phối viên tiếp nhận phiếu hỗ trợ, xử lý báo cáo vi phạm, quản lý nội dung và tạm khóa hoặc mở khóa tài khoản theo quyền được cấp. Quản trị viên có các quyền của điều phối viên, đồng thời quản lý tài khoản điều phối viên và tra cứu nhật ký kiểm toán. Tài khoản nhân viên được tách biệt với tài khoản mua bán thông thường.

Trong khuôn khổ đề tài, nhóm tập trung thực hiện các nhiệm vụ cốt lõi sau:

- Thiết kế dữ liệu lưu trữ tài khoản, tin đăng, ảnh, cuộc trò chuyện, phiên trả giá, đơn COD, vận đơn và đánh giá; xác định trách nhiệm quản lý dữ liệu của từng phân hệ.
- Xây dựng chức năng đăng và quản lý tin, tìm kiếm tin đăng, trò chuyện, trả giá, tạo đơn COD và theo dõi trạng thái giao dịch.
- Tích hợp hãng vận chuyển để hỗ trợ liên kết tài khoản người bán, tra cứu phí, tạo hoặc hủy vận đơn và cập nhật kết quả giao nhận.
- Thiết kế ứng dụng Android và Website cho người mua, người bán và giao diện quản lý riêng trên Website cho điều phối viên, quản trị viên.
- Triển khai xác thực, quản lý phiên và phân quyền, bảo đảm mỗi đối tượng chỉ truy cập dữ liệu và chức năng phù hợp.
- Phát triển tìm kiếm kết hợp từ khóa và ngữ nghĩa, tích hợp LLM để diễn giải truy vấn từ ngôn ngữ tự nhiên thành điều kiện tìm kiếm tin đăng.
- Tích hợp trợ lý AI hỗ trợ nhân viên đọc hồ sơ, tóm tắt vụ việc và đề xuất hướng xử lý có dẫn chiếu dữ liệu. Trợ lý AI chỉ đọc dữ liệu trong phạm vi được cấp; nhân viên phụ trách kiểm tra đề xuất và thực hiện thao tác quản lý.
- Xây dựng API cho các nghiệp vụ, tổ chức các thành phần theo ranh giới trách nhiệm và kiểm thử tính đúng đắn, nhất quán của các luồng xử lý.

== Cơ sở lý thuyết

=== Kiến trúc Microservices và nguyên lý Database-per-Service

Microservices là kiến trúc tổ chức ứng dụng thành các dịch vụ nhỏ, mỗi dịch vụ đảm nhận một nhóm nghiệp vụ riêng và giao tiếp với nhau thông qua các giao diện (API) được xác định rõ. Mỗi dịch vụ có thể được phát triển, triển khai và mở rộng tương đối độc lập. So với kiến trúc nguyên khối (monolithic), cách tổ chức này giúp thay đổi từng chức năng linh hoạt hơn, nhưng đồng thời làm tăng yêu cầu về giao tiếp qua mạng, xử lý lỗi và đồng bộ dữ liệu giữa các dịch vụ.

#figure(
  table(
    columns: (1fr, 1.7fr, 1.7fr),
    align: left,
    table.header([*Tiêu chí*], [*Monolithic*], [*Microservices*]),
    [Tổ chức ứng dụng], [Các phân hệ được tích hợp trong một đơn vị triển khai.], [Các dịch vụ được phân tách theo trách nhiệm nghiệp vụ.],
    [Triển khai], [Mỗi lần cập nhật phải xây dựng và triển khai lại toàn bộ ứng dụng.], [Từng dịch vụ có thể được triển khai độc lập.],
    [Mở rộng], [Nhân bản toàn bộ ứng dụng.], [Có thể mở rộng riêng các dịch vụ có nhu cầu tài nguyên và tải cao.],
    [Giao tiếp], [Gọi trực tiếp trong cùng tiến trình.], [Giao tiếp qua mạng bằng API, RPC hoặc sự kiện, cần xử lý độ trễ và lỗi kết nối.],
    [Quản lý dữ liệu], [Dùng chung một cơ sở dữ liệu, thuận lợi cho các giao dịch cục bộ.], [Mỗi dịch vụ quản lý dữ liệu riêng; nghiệp vụ liên quan đến nhiều dịch vụ khác cần cơ chế đảm bảo tính nhất quán.],
    [Phạm vi ảnh hưởng của lỗi], [Lỗi nghiêm trọng trong tiến trình có thể làm gián đoạn toàn bộ ứng dụng.], [Lỗi có thể được cô lập theo dịch vụ, nhưng vẫn có nguy cơ lan truyền qua các dịch vụ phụ thuộc.],
    [Kiểm thử và vận hành], [Thiết lập đơn giản, nhưng độ phức tạp tăng khi ứng dụng lớn dần.], [Cần kiểm thử tích hợp giữa các dịch vụ, giám sát phân tán và quản lý nhiều đơn vị triển khai.],
  ),
  caption: [So sánh kiến trúc Monolithic và Microservices],
)

Database-per-Service là nguyên lý mỗi dịch vụ sở hữu và quản lý dữ liệu thuộc phạm vi nghiệp vụ của mình. Các dịch vụ khác truy cập thông tin thông qua API, RPC hoặc sự kiện, không đọc hoặc ghi trực tiếp vào các bảng nội bộ của dịch vụ đó. Việc phân tách dữ liệu có thể thực hiện bằng bảng, schema hoặc cơ sở dữ liệu riêng kèm cơ chế phân quyền truy cập phù hợp, và không nhất thiết phải dùng máy chủ vật lý riêng. Nguyên lý này giúp giảm sự phụ thuộc về dữ liệu giữa các dịch vụ, nhưng đặt ra bài toán đảm bảo nhất quán cho các nghiệp vụ liên quan đến nhiều dịch vụ khác.
#pagebreak()
=== Mô hình giao tiếp hướng sự kiện

Trong mô hình hướng sự kiện, một thành phần phát thông báo về thay đổi đã xảy ra, còn các thành phần đăng ký nhận sẽ xử lý theo trách nhiệm của mình. Bên phát không cần biết toàn bộ bên nhận, nhờ đó giảm sự phụ thuộc trực tiếp và cho phép bổ sung các phản ứng mới mà ít ảnh hưởng đến nơi phát sinh thay đổi.

Khác với giao tiếp đồng bộ, nơi bên gọi chờ kết quả trước khi tiếp tục, giao tiếp bất đồng bộ cho phép bên nhận xử lý sau thời điểm sự kiện phát sinh. Sự kiện có thể được chuyển qua event bus hoặc message broker tùy cách triển khai. Thiết kế cần xét đến độ trễ, thứ tự nhận và khả năng giao tiếp lặp lại; bên nhận phải kiểm tra trạng thái phù hợp trước khi thực hiện các hàm nghiệp vụ.
#align(center)[
  #image("../../../common/assets/chuong2-image/event-driven.png", width: 100%)
]
=== Transactional Outbox và tính idempotent

Transactional Outbox là mẫu thiết kế lưu thay đổi nghiệp vụ và sự kiện tương ứng trong cùng một giao dịch cơ sở dữ liệu. Sau khi giao dịch hoàn tất, một tiến trình chuyển tiếp đọc các sự kiện đang chờ và gửi đến bên xử lý. Cách làm này tránh tình huống dữ liệu đã được cập nhật nhưng sự kiện bị mất do lỗi xảy ra giữa hai thao tác ghi và gửi.

Tiến trình chuyển tiếp có thể gửi lại sự kiện nếu chưa xác nhận được kết quả lần gửi trước. Vì vậy, bên nhận cần bảo đảm tính idempotent: xử lý lại cùng một thao tác không tạo thêm tác động ngoài kết quả hợp lệ đã có. Các biện pháp thường dùng gồm định danh yêu cầu hoặc sự kiện, ràng buộc duy nhất và kiểm tra trạng thái trước khi cập nhật. Outbox bảo đảm sự kiện được ghi cùng dữ liệu, còn idempotency giúp xử lý an toàn khi sự kiện hoặc yêu cầu được thực hiện lại.
#pagebreak()
=== Saga Pattern

Saga là mẫu thiết kế tổ chức một quy trình nghiệp vụ thành chuỗi giao dịch cục bộ. Mỗi giao dịch cập nhật dữ liệu trong phạm vi của một thành phần và được commit độc lập. Nếu quy trình không thể tiếp tục, các thao tác bù tương ứng được thực hiện để xử lý tác động của những bước đã hoàn thành theo quy tắc nghiệp vụ.

Saga có hai hình thức phối hợp phổ biến: choreography, trong đó các thành phần phản ứng với sự kiện; và orchestration, trong đó một bộ điều phối quản lý các bước thực hiện. Thao tác bù trừ là một giao dịch nghiệp vụ mới, không phải rollback các giao dịch đã commit và không nhất thiết khôi phục chính xác trạng thái ban đầu. Saga không bảo đảm tính cô lập như một giao dịch ACID duy nhất; vì vậy, hệ thống cần kiểm soát các trạng thái trung gian, đồng thời thiết kế cơ chế chịu lỗi và xử lý bù trừ an toàn.


=== Durable Execution

Durable Execution, hay thực thi bền vững, là cơ chế lưu tiến trình và kết quả các bước để quy trình có thể tiếp tục sau khi ứng dụng bị gián đoạn. Thay vì chạy lại mọi bước xử lý từ đầu, hệ thống sử dụng lịch sử đã ghi nhận để khôi phục trạng thái xử lý và tiếp tục những phần chưa hoàn thành.

Một quy trình cần tách rõ bước tương tác dữ liệu hoặc dịch vụ bên ngoài với phần quyết định nghiệp vụ. Các giá trị như định danh và thời gian phải được quản lý nhất quán khi chạy lại. Durable Execution hỗ trợ phục hồi và thử lại, nhưng không tự làm cho mọi tác động bên ngoài trở thành idempotent. Vì vậy, cơ chế này cần kết hợp với khoá định danh và xử lý bù trừ khi quy trình yêu cầu. Saga mô tả cách phối hợp và bù trừ nghiệp vụ, còn Durable Execution cung cấp cơ chế duy trì việc thực thi qua sự cố.

=== WebSocket và Server-Sent Events

WebSocket là giao thức duy trì kết nối hai chiều giữa ứng dụng khách và máy chủ, cho phép hai bên gửi dữ liệu mà không phải tạo một yêu cầu HTTP mới cho mỗi thông điệp. Đặc điểm này phù hợp với các chức năng như trò chuyện và thông báo thay đổi trạng thái.

Server-Sent Events (SSE) cung cấp luồng sự kiện một chiều từ máy chủ đến ứng dụng khách qua HTTP, phù hợp với việc hiển thị tiến trình hoặc phản hồi được gửi dần.

=== LLM, Hybrid Search và Image Search

Mô hình ngôn ngữ lớn (Large Language Model - LLM) có khả năng xử lý và sinh nội dung ngôn ngữ theo ngữ cảnh đầu vào. Trong tìm kiếm, LLM có thể diễn giải nhu cầu thành câu truy vấn hoặc các điều kiện như danh mục, khoảng giá và tình trạng món hàng, địa danh. Đầu ra cần được kiểm tra với dữ liệu hợp lệ; khi mô hình lỗi, hệ thống có thể sử dụng truy vấn gốc làm phương án dự phòng.

Hybrid Search kết hợp tìm kiếm từ khóa và tìm kiếm ngữ nghĩa. Nhánh từ khóa khai thác sự xuất hiện của từ trong nội dung, có thể xếp hạng bằng BM25; nhánh ngữ nghĩa so sánh các vector embedding của truy vấn và tài liệu. Hai cách tiếp cận bổ sung cho nhau khi người dùng cần khớp chính xác tên món hàng hoặc diễn đạt nhu cầu bằng những từ khác với tin đăng. Kết quả có thể được hợp nhất bằng Reciprocal Rank Fusion (RRF) dựa trên thứ hạng trong từng danh sách kết quả:

$ "RRF"(d) = sum_(i=1)^m frac(1, k + "rank"_i(d)) $


Image Search sử dụng ảnh làm đầu vào để tìm những ảnh hoặc tin đăng có biểu diễn gần nhau. Đề tài sử dụng SigLIP2 cung cấp embedding ảnh và văn bản để hỗ trợ truy xuất giữa các loại dữ liệu. Tùy thiết kế, kết quả từ nhánh ảnh có thể được sử dụng riêng hoặc hợp nhất với các nhánh tìm kiếm khác. Dù truy xuất bằng văn bản hay ảnh, kết quả vẫn cần tuân thủ các điều kiện về trạng thái hiển thị, giá và danh mục.

=== Trợ lý AI và Model Context Protocol

Trợ lý AI kết hợp mô hình ngôn ngữ với công cụ và cơ chế điều phối để thực hiện nhiệm vụ qua nhiều bước. Thay vì chỉ sinh một phản hồi từ đầu vào, trợ lý AI có thể lựa chọn công cụ, truy xuất dữ liệu, xem xét kết quả và tiếp tục xử lý hoặc hỏi lại khi thiếu thông tin. Các kết quả công cụ cung cấp căn cứ để tổng hợp câu trả lời, nhưng vẫn cần được kiểm tra về độ chính xác và mức độ liên quan.

Model Context Protocol (MCP) là giao thức kết nối ứng dụng AI với các công cụ và nguồn dữ liệu thông qua giao diện thống nhất. MCP không tự quyết định quyền truy cập; hệ thống cung cấp công cụ phải xác thực chủ thể và kiểm tra quyền cho từng yêu cầu. Việc giới hạn công cụ ở chế độ chỉ đọc giúp giảm tác động trực tiếp lên dữ liệu, trong khi dẫn nguồn và lưu lịch sử hỗ trợ kiểm tra kết quả.

Khi sử dụng trợ lý AI, cần giới hạn thời gian, số lần gọi mô hình và ngân sách, đồng thời phân biệt nội dung được truy xuất với chỉ dẫn điều khiển. Những đề xuất có ảnh hưởng đến tài khoản hoặc nội dung cần được người có thẩm quyền xem xét trước khi thực hiện. Cách tiếp cận này giữ vai trò của trợ lý AI ở mức hỗ trợ phân tích và tổng hợp, thay vì mặc định giao toàn bộ quyền quyết định cho mô hình.

== Công nghệ sử dụng

#figure(
  kind: table,
  table(
    columns: (0.9fr, 1.3fr, 2fr, 2fr),
    align: left + top,
    table.header([*Nhóm*], [*Công nghệ*], [*Vai trò trong hệ thống*], [*Lý do sử dụng*]),
    [Backend], [Go], [Xây dựng API, xử lý nghiệp vụ và phối hợp giữa các phân hệ.], [Hỗ trợ xử lý đồng thời, biên dịch thành tệp binary thuận tiện cho việc đóng gói dịch vụ.],
    [Cơ sở dữ liệu], [PostgreSQL], [Lưu trữ dữ liệu nghiệp vụ, quản lý giao dịch và kiểm soát truy cập đồng thời.], [Cung cấp giao dịch ACID, ràng buộc dữ liệu và khả năng mở rộng bằng các phần mở rộng.],
    [Tìm kiếm], [ParadeDB (`pg_search`), pgvector], [Tìm kiếm theo từ khóa bằng BM25 và truy vấn vector phục vụ tìm kiếm ngữ nghĩa, hình ảnh.], [Kết hợp tìm kiếm từ khóa và vector trong PostgreSQL, hạn chế nhu cầu đồng bộ sang hệ thống tìm kiếm riêng.],
    [Thực thi bền], [Restate], [Điều phối quy trình nhiều bước, ghi nhận tiến độ, hỗ trợ thử lại và tiếp tục thực thi sau sự cố.], [Phù hợp với các quy trình có thời hạn hoặc tương tác với hệ thống bên ngoài; kết hợp xử lý idempotent để hạn chế tác động trùng lặp.],
    [Lưu trữ đối tượng], [RustFS], [Lưu ảnh, video và cung cấp cơ chế truy cập tệp tương thích S3.], [Tách dữ liệu tệp khỏi cơ sở dữ liệu nghiệp vụ và tận dụng các công cụ tương thích S3.],
    [Ứng dụng di động], [Kotlin, Jetpack Compose, Hilt], [Xây dựng ứng dụng Android cho người mua và người bán; cung cấp giao diện và quản lý phụ thuộc giữa các thành phần.], [Giao diện khai báo theo chuẩn Android, thuận tiện tích hợp chức năng nền tảng; Hilt hỗ trợ tổ chức và kiểm thử các thành phần.],
    [Website], [Astro, React, Tailwind CSS], [Xây dựng website, dựng trang phía máy chủ và cung cấp các thành phần giao diện tương tác.], [Kết hợp dựng trang phía máy chủ với giao diện tương tác; hỗ trợ giữ phiên đăng nhập trong cookie HttpOnly.],
    [Website điều hành], [React, Vite], [Xây dựng giao diện cho nhân viên, truy vấn dữ liệu và cập nhật trạng thái xử lý trên console.], [Tách giao diện vận hành khỏi website người dùng; hỗ trợ tổ chức giao diện và quản lý dữ liệu lấy từ API.],
    [AI Agent], [NestJS, Strands Agents SDK], [Xây dựng dịch vụ trợ lý AI cho nhân viên, điều phối mô hình và các công cụ chỉ đọc để tra cứu, tổng hợp bằng chứng và đề xuất xử lý.], [Tách vòng lặp agent khỏi lõi nghiệp vụ; nhân viên xác nhận và thực hiện các thao tác thay đổi dữ liệu.],
    [AI Gateway], [LiteLLM], [Tập trung các lời gọi mô hình ngôn ngữ, quản lý khóa truy cập và hạn mức chi phí theo chức năng.], [Thống nhất cấu hình truy cập mô hình và kiểm soát ngân sách cho nhiều chức năng AI.],
    [Text Embedding Model], [BGE-M3], [Tạo embedding vector cho văn bản phục vụ tìm kiếm ngữ nghĩa.], [Hỗ trợ biểu diễn ngữ nghĩa đa ngôn ngữ, phù hợp với truy vấn và tin đăng tiếng Việt.],
    [Image Embedding], [SigLIP 2], [Tạo embedding vector cho hình ảnh, phục vụ tìm bằng ảnh và tìm tin tương tự.], [Biểu diễn ảnh và văn bản trong không gian vector chung, hỗ trợ đối chiếu mức độ tương đồng.],
    [Nhận dạng tiếng nói], [Gipformer], [Chuyển lời nói tiếng Việt trong video thành văn bản để hỗ trợ tạo bản nháp tin đăng.], [Bổ sung thông tin từ lời nói bên cạnh các khung hình khi phân tích video đăng tin.],
    [Xác thực], [Firebase Authentication], [Xác minh số điện thoại và hỗ trợ đăng nhập bằng tài khoản Google.], [Sử dụng dịch vụ xác thực cho các phương thức đăng nhập này, kết hợp cơ chế quản lý phiên của backend.],
    [Thông báo đẩy], [Firebase Cloud Messaging], [Gửi thông báo đẩy đến ứng dụng Android khi có cập nhật liên quan đến người dùng.], [Cung cấp kênh thông báo tới thiết bị, bổ sung cho thông báo trong ứng dụng.],
    [Tích hợp vận chuyển], [API GHTK, GHN], [Liên kết tài khoản người bán, tra cứu phí, tạo hoặc hủy vận đơn và tiếp nhận trạng thái giao nhận.], [Hỗ trợ xử lý giao hàng trên tài khoản hãng của người bán, giảm nhập liệu thủ công và phục vụ theo dõi đơn.],
    [Đặc tả API], [OpenAPI], [Mô tả các điểm cuối API, cấu trúc dữ liệu và cơ chế bảo mật; làm căn cứ kiểm tra hợp đồng giao tiếp.], [Thống nhất đặc tả giữa backend, ứng dụng di động, website, trang điều hành và kiểm thử.],
    [Đóng gói và triển khai], [Docker Compose, Kubernetes (k3s), Argo CD], [Tổ chức môi trường phát triển bằng Compose; triển khai trên Kubernetes và đồng bộ cấu hình bằng Argo CD.], [Hỗ trợ tái tạo môi trường phát triển và quản lý cấu hình triển khai theo GitOps.],
    [Quan trắc hệ thống], [OpenTelemetry, Grafana LGTM, Prometheus], [Thu thập và khai thác nhật ký, dấu vết phân tán và số liệu vận hành để theo dõi hệ thống.], [Hỗ trợ truy vết yêu cầu, phân tích thời gian phản hồi và xác định nguyên nhân lỗi giữa các thành phần.],
  ),
  caption: [Các công nghệ sử dụng trong hệ thống],
)
