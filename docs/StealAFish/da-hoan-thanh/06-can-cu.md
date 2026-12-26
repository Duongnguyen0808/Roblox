# 06 · Tám bến sau nhà, năm đời tàu

[Thứ tự làm](../README.md) · [Chạy thử bến](../tai-lieu/ben-ca.html#ben) · [Hành trình](../dang-lam/08-tham-hiem.md) · [Ảnh Raft, Fisch và DREDGE](../tai-lieu/doi-chieu.md)

## Mốc thử hiện tại

Mỗi máy khách Studio có thể thấy một bè mô hình và trụ đèn tại nhà của chính mình, dùng BaseId để chọn bờ. Cột ở |X| = 133 và bè ở |X| = 140 là điểm mở bài tập. Các bộ phận không va chạm, không thể bước lên làm cầu. Mở bằng F tại trụ hay F6 từ xa trong Studio. Bản thử lái theo trục ngang và dọc trên mặt nước 3D. Khi xuống nước khóa vào mặt phẳng ngang của [rạn tập](tai-lieu/quai-bien.md). Bản hoàn thiện dưới đây mở rộng thành bến có thể đi bộ và điều khiển theo hướng tàu.

## Bố trí đúng bản đồ hiện có

Đã đo trong Edit khi có phiên Play. Tâm Floor ở X = ±96 và Z lần lượt −135, −45, 45, 135. Nền rộng 64,8 theo X. ShieldGate ở X = ±64,8 quay vào sông. Sân BasePlazaDeck kết thúc tại |X| = 135. BoundEast và BoundWest có tâm X = ±188, dày 4, bật va chạm. Mép trong cách sân 51 stud. Không lấy LookVector của Floor làm hướng sau vì cả hai dãy cùng nhìn về −Z.

| Bến | Dãy X âm | Dãy X dương |
|---|---|---|
| Z = −135 | Base_1 | Base_4 |
| Z = −45 | Base_2 | Base_5 |
| Z = 45 | Base_3 | Base_6 |
| Z = 135 | Base_7 | Base_8 |

Đặt s = dấu của Floor.Position.X và giữ Z của nhà. Tạo bến độc lập theo BaseId. Phương án nhìn từ trên xuống cho dãy X dương, soi gương cho dãy còn lại.

```text
sông ← khiên      nhà      mép sân    cầu gỗ     bè neo      phao chuyển    biên
       64,8       96         135       144        160            178        186
                              ╰──── 18 × 8 ────╯  [16 × 10]       ◉         ▓
```

Hộp kiểm tra 44 × 9 × 18 tâm (158s, 4, Z) không trả về BasePart qua GetPartBoundsInBox tại cả 8 vị trí trong Edit. Chưa đo mặt nước, Terrain, vật thể CanQuery tắt hoặc vật sinh khi chạy. Đo lại độ cao và thử đi bộ trong Play. Từ mép Floor |X| = 128,4 tới mép sân có 6,6 stud. Kiểm tra lối đi vòng bên hông, không đục mặt sau nhà. Bố trí tương tác **Ra bến** trong sân nếu tường kín.

## Qua biên mà không phá bản đồ

1. Ở nhà chỉ trưng mô hình thu nhỏ vừa vùng neo 16 × 10. Dùng dây, mạn tàu và đèn để nhận biết cấp. Chỉ chủ nhà được lên, không va chạm với người khác. Không dùng tàu làm thang leo qua khiên.
2. Đến bến, chọn vùng và xem trạng thái khiên. Xác nhận chỗ trống ở biển rồi mới nhận người lái. Dùng phao làm điểm chuyển cảnh, không đẩy thân tàu dài xuyên mặt tường. Giữ nguyên MapBoundaries và căn cứ.
3. Bản thử dùng một khu biển tách biệt trong cùng máy chủ, tối đa 8 điểm xuất phát và điểm neo riêng. Chọn tọa độ sau khi quét nền, đường biên, vùng chết, đồ trang trí và tải cảnh. Chưa có chứng cứ cho một tọa độ ngoài biên an toàn. Phương án đầu nếu di chuyển nhân vật bị hệ thống kéo về là dùng khu thử cách ly và kiểm tra quy tắc giới hạn trước khi mở.
4. Khi trở về, xác thực chủ nhà hiện tại rồi đặt người chơi tại đầu cầu đúng BaseId. Nếu nhà vừa đổi, dùng khu chờ an toàn và cho nhận hàng đã ghi. Chặn hồi hương qua hệ thống này khi đang mang hoặc cướp cá. Đi biển không tăng khiên, dừng hồi chiêu hoặc khóa nhà. Cảnh báo trước chuyến dài và có nút cứu hộ.

## Xưởng đóng tàu

Mượn cách [Fisch đặt người bán tại cầu tàu](https://www.droidgamers.com/guides/fisch-boats-guide/) và cách [Raft cho thấy chiếc bè lớn dần](https://store.steampowered.com/app/648800/Raft/). Chỉ có một dòng nâng cấp. Giữ quyền chọn ngoại hình cũ. Bản đầu chỉ hai hàng đầu và một vùng.

| Thân tàu | Dấu tích lũy | Giá một lần | Tốc độ stud/s | Đạt tốc độ tối đa | Quay độ/s | Khoang | Dấu hiệu từ xa |
|---|---:|---:|---:|---:|---:|---:|---|
| Bè tre | 0 | 0 | 12 | 1 giây | 100 | 1 | Dây đay, mái chèo |
| Xuồng gỗ | 2 | 500 | 18 | 1,5 giây | 92 | 2 | Mũi cong, đèn dầu |
| Thuyền buồm | 6 | 9.800 | 24 | 2 giây | 82 | 3 | Buồm tam giác |
| Ca nô | 12 | 832.000 | 30 | 2,5 giây | 76 | 4 | Động cơ đôi, vệt sóng |
| Tàu khảo sát | 20 | 56.800.000 | 36 | 3 giây | 70 | 5 | Cabin, cần cẩu, đèn dò |

Giá lần lượt bằng 20% B(0), B(4), B(10), B(18) cho bốn lần nâng. Cần thân liền trước và đủ dấu. Không yêu cầu R tương ứng, không mất dấu, không tiêu nhiên liệu. Ở $5/s chỉ một cá hề, tích $500 mất 100 giây nếu thu đủ. Hai chuyến đầu dự kiến 240 giây. Từ bến nhắc **Thu tiền tại nhà**, không tự lấy từ bục.

Khoang chỉ chở cá trưng. Mỗi cá chiếm 1, tối đa theo thân tàu. Mảnh, ngọc và dấu không chiếm khoang. Xe nhanh không làm tăng số lượt mở sò. Cho thuê miễn phí tàu mẫu của vùng xa sau khi đủ dấu nhưng chưa đủ tiền, một lần xem thử không thưởng. Không thu tiền trước khi cho xem chỉ số.

## Lái, neo, chống kẹt

Bàn phím dùng W/S tăng giảm ga, A/D đổi hướng, E thả neo khi có lời nhắc. Điện thoại dùng cần trái, nút neo bên phải và bật giữ ga tùy chọn. Phanh về 0 trong tối đa 1 giây. Neo khi cách phao ≤ 12 stud, đã chậm xuống ≤ 4 stud/s trong 0,5 giây. Hỗ trợ giảm ga từ khoảng cách đủ phanh theo vận tốc. Nếu đứng yên mắc cạn 5 giây, cho đặt lại ở phao hợp lệ gần nhất và giữ mã chuyến.

Tốc độ trong bảng là trần khi thẳng. Dùng gia tốc theo thời gian thực, giảm ga khi quay gắt, ngăn va chạm tàu với tàu trong vùng neo. Chọn tốc độ thấp khi cập, không cho quay camera ép người chơi. Máy chủ đối chiếu quãng đường và thời gian, không công nhận chỉ nhờ chạm phao.

## Bể bến và trang trí

Một bể trưng tách khỏi 40 ô kinh tế. Hiện tối đa 3 loài từ bộ cá bến đã mang về, các loài còn lại chọn lại qua nhật ký. Khung bể gắn bến, không sửa mô hình cá gốc. Một biển chủ nhà, một kệ cúp boss và một vị trí đổi kiểu buồm. Có thể xem thử tại chỗ trước khi dùng vật liệu. Cất đồ khi đổi chủ và dựng lại từ hồ sơ đúng người.

Giữ ý tưởng trang trí sau khi vòng chơi đã ổn. Sọc cầu cảng $250, kệ tầng hai $1.420, cổng san hô $416.000, trần sao $34,2 triệu và đèn mái $880 triệu. Chỉ hiện khi vị trí thực đã mở. Màn trình diễn 90 giây giá 2% B(R) cần thử hiệu năng riêng. Các khoản này đều không thuộc bản bến đầu tiên.

## Đạt yêu cầu khi

Chạy cả 8 nhà đồng thời, vào lại khi đang neo, rời lúc chuyển vùng, đổi nhà và kiểm tra trên cảm ứng. Đo va chạm từ mép sân tới cầu, góc nhìn từ phao, FPS khi tám tàu cùng hiện, chống lối tắt qua khiên và thời gian quay lại sau sự cố. Kiểm tra các ô 8–9 và 32–33 vẫn vận hành như trước.
