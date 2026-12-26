# 08 · Một chuyến đi biển đáng để đi lần nữa

[Ưu tiên](../README.md) · [Bến và tàu](../da-hoan-thanh/06-can-cu.md) · [Bấm thử lặn](../tai-lieu/ben-ca.html#lan) · [Mô phỏng](../12-can-bang.md) · [Giao diện tham khảo](../tai-lieu/doi-chieu.md)

## Quyết định mới · mặt biển 3D, dưới nước 2.5D

Giữ cả hai pha trên cùng máy chủ. Không dùng TeleportService hay tạo Place riêng. Mặt biển nhìn theo sau bè, cảnh lặn dùng camera ngang và một mặt phẳng điều khiển X–độ sâu. Bản tập Studio dựng cảnh cục bộ bằng [ViewportFrame](https://create.roblox.com/docs/ui/viewport-frames), máy chủ mô phỏng kịch bản từng người. Dùng mô hình ba chiều và camera phối cảnh đặt xa, không cần tính năng beta. Lớp nền và san hô trang trí không gây va chạm khi lặn. Giữ cá làm mục tiêu bắt. Địch thường là giáp lặn bị rong điều khiển và cụm xúc tu.

[Đọc sơ đồ, số liệu đòn và cách né](tai-lieu/quai-bien.md) · [Cách chạy](../../StudioRevision/ReefRun/NOTES.md)

Trong bản tập, xuất phát từ điểm đầu khung cảnh. Cột đèn chỉ mở giao diện, không đi xuyên tường. Mỗi chuyến một lần lặn và dùng giữ E trong bán kính, chưa đo hướng vợt. Khi hết oxy bị kéo lên bè và chuyến không có dấu. Mỗi lần thoát hủy kết quả tập. Các mục sau là đặc tả bản đích, kể cả thời gian dự kiến 120 giây, giới hạn lượt, hướng ngắm và giữ đồ.

## Bản đầu trong hai phút

Người chơi có thể quay về sớm với con cá đã bắt hoặc bơi thêm một đoạn tìm sò. Hiện thời gian quay lại ngay cạnh oxy để quyết định có cơ sở. Chuyến đầu không yêu cầu Cash, Rebirth, vũ khí hay người cùng chơi. Bỏ phí thuê theo chuyến trong bản cũ.

| Giây mục tiêu | Cảnh và thao tác | Phản hồi bắt buộc |
|---|---|---|
| 0–8 | Chạm bè sau nhà, chọn Rạn San Hô | Giá $0, mô tả hàng, khiên vẫn chạy |
| 8–23 | Lái theo ba phao tới rạn | Đếm khoảng cách, phao cuối đổi hình thành neo |
| 23–28 | Neo và chọn lặn | Vòng oxy đầy, vệt sáng chỉ lối về |
| 28–53 | Đi theo bóng cá, dùng vợt bắt cá hề | Khoang 1/1, cá đã ở trên bè |
| 53–70 | Chạm bia vỏ ốc để khảo sát | “Đã xác định luồng nước” và đường bong bóng |
| 70–90 | Bơi tới cụm sò, xem tỷ lệ, giữ để tách vỏ | Nhận mảnh chắc chắn, có thể thêm ngọc |
| 90–100 | Nổi lên ở dây neo | Hiện hàng đã bảo toàn và thời gian |
| 100–115 | Lái về phao cảng | Tự căn hướng khi gần phao |
| 115–120 | Chốt tại bến | +1 dấu, xem cá trong bể, chỉ còn 1 chuyến để mở xuồng |

Các mốc là ngân sách thiết kế, chưa đo. Đi thẳng 180 stud ở 12 stud/s mất 15 giây nếu bỏ qua gia tốc. 18 giây trong bảng tính dành cho thao tác và chuyển cảnh. Không ép chờ đủ 120 giây mới được về.

## Người chơi tìm gì?

| Vùng | Tàu tối thiểu | Quãng một chiều | Độ sâu cảnh | Cá mục tiêu gợi ý | Dấu hiệu và quyết định |
|---|---|---:|---:|---|---|
| Rạn San Hô | Bè | 180 stud | 8–18 stud | Cá hề, cá cơm, cá mòi | Theo bọt nước tới sò hoặc về ngay khi đã bắt cá |
| Xác Tàu | Xuồng | 360 | 20–34 | Cá đuối gai | Mở van đúng hình để lấy bản khắc chuông, có đường vòng rộng |
| Miệng Phun | Buồm | 600 | 32–46 | Cá mập đầu búa | Đợi cột khí ngừng 6 giây hoặc đi lối xa có túi khí |
| Vòm Băng | Ca nô | 900 | 44–58 | Cá ngừ vây xanh | Tìm lỗ thở bằng cọc có số, nhớ cặp ký hiệu |
| Vực Đèn | Tàu khảo sát | 1.260 | 56–72 | Cá mập yêu tinh | Chọn nhánh theo chuỗi đèn và rung, ghép phù điêu |

Cá trên bảng là mục tiêu trưng bày từ thư viện game, không chuyển vào kho cá kinh tế. Các loài lớn dùng ảnh quan sát trong nhật ký thay vì nhét cả mô hình vào khoang. Mở vùng khi có thân yêu cầu và đã về thành công từ vùng liền trước. Chỉ cho đi thử vùng sau một lần khi đủ dấu theo trang 06. Từ lần về hợp lệ thứ 1, 3, 5 ở mỗi vùng, nhận lần lượt tranh, họa tiết thân, mô hình vùng. Thưởng xác định, không phụ thuộc ngọc. Chỉ rạn đầu có sò ngẫu nhiên.

## Điều khiển dưới nước

- Chọn **Lặn** ở thang sau tàu. Bơi theo hướng nhìn, nút nổi luôn hiện. Camera giữ đường chân trời, tắt lắc tùy chọn. Vòng tâm bám nhẹ mục tiêu ở cự ly gần. Cảm ứng có chế độ chạm thay cho giữ, vẫn dùng cùng thời gian xác minh.
- Bắt cá nhỏ khi vào trong 8 stud và nhìn rõ. Giữ mục tiêu trong nón nửa góc 25° tổng 1,2 giây trong cửa sổ 2,4 giây. Máy chủ kiểm tra quãng cách, vật cản và chuyển động mục tiêu. Vợt trượt thì cá vòng lại sau 3 giây. Hai lần trượt cùng mục tiêu cho chạy chậm đàn tập và tăng nửa góc lên 35°. Không mất mồi. Không quay xác suất bắt sau khi đã thao tác đúng.
- Chuyến đầu cố định một cá hề và một đường an toàn. Các lần sau xoay ba bố cục trái, giữa, phải theo thứ tự không lặp liền, tất cả có cá và lối thoát. Nhìn được loài trước khi bắt. Có thể thả cá để đổi chỗ sau khi xác nhận. Loài đã đưa về còn trong nhật ký. Bắt lại cùng loài không nhân thu nhập.
- Bia và sò là hai thao tác riêng. Tới gần trong 6 stud, có tầm nhìn và tương tác 1,5 giây tại mỗi điểm. Người cùng vùng không thể lấy mất sò, cá hay oxy của nhau. Người không muốn bắt cá vẫn có thể khảo sát rồi về.

## Oxy và sự cố

Bình tiêu chuẩn 100 giây, trừ một mỗi giây ngập nước, không trừ trên tàu. Nạp đầy khi lên thang trong 5 giây. Một chuyến có tối đa 300 giây từ lúc rời phao đến phao về. Có thể lặn nhiều lần trong thời gian đó. Các vùng có tuyến dài hơn 100 giây bố trí hai túi khí mỗi túi +35 giây, dùng một lần/chuyến, không vượt sức chứa. Bố trí túi đầu trong 60 giây từ điểm neo. Tuyến chính mọi vùng phải qua được với bình thường.

Tốc độ bơi mẫu 8 stud/s. Dự báo về theo chuỗi điểm an toàn tránh đá, lấy trần của quãng đường chia tốc độ thực thận trọng rồi cộng 5 giây thao tác. Khi oxy còn ít hơn dự báo cộng 10 giây, hiện mũi tên về. Ví dụ đường dài 96 stud cần 17 giây, cảnh báo từ 27 giây. Nếu không tính được đường, luôn hiện nút cứu hộ. Không dùng mỗi khoảng cách thẳng xuyên vách.

Hết oxy đưa về thang, hết giờ hoặc chọn cứu hộ đưa về nhà. Giữ mảnh, ngọc đã chốt và cá đã đưa vào khoang. Chưa hoàn tất một lượt về chủ động thì không cấp dấu, cúp vùng hoặc kỷ lục. Không lấy mất cá nhà. Sau hai cứu hộ liên tiếp đề xuất tuyến tập ngắn hơn. Không tự mở shop.

## Luật mở sò và chống chuỗi xấu

**Khảo sát sò là hoạt động miễn phí độc lập**. Ai cũng có thể chọn **Khảo sát chuẩn** ở bến bằng bè miễn phí. Khi chọn chế độ này, tất cả dùng cùng tốc độ, bình và công cụ, kể cả người sở hữu tàu khảo sát. Không trả phí đổi tuyến, mua thêm lượt, mua thời gian, tự động mở hay gắn nâng cấp tăng tỷ lệ. Các chuyến tự do khác chỉ có cá và phần thưởng vùng đã niêm yết. Chuyến hướng dẫn dùng chế độ chuẩn.

1. Mỗi lần khởi hành chuẩn cách lần chuẩn đã phát thưởng trước ít nhất 120 giây **tính từ lúc khởi hành trước**. Nếu còn thời gian, hiện số giây và lựa chọn đi tự do. Hủy trước khi nhận thưởng có thể bắt đầu lại ngay, không có kết quả ẩn để dò.
2. Sau khi đọc bia và mở sò, chắc chắn +1 mảnh vỏ. Thêm tối đa 1 ngọc với tỷ lệ lần lượt **15%, 20%, 30%, 50%, 100%** theo số lần liên tiếp chưa có ngọc. Trước khi mở hiển thị cả xác suất có và không có ngọc. Không cần bắt cá để mở. Không dùng số dư, chi tiêu hay thời gian nghỉ để đổi tỷ lệ.
3. Chốt ngay khi mở. Nếu có ngọc, lần sau về 15%. Nếu chỉ có mảnh, chuyển lên một bậc. Ra khỏi game, đổi ngày, tái sinh hoặc cứu hộ không xóa tiến độ. Một mã khảo sát trả một biên nhận. Không mở lần hai khi lặn lại.
4. Đổi ngay tại bến theo công thức cố định. 2 mảnh mở viền vỏ ốc, 1 ngọc mở đèn mũi, 5 mảnh + 2 ngọc mở buồm ánh trăng. Trừ vật liệu một lần, trang bị lại miễn phí. Xem trước trước khi xác nhận. Chưa có buồm thì được lưu quyền dùng sau. Giữ bản sưu tầm không trùng. Sau khi đủ bộ, hiện rõ đã đủ, cho phép ẩn lời nhắc sò.

## Khi nào tính một chuyến?

Mã chuyến đi qua bến → đã tới phao → đã lặn → đủ mục tiêu → chủ động về → đã chốt. Đủ mục tiêu khi có cá giữ trong khoang, ảnh loài lớn hợp lệ, hoặc hoàn tất cặp khảo sát của vùng. Tại rạn, cặp là bia và sò trong chế độ chuẩn. Trong chuyến tự do thay sò bằng tranh san hô. Về phải qua phao cảng. Một chuyến tối đa 1 dấu, kể cả đã lặn lại. Trải nghiệm thử tàu không thưởng loại khỏi mọi bộ đếm. Cứu hộ và mất kết nối theo [trang 13](13-kiem-thu.md).

Đo số người tự đi chuyến hai, số lần trượt vợt, khoảng cách còn lại lúc cạn oxy, tỷ lệ hoàn thành khảo sát và thời gian đến đèn mũi đầu tiên. Nếu người chơi chưa mở được sò vì không tìm thấy bia, sửa chỉ đường trước khi đổi xác suất.
