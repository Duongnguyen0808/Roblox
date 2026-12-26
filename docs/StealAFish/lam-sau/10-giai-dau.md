# 10 · Giải theo giờ – Đường đua máy ảnh

> [Làm sau](README.md) · Bản ý tưởng cũ. Mọi mức thưởng và yêu cầu đi biển phải tính lại trước khi mở.

[Danh mục](../README.md) · [Hợp đồng ghi hình](02-hop-dong.md) · [Ngân sách](03-ngoc-trai.md)

## Mục đích

[Giải câu cá Animal Crossing](https://nookipedia.com/wiki/Fishing_Tourney) dùng các lượt ngắn tính điểm. Steal A Fish có chênh lệch sức mua lớn giữa R0 và R32, nên đề thi dùng cá mô phỏng trong khu riêng. Không thu phí dự thi, không đặt cược hoặc lấy tiền người thua chia cho người thắng. Một người vẫn có thể đạt huy chương.

## Lịch và luật

Bắt đầu phút 00 mỗi giờ UTC. Báo trước 60 giây, người đăng ký xác nhận khi còn 10 giây. Chỉ người không mang cá, không trộm, không trong phiên khác mới vào. Ai đến muộn có thể tập cùng luật nhưng không tính giải. Đấu tại máy chủ hiện tại, không quảng bá bảng xếp hạng toàn cầu.

- 180 giây gồm 3 vòng 60 giây. Mỗi vòng có 4 đợt kéo dài 15 giây. Trong một đợt có 3 hình cá và một mục tiêu duy nhất ghi bằng hình và tên. Tối đa 12 mục tiêu.
- Vòng 1 nhận diện theo tên, vòng 2 theo bóng kèm đặc điểm chữ, vòng 3 theo hai đặc điểm như vây và sọc. Không yêu cầu phân biệt màu đơn độc. Chọn mục tiêu rồi giữ tâm 1 giây. Sai thì nghỉ 2 giây trước khi thử lại trong đợt.
- Cùng đề, thời gian và quỹ đạo cho mọi người. Máy chủ chọn danh sách xác định theo mã giờ và phiên bản đề. Không có yếu tố cá hiếm tăng điểm. Mỗi người có quyền chụp riêng, người khác không thể lấy mất mục tiêu.
- Không sử dụng Radar, chỉ số di chuyển, tích lũy Cash, thiết bị hoặc vật phẩm tăng điểm. Tắt hiệu ứng trang phục gây che khuất. Khi hết giờ, trả về bến mà không đổi trạng thái cá.

## Cách chấm có thể kiểm toán

Mỗi mục tiêu đúng được 10 điểm. Thêm 2 nếu đúng ngay lần đầu của đợt. Một vòng đủ 4 mục tiêu cộng 5. Không trừ điểm âm. Tối đa 12 × 12 + 3 × 5 = 159 điểm. Thí dụ chụp được 9 mục tiêu, 7 ngay lần đầu, 1 vòng đủ cho 90 + 14 + 5 = 109 điểm.

| Điểm | Mốc | Phần thưởng |
|---:|---|---|
| 0–59 | Luyện tập | Xem lại các mục tiêu sai |
| 60–99 | Đồng | 4 ngọc khi đạt từ Đồng lần đầu ngày |
| 100–139 | Bạc | Cùng giới hạn 4 ngọc, thêm huy hiệu hồ sơ Bạc |
| 140–159 | Vàng | Cùng giới hạn 4 ngọc, thêm huy hiệu Vàng |

Ghi huy hiệu cao nhất, hiển thị đồng hạng khi bằng điểm. Hạng nhất có biểu tượng trên bảng cảng tới giờ kế tiếp. Không dùng độ trễ gửi gói tin làm tiêu chí phá hòa. Bảng kết quả cho xem số đúng, điểm chính xác và số vòng đủ.

## Xử lý trường hợp biên

Máy chủ lưu mã giờ UTC, lần đăng ký, danh sách đợt, trạng thái chụp và điểm. Kiểm tra mục tiêu tồn tại, đúng cửa sổ, tầm nhìn, thời gian giữ và đợt chưa ghi. Bấm nhiều lần không nhân điểm. Từ chối nhận điểm số trực tiếp từ máy khách. Quay lại cùng máy chủ trước khi kết thúc tiếp tục ở đợt hiện hành. Đổi máy chủ không được bắt đầu lại cùng giờ.

Thử đề ở màn hình nhỏ và bàn phím, mạng trễ, người chơi duy nhất, 8 người cùng chụp, chạm đúng lúc đổi đợt và người đã nhận ngọc. Mỗi đề phải có đúng một đáp án. Đo điểm trung vị theo kiểu nhập, tỷ lệ thoát ở từng vòng và số khiếu nại ảnh giống nhau. Nếu cảm ứng thấp hơn nhiều, nới vùng chọn và thử lại trước khi mở bảng hạng.
