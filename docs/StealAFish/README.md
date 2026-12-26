# Steal A Fish · Từ bè tre tới biển sâu

**[Bấm thử giao diện](tai-lieu/ben-ca.html)** · [Ảnh và bài học từ các game](tai-lieu/doi-chieu.md) · [Mô hình phần thưởng](tai-lieu/mo_phong.py) · [Bảy đề mục làm sau](lam-sau/README.md)

Thiết kế ngày 26/12/2026 cho Studio Edit 102237113296729. Tải tệp HTML về và mở bằng trình duyệt nếu trình xem Markdown không chạy HTML. Mẫu dùng dữ liệu giả, hoạt động ngoại tuyến. Có bản tập tách riêng trong Studio Edit. Bảng giá và tiến độ bền vững vẫn là đề xuất.

## Chơi thử rạn và quái

**Studio → Play → F6**, hoặc tới cột đèn sau nhà và nhấn **F**. Tập trong cùng phiên máy chủ bằng một khung cảnh riêng. Lái bè 3D với W/A/S/D, thả ga ở phao rồi giữ E để chuyển sang lặn 2.5D. Xung đẩy bằng Q, thoát bằng F6 hoặc nút Thoát. Đường dễ là bơi gần mặt nước rồi lặn thẳng xuống từng mục tiêu. Bản tập có đường về cảng bằng S.

[Đọc sơ đồ rạn và quái](tai-lieu/quai-bien.md) · [Mã nguồn bản tập](../../StudioRevision/ReefRun/NOTES.md) · [Điểm đã và chưa kiểm thử](13-kiem-thu.md)

**Đã có trong bản tập** gồm bè, một rạn, cá hề, bia, sò, oxy, Thợ Lặn Rỗng và Tua Neo. Dùng vật thể dựng riêng trong ViewportFrame. Nhân vật thật vẫn ở bản đồ gốc. Hệ thống không cộng vào ví, bể hay kho thật. Chỉ bộ đếm trượt sò được giữ giữa các lượt trong cùng phiên của người chơi. Bản tập không có giới hạn 120 giây. HTML cũ chỉ minh họa các màn hình, không chứa mã điều khiển quái.

**Chưa triển khai** gồm di chuyển nhân vật thật qua phao, biển chung nhìn thấy tàu của bạn, nâng cấp thân tàu, lưu tiến độ, các vùng xa và boss. Nếu mở cho người chơi thật phải xử lý tình trạng nhân vật ở bến, chặn hành động xung đột và kiểm tra hồ sơ theo trang 13.

## Chỉ làm sáu phần này, theo thứ tự dưới đây

| Thứ tự | Tài liệu | Mục tiêu của bước đầu | Dấu hiệu có thể đi tiếp |
|---|---|---|---|
| 1 | [12 · Cân bằng](12-can-bang.md) | Chốt ngân sách thưởng và chi phí phương tiện | Chạy lại được mô hình, không cần mua lượt |
| 2 | [13 · Lưu và kiểm thử](13-kiem-thu.md) | Mã chuyến, ghi một lần, khôi phục | Thử ngắt kết nối không mất hay nhân đồ |
| 3 | [06 · Nhà và bến](da-hoan-thanh/06-can-cu.md) *(Đã hoàn thành)* | Một bến mỗi nhà, bè miễn phí, xuồng nâng cấp | Cả 8 bến dùng được, không đụng tường hoặc mở cửa sau cho trộm |
| 4 | [08 · Đi biển và lặn](dang-lam/08-tham-hiem.md) *(Đang làm)* | Một rạn, bắt cá, mở sò và quay về | Người mới tự mang được cá đầu tiên về |
| 5 | [01 · Nghiên cứu](da-hoan-thanh/01-phong-nghien-cuu.md) *(Đã hoàn thành)* | Chọn nâng kinh tế biển theo độ hiếm cá & thời gian chờ | Xem được lợi ích thực và tiền còn thiếu cho Rebirth |
| 6 | [09 · Boss](09-boss.md) | Cứu một sinh vật bị mắc lưới, chơi đơn hoặc cùng nhóm | Kiểm đủ công với 1, 4 và 8 người |

12 và 13 là việc nền song hành. **Bản chơi được đầu tiên dừng ở hàng 4**, chỉ một rạn và hai thân tàu. Không xây cả đại dương trước khi biết người chơi có thích chuyến thứ hai. Hoãn cửa hàng ngọc, hợp đồng, bộ sưu tập toàn game, máy ghép, phụ kiện, giải và mùa. Các phần tư liệu trong thư mục con không tạo thêm yêu cầu cho bản đầu.

![Màn hình mẫu khảo sát sò tại rạn](tai-lieu/mau-lan.png)

## Chuyến đầu nên cho người chơi thấy gì?

- Tại nhà, nhìn qua sân sau thấy bè buộc dây và đàn cá dưới cầu. Chỉ dẫn duy nhất là **Lên bè miễn phí**. Không cần Rebirth để thử.
- Qua phao, lái khoảng 15 giây tới rạn. Lặn theo bong bóng, khép vợt quanh một cá hề, tìm vỏ sò có vân sáng. Có vật liệu chắc chắn và cơ hội tìm ngọc trang trí.
- Về trưng cá ở bể bến riêng. Sau hai chuyến và đủ $500 từ thu nhập bình thường có thể nâng xuồng. Đổi thân tàu hiện rõ cả khi đứng ở nhà. Người chơi được chọn để dành tiền cho Rebirth.
- Các chuyến sau mở tuyến sâu bằng tiến độ thực. Boss dùng kỹ năng đã học khi lặn. Không nhiệm vụ nào yêu cầu trả tiền để thử vận may.

## Quy tắc dùng chung

Quan sát Studio có 8 nhà, 40 ô tối đa mỗi nhà, 150 mã cá, 7 trang bị và 4 gói CoinPacks. [RebirthConfig hiện hành](../../StudioRevision/RebirthPatch/RebirthConfig.luau) có 32 mốc. Rebirth giữ cá, đặt tiền và khoản chưa thu về 0. Đề xuất giữ thêm thân tàu, đồ trưng, số chuyến, nghiên cứu và chuỗi mở sò. Không sửa luật 8 ô mỗi tầng.

| Tài nguyên | Nguồn | Công dụng | Điều bị loại |
|---|---|---|---|
| Cash | Vòng chơi hiện hành và gói Coins | Mua thân tàu, nghiên cứu, trang trí | Không chi để thay kết quả sò |
| Dấu hải trình | Mỗi chuyến đủ điều kiện về bến được 1 | Điều kiện tích lũy, không bị trừ | Không mua, không cần ngọc để mở tuyến |
| Mảnh vỏ và ngọc biển | Khảo sát miễn phí tại rạn đầu | Khảm màu, đèn, buồm | Không bán thành Cash, không giao dịch, không tăng thu nhập |
| Cá bến | Bắt bằng kỹ năng | Trưng trong bể bến | Không chiếm ô Rebirth, không sinh Cash |
| Công cứu hộ | Boss | Cờ, bảng tên, mô hình | Không phát tiền hoặc ngọc của cửa hàng tương lai |

[Roblox về vòng chơi](https://create.roblox.com/docs/production/game-design/core-loops) và [cân bằng kinh tế](https://create.roblox.com/docs/production/game-design/balance-virtual-economies) là cơ sở tách mục tiêu chơi khỏi phần thưởng tiền. Thông tin giá và thời gian ở 06, 08, 12 thay thế phí thuê thuyền và hạn mức ngọc của bản ý tưởng cũ.
