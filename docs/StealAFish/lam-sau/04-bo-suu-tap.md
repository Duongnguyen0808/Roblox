# 04 · Hải đồ 150 loài

> [Làm sau](README.md) · Bản ý tưởng cũ. Mọi mức thưởng và yêu cầu đi biển phải tính lại trước khi mở.

[Danh mục](../README.md) · [Hợp đồng](02-hop-dong.md) · [Trưng bày](../06-can-cu.md)

## Số liệu và mục tiêu

FishRegistry trong Studio có 150 mã khác nhau. BaseManager.RecordIndex lưu BestMutation và BestIncome theo SpeciesId. Một cá được đặt lại ở cấp Rebirth cao có thể cho thu nhập tốt hơn dù đột biến không đổi. Vì vậy dùng **số loài** để trao thành tựu, giữ kỷ lục tiền ở dòng phụ kèm mô tả “lúc ghi nhận”.

| Bậc | Số loài | Ví dụ trong game | Khoảng giá gốc Cash |
|---|---:|---|---:|
| Common | 30 | Cá hề | 18–105 |
| Rare | 30 | Cá ngừ vây xanh | 140–372 |
| Epic | 30 | Cá đuối gai | 750–2.348 |
| Legendary | 15 | Cá mập đầu búa | 4.500–11.769 |
| Mythic | 15 | Cá mập yêu tinh | 28.000–75.222 |
| Sea God | 8 | Cá nhà táng | 135.000–240.000 |
| Secret | 7 | Cá mập Megalodon | 500.000–950.000 |
| OG | 4 | Cá mập trắng lớn | 2.000.000–5.000.000 |
| Titan | 11 | Bạch tuộc Kraken | 8.000.000–15.000.000 |

Học cách [Animal Crossing](https://animalcrossing.nintendo.com/new-horizons/explore/) ghi nhận khám phá và [Bee Swarm Simulator](https://beeswarmsimulatorwiki.com/wiki/badges/index.html) chia thành tích thành nhiều mốc. Cho người chơi thấy mục tiêu gần nhất bên cạnh danh hiệu cuối.

## Trải nghiệm và phần thưởng

Trên IndexGrid có bộ lọc **Chưa có**, **Đã thấy**, **Đã sở hữu**, **Đang giữ** và bậc cá. Thẻ chưa thấy hiển thị bóng và khu vực hợp lệ. Ghi hình hợp đồng mở hình và tên. Cá về căn cứ hợp lệ mới ghi sở hữu. Đã mất cá vẫn giữ lịch sử. Đang giữ là trạng thái hiện thời, kiểm tra cả bể lẫn túi. Cho ghim một mục tiêu thủ công miễn phí. Radar bổ sung cảnh báo khi mục tiêu xuất hiện.

| Mốc | Phần thưởng nhận một lần | Mục đích |
|---|---|---|
| 5 | Hoàn thành mục khởi đầu đang có | Dẫn sang bộ sưu tập |
| 10 | Danh hiệu Nhà Quan Sát | Thưởng dễ thấy |
| 25 | Nền hồ sơ Dải Cát | Tùy biến sớm |
| 50 | Hiệu ứng bong bóng khi đặt cá | Phản hồi trong vòng chơi |
| 75 | Họa tiết biển tên Rạn Đỏ | Trưng ở căn cứ |
| 100 | Danh hiệu Người Giữ Biển | Mốc dài hạn |
| 125 | Ánh sáng vực sâu | Trang trí tầng trên |
| 150 | Tượng Hải Đăng và huy hiệu Bộ Gốc | Vinh danh hoàn thành |

Khi đạt, tự cấp quyền và hiện **Xem thử**. Nếu chưa có vị trí trưng, giữ trong kho. Chỉ mở các mốc có tài sản hiển thị đã kiểm tra. Tránh thưởng thêm hệ số Cash khi Phòng nghiên cứu đã có nhánh thu nhập.

## Hai tình huống dễ sai

1. Người cũ mở game với 76 loài. Chuẩn hóa khóa cũ qua bảng ánh xạ được duyệt, lấy hợp của các mã hợp lệ, cấp bù mốc 10, 25, 50, 75 một lần. Mã lạ giữ nguyên trong hồ sơ để đối chiếu. Không đếm hai lần tên và ID.
2. Thêm 10 loài thám hiểm. Danh sách gốc là tập 150 ID đã đóng phiên bản, trang mới có tiến độ riêng 0/10. Nếu một loài gốc ngừng xuất hiện, cho tuyến thu thập thay thế công bằng trước khi khóa nguồn. Không thu hồi cúp cũ.

## Kiểm thử và đo

Ghi riêng Seen, FishIndex và tập mốc đã trao. Kiểm tra hai cá cùng loài khác đột biến, ghi hình không mua, mua rồi hủy chuyến mang về, bị trộm, ghép, Rebirth và hồ sơ có ID lặp. Đối chiếu IndexGrid, TitanGallery và số ở tab nhiệm vụ. Theo dõi số người kẹt tại 9/10, 74/75 và 149/150. Trước khi mở mốc cuối phải chứng minh từng loài có ít nhất một đường lấy được trong bản phát hành.
