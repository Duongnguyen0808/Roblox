# 05 · Xưởng ghép cá và nuôi đột biến

> [Làm sau](README.md) · Bản ý tưởng cũ. Mọi mức thưởng và yêu cầu đi biển phải tính lại trước khi mở.

[Danh mục](../README.md) · [Bộ sưu tập](04-bo-suu-tap.md) · [Lưu an toàn](../13-kiem-thu.md)

## Vấn đề đang có

FuseMachine có trong bản đồ. ProgressionManager.FusePair chọn cặp đầu trong bậc thấp nhất đủ hai cá, bỏ trạng thái và hình ảnh cũ, rồi chọn loài, đột biến và đặc tính ngẫu nhiên. Người chơi chưa được chọn đích. Tiền StoredCash đầu vào có nguy cơ biến mất. Chuỗi thông báo “dưới OG” còn lệch với danh sách có Titan sau OG. Đây là quan sát mã, chưa tái hiện bằng Play.

[Hệ thống rèn trong Minecraft](https://www.minecraft.net/en-us/article/minecraft-java-edition-1-19-4) minh họa việc ghép vật liệu đúng ô cho một thay đổi xác định. Xưởng nên có công thức rõ, dành phần xác suất riêng cho nghiên cứu đã kiểm soát. [Quy định Roblox](https://create.roblox.com/docs/production/monetization/paid-random-items) nêu cả trường hợp tổng hợp vật phẩm. Cá mua bằng Cash có thể là đầu vào trả phí gián tiếp. Cần rà soát và đóng đường gọi ngẫu nhiên cũ trước khi mở xưởng mới.

## Ba thao tác với cá dư

| Chế độ | Tiêu hao | Nhận được | Giới hạn |
|---|---|---|---|
| Ghép bậc | 2 cá Normal, Trait None cùng bậc và phí hiển thị | 1 cá Normal, Trait None thuộc bậc kế, chọn trước từ loài đã sở hữu | Bản đầu chỉ Common → Rare và Rare → Epic |
| Tách mẫu | 1 cá Normal, Trait None | 1 mẫu gắn đúng bậc của cá | Tối đa 20 mẫu/bậc, đầy thì từ chối trước khi tiêu |
| Nuôi màu | 1 cá Normal giữ lại, 3 mẫu cùng bậc và phí | Chính cá đó thành Golden x2, giữ đặc tính | Chỉ Common và Rare, không cộng dồn |

Mẫu là nguyên liệu gắn tài khoản, không giao dịch, không mua trực tiếp. Giữ qua Rebirth. Không cho tạo OG, Titan hay đột biến sự kiện ở bản đầu. MutationConfig hiện có 12 mục kể cả Normal. Khóa cá theo mặc định nếu có đột biến, thuộc bậc cao, được ghim hoặc là cá cuối đang tạo thu nhập. Khóa chỉ bảo vệ thao tác tự hủy và bán, không làm cá miễn nhiễm trộm.

## Phí và lỗ hổng mua đi bán lại

Phí ghép bằng giá niêm yết cá đích. Hai cá đầu vào là chi phí để lấy đúng loài mong muốn ngay khi không có trên sông. Tránh cho sản xuất cá quý rẻ rồi bán lại. Vì bán hiện trả khoảng nửa giá gốc, mua cá cơm $18 và cá mòi $21 để ghép cá ngừ vây xanh Rare giá $140 sẽ mất tổng $179 trước khi bán. Bán ngay chỉ thu $70 ngoài khoản thu nhập thực đã tích. Không dùng giá sale làm cơ sở trả lại.

Phí nuôi màu bằng 2 lần giá gốc cá đích. Ví dụ cá hề giá $100, thu $5/s ở R0 với Trait None. Golden đưa lên $10/s, thêm $5/s, hoàn riêng phí $200 sau 40 giây. Ba mẫu còn có chi phí cơ hội. Nếu tách ba cá hề đang đặt, mất $15/s để thêm $5/s. Hiện **tổng thu nhập sau giao dịch** và cảnh báo khi giảm. Thử nghiệm so với chi phí giữ cả đàn trước khi mở rộng bậc.

## Luồng thao tác

1. Mở xưởng trong tầm tương tác. Xem từng cá với tên, tầng, số bục, đột biến, thu nhập và ổ khóa. Lọc theo bậc. Không tự chọn cá.
2. Chọn cá A, B rồi chọn đích. Thẻ trước/sau ghi phí, số ô trống, thu nhập, khoản chưa thu và điều kiện Rebirth có thể bị mất. Không có đích hợp lệ thì dẫn đến Hải đồ.
3. Máy chủ cấp báo giá gắn mã cá riêng và phiên bản bể. Khi xác nhận, từ chối nếu cá vừa bị lấy, đang về, đang chuyển, đã khóa, hoặc hai ô trỏ cùng cá. Đảm bảo không làm mất nguồn thu cuối khi tách.
4. Giữ nguyên StoredCash của cả hai bằng cách chuyển tổng sang cá kết quả ở ô A, giải phóng B. Tách mẫu chỉ cho làm khi đã thu hết phần nguyên, hiển thị và xử lý phần lẻ theo cùng quy tắc thu của game. Nuôi màu giữ số dư cũ. Không nhân số dư theo hệ số mới.
5. Chốt hồ sơ trước khi thay hình ảnh. Nếu hình mới lỗi, dựng lại từ hồ sơ đã chốt. Thất bại trước chốt giữ nguyên cả cặp và ví.

## Điều kiện triển khai

Dữ liệu bể hiện lưu Slot và SpeciesId, chưa đủ phân biệt hai bản sao. Bổ sung mã cá bền vững qua đặt, cầm, lưu, đổi chủ. Không lấy Slot làm mã cá. Kiểm tra quy định chuyển giao vật phẩm trả phí với cả cơ chế trộm trước khi cho chuyển cá tạo từ xưởng.

Thử cặp cùng ID loài khác mã cá, bể đủ 40 ô, mất kết nối khi xác nhận, trộm đồng thời, mẫu thứ 21, xóa công thức, chuyển tầng, mất mô hình. So sánh số cá trước/sau lần lượt −1, −1, 0. Đo tỷ lệ hủy ở bước xem trước và số khiếu nại mất cá. Một lỗi nhân bản hoặc thất thoát ngoài mô tả là điều kiện tắt xưởng.
