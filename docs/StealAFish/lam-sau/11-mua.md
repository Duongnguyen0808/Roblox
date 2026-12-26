# 11 · Mùa bốn tuần – Ánh sáng nơi đáy biển

> [Làm sau](README.md) · Bản ý tưởng cũ. Mọi mức thưởng và yêu cầu đi biển phải tính lại trước khi mở.

[Danh mục](../README.md) · [Boss](../09-boss.md) · [Giải](10-giai-dau.md)

## Kết nối nội dung

[Roblox về thiết kế mùa](https://create.roblox.com/docs/production/game-design/season-pass-design) khuyến nghị gắn tiến trình với hoạt động chính và phù hợp nhiều lối chơi. [Reboot Rally của Fortnite](https://www.fortnite.com/reboot-rally?shared=true) là ví dụ theo dõi nhiệm vụ và các mốc thưởng chung. Mùa đầu thử miễn phí, không bán cấp hoặc yêu cầu đăng nhập liên tục.

MutationConfig trong Studio có chu kỳ 960 giây, thời lượng 150 giây và 8 loại sự kiện gồm Frozen, Tsunami, Magma, Aurora, Shadow, Rainbow, Cosmic, Abyssal. TideEvents còn hỗ trợ bật thủ công. Không tạo bộ quay thời tiết mới. Đọc trạng thái hiện có để đổi màu bản đồ minh họa và mở gợi ý phụ. Nếu nhiều thủy triều cùng chạy, một tương tác chỉ tính một lần.

## Kịch bản phát hành

| Tuần | Mở chương | Đề A | Đề B | Đề C |
|---|---|---|---|---|
| 1 | Bản đồ thất lạc | Thu tiền 5 lần | Quan sát 4 loài | Hoàn thành 3 ô ngày |
| 2 | Dấu vết san hô | Quét 2 bia trong chuyến tập | Quan sát 2 loài Rare | Hoàn thành 4 ô ngày |
| 3 | Tiếng gọi từ xoáy | Góp công ở 2 pha boss | Đạt Đồng trong giải | Hoàn thành 5 ô ngày |
| 4 | Thắp hải đăng | Về phao trong chuyến tập | Ghi hình 6 loài | Hoàn thành 3 ô ngày |

Mỗi đề hoàn thành một lần cho 40 điểm. Từng chương mở vào thứ Hai 00:00 UTC và duy trì tới cuối ngày thứ 28. Tính từ khi chương mở, không yêu cầu bấm nhận nhiệm vụ trước. Đề thu tiền chỉ tính các lượt dương cách nhau tối thiểu 20 giây. Hoạt động tập của mùa cho mọi R, không thu tiền, không cấp dấu thám hiểm. Mỗi đề phụ thuộc giờ hoặc vùng có phương án tại cảng. Ví dụ thay boss bằng ghi hình 5 loài khác nhau, thay giải bằng hoàn thành bài tập 6 mục tiêu. Chỉ trao điểm một phương án cho mỗi mã đề.

## Người đến muộn có thể hoàn tất không?

Tối đa 12 × 40 = 480 điểm. Mốc cuối 320 cần 8 đề. Người mới vào tuần 4 có thể làm 1A, 1B, 2A, 2B, 3A thay thế, 3B tập, 4A và 4B. Một ảnh có thể tính cho nhiều đề đang mở, mỗi đề vẫn kiểm tra danh sách loài riêng. Không yêu cầu mua Cash hoặc thắng PvP. Thứ tự thưởng cố định.

| Điểm | Vật phẩm |
|---:|---|
| 40 | Nhãn chương Đại Dương |
| 120 | Nền hồ sơ Sao Đêm |
| 200 | Họa tiết thẻ Hải Đăng |
| 280 | Đèn cửa sổ căn cứ |
| 320 | Cờ mái Hải Đăng |

Điểm chỉ là tiến độ, không tiêu. Tự mở quyền theo mốc khi ghi điểm. Sau mùa, thẻ tổng kết giữ 7 ngày. Điểm cũ đóng sổ, không chuyển qua mùa mới, đồ vẫn còn. Sau một mùa nghỉ, cho đổi lại đồ trang trí bằng ngọc theo danh sách công khai. Không bán cho người đã có.

## Lịch không chặn nhau

Giải bắt đầu phút 00, boss phút 15 và 45. Ở phút trùng thủy triều, dành dòng trên cho hoạt động đang chơi, dòng nhỏ cho thời tiết. Không mở cửa sổ giữa thao tác mang cá. Giới hạn một lời mời mỗi phiên sự kiện và cho tắt nhắc. Không tự đưa người chơi ra khỏi căn cứ.

## Vận hành và nghiệm thu

Theo [Roblox về kế hoạch vận hành](https://create.roblox.com/docs/production/game-design/liveops-planning), chuẩn bị lịch, phần thưởng, phương án lỗi trước khi mở. Lưu mã mùa, thời điểm UTC, phiên bản đề, tập đã hoàn tất và mốc đã trao. Khi tắt một hoạt động, bật ngay đề tương đương và giữ phần đã nhận. Nếu lỗi cấp đồ, lưu quyền chờ giao và dựng lại từ hồ sơ. Kiểm tra chồng sự kiện thủ công, giao tuần, chuyển mùa, vào muộn, tài sản thiếu và hồ sơ cũ. Đo tỷ lệ đạt 40 và 320 theo tuần gia nhập riêng, tránh lấy nhóm chơi trọn tháng làm chuẩn cho người chỉ có vài ngày.
