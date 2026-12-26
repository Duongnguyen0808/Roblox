# Sinh vật canh cổng · Thiết kế địch cho cảnh lặn 2.5D

[Đi biển](../08-tham-hiem.md) · [Boss](../09-boss.md) · [Cân bằng](../12-can-bang.md) · [Logic đang thử](../../../StudioRevision/ReefRun/Voyage.luau)

## Quy tắc nhận diện trong một giây

Cổng đưa cá sống về cảng, đồng thời kéo lên những bộ đồ lặn rỗng và dây neo bị rong điều khiển. Từ xa chúng trông như thủy thủ mắc kẹt. Tới gần sẽ thấy ánh sáng lọt qua lỗ trống trong mũ. Đây là nguồn gốc nhóm “xác lặn” của Steal A Fish. Không cần hình ảnh thi thể, máu hoặc hù bất ngờ.

| Hình đọc được khi bỏ màu | Ý nghĩa | Phản ứng |
|---|---|---|
| Cá có vây, mắt tròn, thân có khoang | Có thể sưu tầm | Tới gần và giữ vợt |
| Mũ lặn trống, hai mắt sáng, tay rong | Thợ Lặn Rỗng chuẩn bị lao | Ra khỏi dải hoặc dùng xung |
| Cụm tua cắm vào đá, mắt lớn | Tua Neo khóa vị trí | Rời vòng trước khi khép |
| Bia hình chữ thập, dây neo, dải gần mặt nước | Đường rút | Tới gần để cắt đợt tấn công |
| Sinh vật lớn vướng lưới trong sự kiện | Mục tiêu cứu hộ | Gỡ dây, không đánh sinh vật |

Ngay cả cá mập được thêm về sau cũng thuộc nhóm quan sát. Không đổi một loài trong FishRegistry thành địch. Vợt không gây sát thương, xung không bắt cá. Tránh nhu cầu hạ quái để kiếm tiền. Mục đích của địch là đặt người chơi trước lựa chọn về đường đi và thời điểm.

## Sơ đồ rạn đã dựng trong bản tập

Trục X tăng về phải, D là độ sâu tăng xuống dưới, đơn vị stud. Camera nhìn ngang. Đồ họa có chiều sâu nhưng vị trí tính trúng đòn chỉ có X và D. Vùng (0–94, 2–27). Nhân vật đi 8 stud/s kể cả đường chéo.

```text
 X     4      17          34      44      55         72         87
 D 4   ⚓──────────────────── đường rút an toàn ──────────────────────
   8   ───────────────────── vạch mặt nước ──────────────────────────
  13          cá
  17                      ←──── [mũ] ───→ [+]
  22                                                  ◎          sò
  27   ━━━━━━━━━━━━━━━━━━━━━━━ đáy rạn ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

**Đường học.** Giữ W lái tới phao rồi thả ga, giữ E để lặn. Bơi phải xuống cá tại (17,13). Giữ E trong 1,2 giây. Từ cá, lên D=5, đi ngang tới X=55 rồi lặn thẳng vào bia. Đọc bia trong 1,5 giây. Lặp đường trên tới X=87, xuống D=22. Mở sò trong 1,5 giây. Ngược đường trên về (4,4), giữ E để lên bè, giữ S về cảng, dừng và giữ E. Trên điện thoại dùng các nút hướng và nút tương tác.

**Đường mạo hiểm.** Từ cá bơi ngang D=17, chờ dải đỏ rồi bơi lên hoặc nhấn Q. Tiếp tục xuống gần (72,22), dụ vòng đỏ đặt tại vị trí cũ rồi bơi ngang. Không nhân thưởng theo đường đi. Khi đang học, đứng tại (34,17) hoặc (72,22) để thử từng đòn. Thoát qua nút Thoát bất kỳ lúc nào.

## Hai địch đang chạy

| Thông số | Thợ Lặn Rỗng | Tua Neo |
|---|---|---|
| Vị trí | (44,17) | (72,22) |
| Kiểm tra | Cách ≤13 và lệch độ sâu ≤2,5 | Cách ≤13 |
| Khóa mục tiêu | Hướng trái hoặc phải khi báo | Điểm (X,D) lúc báo, không đuổi theo |
| Báo trước | Dải ngang 1,5 giây và câu “Bơi lên” | Vòng bán kính 4 trong 1,8 giây |
| Tác động | Lao 24 stud/s tối đa 0,65 giây, hộp trúng đòn nửa cạnh 2,5 | Kiểm tra khoảng cách tới tâm đúng một lần |
| Trúng | Trừ thêm 6 giây oxy | Trừ thêm 5 giây oxy |
| Sau đòn | Về điểm cũ, nghỉ 4 giây | Thu tua, nghỉ 4 giây |
| Phản đòn | Bơi khỏi dải hoặc phát xung trước khi chạm | Rời vòng, hoặc phát xung khi còn gần gốc |

### Luồng máy trạng thái

1. **Chờ.** Tìm người chơi của chính chuyến này. Không đuổi người ở chuyến bên cạnh. Không có sát thương chỉ vì chạm hình trang trí.
2. **Báo.** Ghi hướng hoặc tọa độ đúng một lần. Nếu người chơi vào vùng an toàn thì hủy. Không bẻ hướng giữa đòn. Khóa ít nhất 5 giây tính từ lúc bắt đầu báo trước khi cho địch khác khởi động đòn thường.
3. **Ra đòn.** Mũ chạy từng bước 0,05 giây, tương đương 1,2 stud mỗi bước. Tua kiểm tra đúng một lần khi hết báo. Không dùng vị trí camera làm vùng va chạm.
4. **Nghỉ.** Kết thúc hoặc bị xung đẩy thì quay về và ngừng tấn công 4 giây. Cả rạn có khoảng nghỉ ít nhất 2 giây sau khi rút. Nếu trúng, nhân vật được miễn tiếp 4 giây và đợt mới bị hoãn 4 giây.
5. **Dọn.** Khi đã về bè hoặc đóng chuyến, ngừng chạy logic địch và bỏ cảnh lặn. Không có sát thương từ đòn đã đặt ở lần lặn trước.

Vùng an toàn là D ≤ 8, X < 25, X > 82, cách tâm bia tối đa 4 stud hoặc còn tối đa 20 giây oxy. Chạm vùng này hủy cả đòn đang báo và đòn đang lao. Bia có tầm tương tác 6 nhưng chỉ bảo vệ bán kính 4, nên cần vào gần tâm. Xung Q kiểm tra khoảng cách đến **thân quái** tối đa 14 stud, hồi 6 giây, không tiêu tiền hoặc oxy. Bấm hụt vẫn hồi. Tổn thất oxy do thời gian bơi vẫn tiếp tục.

## Vì sao hai đòn này phù hợp với người mới?

Với tốc độ 8 stud/s, rời giữa dải cao 5 cần hơn 0,3125 giây. Rời tâm vòng bán kính 4 cần hơn 0,5 giây. Cộng một bước 0,05 giây để vượt biên. Cửa sổ 1,5 và 1,8 giây còn chỗ cho việc nhận biết và chạm điều khiển. Đây là tính toán lý tưởng. Cần đo thêm trễ mạng, tốc độ đọc HUD và vùng bị che bởi ngón tay.

Khi kiểm thử ban đầu, tại (34,25) địch kích hoạt dù người chơi ở dưới đường lao. Bơi lên theo gợi ý khiến họ trúng đòn. Điều kiện mới chỉ cho mũ khởi động khi người chơi nằm trong dải độ sâu. Tại bia từng có thể trúng ngay khi phải đứng yên đọc, do đó bổ sung vùng bảo vệ. Xem [ca thử](../../../StudioRevision/ReefRun/verify.luau).

## Mở rộng sau khi rạn đầu đạt yêu cầu

| Vùng | Quái đề xuất | Cách dạy trước khi phạt | Đòn và cách thoát thử nghiệm |
|---|---|---|---|
| Xác Tàu | Xác Gác Chuông, giáp rỗng kéo chuông | Làm rung chuông cạnh lối rẽ, chỉ hướng sóng trên nền | Sau 2 giây sóng theo hành lang. Núp sau vách hoặc dừng vợt trước lần rung. Mất 5 oxy nếu trúng |
| Miệng Phun | Lò Rỗng, giáp đá nứt sáng | Phun thử ở khe không có đồ | Sau 2 giây phun cột rộng 5 stud trong 1 giây. Né ngang. Một đòn tối đa 6 oxy |
| Vòm Băng | Bàn Tay Sương, găng lặn trong băng | Chỉ rõ vùng sinh băng từ xa | 2,2 giây rồi tạo tường tạm 3 giây, không mất oxy trực tiếp. Không bao giờ khóa lối duy nhất |
| Vực Đèn | Kẻ Nghe Đáy, mặt nạ có vòng âm | Cho thử chuyển động chậm trong vùng sáng | Bơi nhanh gần nó để lại dấu. Sau 2 giây quái lao tới dấu cũ. Có lối đi chậm và đèn hướng dẫn |

Các hàng trên là ý tưởng, chưa có mã. Mỗi vùng dạy một quy tắc mới trong tình huống không phạt trước khi kết hợp. Không thay đổi tỷ lệ ngọc dựa vào trúng đòn, không thêm phí hồi sinh. Không sinh quái bằng xác suất ngay sau lưng. Nếu thêm nhiều quái cần giữ một đòn đang báo mỗi người, không đặt vật cản lên đường rút cuối và kiểm tra mọi bố cục bằng đường bơi thực.

## Nguyên tắc tham khảo

Xem [đối chiếu cơ chế](doi-chieu.md). Tên, mô hình, đường đi, chỉ số và cách né trong tài liệu là thiết kế riêng cho Steal A Fish. Trước khi phát hành, rà lại [phân loại nội dung Roblox](https://create.roblox.com/docs/production/promotion/content-ratings) theo hình ảnh và tần suất xuất hiện thực tế.
