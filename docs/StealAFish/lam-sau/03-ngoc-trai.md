# 03 · Ngọc trai và quầy đổi tại cảng

> [Làm sau](README.md) · Bản ý tưởng cũ. Mọi mức thưởng và yêu cầu đi biển phải tính lại trước khi mở.

[Danh mục](../README.md) · [Hợp đồng](02-hop-dong.md) · [Trang trí](../06-can-cu.md)

## Vai trò của ngọc

Cash mua tiến độ và dịch vụ. Ngọc ghi nhận việc người chơi thực hiện hoạt động. [Wizard’s Vault của Guild Wars 2](https://wiki.guildwars2.com/wiki/Astral_Acclaim) cho thấy có thể kết nối nhiệm vụ nhiều kỳ với một danh mục đổi thưởng. [Roblox về cân bằng tiền tệ](https://create.roblox.com/docs/production/game-design/balance-virtual-economies) khuyến nghị xem cả nguồn phát và nơi tiêu trước khi thêm tài nguyên.

Ngọc là số nguyên, giữ qua Rebirth và đổi mùa. Không mua bằng Robux hoặc Cash, không tặng, không đổi lại tiền, không đặt cược, không dùng thử nghiệm. Không tự sinh khi đứng yên. Trang shop này tách khỏi Shop đang dùng MarketplaceService.

## Ngân sách đã tính cho một tuần UTC

| Nguồn | Mỗi lần | Giới hạn | Tối đa/tuần |
|---|---:|---|---:|
| Hợp đồng A, B, C và thưởng ngày | 5 + 8 + 12 + 5 | 1 bộ/ngày | 210 |
| Hợp đồng tuần | 30 | 1/tuần | 30 |
| Boss đủ đóng góp | 6 | Lần thắng đủ chuẩn đầu mỗi ngày | 42 |
| Giải đạt huy chương | 4 | Lần đạt chuẩn đầu mỗi ngày | 28 |
| **Tổng khi mở hết** | | | **310** |

Bản đầu chỉ có 240. Thám hiểm thu phí không phát ngọc. Bộ sưu tập và mùa trao trực tiếp đồ trang trí. Mở thêm nguồn mới phải tính lại bảng này.

## Danh mục mở bán

| Mã | Tên | Giá ngọc | Phạm vi | Khi nào có |
|---|---|---:|---|---|
| tag.sea | Bảng tên Bọt Biển | 15 | Tài khoản | Bản đầu |
| frame.reef | Khung hồ sơ San Hô | 60 | Hồ sơ | Bản đầu |
| trail.lantern | Vệt Đèn Lồng | 180 | Nhân vật, tự tắt khi thi | Bản đầu |
| sign.shell | Biển tên Vỏ Sò | 120 | Căn cứ | Khi có khung biển tên |
| theme.moon | Chủ đề Trăng Rằm | 600 | Các tầng đã mở | Khi có xem trước |
| fountain.star | Đài phun Sao Biển | 900 | Chân đế sân nhà | Sau kiểm tra hiệu năng |

Chơi A và B trong ba ngày thu 39 ngọc. Làm đủ ba ô trong ba ngày cùng tuần thu 120 gồm thưởng tuần. Với 240 ngọc/tuần, chủ đề 600 cần 2,5 tuần theo tốc độ trung bình. Khi mở hết nguồn, 600/310 xấp xỉ 1,94 tuần. Đây là tốc độ tối đa giả định, không hứa ngày nhận cụ thể. Ba món đầu tổng 255 nên người chơi tích cực sẽ sớm hết thứ để mua. Chuẩn bị danh mục tiếp theo trước tuần thứ hai hoặc thu hẹp thời gian thử.

## Trải nghiệm mua và dữ liệu

Mở thẻ ví để thấy số hiện tại, mục tiêu đang ghim và lịch sử cộng trừ gần nhất. Chọn món để xem thử cục bộ 15 giây, hiệu ứng không xuất hiện cho người khác. Ví dụ có 39 ngọc, khung 60 hiển thị “Thiếu 21 · Xem hợp đồng”. Đủ tiền thì hiển thị số dư sau mua. Đã sở hữu thì hiện **Trang bị**. Có nút tháo và trở lại mặc định.

Máy chủ kiểm tra mã món khả dụng, số dư và quyền sở hữu. Ghi trừ và mở khóa cùng lúc. Lưu mã sở hữu riêng với mã đang mặc. Khi tài nguyên hình ảnh lỗi, giữ quyền và cho dùng mặc định. Không bán lại món đã có hoặc bán món chưa có nơi sử dụng. Lịch sử hiển thị tối đa 20 dòng, không dùng làm cơ chế chống nhận trùng.

## Nghiệm thu và điều chỉnh

- Gửi hai lần ở đúng 60 ngọc chỉ mở một khung và còn 0. Đổi máy chủ vẫn sở hữu. Thử mã hết bán, số âm, mã của món đã nhận từ mùa.
- So tổng số dư đầu kỳ + phát − tiêu với cuối kỳ trên cùng tập hồ sơ. Sai khác một ngọc đã cần truy vết.
- Đo thời gian đến lần mua đầu, lượng ngọc chưa tiêu ở người đã sở hữu mọi món và lượt xem trước. Nếu ngọc tồn vì không có mặt hàng phù hợp, thêm lựa chọn theo gu trước khi tăng giá.
