# 13 · Giao dịch, thử nghiệm và vận hành

[Danh mục](README.md) · [Nghiên cứu](01-phong-nghien-cuu.md) · [Mô phỏng](12-can-bang.md)

## Bản thử bến · điều kiện nhận bàn giao

Đọc [06](06-can-cu.md), [08](dang-lam/08-tham-hiem.md), [09](09-boss.md) và [mô hình số](12-can-bang.md). Chỉ thử trên dữ liệu tạm. Không để người đang chơi phải dừng phiên để kiểm tra tài liệu. Phạm vi đầu tiên gồm một bến mẫu, một rạn, bè và xuồng, sau đó nhân ra 8 vị trí.

### Bằng chứng hiện có

Đã chạy mô hình Python trên máy cục bộ, kiểm tra bố cục giao diện HTML trong Chromium ở 320 × 720, 390 × 844, 844 × 390 và 1280 × 820. Đã bấm qua nâng xuồng, 5 lượt mở sò minh họa, hai lần nghiên cứu hỏng rồi hoàn tất và góp 2 pha cứu hộ. Màn hình ngang đã chỉnh để thấy nút chính mà không cần cuộn. HTML là mô phỏng từng màn với số liệu mẫu riêng, đường mở sò cố ý minh họa chuỗi khó nhất. Dùng Python để kiểm tra xác suất thực của đề xuất.

Chưa chạy ca B01–B12 trên Roblox, chưa đo Terrain, thiết bị thật, lưu hồ sơ hoặc hành vi người dùng. Đợt đo bến ban đầu chỉ truy vấn Edit. Bản tập rạn được bổ sung sau khi đã trở lại Edit. Kiểm tra khoảng trống ở 06 không thay thế bước đi thử.

### Phần đã chạy sau khi bổ sung quái

- Kiểm tra độc lập [Voyage](../../StudioRevision/ReefRun/Voyage.luau) và [bộ ca Luau](../../StudioRevision/ReefRun/verify.luau) trên máy cục bộ và với ModuleScript sao chép trong Studio Edit. Có các ca trúng đơn, né, xung, cạn oxy, hết giờ, mở sò trước bia, đường an toàn, năm mức chuỗi trượt và quét điểm cảnh báo.
- Khởi tạo ViewportFrame tách rời. Đếm 183 đối tượng con ở cảnh mặt biển, 252 ở rạn rồi trở về 183. Đây là kiểm tra dựng và dọn cây đối tượng. Không có phép đo khung hình hay ảnh chụp Play.
- Chạy [bộ giả lập dịch vụ](../../StudioRevision/ReefRun/make_check.py) trong Edit. Giả lập F6, W, E, D, S, quay về và đóng màn hình. Kiểm tra được nhãn oxy 100 giây, cá 1/1 và nhận 1 dấu thử. Các dịch vụ người chơi, sự kiện đầu vào, mạng và đồng hồ là giả. Chưa kiểm tra thao tác bằng bàn phím hoặc điện thoại thật.
- Mã bản tập dùng một chuyến một người, không gọi lưu hồ sơ. Thử dùng lại F6 sẽ tạo lượt mới, giữ số lần mở sò chưa có ngọc trong phiên. Người chơi rời máy chủ mất trạng thái tập. Không có phí, không ghi FishIndex, không sửa dữ liệu mua hàng. Không công nhận kết quả tập trong bản phát hành.

### Ca cần thử bằng người chơi thật trong môi trường cách ly

| Mã | Thao tác | Mong đợi |
|---|---|---|
| Q01 | Dùng F tại trụ của cả hai bờ, Thoát rồi vào lại | Đúng nhà, không trùng prompt, lấy lại điều khiển thường |
| Q02 | Vừa di chuyển vừa giữ E hoặc Q bằng cảm ứng | Điều khiển song song, nhả không kẹt, không kích hoạt thao tác của HUD cũ |
| Q03 | Hai người mở cùng giờ, một người mở sò và một người bị đánh | Trạng thái độc lập, không có quái của người khác |
| Q04 | Tăng trễ mạng, đổi hướng đúng lúc mũ khóa đòn | Dải vẫn chỉ hướng ban đầu, không đổi hướng theo người sau khi báo |
| Q05 | Hồi sinh khi đang lặn, thoát lúc đang trúng | Xóa phiên, trả phím và không có sát thương sau khi trở về |
| Q06 | Nhân vật thật bị đẩy hoặc bị trộm khi đang tập | Xác minh rõ rủi ro và cách báo chủ nhà trước khi triển khai bản có thưởng |

Không chuyển cờ Studio sang phát hành khi còn có thể mở từ xa, bỏ qua hồi lượt, tương tác chồng HUD hoặc người thật chưa được đưa tới vị trí an toàn. Phần hợp đồng sau đây áp dụng cho bản có lưu dữ liệu, không mô tả tính năng đã có của bản tập.

### Ai quyết định?

Máy chủ giữ chủ nhà, mã chuyến, tuyến, thân tàu, pha, thời gian, oxy, phiên bản bố cục, mục tiêu đã xác nhận và khoang. Máy khách dự báo chuyển động và hiển thị HUD. Không nhận trực tiếp số dấu, mảnh, ngọc, công, vị trí đích hay giá từ giao diện. Một tài khoản chỉ có một chuyến hoặc một phiên cứu hộ tại một thời điểm.

| Trạng thái | Điều kiện chuyển | Dữ liệu cần giữ |
|---|---|---|
| Nhà → sẵn sàng | Đúng chủ, không tranh chấp cá, có điểm vào còn trống | Mã chuyến, chế độ, tàu, giờ khởi hành, phiên bản quy tắc |
| Đang đi → neo | Hành trình hợp lệ, đủ gần và chậm | Vùng, phao và giờ neo |
| Neo ↔ lặn | Ở thang, còn thời gian | Oxy, túi đã dùng, danh sách cá, bia riêng |
| Đã mở sò | Chế độ chuẩn, đã đọc bia, kiểm tra một lần | Mã khảo sát, số trượt trước/sau, mảnh, ngọc, thời điểm đủ điều kiện kế |
| Về chủ động | Vượt phao cảng, hoàn thành điều kiện, còn giờ | Ghi dấu, cúp vùng, cá và biên nhận cùng lần |
| Cứu hộ hoặc hết giờ | Hủy phần đang làm, giữ phần đã chốt | Cá khoang đã xác nhận vào nhật ký bến, không ghi dấu |
| Đóng | Dọn tàu, chỗ neo, đối tượng tương tác và kết nối | Không thể phát thưởng từ thông báo cũ |

Mã chuyến khác số thứ tự khảo sát. Khi bỏ một chuyến chưa mở sò, không để hổng số thứ tự khảo sát. Chỉ tăng số này khi chốt. Dùng mã người + mã chuyến + loại hành động để trả lại cùng kết quả nếu mở đồng thời. Đảm bảo một chuyến không thể đổi mã khảo sát để chốt hai lần. Giữ bộ đếm trượt qua ngày UTC và Rebirth. Không đặt lại khi thoát. Chỉ có máy chủ chọn giá trị ngẫu nhiên, không dùng hạt giống từ mô hình thử.

**Mất kết nối.** Lưu ngay mốc nhận cá, mở sò và về bến. Vào lại cùng phiên trong 45 giây được tiếp tục từ phao đã xác minh, giữ hạn 300 giây và không hồi lại vật tư bị dùng. Nếu không còn phiên, đưa về nhà theo luật cứu hộ. Nếu chưa biết đã ghi thành công, khóa lần nhận mới cho đến khi đối soát. Không hồi sinh tại nhà người khác. Không cho Rebirth trong chuyến. Sau khi về, chỉ đặt lại ví và tiền chưa thu theo cơ chế cũ.

### Ma trận thử trong Play

| Mã | Tình huống | Kỳ vọng |
|---|---|---|
| B01 | Đủ 8 bến, từng chủ đi và về, đổi BaseId | Phản chiếu đúng hai bờ, không xuyên biên, không lẫn tàu |
| B02 | R0, Cash 0, bể đầy 8/8 | Vẫn lái, bắt và trưng được cá, thu nhập nhà không đổi vì cá bến |
| B03 | 1 dấu đủ tiền, 2 dấu $499, 2 dấu $500 | Chỉ cuối cùng mở xuồng, giữ 2 dấu, bấm lại không trừ thêm |
| B04 | Liên tục dùng giá trị 99, mở lại cùng mã, hủy giữa các lần | Sau 5 lần hợp lệ đúng 5 mảnh, 1 ngọc, bộ đếm về 0 |
| B05 | Tàu cuối, bình tốt nhất, đã mua Coins | Khảo sát chuẩn vẫn tốc độ 12, oxy 100, cùng xác suất |
| B06 | Hai người cùng sò, cùng lúc mất mạng sau mở | Mỗi người 1 biên nhận, không mất hay nhân phần thưởng |
| B07 | Kẹt hướng, quét xuyên đá, gửi tọa độ phao thẳng từ bến | Cứu được người kẹt, không cấp dấu cho đường đi giả |
| B08 | Hết oxy lúc bắt, hết giờ lúc chạm phao | Máy chủ xét thời hạn trước thao tác trùng thời điểm, giữ kết quả đã chốt |
| B09 | Rời ngay sau khi có ngọc rồi đổi máy chủ | Giữ ngọc, không tạo lượt chuẩn sớm hơn mốc 120 giây |
| B10 | Hai lần gọi khảm cùng một viên ngọc | Mở đúng đèn, chỉ trừ một lần, không cấp vật liệu âm |
| B11 | 1, 4, 8 người cứu hộ, có người bỏ và vào muộn | Mục tiêu từng pha đúng quy tắc, không phát quá 4 công/ngày |
| B12 | Tắt hoạt động khi đang lặn, nhà bị trộm, đăng nhập lại | Dọn chuyến theo cứu hộ, không xóa giao dịch trộm đã chốt hoặc tăng khiên |

Mở riêng từng phần theo thứ tự bến, khảo sát, nâng tàu, phòng, boss. Nếu sai ví hoặc nhân thưởng, ngừng nhận chuyến mới, giữ đường về và quyền nhận đã chốt. Khi thử trải nghiệm, ghi tỷ lệ tự đi lần hai, phút tới dấu thứ hai, số lượt trước ngọc đầu và tỷ lệ cần cứu hộ. Nếu dưới 80% người mới tới được sò, xem lại video đường đi và vị trí bia trước khi tăng thưởng. Mốc 80% chỉ là ngưỡng đề xuất cho thử nghiệm.

## Phạm vi và điểm tích hợp

Các tên dưới đây là điểm đọc trong Studio, chưa sửa mã. Phần mở rộng nên thêm dịch vụ theo trách nhiệm, sử dụng một nơi duy nhất để cập nhật số dư. Không thay toàn bộ MainServer hay ghi đè tài sản cá của nhóm.

| Điểm đang có | Thay đổi đề xuất | Rủi ro cần chứng minh |
|---|---|---|
| MainServer, DataManager.Grant và ProcessReceipt | Nhận lệnh, đưa giao dịch theo người chơi vào hàng đợi | Biên nhận Robux đến cùng lúc với Rebirth |
| DataManager.Load, Save, Unload | Giá trị mặc định, kiểm tra phiên bản, khóa phiên và lưu biên nhận | Ghi đè dữ liệu cũ hoặc máy chủ thứ hai cùng mở |
| BaseManager, CarryFish, StealManager | Định danh cá, thu tiền, ghi sự kiện giao cá thật | Nhân tiền khi nhấc bục hoặc đổi chủ |
| ProgressionManager, RebirthConfig | Báo giá theo mốc, định tuyến nâng cấp và chặn tranh chấp | Tái sinh giữa lúc xác nhận |
| UIController, Screens, IndexGrid | Xem trước, nút xác nhận và lịch sử | Bấm hai lần, màn nhỏ, số lớn |
| TideEvents, MutationConfig | Đọc lịch hiện có, khóa trạng thái mỗi phiên | Nhiều sự kiện đồng thời |

DataManager hiện có Revision, Receipts và chờ ghi theo người chơi. Cần kiểm tra thêm khóa phiên xuyên máy chủ và thứ tự cập nhật bộ nhớ. Không mặc định cơ chế cũ đã bảo đảm mọi thao tác mới. [Hướng dẫn lưu hồ sơ và mua hàng](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing) giải thích các rủi ro của hồ sơ cùng mở và lưu lại sau lỗi.

## Hợp đồng giao dịch

1. Tải hồ sơ thành công rồi mới cho mua. Dữ liệu cũ thiếu nhánh mới nhận cấp 0, tập quyền rỗng và 0 ngọc. Không thay thế hồ sơ tải lỗi bằng hồ sơ trắng có thể ghi ngược.
2. Máy chủ tạo báo giá có mã dùng một lần, người chơi, hành động, phiên bản bảng giá, điều kiện đầu vào, xác suất hiện thời, phí và hạn 30 giây. Hết hạn chỉ làm mới báo giá. Không mất tiến độ.
3. Người chơi gửi mã và lựa chọn. Không nhận giá, kết quả, tăng tiền, mã chủ sở hữu hoặc tỷ lệ do máy khách tự đặt. Xác minh trạng thái phiên, chính sách, cấp, quyền, số dư và khoảng cách nếu có trạm. Khóa riêng từng hồ sơ, không chặn người khác.
4. Tạo kết quả đúng một lần cho ý định hợp lệ. Cùng một bản ghi hồ sơ chứa số dư mới, cấp hoặc vật phẩm, số lần thất bại và biên nhận. Khi hàm cập nhật được gọi lại, giữ kết quả cũ. Không cấp vật phẩm hay phát hiệu ứng trong hàm có thể chạy nhiều lần.
5. Sau khi xác nhận lưu mới cập nhật hình ảnh, báo số dư và ghi đo lường. Nếu chưa rõ lần ghi đã thành công, chuyển sang **Đang đối soát**. Đọc lại kết quả đã cam kết theo mã, không trừ hay hoàn thêm cho đến khi biết trạng thái thật.
6. Mã giao dịch lặp trả biên nhận đã có. Dùng số thứ tự tăng đơn điệu theo hồ sơ để từ chối yêu cầu quá cũ sau khi dọn lịch sử hiển thị. Giữ cơ chế xử lý PurchaseId của Roblox tách khỏi danh sách giao dịch thường. Không cắt biên nhận thanh toán theo giới hạn lịch sử UI.

Giao dịch đổi chủ liên quan hai hồ sơ cần quy trình khôi phục riêng. Chưa chứng minh chuyển giao an toàn thì giữ tính năng mới gắn tài khoản. [PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService) có điều kiện riêng về giao dịch vật phẩm trả phí. Rà đường chuyển qua trộm, thả, cầm và trao trước khi cho vật phẩm mới đi qua. Không tự suy luận quyền qua quốc gia.

## Bộ ca nghiệm thu tối thiểu

| Mã | Dữ liệu giả và thao tác | Kết quả cần có |
|---|---|---|
| A01 | R4, có cấp I, ví 3.919, thử cấp II | Không trừ, không tăng đếm |
| A02 | R4, ví 11.760, ép hai lần hỏng rồi hoàn tất | Ví 0, cấp II, đếm 0 |
| A03 | R10, ví 500.000, hỏng III một lần | Ví 250.400, mua chắc còn 436.800 |
| A04 | Cấp V, hỏng 5 lần rồi đổi máy chủ | Chỉ có lựa chọn 100% với giá 472.000.000 |
| A05 | Chính sách hạn chế, lỗi hoặc trống | Xem được giá chắc chắn, gửi lệnh thử bị từ chối |
| A06 | Gửi lại cùng mã sau khi mất phản hồi | Cùng biên nhận, không cấp hai lần |
| A07 | Ghi thất bại trước chốt và sau chốt | Đối soát đúng trạng thái, không tự hoàn hai lần |
| A08 | Mở màn hình rồi Rebirth hoặc đổi bảng giá | Báo giá cũ không dùng được, bộ đếm đang có giữ nguyên |
| A09 | Mua gói tiền đồng thời với nâng cấp | Mỗi PurchaseId cộng đúng một lần, số dư khớp thứ tự |
| A10 | Máy chủ thứ hai mở cùng hồ sơ | Chỉ một máy chủ có quyền ghi |
| A11 | Giao ngày UTC khi đang nhận công cứu hộ | Từng nguồn cấp đúng một lần, không mất phần đã đạt |
| A12 | UI hẹp, số tiền 12 chữ số, giảm chuyển động | Đọc được giá, tỷ lệ, kết quả và nút thoát mà không phụ thuộc màu |

Ép kết quả chỉ trong bộ kiểm thử cô lập. Không đưa lệnh ép thắng vào đường gọi người chơi. Dùng dữ liệu giả và môi trường thử riêng. Thực hiện thêm các ca riêng ở từng trang tính năng. Chưa có kết quả Play cho các ca A01–A12.

## Đo trước và sau

Theo [Roblox Economy Events](https://create.roblox.com/docs/production/analytics/economy-events), sự kiện kinh tế thực chỉ gửi từ máy chủ game đã phát hành. Studio dùng nhật ký giả lập để đối chiếu. Không phát hành chỉ để kiểm tra biểu đồ.

- **Sổ Cash.** Đầu kỳ + tiền thu, bán, mã quà, hoàn và gói mua − mua cá, trang bị, nghiên cứu, dịch vụ và số dư xóa bởi Rebirth = cuối kỳ. StoredCash chưa thu là sổ riêng. Khi bán tách phần gốc và phần thu đang giữ, tránh cộng hai lần.
- **Sổ vật liệu bến.** Mỗi mã khảo sát chốt đúng một mảnh, tối đa một ngọc. Kiểm tra đầu kỳ + nhận − khảm = cuối kỳ trên mọi máy chủ. Không nhập vào ví ngọc của bản ý tưởng làm sau.
- **Hành trình.** Tách mở phòng, xem nhánh, xác nhận, thành công, hỏng, hoàn tất chắc chắn và thoát. Theo dõi thời gian đến Rebirth đầu, số phút chơi chủ động và tỷ lệ quay lại ngày sau theo nhóm R0–3, R4–9, R10–17, R18–27, R28–32.
- **Cách so sánh.** Đo ít nhất một tuần trước khi mở. Thử bản chỉ mua chắc trước. Khi đã duyệt chính sách, so nhóm có thêm lựa chọn thử với nhóm mua chắc trong tập đủ điều kiện. Giữ cùng giá, nhiệm vụ và lịch. Đặt trước mức thay đổi cần phát hiện và cỡ mẫu dựa trên số liệu nền. Không kết luận từ vài người tự chọn đường thử.

## Điều kiện dừng và quay lại

Sai ví, sai tỷ lệ công bố, nhân đồ, mở sai quyền hoặc mất dữ liệu dù một ca đều phải dừng phần liên quan. Khi thời gian trung vị đến Rebirth đầu tăng trên 15% hoặc tỷ lệ rời sau thất bại tăng 5 điểm phần trăm so với mốc theo dõi, tạm ngừng mở rộng và kiểm tra nguyên nhân. Đây là ngưỡng vận hành đề xuất, không phải kết quả thử.

Tắt riêng đường thử, giữ mua chắc và số lần hỏng. Để giao dịch đang đối soát hoàn tất, bảo toàn quyền đã cấp. Khi dịch vụ hỏng, hoàn theo mã giao dịch đã xác minh. Không khôi phục toàn bộ hồ sơ cũ đè lên cá, quyền mua và thay đổi sau đó. Ghi phiên bản, thời điểm, phạm vi, số ca lỗi và bằng chứng trước khi bật lại.
