#import "../../common/tokens.typ": *

= CƠ SỞ LÝ THUYẾT VÀ CÔNG NGHỆ

== Thương mại điện tử C2C và bài toán niềm tin

Trong thương mại điện tử giữa các cá nhân (C2C), người bán không phải doanh nghiệp mà là một người dùng bình thường, còn nền tảng chỉ đứng giữa để hai bên tìm thấy nhau. Mỗi món do một cá nhân bán là một món cụ thể, nhất là khi hàng đã qua sử dụng, và tình trạng thật của nó chỉ người bán biết. Thông tin giữa hai bên vì vậy không cân xứng: người mua phải quyết định trả tiền dựa trên ảnh và lời mô tả của một người lạ, còn người bán phải gửi hàng cho một người chưa chắc sẽ nhận.

Các nền tảng hiện nay thu hẹp khoảng cách này theo một trong hai cách. Cách thứ nhất là nền tảng giữ tiền: người mua trả cho nền tảng, nền tảng chỉ chuyển cho người bán khi người mua xác nhận hàng đúng, và khi có tranh chấp thì nhân viên của nền tảng phân xử. Cách này cho người mua cảm giác an toàn nhưng đòi hỏi giấy phép trung gian thanh toán, một bộ phận xử lý khiếu nại lớn dần theo số đơn, trong khi người phân xử hiếm khi có căn cứ nào hơn lời kể của hai bên. Cách thứ hai là nền tảng chỉ đăng tin, để hai bên tự thỏa thuận chuyển khoản hoặc gặp mặt; chi phí vận hành thấp nhưng mọi rủi ro dồn về người dùng.

Đề tài dựa trên ba cơ chế được trình bày trong chương này: giao hàng thu tiền hộ có đồng kiểm để người mua chỉ trả tiền sau khi thấy hàng; uy tín gồm các số liệu quan sát được thay cho lời phân xử; và AI hỗ trợ ở những chỗ người dùng tốn công nhất, gồm viết tin đăng, tìm đúng món trong kho tin do người không chuyên viết, nhận ra dấu hiệu lừa đảo trong tin nhắn, và giúp nhân viên tra cứu khi xử lý phiếu hỗ trợ hay báo cáo vi phạm.

== Giao hàng thu tiền hộ có đồng kiểm

Giao hàng thu tiền hộ (COD) là dịch vụ trong đó hãng vận chuyển giao hàng, thu tiền của người nhận rồi chuyển lại cho người gửi theo kỳ đối soát. Đồng kiểm là lựa chọn cho phép người nhận mở gói xem hàng trước khi trả tiền. Nếu hàng không đúng, người nhận từ chối, shipper mang hàng về và hãng tính phí cả chiều đi lẫn chiều về cho người gửi. GHTK và GHN đều cung cấp dịch vụ này và cho phép một ứng dụng thay mặt người gửi tạo, hủy vận đơn, hỏi phí và nhận trạng thái giao hàng [17], [18].

Với bài toán niềm tin, điểm quan trọng của COD đồng kiểm là thời điểm trả tiền được dời tới sau khi người mua đã thấy hàng, và bên cầm tiền trong khoảng giữa là hãng vận chuyển chứ không phải hệ thống. Trong hệ thống, vận đơn được tạo trên tài khoản hãng của chính người bán và đặt chế độ người nhận trả phí vận chuyển. Hình 2.1 tách ba dòng chảy của một giao dịch: hàng đi từ người bán qua hãng tới người mua; tiền đi ngược lại từ người mua qua shipper và hãng về tài khoản ngân hàng của người bán; hệ thống chỉ trao đổi thông tin, gồm lệnh tạo vận đơn và trạng thái hãng báo về. Khi người mua từ chối, hàng quay về người bán và không có khoản tiền nào phải hoàn.

#fig(
  [Dòng hàng, dòng tiền và dòng thông tin của giao dịch COD đồng kiểm],
  spacing: (36mm, 12mm),
  node(enclose: ((0, 0), (2, 0)), text(weight: 700)[Hệ thống: chỉ trao đổi thông tin, không giữ tiền],
    fill: rgb("#E4E4E4"), stroke: 1pt + ink, corner-radius: 5pt, name: <shop>),
  np((0, 2), [Người bán], name: <ban>),
  np((1, 2), [Hãng vận chuyển\ và shipper], name: <hang>),
  np((2, 2), [Người mua], name: <mua>),

  edge((0, 2), (0, 0), "<|-|>", snap-to: (<ban>, <shop>), stroke: (dash: "dashed"),
    label-side: right, text(size: 8.5pt)[đăng tin, tạo đơn;\ trạng thái đơn]),
  edge((1, 2), (1, 0), "<|-|>", snap-to: (<hang>, <shop>), stroke: (dash: "dashed"),
    label-side: right, text(size: 8.5pt)[tạo, hủy vận đơn;\ báo trạng thái]),
  edge((2, 2), (2, 0), "<|-|>", snap-to: (<mua>, <shop>), stroke: (dash: "dashed"),
    label-side: left, text(size: 8.5pt)[tìm hàng, trả giá,\ yêu cầu COD; trạng thái]),

  edge(<ban>, <hang>, "-|>", shift: 5pt, label-side: left, text(size: 8.5pt)[Hàng: giao cho hãng]),
  edge(<hang>, <ban>, "=|>", shift: 5pt, label-side: left,
    text(size: 8.5pt)[Tiền: chuyển tiền hàng\ vào tài khoản người bán]),
  edge(<hang>, <mua>, "-|>", shift: 5pt, label-side: left, text(size: 8.5pt)[Hàng: giao tới cửa,\ mở xem trước]),
  edge(<mua>, <hang>, "=|>", shift: 5pt, label-side: left,
    text(size: 8.5pt)[Tiền: nhận hàng thì trả tiền\ hàng và phí vận chuyển]),
  edge(<mua>, (2, 3.6), (0, 3.6), <ban>, "-|>", stroke: (dash: "dotted"), corner-radius: 4pt,
    label-pos: 0.5, label-side: left,
    box(fill: soft, inset: 2pt, text(size: 8.5pt)[Từ chối nhận: hàng quay về người bán, hãng tính phí hai chiều cho người bán])),
  node((1, 4.5), text(size: 8pt)[Nét liền: hàng · nét đôi: tiền · nét đứt: thông tin · nét chấm: hàng hoàn],
    stroke: none, fill: none),
)

Sau khi người mua đã trả tiền cho shipper thì không còn bên thứ ba nào đang giữ tiền để hoàn lại. Rủi ro còn sót là lỗi không thấy được khi xem tại cửa. Hai bên tự trao đổi về phần này trong cuộc trò chuyện, và đánh giá sau đơn ghi lại kết quả cho người mua sau đọc.

== Uy tín dựa trên số liệu quan sát được

Hệ thống uy tín thay câu hỏi khó trả lời "lần này ai đúng" bằng câu hỏi dễ hơn "người này thường cư xử ra sao". Đánh giá sao sau giao dịch là dạng phổ biến nhất nhưng có hai nhược điểm: người dùng hiếm khi chấm dưới mức tối đa vì ngại bị đánh giá trả đũa, và một tài khoản mới chưa có lịch sử thì không mang thông tin gì.

Hệ thống xử lý nhược điểm thứ nhất bằng đánh giá hai chiều ẩn: người mua và người bán đánh giá nhau sau mỗi đơn hoàn tất hoặc giao không thành, nhưng mỗi đánh giá chỉ hiện khi bên kia cũng đã đánh giá hoặc sau 7 ngày kể từ khi đơn đóng, nên không ai viết theo số sao của người kia. Người viết chỉ sửa được khi đánh giá còn ẩn; người được đánh giá trả lời được một lần, rồi đánh giá khóa lại. Đơn mà hãng làm mất hàng không mở đánh giá, vì lỗi không thuộc bên nào. Với nhược điểm thứ hai, hệ thống dùng thêm các số liệu do hành vi sinh ra: số món đã bán, thời gian người bán thường trả lời tin nhắn, số điện thoại đã xác minh, và với người mua là số đơn COD giao không thành trong 90 ngày theo báo cáo của hãng vận chuyển. Ba số liệu đầu hiện công khai trên tin đăng và trang người bán; tỉ lệ trả lời và số đơn giao không thành chỉ chủ tài khoản thấy trong mục "Uy tín của bạn".

Một lần giao không thành đơn lẻ không nói lên điều gì, vì hàng có thể sai thật; một tỉ lệ cao trên nhiều đơn thì có. Vì vậy các số liệu được hiện kèm số đơn hay số cuộc trò chuyện làm mẫu: tỉ lệ trả lời trong 24 giờ chỉ tính khi có từ 5 cuộc trò chuyện trong 90 ngày, thời gian trả lời chỉ hiện khi có từ 5 lần trả lời trong 30 ngày, và đơn bị hãng làm mất hàng không tính là giao không thành. Hệ thống không quy đổi các số liệu thành một điểm tổng hay một bậc: một con số tổng hợp cần một bảng cộng trừ do hệ thống tự đặt, người dùng khó kiểm lại, còn số liệu gốc thì ai cũng hiểu. Hạn mức (3 đơn COD đang mở, 20 tin đang bán) như nhau cho mọi tài khoản và không mua được bằng gói trả phí, vì nếu mua được thì con số không còn phản ánh hành vi.

== Tìm kiếm ngữ nghĩa và tìm kiếm lai

Tin đăng do người không chuyên viết: cùng một món có thể được ghi "ip 13 zin", "iPhone 13 cũ" hay "điện thoại Apple". Tìm kiếm theo từ khóa dùng hàm xếp hạng BM25 [12], cho điểm một tin theo số lần từ của câu tìm xuất hiện trong tin và độ hiếm của từ đó; nó tốt với tên riêng và mã model nhưng không hiểu "đồ tặng sinh nhật" và "quà" là gần nhau. Phần mở rộng pg_search của ParadeDB [20] đặt chỉ mục BM25 ngay trong PostgreSQL, cập nhật cùng giao dịch ghi tin. Khách chưa đăng nhập chỉ được tìm theo từ khóa trên câu gốc; các nhánh dưới đây dành cho người đã đăng nhập.

Tìm kiếm ngữ nghĩa biểu diễn mỗi đoạn văn bản thành một vector nhúng sao cho các câu cùng nghĩa có vector gần nhau, rồi trả về những tin gần câu tìm nhất. Mô hình BGE-M3 [4] cho vector 1024 chiều và hiểu được tiếng Việt viết tự do; hệ thống gọi mô hình này qua cổng mô hình ngôn ngữ ở mục sau. Ảnh được nhúng bằng mô hình SigLIP 2 [13], chạy ngay trên máy chủ của hệ thống, đưa ảnh và câu chữ vào cùng một không gian vector, nhờ đó người mua tìm được bằng một tấm ảnh chụp món đồ, và hai tin có ảnh giống nhau được xem là tương tự. Để không phải so câu tìm với mọi tin, chỉ mục HNSW [9] tìm lân cận gần đúng với số phép so sánh nhỏ hơn nhiều; phần mở rộng pgvector [21] đặt chỉ mục này trong PostgreSQL, cạnh các bộ lọc giá, danh mục và vị trí.

Các cách tìm trên cho các danh sách xếp hạng với thang điểm khác nhau, không cộng trực tiếp được. Reciprocal Rank Fusion [5] chỉ dùng thứ hạng: một tin được cộng điểm theo nghịch đảo thứ hạng của nó trong từng danh sách, theo công thức (2.1):

#[
  #set math.equation(numbering: n => "(2." + str(n) + ")", block: true)
  $ "RRF"(d) = sum_(i) w_i / (k + r_i (d)) $
]

trong đó $r_i (d)$ là thứ hạng của tin $d$ trong danh sách thứ $i$, $w_i$ là trọng số của danh sách và $k$ là hằng số làm mượt, hệ thống dùng $k = 60$. Tin không có trong một danh sách thì không nhận điểm từ danh sách đó. Hằng số $k$ làm giảm chênh lệch giữa hạng 1 và hạng 2, nên một tin đứng khá cao ở nhiều danh sách thường vượt một tin chỉ đứng đầu ở một danh sách.


== Mô hình ngôn ngữ lớn trong hệ thống

Mô hình ngôn ngữ lớn (LLM) hiểu được câu chữ tự do nhưng có thể trả lời sai, chậm hoặc tự thêm điều người dùng không nói. Hệ thống dùng LLM theo cách giới hạn được các rủi ro đó: mô hình chỉ trả về dữ liệu theo một lược đồ cố định, hệ thống kiểm từng giá trị với dữ liệu thật trước khi dùng, và quyết định cuối thuộc về người dùng hoặc nhân viên.

Với câu tìm như "xe đạp cho bé 6 tuổi, tầm 500 nghìn, gần đây thôi", mô hình đọc câu một lần và trả về các điều kiện ưu tiên: cụm từ cần khớp, danh mục, khoảng giá, tình trạng, nơi bán, độ gần, độ mới. Mô hình không đặt trọng số; danh mục, tỉnh, xã mà mô hình nêu phải khớp một dòng có thật, không khớp thì bị bỏ. Câu gốc luôn được giữ làm một cụm từ tìm, nên khi mô hình lỗi hoặc quá 4 giây, kết quả bằng kết quả tìm theo câu gốc. Mỗi điều kiện hiện thành một chip người mua tắt được, và cách đọc một câu được lưu lại 7 ngày nên câu tìm lặp lại không gọi mô hình lần nữa.

Với tin đăng, người bán quay một đoạn video ngắn hoặc chụp một ảnh món hàng. Từ video, hệ thống chọn tối đa 8 khung hình rõ nhất và, khi điện thoại chưa tự chép lời, chuyển lời nói tiếng Việt thành văn bản bằng mô hình nhận dạng tiếng nói chạy trên máy chủ của hệ thống. Mô hình ngôn ngữ đọc khung hình và lời nói rồi điền một bản nháp theo lược đồ của tin đăng. Bản nháp không tự đăng: người bán sửa và đăng nó như mọi tin khác, nên một lỗi của mô hình chỉ làm người bán mất thêm vài thao tác sửa.

Với cảnh báo lừa đảo, mô hình làm việc như một bộ phân loại nhiều nhãn: đọc các tin nhắn gần nhất của cuộc trò chuyện và chỉ chọn trong một danh sách mã dấu hiệu cố định do hệ thống định nghĩa. Số điện thoại, số tài khoản, số thẻ, email và đường link được che trước khi mô hình đọc. Vì đầu ra là danh sách mã, các kết quả đã lưu dùng được làm dữ liệu huấn luyện cho một mô hình riêng sau này mà không đổi phần còn lại của hệ thống.

Với nhân viên, hệ thống dùng một trợ lý AI (AI agent): mô hình được gọi lặp lại, mỗi lần chọn một hành động, đọc kết quả rồi quyết định bước tiếp. Vòng lặp ReAct [14] xen kẽ suy luận và hành động theo cách này cho đến khi đủ thông tin để trả lời. Cách làm phổ biến là khai báo cho mô hình một danh sách công cụ và dán nguyên kết quả mỗi lần gọi vào ngữ cảnh; một câu trả lời API lớn khi đó lấp ngữ cảnh bằng dữ liệu mô hình không cần. Hệ thống chạy trợ lý AI trên den, một runtime mã nguồn mở viết bằng Go: mô hình làm việc với một shell trong sandbox bubblewrap không có mạng và không giữ khóa nào, còn các thao tác của trang điều hành hiện thành lệnh `shopnexus`. Mô hình nhờ vậy lọc câu trả lời bằng `jq`, lưu kết quả dài ra tệp rồi tìm trong đó, và nối các lệnh bằng ống. Mỗi lệnh `shopnexus` đi qua một broker bên ngoài sandbox, được kiểm theo lược đồ rồi chuyển về dịch vụ nền, nơi lệnh chạy trên API của trang điều hành với quyền của nhân viên đã hỏi.

Trợ lý AI không tự thay đổi dữ liệu. Một thao tác đọc chạy ngay khi agent có capability tương ứng và vai trò của nhân viên cho phép. Một thao tác thay đổi, như tạm khóa tài khoản hay trả lời phiếu hỗ trợ, trở thành một yêu cầu chờ duyệt trong cuộc trò chuyện; nó chỉ chạy khi một nhân viên bấm duyệt, với quyền của người duyệt, và được ghi vào nhật ký kiểm toán dưới tên người đó. Một chỉ dẫn giấu trong tin nhắn của người dùng vì vậy nhiều nhất chỉ khiến trợ lý AI đề nghị một thay đổi sai, để nhân viên đọc rồi từ chối. Các giới hạn khác đi cùng hướng đó: truy cập internet chỉ có khi quản trị viên bật cho agent, và một địa chỉ ngoài danh sách phải được nhân viên cho phép ngay trong cuộc trò chuyện; khóa bí mật mà nhân viên đưa vào cuộc trò chuyện chỉ đến được các lệnh, mô hình không đọc được giá trị; mỗi lượt có thời hạn, và khi lịch sử dài gần chạm cửa sổ ngữ cảnh, mô hình tóm tắt phần đã qua để các lần gọi sau bắt đầu từ bản tóm tắt.

== Cổng mô hình ngôn ngữ

Các chức năng AI của hệ thống gọi mô hình của nhiều nhà cung cấp, mỗi nhà có địa chỉ, khóa truy cập và cách tính tiền riêng. Cổng mô hình ngôn ngữ (LLM gateway) là một dịch vụ đứng giữa bên gọi và các nhà cung cấp, nhận mọi lời gọi qua một giao diện chung theo chuẩn API của OpenAI. Bên gọi chỉ nêu tên mô hình theo dạng nhà cung cấp/mô hình; địa chỉ và khóa của nhà cung cấp do cổng giữ. Nhờ vậy, đổi mô hình của một chức năng không cần sửa mã bên gọi, và cổng là nơi duy nhất đếm chi phí và chặn lời gọi vượt mức. Các mô hình chạy trên máy chủ của hệ thống (nhận dạng tiếng nói, vector ảnh, cắt khung hình video) không đi qua cổng.

Cổng cấp cho mỗi bên gọi một khóa ảo (virtual key) thay cho khóa thật của nhà cung cấp. Một khóa ảo thuộc về một chức năng AI và chỉ gọi được mô hình chính cùng các mô hình dự phòng của chức năng đó, nên khóa của chức năng tìm kiếm có bị lộ cũng không gọi được mô hình của trợ lý AI. Giá trị khóa do cổng sinh ra; dịch vụ nền đọc lại và chỉ giữ trong bộ nhớ, rồi gửi khóa của trợ lý AI kèm mỗi lượt chạy. Khóa ảo vì thế không nằm trong mã nguồn hay cơ sở dữ liệu, còn khóa của nhà cung cấp không ra khỏi cổng.

Mỗi chức năng AI có một hạn mức chi phí theo tháng, tính bằng USD, và mỗi bên gọi có giới hạn số yêu cầu và số token (đơn vị văn bản mà mô hình xử lý) trong một phút. Chi phí của một lời gọi bằng số token vào và ra nhân với giá của mô hình; giá do dịch vụ nền lưu theo bảng giá niêm yết của nhà cung cấp, nên hạn mức là tiền thật. Khi hạn mức của tháng đã hết, cổng từ chối lời gọi cho tới khi quản trị viên nâng hạn mức hoặc sang tháng mới. Lời gọi vượt giới hạn tần suất cũng bị từ chối, bên gọi chờ rồi gửi lại. Vì hạn mức tách theo chức năng, một chức năng dùng quá mức không làm các chức năng khác ngừng, và chức năng bị từ chối tự lùi về cách làm không cần AI hoặc báo tạm ngừng: tìm kiếm khi đó tìm theo câu gốc, còn lượt của trợ lý AI kết thúc và ô hỏi báo đã hết ngân sách tháng.

Chính sách AI gồm mô hình của từng chức năng, mô hình dự phòng, giá, hạn mức và giới hạn tần suất. Chính sách này nằm trong cơ sở dữ liệu của dịch vụ nền, quản trị viên sửa trên trang điều hành. Sau mỗi lần sửa, và định kỳ 5 phút một lần, dịch vụ nền ghi lại các nhóm, khóa ảo, hạn mức và giá vào cổng qua giao diện quản trị của cổng, và không bên nào khác ghi vào các mục này. Danh sách nhà cung cấp và khóa của họ thuộc cấu hình triển khai: thêm một nhà cung cấp là một thay đổi hạ tầng, không phải một thao tác trên trang điều hành. Mỗi loại dữ liệu chỉ có một nơi ghi, nên cấu hình trên cổng không lệch với cấu hình trên trang điều hành (Hình 2.2).

#fig(
  [Bên gọi, cổng mô hình ngôn ngữ và các nhà cung cấp],
  spacing: (30mm, 12mm),
  np((0, 0), [Dịch vụ nền\ (tìm kiếm, vector văn bản,\ đọc tin, cảnh báo lừa đảo)], name: <nen>),
  np((0, 2), [Runtime trợ lý AI\ (den)], name: <tl>),
  ncore((1, 1), [Cổng Bifrost], name: <cong>),
  np((2, 0), [Nhà cung cấp upstream\ (các mô hình Claude)], name: <up>),
  np((2, 2), [OpenRouter\ (Gemini, BGE-M3)], name: <or>),
  edge(<nen>, <cong>, "-|>", label-pos: 0.45, label-side: right, label-fill: soft, rel[gọi mô hình bằng\ khóa ảo]),
  edge(<tl>, <cong>, "-|>", label-pos: 0.45, label-side: left, label-fill: soft, rel[khóa ảo kèm\ mỗi lượt chạy]),
  edge(<nen>, (1, 0), <cong>, "-|>", stroke: (dash: "dashed"), label-pos: 0.25, label-side: left,
    rel[ghi khóa ảo, hạn mức, giá]),
  edge(<cong>, <up>, "-|>", label-pos: 0.55, label-side: right, label-fill: soft, rel[khóa của\ nhà cung cấp]),
  edge(<cong>, <or>, "-|>", label-pos: 0.55, label-side: left, label-fill: soft, rel[khóa của\ nhà cung cấp]),
)

Hệ thống dùng Bifrost [16], một cổng mã nguồn mở viết bằng Go, thay cho LiteLLM, cổng viết bằng Python mà giai đoạn trước dùng. Trong lần thử ngày 26/11/2026 với phiên bản 2.6.0, Bifrost chạy thành một tệp thực thi duy nhất, dùng 260–440 MiB bộ nhớ và sẵn sàng sau 1–2 giây (khoảng 20 giây ở lần đầu, khi tạo bảng trong cơ sở dữ liệu trống); LiteLLM dùng tới 1 GiB và cần khoảng 45 giây. Một tệp Go đã biên dịch kéo theo ít gói phụ thuộc hơn một ứng dụng Python cài từ kho PyPI, nên ít chỗ hơn cho một gói bị chèn mã độc lọt vào hệ thống. Trên cụm máy chủ chạy song song hai môi trường, phần bộ nhớ tiết kiệm được để dành cho các mô hình ảnh và tiếng nói chạy trong dịch vụ nền.

== Kiến trúc nhiều module và độ tin cậy của quy trình

Kiến trúc microservice chia hệ thống thành các dịch vụ nhỏ theo nghiệp vụ; mỗi dịch vụ giữ dữ liệu riêng và chỉ cho dịch vụ khác dùng qua giao diện đã công bố [10], [11]. Cái giá của cách chia này là mỗi lời gọi giữa hai dịch vụ thành một lời gọi mạng có thể lỗi, và mỗi dịch vụ phải được triển khai, giám sát riêng. Khối nhiều module (modular monolith) giữ nguyên các ranh giới đó trong một chương trình duy nhất: mỗi module giữ bảng của mình, chỉ gọi module khác qua giao diện dịch vụ của module đó, và báo một thay đổi bằng sự kiện mà không cần biết ai phản ứng. Dịch vụ nền của hệ thống gồm 22 module theo nghiệp vụ; chẳng hạn phiên trả giá và đơn COD thuộc module deal, đánh giá và cảnh báo lừa đảo thuộc module trust, nên mỗi quy tắc nghiệp vụ nằm ở đúng một chỗ, và một bài kiểm thử chặn mọi lối tắt giữa các module. Nhóm ba người triển khai và kiểm thử một khối dễ hơn nhiều dịch vụ, mà vẫn tách được một module ra chạy riêng khi cần. Trên cụm máy chủ, chính chương trình đó chạy thêm một bản chỉ phục vụ module ai, để bộ nhớ và thời gian nạp các mô hình không ảnh hưởng tới bản phục vụ API.

Khi một thao tác gồm nhiều bước chạm tới hệ thống ngoài, sự cố máy chủ giữa chừng có thể để lại dữ liệu dở dang. Chẳng hạn, khi người bán gửi hàng, hệ thống lần lượt giữ tin cho người mua này, tạo vận đơn trên tài khoản hãng của người bán, lưu đơn, rồi hủy các yêu cầu COD khác trên tin. Cách truyền thống là viết kèm mỗi bước một thao tác bù trừ để hoàn tác [6]. Hệ thống dùng Restate [22], một dịch vụ thực thi bền [3]: mỗi bước đã xong được ghi lại, nên sau sự cố quy trình chạy tiếp từ bước dang dở và không tạo vận đơn thứ hai. Các thao tác ghi cũng được thiết kế để một yêu cầu gửi lặp cho cùng kết quả như gửi một lần [7]. Sự kiện giữa các module được ghi vào một bảng trong cùng giao dịch với thay đổi dữ liệu (mẫu transactional outbox), rồi Restate chuyển từng sự kiện tới các module nhận, nên sự kiện không bị mất khi có sự cố [8].

Ứng dụng Android viết bằng Jetpack Compose theo hướng dẫn kiến trúc của Android [15]: mỗi màn hình hiển thị một trạng thái do tầng xử lý giữ, thao tác của người dùng được gửi ngược về tầng đó, nên trạng thái chỉ đổi ở một nơi và dễ kiểm thử. Website dựng trang ở phía máy chủ và đứng giữa trình duyệt với dịch vụ nền: mã phiên nằm trong cookie mà mã chạy trên trình duyệt không đọc được. Trang điều hành của nhân viên là một ứng dụng web riêng, gọi cùng dịch vụ nền qua nhóm API dành cho nhân viên. Cả ba ứng dụng dùng chung một API HTTP mô tả bằng OpenAPI; ứng dụng và website nhận tin nhắn mới, bước của phiên trả giá và thông báo tức thời qua một kết nối WebSocket, còn trang điều hành nhận diễn biến từng lượt của trợ lý AI qua Server-Sent Events.

== Công nghệ sử dụng

Bảng 2.1 liệt kê các công nghệ chính, vai trò của từng công nghệ trong hệ thống và lý do chọn.

#figure(
  kind: table,
  caption: [Công nghệ sử dụng trong hệ thống],
  table(
    columns: (0.9fr, 1.3fr, 2fr, 2fr),
    align: left + top,
    table.header([*Nhóm*], [*Công nghệ*], [*Vai trò trong hệ thống*], [*Lý do sử dụng*]),
    [Dịch vụ nền], [Go 1.27], [Xây dựng API, xử lý nghiệp vụ của 22 module trong một chương trình; cùng chương trình chạy riêng một bản cho các mô hình tự vận hành.], [Xử lý đồng thời tốt, biên dịch thành một tệp thực thi, khởi động nhanh và dễ đóng gói.],
    [Cơ sở dữ liệu], [PostgreSQL 18 (ảnh ParadeDB 0.26.4), CloudNativePG], [Lưu dữ liệu nghiệp vụ, sự kiện chờ gửi và vector của tin đăng; CloudNativePG vận hành cụm PostgreSQL trên Kubernetes.], [Giao dịch ACID, ràng buộc dữ liệu và mở rộng được bằng các phần mở rộng.],
    [Tìm kiếm], [ParadeDB (`pg_search`), pgvector], [Tìm theo từ khóa bằng BM25 và tìm lân cận vector (HNSW) cho tìm kiếm ngữ nghĩa, tìm bằng ảnh.], [Từ khóa và vector nằm trong cùng PostgreSQL, không phải đồng bộ sang một hệ tìm kiếm riêng.],
    [Thực thi bền], [Restate 1.8, Go SDK 1.1], [Điều phối quy trình nhiều bước, chuyển sự kiện giữa các module, chạy hẹn giờ và việc định kỳ.], [Quy trình chạy tiếp sau sự cố mà không lặp vận đơn, tin nhắn hay thông báo; kết hợp khóa chống trùng.],
    [Lưu trữ đối tượng], [Garage 2.6, imgproxy 4], [Lưu ảnh, video, tệp và không gian làm việc của trợ lý AI qua API S3; imgproxy đổi cỡ ảnh cho website.], [Tách tệp khỏi cơ sở dữ liệu; Garage nhẹ khi không tải, tương thích các thư viện S3.],
    [Ứng dụng di động], [Kotlin 2.4, Jetpack Compose, Material 3, Hilt, Ktor, CameraX], [Ứng dụng Android cho người mua và người bán: giao diện, quay video đăng tin, gọi API và kết nối WebSocket.], [Giao diện khai báo theo chuẩn Android; Hilt tổ chức phụ thuộc và giúp kiểm thử.],
    [Website], [Astro 7, React 19, Tailwind CSS 4], [Dựng trang phía máy chủ cho người mua và người bán, đứng giữa trình duyệt và dịch vụ nền.], [Trang tải nhanh và được công cụ tìm kiếm đọc; giữ phiên trong cookie HttpOnly.],
    [Trang điều hành], [React 19, Vite 8, TanStack Query 5], [Giao diện cho điều phối viên và quản trị viên: phiếu hỗ trợ, báo cáo, cài đặt AI và trò chuyện với trợ lý AI.], [Tách giao diện vận hành khỏi website người dùng; quản lý dữ liệu lấy từ API gọn.],
    [Trợ lý AI], [den 0.2 (Go, bubblewrap)], [Runtime chạy vòng lặp mô hình và các lệnh của mô hình trong sandbox; mỗi lệnh `shopnexus` đi qua dịch vụ nền.], [Không giữ khóa hay cơ sở dữ liệu; mọi thay đổi chờ nhân viên duyệt; dịch vụ nền dùng chung thư viện Go của den.],
    [Cổng mô hình], [Bifrost 2.6], [Nhận mọi lời gọi mô hình từ xa, cấp khóa ảo cho từng bên gọi, đếm chi phí, chặn vượt hạn mức.], [Một tệp Go nhẹ, khởi động nhanh; mỗi chức năng AI có hạn mức chi phí theo tháng.],
    [Mô hình ngôn ngữ], [Claude (Sonnet, Haiku), Gemini 2.5 Flash qua OpenRouter], [Trợ lý AI, đọc tin đăng, cảnh báo lừa đảo và đọc câu tìm.], [Mỗi chức năng một mô hình hợp chi phí và độ khó; đổi mô hình trên trang điều hành.],
    [Vector văn bản], [BGE-M3 qua OpenRouter], [Nhúng tin đăng và câu tìm thành vector 1024 chiều.], [Đa ngôn ngữ, hiểu tiếng Việt viết tự do.],
    [Vector ảnh], [SigLIP 2, ONNX Runtime], [Nhúng ảnh tin đăng và ảnh tìm kiếm cùng không gian với câu chữ.], [Tìm bằng ảnh và tìm tin tương tự; chạy trên CPU của máy chủ.],
    [Nhận dạng tiếng nói], [Gipformer 1.5, sherpa-onnx], [Chép lời nói tiếng Việt trong video đăng tin.], [Mô hình cho tiếng Việt, chạy trên máy chủ, không tốn phí theo lượt.],
    [Xác thực], [Firebase Authentication, Google Credential Manager], [Xác minh số điện thoại, đăng nhập bằng tài khoản Google; mã đăng nhập qua email do dịch vụ nền gửi.], [Dùng dịch vụ xác minh có sẵn, phiên đăng nhập vẫn do dịch vụ nền quản lý.],
    [Thông báo], [Firebase Cloud Messaging, Resend], [Đẩy thông báo tới điện thoại và trình duyệt; gửi email mã đăng nhập, thông báo về đơn và tài khoản.], [Kênh thông báo ngoài ứng dụng, bổ sung cho danh sách thông báo trong ứng dụng.],
    [Vận chuyển], [API GHTK [18], GHN [17]], [Liên kết tài khoản hãng của người bán, báo phí, tạo, hủy vận đơn và nhận trạng thái giao hàng.], [Giao hàng và thu hộ trên tài khoản của chính người bán; hệ thống không giữ tiền hàng.],
    [Thanh toán], [VNPay], [Nhận tiền người bán trả cho gói đẩy tin; bản giả ký như VNPay dùng ở môi trường phát triển và kiểm thử.], [Khoản tiền duy nhất nền tảng thu; mỗi lần mua một lần thanh toán, không ví, không hoàn tiền.],
    [Đặc tả API], [OpenAPI 3.2 [19]], [Mô tả các điểm cuối, dữ liệu và cơ chế bảo mật; sinh mã gọi API cho ứng dụng và website.], [Một hợp đồng chung cho dịch vụ nền, ba ứng dụng và kiểm thử.],
    [Triển khai], [Docker Compose, Kubernetes (k3s), Argo CD, Sealed Secrets], [Compose chạy toàn bộ hệ thống trên máy phát triển; cụm Kubernetes chạy hai môi trường thử và chính thức.], [Hai cách chạy dùng chung cấu hình; Argo CD đồng bộ cụm theo kho mã (GitOps).],
    [Quan trắc], [OpenTelemetry, Grafana LGTM (Loki, Tempo, Prometheus)], [Thu nhật ký, dấu vết và số liệu của dịch vụ nền và runtime trợ lý AI; cảnh báo sự cố.], [Truy vết một yêu cầu qua các thành phần, đo thời gian phản hồi và tìm nguyên nhân lỗi.],
  ),
)
