# Steal a Fish — yêu cầu triển khai cho Codex

## Mục tiêu
Nâng cấp project Roblox hiện tại theo hai ảnh concept trong `references/`. Đây là ảnh mục tiêu đã được người dùng duyệt, không phải ảnh render của mesh hiện có. Giữ gameplay Steal a Brainrot-style: sáu căn cứ, cá bơi qua kênh trung tâm, mua, thu tiền, đánh cắp, bảo vệ, Rebirth, lưu dữ liệu. Không đổi kinh tế game hoặc xóa dữ liệu. Đọc source trước khi sửa, sử dụng module hiện có.

## 50 sinh vật
Đọc `fish_visual_config.json` (đúng 50 ID). `starter_meshes/` chứa 50 GLB nền chưa rig và chưa có texture PBR hoàn chỉnh; không coi chúng là asset cuối. Mỗi loài thật phải có hình dáng, vây, đuôi, mắt, tỷ lệ, hoa văn giống sinh vật thật. Tham khảo ảnh có nguồn từ NOAA, FishBase, Wikimedia Commons; ghi URL tham khảo và giấy phép nếu tái sử dụng asset. Sinh vật cổ đại tham khảo phục dựng khoa học; Kraken, Leviathan, Abyssal Sea Serpent dùng thiết kế giả tưởng riêng. Ảnh concept không phải danh sách định danh chính xác 50 loài: manifest mới là nguồn danh sách chuẩn.

Dùng Blender Python bpy hoặc mesh có giấy phép phù hợp để dựng thân mesh liên tục, smooth shading, UV, texture, rig. Không ghép cầu/trụ làm cá. Giữ phong cách Roblox semi-realistic, không chibi. Ưu tiên sửa clownfish, tuna, lionfish, pufferfish, ray, bốn OG trước, render kiểm tra rồi triển khai các loài còn lại. Xuất FBX hoặc GLB tương thích quy trình import hiện tại; lưu ảnh preview từng loài. Kiểm tra pivot, hướng đầu, trục lên và tỷ lệ sau import, không giả định trục của GLB giống trục Roblox. Không tạo Asset ID giả. Nếu thiếu Blender/Studio/quyền upload, ghi rõ bước còn thiếu và không tuyên bố đã hoàn tất.

## Kích thước và aura
Dùng chiều dài mục tiêu trong JSON làm thông số thử nghiệm (studs), scale đồng nhất dựa trên bounding box/trục thân, giữ tỷ lệ hình học. Common nhỏ nhất, OG lớn nhất nhìn rõ sự khác biệt. Trong bể, fit model theo kích thước bể để không xuyên kính, giữ khác biệt tương đối. Cá to không được chặn lối đi; hitbox tương tác riêng. Aura là lớp hiệu ứng độc lập, không sơn đè mất màu thật: Common không aura, Rare xanh nhẹ, Epic tím, Legendary vàng, Mythic đỏ, Sea God cyan, Secret tím tối; OG có hiệu ứng riêng theo JSON. Leviathan điện cyan, cá mập trắng năng lượng đỏ, Orca dòng nước xanh trắng, cá voi xanh sóng xanh. Dùng ParticleEmitter/Beam/Highlight nhẹ, giới hạn mật độ, không che cá. Mutation và Trait hiện có giữ nguyên, hiệu ứng phối hợp không chồng quá mức.

## Animation
Cá xuất hiện và bơi bình thường, không có cinematic spawn. Tốc độ mục tiêu 3–4 studs/s (tinh chỉnh theo chiều dài kênh, khoảng 40–60 giây đi hết đường). Animation không thay đổi vận tốc gameplay. Cá mập/cá ngừ vẫy đuôi ngang, cá voi/Orca vẫy đuôi dọc, cá đuối vỗ vây, mực/bạch tuộc co duỗi xúc tu, Leviathan uốn thân nhiều xương theo sóng. Xoay hướng mượt khi mua, idle bơi trong bể, đánh cắp có bong bóng vận chuyển. Dùng Animator/Bone/Motor6D phù hợp rig; client nội suy và quản lý hiệu ứng tập trung, server giữ quyền sở hữu và logic. Không gửi remote mỗi frame.

## Base và map
Bám bố cục game hiện tại, không biến thành công trình quá phức tạp: 6 base đối diện kênh cá, mỗi base lối đi giữa, 3 bể trái + 3 bể phải ở tầng trệt, pad thu tiền hướng vào lối đi, cổng khóa phía trước, cầu thang cuối. Tham khảo `references/base_visual_target.png` về kính, khung, đèn, vật liệu, không bắt buộc sao chép mọi chi tiết. Mở tầng theo Rebirth; nếu chưa có cấu hình, dùng đề xuất tầng trệt 6 slot, Rebirth 1/3/5/10 mở lần lượt thêm 6 slot (tối đa 30). Nếu đã có cấu hình tiến trình, giữ nguyên và đồng bộ bố cục. Bảo vệ tất cả tầng, xác thực server cả khi người chơi tiếp cận từ mái hoặc cầu thang. Không để collision chặn hành lang.

Kênh nước: kiểm tra lớp mesh/Part chồng nhau gây z-fighting, chỉ dùng một hệ thống nước chính; ưu tiên Terrain Water với đáy cát, bờ đá, độ trong hợp lý, gợn nhẹ. Giữ lối đi bộ và mua cá thuận tiện. Lighting Realistic nếu Studio hỗ trợ, GlobalShadows, vật liệu phù hợp, PBR khi có texture hợp lệ; hạn chế neon, bloom và nguồn sáng động. Rong biển, bong bóng, caustics nhẹ; LOD và culling cho trang trí. BillboardGui nhỏ, giới hạn khoảng cách; không chồng chữ.

## Người chơi mới và kiểm thử
Cấp Clownfish miễn phí đúng một lần, đặt bể đầu tiên bên trái, thu nhập hoạt động ngay, lưu cờ cấp cá cùng dữ liệu sở hữu. HUD phải đồng bộ (1/6 sau khi cấp thành công, thu nhập lấy từ server). Không cấp lại khi reconnect; xử lý lỗi load/save an toàn. Giữ thời gian bảo vệ người mới hiện có (nếu chưa có, đề xuất 120 giây). Kiểm thử mua đồng thời, full slot, đánh cắp, khóa mọi tầng, mở tầng, reconnect, starter fish, collision, bơi và hiệu năng 6 người chơi. Báo cáo file đã sửa, asset thật đã import, ảnh preview, lỗi và các bước thủ công còn lại. Không chỉ trả kế hoạch; thực hiện trong project khi có quyền truy cập.

## Tiêu chí nghiệm thu
- Đủ 50 ID duy nhất, không thay bằng cá trùng hình đổi màu; đối chiếu từng loài với reference.
- Có khác biệt kích thước, aura đúng độ hiếm, animation bơi đúng nhóm sinh học.
- Sáu base, lối giữa, bể hai bên, tầng mở khóa hoạt động, không phá gameplay.
- Nước không ô vuông/mảng trắng lỗi, chữ không che model, bóng đổ tự nhiên.
- Không tuyên bố đạt chất lượng concept, FPS, upload hay test nếu chưa thực sự kiểm chứng.
