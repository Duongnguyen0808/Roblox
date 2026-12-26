# 02 · Hợp đồng cảng cá

> [Làm sau](README.md) · Bản ý tưởng cũ. Mọi mức thưởng và yêu cầu đi biển phải tính lại trước khi mở.

[Danh mục](../README.md) · [Ngọc trai](03-ngoc-trai.md) · [Mùa](11-mua.md)

## Vì sao người chơi quay lại?

UIController hiện theo dõi ba thành tích đạt một lần. Giữ các mốc đó trong tab **Khởi đầu**. Thêm tab **Hôm nay** và **Tuần này**. Từ [Angler trong Fisch](https://fisch.wiki/wiki/angler/) lấy ý tưởng giao mục tiêu cụ thể bên bờ. Theo [Roblox về thiết kế nhiệm vụ](https://create.roblox.com/docs/production/game-design/introduction-to-quest-design), nối hành động, phản hồi tiến độ và phần thưởng ngay trong vòng chơi.

Mỗi ngày tự nhận ba hợp đồng. Chỉ một hợp đồng được ghim lên HUD, cả ba vẫn tiến triển. Mốc ngày là 00:00 UTC, tức 07:00 Việt Nam. Tuần bắt đầu thứ Hai cùng giờ. Hiện thời gian còn lại theo thiết bị, máy chủ quyết định kỳ.

## Danh mục bản đầu

| Ô | Mục tiêu chuẩn | Thay thế miễn phí | Thưởng |
|---|---|---|---:|
| A · Chăm bể | Thu tiền từ 2 bục khác nhau | Thu 3 lần cách nhau ít nhất 20 giây | 5 ngọc |
| B · Thủy thủ | Đưa 2 cá mua từ sông về căn cứ | Quan sát 3 loài khác nhau trên sông | 8 ngọc |
| C · Điều tra | Ghi hình 4 loài, có ít nhất 1 Rare trở lên | Ghi hình 6 loài bất kỳ | 12 ngọc |
| Hoàn thành ngày | Đạt đủ A, B, C | Tự cộng khi chốt ô cuối | 5 ngọc |
| Tuần · Chăm chỉ | Hoàn thành 8 ô ngày, không tính thưởng trọn bộ | Cộng dồn trong tuần, không cần liên tiếp | 30 ngọc |

Quan sát là thao tác mới. Khi đứng gần cá đang bơi, người chơi dùng **Ghi hình** tách khỏi **Mua**. Máy chủ kiểm tra cá còn trên sông, người chơi cách tối đa 20 stud, có tầm nhìn liên tục 1 giây. Không chiếm cá, không ghi FishIndex sở hữu. Nếu cá biến mất khi đang ghi, báo lý do và cho thử lại. Chưa có thao tác này thì chưa mở B và C cho công chúng.

## Chọn đề theo hoàn cảnh

- Lúc tạo kỳ, người chỉ có một bục có cá mặc định nhận biến thể thu ba lần. Nếu không còn cá, cho khảo sát hai loài thay A. Người hết ô hoặc đang tiết kiệm chọn quan sát thay B.
- Hiện cả điều kiện và phần thưởng trước khi chọn. Mỗi ô được đổi sang phương án tương đương một lần trước khi hoàn thành. Xác nhận xóa tiến độ của riêng ô vừa đổi. Chuyển tự động vì hoạt động bị tắt không làm mất quyền đổi.
- Biến thể khó hơn khi R cao chỉ dành cho danh hiệu. Không bắt trộm cá của bạn, trả Cash để đảo đề ngẫu nhiên hoặc đợi một thủy triều cụ thể. Đề tuần luôn có thể đạt trong ba ngày chơi.
- Thí dụ hôm nay A thu 2/2, B quan sát 3/3, C ghi hình 3/4. Đã nhận 13 ngọc. Ghi thêm một loài Rare mới trong danh sách ngày cho đủ C, nhận 12 + 5. Một lần ghi hình được tính vào B và C nếu cả hai cùng hợp lệ.

## Quy tắc máy chủ

Ghi trong hồ sơ mã kỳ, mã đề, biến thể đã chọn, tập loài hoặc bục đã tính, số lần hợp lệ và phần thưởng đã cấp. Nguồn sự kiện gồm thu dương thực tế, CarryFish bàn giao cá thành công và quan sát hợp lệ. Không tính nhặt lại cá ở bể, đặt lại từ túi, hoàn tiền hay đổi máy chủ. Gom nhiều bục tính theo số bục có tiền, chỉ tính một lần cho đề thu theo thời gian.

Dòng trạng thái là đang làm → đạt → đã cộng thưởng. Cộng ngọc và đánh dấu hoàn thành trong cùng lần lưu. Nút **Xem thưởng** chỉ xem biên nhận. Nếu mất kết nối lúc 06:59:59, dùng thời điểm máy chủ đã nhận hợp lệ, xử lý kỳ cũ trước khi mở kỳ mới. Rebirth giữ nguyên tiến độ. Đồng bộ qua thẻ tiến độ nhỏ sau mỗi thay đổi.

## Nghiệm thu

1. Thử người có 0, 1 và 40 cá. Cả ba đều có cách hoàn thành mà không chi tiền hoặc bán cá.
2. Thu lại cùng một bục không qua đề hai bục. Nhận lại thông báo cũ sau đổi đề không tăng tiến độ.
3. Hoàn thành ô thứ tám ở ranh giới tuần không được nhận hai lần 30 ngọc. Một tuần trọn vẹn tối đa 240 ngọc từ hợp đồng.
4. Đo thời gian hoàn thành từng ô, số đổi đề và tỷ lệ bỏ sau bước ghi hình. Nếu phần lớn đổi cùng một đề, kiểm tra nguồn cá thực tế trước khi tăng thưởng.
