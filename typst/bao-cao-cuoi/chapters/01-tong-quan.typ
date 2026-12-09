#import "../../common/tokens.typ": *

= TỔNG QUAN

== Bối cảnh và vấn đề

Mua bán giữa các cá nhân tại Việt Nam diễn ra chủ yếu trên các trang rao vặt và các nhóm mạng xã hội. Điện thoại, máy tính, xe đạp, đồ gia dụng, mới hay đã dùng, được rao bởi những người bán không chuyên; người mua và người bán thường ở xa nhau và chưa từng giao dịch trước đó. Khác với TMĐT kiểu B2C, mỗi món do một cá nhân rao là một món cụ thể chứ không phải một mã hàng trong kho: tình trạng của nó chỉ người bán biết, và mô tả thường là một đoạn văn tự do không có chuẩn chung.

Trong điều kiện đó, hai bên chỉ có vài cách trả tiền. Chuyển khoản trước đặt toàn bộ rủi ro lên người mua, và đây là kịch bản lừa đảo phổ biến nhất: nhận tiền rồi biến mất. COD tự phát, tức người bán gửi hàng thu hộ qua một hãng vận chuyển, chuyển rủi ro sang người bán: người mua đặt rồi không nhận ("bom hàng"), người bán chịu phí vận chuyển hai chiều mà không có cách nào ghi nhận người mua đó. Việc trả giá diễn ra qua tin nhắn Zalo hoặc Messenger, tách khỏi tin đăng, nên giá đã chốt, địa chỉ nhận hàng và mã vận đơn nằm rải rác ở nhiều nơi và không thể dùng làm căn cứ khi có sự cố.

Ở phía tìm kiếm, người mua phải dịch nhu cầu của mình thành từ khóa và bộ lọc. Một câu như "kiếm gì đó tặng sinh nhật bạn, tầm 500 nghìn, gần đây thôi" không ứng với một từ khóa nào; người mua phải tự chọn danh mục, khoảng giá, khu vực, rồi lặp lại khi kết quả không vừa ý.

Về pháp lý, Luật Bảo vệ quyền lợi người tiêu dùng [1] và Luật Thương mại điện tử [2] đặt ra trách nhiệm cung cấp thông tin trung thực về hàng hóa và trách nhiệm của chủ nền tảng đối với người bán trên nền tảng. Một nền tảng muốn giữ tiền của người mua thì phải trở thành hoặc hợp tác với tổ chức trung gian thanh toán có giấy phép, điều vượt khỏi khả năng của một nhóm sinh viên và cũng không cần thiết cho những món hàng giá vừa phải mà các cá nhân bán cho nhau.

== Khảo sát các giải pháp hiện có

Nhóm khảo sát ba nền tảng có lượng người dùng lớn tại Việt Nam: Chợ Tốt, Facebook Marketplace và Shopee. Bảng 1.1 so sánh chúng với hệ thống của đề tài theo sáu tiêu chí gắn trực tiếp với các vấn đề nêu trên.

#figure(
  kind: table,
  caption: [So sánh các nền tảng theo tiêu chí giao dịch C2C],
  table(
    columns: (1fr, 2cm, 2.3cm, 2cm, 2.6cm),
    align: (left, center, center, center, center),
    table.header([Tiêu chí], [Chợ Tốt], [Facebook Marketplace], [Shopee], [Đề tài]),
    [Nền tảng giữ tiền người mua], [Không], [Không], [Có], [Không],
    [Nền tảng phân xử khiếu nại], [Không], [Không], [Có], [Không],
    [Trả giá trong ứng dụng], [Qua chat], [Qua Messenger], [Hạn chế], [Có, theo luật giá],
    [COD đồng kiểm qua vận đơn đứng tên người bán], [Không], [Không], [Không], [Có (GHTK, GHN)],
    [Tìm bằng câu tự nhiên, bằng ảnh], [Không], [Không], [Có, bằng ảnh], [Có, cả hai],
    [Cảnh báo lừa đảo trong trò chuyện], [Không], [Không], [Không], [Có],
  ),
)

Chợ Tốt và Facebook Marketplace chỉ làm nơi gặp nhau: việc trả tiền, gửi hàng và xử lý sự cố do hai bên tự lo. Shopee bảo vệ người mua bằng cách giữ tiền và phân xử khiếu nại, nhưng mô hình này được thiết kế cho người bán chuyên nghiệp có hàng trong kho, đòi giấy phép thanh toán, đội ngũ xử lý khiếu nại tăng theo số đơn và không hợp với một người chỉ bán một chiếc điện thoại một lần. Đề tài nhắm vào khoảng giữa hai nhóm: một hệ thống không giữ tiền và không phán xử, nhưng đưa toàn bộ giao dịch vào ứng dụng, để mọi dữ kiện quan trọng đều có nguồn quan sát được và hiện thành số liệu uy tín mà người sau đọc được.

== Mô hình nghiệp vụ đề xuất

Mô hình của hệ thống bắt đầu từ hai ràng buộc gốc. Thứ nhất, hệ thống không giữ tiền giao dịch của ai: không ví, không cọc, không thu hộ, không hoàn tiền qua hệ thống. Thứ hai, hệ thống không phán xử từng vụ việc. Hai ràng buộc này loại bỏ yêu cầu giấy phép thanh toán cho tiền hàng và bộ phận xử lý khiếu nại, đồng thời buộc mọi quy tắc còn lại phải dựa trên dữ kiện quan sát được thay vì lời khai của hai bên. Chín nguyên tắc dưới đây được suy ra từ đó.

+ Tin đăng là một món hàng cụ thể với một giá: tiêu đề, danh mục cùng các thông số danh mục đó yêu cầu, mức tình trạng trên thang ba mức Mới, Như mới, Đã dùng, tối đa 10 ảnh và giá niêm yết. Người bán có thể bắt đầu từ một ảnh hoặc một video ngắn: AI viết tiêu đề và mô tả, hệ thống đoán danh mục, còn tình trạng, thông số và giá do người bán điền; ở bước đặt giá, ứng dụng cho xem các món tương tự đã bán với giá bao nhiêu và sau bao lâu. Người bán đã có tin trên Chợ Tốt có thể liên kết trang cá nhân Chợ Tốt một lần để mang tin sang. Tin không có phần khai vết và AI không chỉ ra vết nào trên hàng, vì mỗi người đánh giá vết trên đồ cũ một khác, còn vết do mô hình nêu ra dễ thành cớ để người mua khiếu nại và khiến người bán rời hệ thống. Người mua tự xem tình trạng hàng khi đồng kiểm tại cửa.

+ Chỉ có một đường giao dịch trong ứng dụng là COD đồng kiểm: người mua xem hàng tại cửa rồi mới trả tiền cho shipper. Người bán liên kết một lần tài khoản GHTK hoặc GHN của chính mình. Khi người bán gửi hàng, hệ thống tạo vận đơn trên tài khoản đó và theo dõi bưu kiện qua các cập nhật hãng báo về. Tiền thu hộ do hãng chuyển cho người bán theo điều khoản tài khoản của người bán. Hãng đã kiểm tra danh tính người bán khi mở tài khoản, nên bán hàng trên hệ thống chỉ cần một số điện thoại đã xác minh.

+ Tiền chỉ chảy theo sự kiện quan sát được. Người mua không trả gì trong ứng dụng; vận đơn đặt chế độ người nhận trả phí vận chuyển, và tại cửa người mua trả shipper cả giá hàng lẫn phí vận chuyển. Mọi dữ kiện của đơn COD do hãng báo về nên không ai phải đọc bằng chứng. Các thời hạn chạy tự động: người bán có 3 ngày để gửi hàng, hãng có 3 ngày để lấy hàng, đơn tự hoàn tất 3 ngày sau khi hãng báo đã giao nếu người mua chưa bấm đã nhận, và bưu kiện còn trên đường sau 30 ngày thì được hỏi lại hãng.

+ "Hoàn tiền" thực chất là từ chối nhận. Người mua từ chối tại cửa thì hàng quay về, người mua không mất đồng nào và hãng tính phí vận chuyển hai chiều vào tài khoản người bán. Sau khi đã trả tiền cho shipper thì hệ thống không có cơ chế đòi lại, và ứng dụng nói rõ điều này trước khi người mua trả. Hàng thất lạc sau khi hãng đã lấy là lỗi của hãng: đơn giao không thành nhưng không tính cho bên nào, tin chuyển sang ẩn, và người bán đòi bồi thường với hãng trên tài khoản của mình.

+ Sau khi đơn COD hoàn tất hoặc giao không thành, hai bên đánh giá nhau, mỗi bên một lần; đánh giá được ẩn tới khi cả hai cùng viết hoặc sau 7 ngày, để không bên nào viết để đáp lại bên kia. Hệ thống không có quy trình khiếu nại hay hoàn tiền; mọi thỏa thuận sau khi nhận hàng là việc của hai người. Người mua chưa nhận được hàng mà hãng đã báo giao thì gửi phiếu hỗ trợ "Báo chưa nhận hàng" ngay từ đơn COD.

+ Uy tín là các số liệu quan sát được, không có điểm, bậc hay huy hiệu. Trên tin đăng và trang người bán, ai cũng thấy số sao trung bình khi bán cùng số lượt đánh giá, số món đã bán, thời gian người bán thường trả lời và việc số điện thoại đã xác minh; trang cá nhân thêm số sao khi mua. Màn hình "Uy tín của bạn" cho chính chủ tài khoản xem thêm tỉ lệ trả lời trong 24 giờ và, khi mua, số đơn COD giao không thành trong 90 ngày. Hạn mức như nhau cho mọi tài khoản, 3 đơn COD đang mở khi mua và 20 tin đang có, và không mua thêm được bằng gói trả phí.

+ Rủi ro lừa đảo trong trò chuyện được cảnh báo tự động: sau mỗi tin nhắn, AI đọc tối đa 20 tin nhắn gần nhất, đã che số điện thoại, số tài khoản, email và đường dẫn, rồi hiện cảnh báo dưới tin nhắn của bên kia khi thấy dấu hiệu như đòi đặt cọc trước, rủ chuyển sang ứng dụng khác hay xin mã OTP. Người dùng quyết định bỏ qua cảnh báo, chặn hay báo cáo vi phạm; người bị cảnh báo không thấy cảnh báo đó.

+ Nhân viên chỉ xử lý phiếu hỗ trợ, hàng cấm hoặc hàng giả bị báo cáo, lừa đảo có dấu hiệu tổ chức và yêu cầu hợp lệ của cơ quan có thẩm quyền, nên khối lượng việc không tăng theo số đơn. Không có chế tài tự động: ẩn tin hay tạm khóa tài khoản đều do nhân viên làm. Trợ lý AI trên trang điều hành đọc hồ sơ thay nhân viên và có thể xin một thay đổi, nhưng thay đổi chỉ chạy khi một nhân viên có quyền phê duyệt, và được ghi vào nhật ký kiểm toán dưới tên người đó.

+ Doanh thu đến từ đẩy tin. Người bán trả 15.000 ₫ cho gói 3 ngày hoặc 29.000 ₫ cho gói 7 ngày để đưa tin lên đầu các danh sách xếp theo tin mới mỗi 24 giờ, trả một lần cho mỗi lần mua qua cổng thanh toán VNPay; hệ thống không giữ số dư và không hoàn tiền gói đẩy tin. Hệ thống không thu phí vận chuyển vì vận đơn nằm trên tài khoản của người bán, và không thu phần trăm mỗi đơn vì không chạm vào tiền hàng. Gói người bán theo tháng đã được định giá nhưng chưa làm, và cũng không mua được uy tín hay hạn mức.

Mô hình ở định kỳ 1 còn có một thang điểm 0–1000 với bốn bậc, xác minh danh tính bằng căn cước gắn chip, ghi nhận sự cố có hạn trả lời 3 ngày và chế tài tự động theo tỉ lệ từ chối nhận. Khi chạy thử trên luồng thật ở giai đoạn 2, nhóm bỏ các phần này. Xác minh danh tính được bỏ để giảm độ phức tạp: đơn COD không trả trước, người mua chỉ trả tiền sau khi xem hàng, hãng đã kiểm tra danh tính người bán, và số điện thoại đã xác minh đủ gắn mỗi tài khoản với một người. Số liệu thật dễ kiểm chứng hơn một thang điểm tự đặt luật. Hệ thống không giữ tiền nên ghi nhận sự cố không dẫn tới khoản hoàn nào để theo dõi. Ngưỡng chế tài cần dữ liệu giao dịch thật để đặt, nên trong lúc chờ, số đơn giao không thành được hiện cho chính người mua, còn hạn mức 3 đơn COD đang mở giữ rủi ro phí vận chuyển hai chiều của người bán ở mức nhỏ. Về sau nhóm bỏ thêm hai đường phụ: người bán tự nhập mã vận đơn đã tạo trên ứng dụng của hãng, và AI đọc tin từ đường dẫn Chợ Tốt; vận đơn nay chỉ được tạo qua hệ thống, còn tin Chợ Tốt được mang sang qua trang cá nhân đã liên kết.

== Mục tiêu và phạm vi

Mục tiêu của đồ án là hiện thực trọn mô hình trên thành một hệ thống chạy được: người dùng đăng nhập bằng số điện thoại, email hoặc Google, đăng tin với AI điền giúp, tìm hàng bằng câu tự nhiên hoặc bằng ảnh, trò chuyện và trả giá có cảnh báo lừa đảo, đặt COD và tạo vận đơn GHTK/GHN, nhận hoặc từ chối hàng tại cửa, đánh giá nhau, thấy số liệu uy tín của mình thay đổi theo các sự kiện đó, và trả tiền đẩy tin cho tin của mình. Nhân viên trả lời phiếu hỗ trợ, xử lý báo cáo vi phạm và hỏi trợ lý AI trên trang điều hành. Hệ thống cũng phải đáng tin cậy ở mức vận hành: khi máy chủ gặp sự cố giữa chừng, đơn COD không bị mất, vận đơn không bị tạo hai lần, gói đẩy tin không bị kích hoạt hai lần và người dùng không nhận hai mã OTP cho một yêu cầu.

Phạm vi gồm máy chủ chia theo module nghiệp vụ, ứng dụng Android và website cho người mua và người bán, trang điều hành cho điều phối viên và quản trị viên cùng trợ lý AI của nó, và kết nối với GHTK, GHN, Firebase để xác thực số điện thoại, Google, dịch vụ gửi email, dịch vụ thông báo đẩy, cổng thanh toán VNPay cho đẩy tin, Chợ Tốt để mang tin sang và các nhà cung cấp mô hình AI qua một cổng AI chung. Ngoài phạm vi là thanh toán tạm giữ tiền hàng, ứng dụng iOS, giao hàng quốc tế, gian hàng doanh nghiệp theo mô hình B2C, gọi thoại giữa hai bên, và việc ký hợp đồng đối tác với hãng vận chuyển và cổng thanh toán. Phần vận chuyển và phần thanh toán được viết theo tài liệu API công khai của GHTK, GHN và VNPay, và được kiểm thử với các bản giả lập của từng bên.

== Phương pháp thực hiện

Nhóm bắt đầu bằng khảo sát: tìm hiểu cách người dùng đang mua bán với nhau trên các trang rao vặt và mạng xã hội, so sánh các nền tảng ở mục 1.2, và liệt kê các rủi ro mà người mua, người bán thường gặp như chuyển khoản rồi mất tiền, bom hàng, bị dụ đặt cọc hay tranh cãi về tình trạng hàng. Mỗi rủi ro được đối chiếu với một nguyên tắc trong mô hình nghiệp vụ ở mục 1.3.

Từ mô hình đó, nhóm mô hình hóa nghiệp vụ bằng UML. Sơ đồ ca sử dụng xác định ai làm gì trên hệ thống; sơ đồ hoạt động mô tả các quy trình đăng tin, trả giá và giao nhận; sơ đồ trạng thái mô tả vòng đời của tin đăng và đơn COD. Ca sử dụng được đánh mã UC, yêu cầu chức năng FR, quy tắc nghiệp vụ BR, yêu cầu phi chức năng NFR và quyết định kiến trúc ADR, tất cả ghi trong một danh mục yêu cầu duy nhất. Mã trong code, trong kiểm thử, trong đặc tả API và trong tài liệu được một công cụ đối chiếu với danh mục đó, để mỗi quy tắc truy vết được tới ca sử dụng, tới code hiện thực và tới ca kiểm thử tương ứng.

Máy chủ là một khối gồm nhiều module tách biệt: tài khoản, tin đăng, media, khám phá, trò chuyện, giao dịch, vận chuyển, uy tín, hỗ trợ, thông báo, đẩy tin, thanh toán, trợ lý AI của trang điều hành và các module phụ trợ. Mỗi module giữ một nhóm quy tắc và các bảng dữ liệu của riêng mình, và chỉ gọi module khác qua giao diện dịch vụ của module đó, nên khi một quy tắc thay đổi thì chỉ một module phải sửa.

Công việc chia thành ba giai đoạn bốn tuần. Giai đoạn 1 gồm khảo sát, đặc tả, thiết kế tổng thể và nguyên mẫu màn hình. Giai đoạn 2 hoàn thành các quy trình chính trên dữ liệu thật: đăng tin với AI, tìm kiếm, trò chuyện, trả giá, đặt COD, kết nối hãng vận chuyển, đánh giá và uy tín, cùng website và trang điều hành. Giai đoạn 3 hoàn thiện trợ lý AI cho nhân viên, kiểm thử, đo chất lượng tìm kiếm và triển khai. Cuối mỗi giai đoạn nhóm có một phiên bản chạy được để giáo viên hướng dẫn góp ý.

Kiểm thử được thực hiện theo kịch bản nghiệp vụ: mỗi kịch bản đi trọn một quy trình như người bán đăng tin, người mua trả giá, hai bên chốt giá, hãng báo đã giao hoặc người mua từ chối nhận, rồi kiểm tra kết quả mà từng bên nhìn thấy, gồm trạng thái đơn, tin đăng và số liệu uy tín. Kịch bản chạy trên cơ sở dữ liệu Postgres, Restate và kho lưu trữ đối tượng thật, không dùng bản giả trong bộ nhớ, để kết quả phản ánh đúng hành vi khi vận hành; chỉ các dịch vụ bên ngoài như hãng vận chuyển, cổng thanh toán và mô hình AI được thay bằng bản giả lập.
