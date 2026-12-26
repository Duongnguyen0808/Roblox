# 12 · Bảng tính kinh tế và mô phỏng

[Danh mục](README.md) · [Bảng phí công bố](01-phong-nghien-cuu.md) · [Kế hoạch đo](13-kiem-thu.md)

## Độ khó của rạn 2.5D

[Rương trên đảo](dang-lam/08-tham-hiem.md) · [Kiểm thử lặp lại](../../StudioRevision/ReefRun/verify.luau)

Bản tập chạy bước cố định 0,05 giây, tách phần dựng hình khỏi va chạm. Máy chủ kiểm tra ý định, tính vị trí và oxy. Máy khách nhận trạng thái khoảng 10 lần/giây rồi nội suy. Không dùng thời gian quay camera để tính thời hạn né.

| Phép thử | Kết quả đo trong mô hình | Điều chưa xác minh |
|---|---|---|
| Lái bè, bắt cá, đọc bia, mở sò, về bằng dải nước nông | 70,5 giây, còn 63,2 giây oxy, 0 đòn trúng ở cả 5 mức chuỗi sò | Chưa tính thời gian học và trễ hiển thị |
| Đứng tại (34,17) trong 2,5 giây | 1 đòn của mũ, còn 91,5 giây oxy | Cần nhìn từ màn hình hẹp có thấy dải đầy đủ không |
| Đứng tại (72,22) trong 2,5 giây | 1 đòn của tua, còn 92,5 giây oxy | Cần kiểm tra vòng khóa trên nền nhiều san hô |
| Quét 95 cột × 26 độ sâu, khởi tạo lại ở mỗi điểm | 2.470 điểm, 479 điểm kích hoạt cảnh báo ở bước đầu, không cảnh báo đôi | Chưa bao quát mọi quỹ đạo bơi đang chuyển động |
| Đợi tổng cộng 12 bước kể từ khởi tạo rồi bơi thẳng lên 3 giây | 479/479 điểm đang báo đều tránh được | Không suy ra 100% người chơi thật sẽ né được |

**Giới hạn phản ứng.** Tại hai điểm đứng mẫu trên, thử trễ đầu vào từ 0 đến 2,5 giây với bước 0,05 giây. Mốc bắt đầu bơi lên muộn nhất vẫn an toàn là 1,55 giây với mũ và 1,30 giây với tua tính từ khi mô phỏng bắt đầu. Mũ còn phải di chuyển tới người chơi. Đây không phải thời gian đảm bảo cho mọi vị trí. Nếu người chơi thường trúng trước khi thấy cảnh báo, kiểm tra thời điểm gói tin đến và thử kéo dài cảnh báo trước khi chỉnh hình phạt.

**Ảnh hưởng kinh tế.** Quái không phát Cash, ngọc, dấu hoặc vật phẩm khi bị đẩy. Một lần trúng không xóa mảnh đã nhận và không đổi chuỗi xác suất. Với đường bơi nhanh nói trên, hai đòn khác loại tiêu thêm 11 giây oxy, còn khoảng 52,2 nếu quãng đường giữ nguyên. Không tự tăng độ khó cho người có ví lớn hoặc người đã từng mua Coins.

Thời lượng 120 giây trong mô hình bên dưới là giả định của bản đích, không phải thời gian khóa lượt của bản tập. Bản tập có thể đi nhanh hơn, do đó tuyệt đối không dùng số ngọc tập để dự báo lượng phát trong game thật.

## Đi biển · ưu tiên kiểm chứng trước khi làm thêm nội dung

**Quyết định.** Đường tiến cấp dựa trên dấu và Cash. Dùng xác suất cho món trang trí chỉ có ở tuyến miễn phí. Nếu buộc có ngọc để mua tàu, thời gian chờ của người kém may sẽ quyết định lúc họ được chơi bản đồ kế. [Quy định về phần thưởng ngẫu nhiên](https://create.roblox.com/docs/production/monetization/paid-random-items) cũng là lý do không dùng phí, gói mua hay chỉ số trả tiền để tác động đến sò.

### So sánh hai thuật toán với cùng lượng phát dài hạn

Ý tưởng kiểm soát thử nghiệm là giữ nguyên số ngọc trung bình rồi chỉ thay đổi độ dài chuỗi bỏ lỡ. Gọi k là số lần liên tiếp chỉ nhận mảnh. Mỗi khảo sát đạt chuẩn cấp đúng 1 mảnh. Sinh số nguyên đều từ 0 đến 99. Nếu số này nhỏ hơn tỷ lệ hiện tại, cộng 1 ngọc và đặt k về 0. Nếu không, tăng k thêm 1. Lần 5 luôn được. Bảng là phần trăm chính xác, không phải ước tính.

| Lượt từ lần có ngọc gần nhất | Có ngọc khi mở | Chỉ có mảnh | Xác suất ngọc đầu rơi đúng lượt này | Đã có ngọc tính đến đây |
|---|---:|---:|---:|---:|
| 1 | 15% | 85% | 15% | 15% |
| 2 | 20% | 80% | 17% | 32% |
| 3 | 30% | 70% | 20,4% | 52,4% |
| 4 | 50% | 50% | 23,8% | 76,2% |
| 5 | 100% | 0% | 23,8% | 100% |

Số lần mở trung bình bằng 1 + 0,85 + 0,68 + 0,476 + 0,238 = **3,244**. Đối chứng tung độc lập với xác suất 1/3,244 ≈ 30,8261% mỗi lần. Hai mô hình có cùng tỷ lệ phát về dài hạn. Trong một phiên ngắn bắt đầu ở k = 0, kết quả có thể khác.

| Mô phỏng 100.000 chuỗi mỗi cách | Trung bình | Trung vị | 90% có sau | 95% có sau | 99% có sau | Chưa có sau 5 lần |
|---|---:|---:|---:|---:|---:|---:|
| Cố định | 3,238 | 2 lượt | 7 | 9 | 13 | 15.868 |
| Tăng dần | 3,242 | 3 lượt | 5 | 5 | 5 | 0 |

Đổi lại, xác suất có ngọc trong hai lượt đầu giảm từ khoảng 52,15% còn 32%. Vì vậy mở viền bằng đúng 2 mảnh để người chưa trúng vẫn có vật trưng ở lần thứ hai. Không tuyên bố cách tăng dần làm mọi người hài lòng hơn. Cần đo tỷ lệ tự đi chuyến thứ ba của người chưa có ngọc. Nếu thấp, kiểm tra độ hấp dẫn của viền hoặc thử tỷ lệ đầu cao hơn rồi tính lại cả bảng.

### Thời gian chờ thực khi có thất bại thao tác

Thử thêm 100.000 chuỗi ở từng tỷ lệ hoàn tất giả định độc lập. Mỗi lần thử dùng tròn 2 phút kể cả khi bỏ dở, không có thời gian nghỉ. Thất bại trước lúc chốt giữ k. Đây là phép thử độ nhạy chứ chưa đo hành vi người chơi.

| Hoàn tất khảo sát | Thời gian trung bình lý thuyết | 90% chuỗi mô phỏng đạt ngọc trong |
|---|---:|---:|
| 55% | 11,80 phút | 20 phút |
| 80% | 8,11 phút | 14 phút |
| 100% | 6,49 phút | 10 phút |

**Cam kết 5 lần mở hợp lệ, không cam kết 5 lần ra khơi.** Nếu chỉ hoàn tất 55%, cần sửa đường tìm bia hoặc thao tác giữ. Tăng phần thưởng không cứu được người chưa chạm được vào sò. Hạt giống cố định chỉ dùng kiểm thử ngoại tuyến. Chạy từ gốc dự án bằng `python docs/StealAFish/tai-lieu/mo_phong.py`. [Mã tham chiếu](tai-lieu/mo_phong.py) có kiểm tra lệnh lặp, đủ 100 giá trị đầu vào mỗi bậc và mô phỏng 500.000 chuỗi. Không phải dịch vụ lưu dữ liệu Roblox.

### Tốc độ tàu và thời gian đi

Mô hình giây một chuyến = 2 × quãng một chiều / tốc độ + thời gian lặn + 18. Chưa mô phỏng va chạm, cua, thời gian tải và thời gian xem đồ. Tàu sau hữu ích khi quay lại vùng cũ. Ví dụ tại rạn, bè tốn 30 giây cả đi lẫn về, xuồng 20 giây. Khảo sát sò chuẩn luôn dùng bè.

| Tàu và vùng tự do tương ứng | Dấu mở | Lặn, giây | Cả chuyến, giây | Thời gian tích lũy theo tuyến mẫu trước khi mở |
|---|---:|---:|---:|---:|
| Bè · Rạn | 0 | 72 | 120 | 0 |
| Xuồng · Xác tàu | 2 | 95 | 153 | 4 phút |
| Buồm · Miệng phun | 6 | 110 | 178 | 14 phút 12 giây |
| Ca nô · Vòm băng | 12 | 130 | 208 | 32 phút |
| Tàu khảo sát · Vực đèn | 20 | 145 | 233 | 59 phút 44 giây |

Giả định luôn về thành công tại vùng mới nhất, đủ tiền từ bể, nâng ngay và không chờ. Đây là thời gian theo tuyến mẫu, người quay lại rạn có thể nhanh hơn. Chi phí trọn bộ $57.642.300. Nếu chỉ có $5/s, riêng xuồng cần 100 giây và buồm cần thêm 1.960 giây. Nút **Để sau** bảo toàn dấu. Người chơi có thể quay lại sông để nâng thu nhập tại nhà. Không giao nhiệm vụ ép mua nâng cấp khi thiếu Cash. Theo dõi riêng thời gian kẹt vì tiền và vì dấu.

## Phòng nghiên cứu · tính giá và rủi ro

## Quy ước giá

R là số lần Rebirth đã hoàn tất. B(r) là CashRequired tại cấp min(r + 1, 32) của [RebirthConfig](../../StudioRevision/RebirthPatch/RebirthConfig.luau) trong bản Studio đã kiểm tra. Dùng giá cấp cuối làm chuẩn ở R32, không mở thêm Rebirth. Tài khoản đạt trần ô sớm vẫn dùng R thực. Mỗi giá niêm yết làm tròn lên một Cash. Khóa bảng giá theo phiên bản để bản vá Rebirth về sau không tự tăng giá món đã báo.

| R | B(r) | Tỷ lệ tính phí một thử nghiệm | Phí | Trung bình nếu luôn thử | Trung bình / B |
|---:|---:|---:|---:|---:|---:|
| 0 | 2.500 | 8% | 200 | 200 | 8% |
| 4 | 49.000 | 8% | 3.920 | 5.448,8 | 11,12% |
| 10 | 4.160.000 | 6% | 249.600 | 468.000 | 11,25% |
| 18 | 284.000.000 | 5% | 14.200.000 | 35.863.963,75 | 12,63% |
| 28 | 11.800.000.000 | 4% | 472.000.000 | 1.551.976.562,5 | 13,15% |

Đây là giá một cấp của một nhánh. Cả bảy nhánh cấp V riêng phần V tiêu trung bình gần 92,07% B(28). Không giao nhiệm vụ buộc nâng hết. Công nghệ là khoản chi hữu hạn. Khi đã nâng tối đa, các dịch vụ trang trí và hoạt động theo mùa tiếp nhận phần tiền dư. [Roblox về cân bằng kinh tế](https://create.roblox.com/docs/production/game-design/balance-virtual-economies) khuyến nghị đánh giá chi phí theo tốc độ kiếm tài nguyên.

## Tính xác suất, tiền và thời gian

Gọi c là phí một lần, p là xác suất thành công thường, q = 1 − p, N là lượt bắt buộc thành công. Sau f lần hỏng còn m = N − f lượt.

- Trước lượt cuối, xác suất kết thúc ở lượt k là q^(k−1) × p. Xác suất cần tới lượt cuối là q^(N−1). Lượt cuối luôn thành công.
- Số lượt kỳ vọng còn lại là 1 + q + … + q^(m−1). Giá mua thẳng bằng c nhân tổng này rồi làm tròn lên. Trần chi thêm là m × c. Đây là giá khi **đã biết** những lần trước thất bại, không lấy giá ban đầu trừ phí cũ.
- Cấp III có bốn xác suất kết thúc 50%, 25%, 12,5%, 12,5%. Tương ứng chi $249.600, $499.200, $748.800 hoặc $998.400. Trả thẳng $468.000 loại bỏ biến động. Thử một lần rồi mua chắc nếu hỏng tốn tối đa $686.400.
- Riêng cấp V có 23,73% người thử phải tới lượt 6. Nếu muốn giảm chuỗi xấu, thử trần 4 lượt với cùng phí và xác suất. Kỳ vọng còn 2,734375 lượt, tổng trần $1.888.000.000. Phải cập nhật giá mua thẳng tương ứng trước khi thử. Không sửa tỷ lệ giữa một chuỗi.

## So hai phương án cấp V trước khi quyết định

| Thuộc tính | A · Mốc 6 như bảng gốc | B · Mốc 4 thử thay thế |
|---|---:|---:|
| Phí và xác suất thường | $472 triệu · 25% | $472 triệu · 25% |
| Rủi ro phải trả đủ số lượt | 23,73% | 42,19% |
| Số lần hỏng tối đa | 5 | 3 |
| Mua chắc ban đầu | $1.551.976.563 | $1.290.625.000 |
| Trần phí | $2.832.000.000 | $1.888.000.000 |

Với B, số người chạm trần tăng vì lần bảo đảm đến sớm. Người kém may nhất tiết kiệm $944 triệu. Ưu tiên thử B khi mở tới cấp V nếu mục tiêu là giảm chuỗi thất bại. Mô phỏng phía dưới vẫn dùng A để có số đối chiếu. Không áp dụng song song hai trần cho cùng một nhánh của một tài khoản.

## Kiểm tra độ nhạy với đàn cá

Mỗi hàng giả định đúng một cá của bậc đang nhắm tới, thu nhập cơ bản thấp nhất bậc, hệ số Rebirth hiện tại, không đột biến, không cộng nghiên cứu. Đây là mốc so sánh, **không phải** dự báo thời lượng phiên hoặc đàn đủ điều kiện Rebirth. Giả định thu tiền ngay, không mất cá.

| R | Cá mẫu | Cash/giây | Giây để kiếm phí trung bình | Giây để kiếm tổng trần |
|---:|---|---:|---:|---:|
| 0 | Rare | 18 | 11,1 | 11,1 |
| 4 | Epic | 306 | 17,8 | 38,4 |
| 10 | Legendary | 6.300 | 74,3 | 158,5 |
| 18 | Sea God | 315.000 | 113,9 | 225,4 |
| 28 | Titan | 28.000.000 | 55,4 | 101,1 |

Ở R0 chỉ có cá hề $5/s thì $200 mất 40 giây. Một cá hề nhận +2% vẫn chỉ cho floor(5 × 1,02) = 5. Hiển thị chênh lệch thực trước khi bán. Ở R18, ba cá mẫu thay vì một làm thời gian trung bình xuống khoảng 38 giây. Cá mạnh hoặc nhiều đột biến có thể khiến giá cuối game quá nhẹ.

**Thời gian hoàn vốn** khác thời gian tích tiền. Với một Legendary ở R10, tăng từ +4% lên +6% thêm $126/s. Giá thẳng $468.000 mất gần 62 phút để hoàn riêng phần tăng nếu đàn cá không đổi. Đừng quảng cáo mua cấp này giúp lên Rebirth ngay. Hiển thị thời gian hoàn vốn ước tính theo chênh lệch thực và bỏ ước tính nếu chênh lệch bằng 0.

## Kết quả mô phỏng cục bộ

Python 3.14, hạt giống cố định, 100.000 chuỗi mỗi cấp, kể cả cấp I chắc chắn. Tất cả đều chọn thử cho tới khi thành công. Không sử dụng dữ liệu người chơi.

| Cấp | Phí trung bình mô phỏng | Số chuỗi dùng lượt cuối | Xác suất lý thuyết tới lượt cuối |
|---|---:|---:|---:|
| I | 200 | 100.000 | 100% |
| II | 5.446,29 | 8.929 | 9% |
| III | 468.434,30 | 12.495 | 12,50% |
| IV | 35.917.906 | 18.071 | 17,85% |
| V | 1.553.049.920 | 23.755 | 23,73% |

Sai lệch trung bình so với kỳ vọng dưới 0,2% ở từng hàng. Chỉ kiểm tra mô hình giá và bộ đếm. Chưa xác minh triển khai Luau, hành vi người thật, tác động lên khả năng giữ chân hoặc doanh thu.

## Mã chạy lại với Python chuẩn

```python
from fractions import Fraction as F
from math import ceil
from random import Random

# Giá Rebirth 1 đến 32 trong Studio
B = [2500,7100,15200,30300,49000,139000,276000,485000,810000,2080000,4160000,6630000,10400000,24000000,41200000,62300000,76500000,171000000,284000000,417000000,480000000,856000000,1400000000,2020000000,2330000000,4400000000,7080000000,10200000000,11800000000,23900000000,38200000000,54000000000]
# R, tỷ lệ thành công %, số lượt tối đa, phí % B, thu mỗi giây
rows = [(0,100,1,8,18), (4,70,3,8,306), (10,50,4,6,6300),
        (18,35,5,5,315000), (28,25,6,4,28000000)]
rng = Random(102237113296729)
trials = 100_000
for r, pct, n, rate, income in rows:
    c = ceil(F(B[r]*rate,100))
    q = F(100-pct,100)
    direct = [ceil(c*sum(q**j for j in range(n-f))) for f in range(n)]
    probs = [q**i*(1-q) for i in range(n-1)] + [q**(n-1)]
    mean = sum((i+1)*c*prob for i,prob in enumerate(probs))
    assert sum(probs)==1 and ceil(mean)==direct[0] and direct[-1]==c
    assert all(f*c+d<=n*c for f,d in enumerate(direct))
    hits = [0]*n
    for _ in range(trials):
        i = 0
        while i<n-1 and rng.randrange(100)>=pct:
            i += 1
        hits[i] += 1
    observed = sum((i+1)*c*h for i,h in enumerate(hits))/trials
    assert abs(observed/float(mean)-1)<0.01
    print(r,c,direct,round(float(mean),3),observed,hits,
          round(float(mean)/income,1),round(n*c/income,1))
assert [B[i]//5 for i in (0,4,10,18)] == [500,9800,832000,56800000]
assert sum([30,30,30,15,15,8,7,4,11])==150
```

Chạy nguyên khối theo đúng thứ tự. Các cột in lần lượt là R, phí, dãy giá mua thẳng theo số lần hỏng, trung bình lý thuyết, trung bình mô phỏng, số lần kết thúc ở từng lượt, thời gian trung bình và thời gian tới trần.
