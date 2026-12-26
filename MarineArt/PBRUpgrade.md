# Nâng cấp 149 loài PBR & Aura 3D • Steal A Fish

Nhóm Roblox: `412217398` • Place ID: `102237113296729`

## 1. Hoàn tất 150/150 model cá có `SurfaceAppearance` PBR
- **1 loài đã nâng sẵn (giữ nguyên)**: `blue_shark` (`PelagicBlue`, Mesh `130958081649924`, 13.192 tam giác).
- **149 loài còn lại**: đã dựng lại bằng `upgrade_all_pbr.py` (nội suy Catmull-Rom mượt hơn, vây airfoil, mắt đa lớp bóng, texture `BaseColor` + `Normal` + `Roughness` + `Metalness` theo họ sinh vật: vảy/răng da cá mập, nếp cổ cá voi, ánh kim cá nổi, mai giáp giáp xác, gân vỏ sò/san hô, sứa trong mờ, da mực/bạch tuộc).
- Tất cả 150/150 model trong `ReplicatedStorage.Assets.OceanWildlife` đã kiểm tra: có `SurfaceAppearance` đủ 3 bản đồ (`ColorMap`, `NormalMap`, `RoughnessMap`), đúng `JointCount`, và đúng xương `_Spine0..N`.
- Bản cũ của 149 loài được lưu tại `ServerStorage.MarinePrevious85`.
- Lưu ý: `sea_pen` dùng 2 xương (`JointCount = 2`, khớp đúng bản gốc) do Roblox tự lược xương có trọng số 0 khi nhập mesh thẳng đứng.

| Gói | Asset ID | Số loài | Độ phân giải PBR/loài |
|---|---:|---:|---|
| `AuraMeshes3D` | `98368091127266` | 8 mesh aura 3D | — |
| `PBR_Hero1` | `94186437157175` | 4 | 512×512 (atlas 1024×1024 2×2) |
| `PBR_Hero2` | `92690977373264` | 4 | 512×512 |
| `PBR_Hero3` | `114259382424275` | 4 | 512×512 |
| `PBR_Set01` | `90352513368031` | 9 | 341×341 (atlas 1024×1024 3×3) |
| `PBR_Set02` | `139996515545592` | 9 | 341×341 |
| `PBR_Set03` | `82449439270019` | 9 | 341×341 |
| `PBR_Set04` | `133477128578151` | 9 | 341×341 |
| `PBR_Set05` | `91735799441911` | 9 | 341×341 |
| `PBR_Set06` | `93324531585981` | 9 | 341×341 |
| `PBR_Set07` | `129999164259219` | 9 | 341×341 |
| `PBR_Set08` | `139695254578916` | 9 | 341×341 |
| `PBR_Set09` | `129399544226997` | 9 | 341×341 |
| `PBR_Set10` | `104930232807307` | 9 | 341×341 |
| `PBR_Set11` | `135784461954055` | 9 | 341×341 |
| `PBR_Set12` | `110175329776031` | 9 | 341×341 |
| `PBR_Set13` | `101612276318669` | 9 | 341×341 |
| `PBR_Set14` | `134894543645526` | 9 | 341×341 |
| `PBR_Set15` | `107162113454807` | 9 | 341×341 |
| `PBR_Set16` | `102935607348772` | 2 | 341×341 |

## 2. Nâng cấp Aura lên 3D Volumetric
- Bộ 8 mesh 3D lưu tại `ReplicatedStorage.Assets.AuraMeshes` (từ `AuraMeshes.glb` / `aura_meshes.py`):
  - `AuraTorus`, `AuraCrownRing`, `AuraHelix`, `AuraShard`, `AuraBoltArc`, `AuraWaveRing`, `AuraRuneBand`, `AuraShell`.
- Đã cập nhật trực tiếp trong Studio:
  - `StarterPlayer.StarterPlayerScripts.Fish.AuraController`: thay `Beam`/`Trail` 2D bằng hệ thống aura 3D phân cấp 9 bậc độ hiếm (Common → Titan) + hiệu ứng riêng cho `leviathan`, `orca`, `blue_whale`, `great_white_shark`.
  - `StarterPlayer.StarterPlayerScripts.Fish.MutationLayers`: 11 đột biến (`Golden`, `Diamond`, `Toxic`, `Frozen`, `Magma`, `Shadow`, `Rainbow`, `Cosmic`, `Abyssal`, `Tsunami`, `Aurora`) dùng mesh 3D, vật liệu `Metal`/`Glass`/`Ice`/`Neon`/`ForceField`, pha lê quay quỹ đạo và hạt phụ trợ tiết chế.
  - `StarterPlayer.StarterPlayerScripts.Fish.FishAnimationController`: thêm `AuraController.Sync(r, t, len)` mỗi frame sau `Service.Place` để aura 3D bám mượt không trễ.
- Bản script aura 2D cũ được sao lưu tại `ServerStorage.Aura2DBackup`.
- Tệp `AllFish3D.html` hiển thị ảnh render cục bộ của cá PBR mới, bảng so sánh trước/sau và mô phỏng aura 3D.
- Lưu ý gói (package): các bản đã xử lý nằm cục bộ trong `OceanWildlife` và `AuraMeshes` (đã tách khỏi package link), vì vậy nếu cập nhật lại từ package gốc trên Cloud cần chạy lại bước chuẩn hóa trục/xương/`JointCount`.

## 3. Cập nhật v100 — 8 sự kiện thời tiết thực tế, bầu trời tối, Aura sạch cho cá thường & 2 loài dựng lại chuẩn sinh học
- **Texture dải cực quang mới**: `AuroraBeam_Real` (`rbxassetid://109721876465411`, từ `MarineArt/AuroraBeam.png` — xem trước ở `MarineArt/AuroraBeamPreview.png`), tia sáng dọc liền mạch ngọc lục bảo → xanh ngọc → tím.
- **`StarterPlayer.StarterPlayerScripts.TideView`**: bỏ hoàn toàn 6 thanh trụ neon (`Cylinder = 0` trên mọi sự kiện), vẽ lại cả **8 sự kiện**:
  - **Aurora (Cực quang)**: 4 dải rèm `Beam` cong chữ S uốn lượn trên trời đêm `00:15` + sao lấp lánh + sương nhẹ trên sông.
  - **Shadow (Nhật thực)**: mặt trăng tối che nhật thực + 2 vòng hào quang tím-trắng (`AuraTorus`) + khí plasma + khói bóng tối dọc sông (`22:48`).
  - **Rainbow (Cầu vồng)**: vòng cung 7 màu cong mượt mờ dần 2 chân trời + sương lấp lánh sau mưa (`15:12`).
  - **Tsunami (Sóng thần)**: mưa xiên theo gió + 5 lớp sóng kính xanh và bọt trắng cuộn dọc sông (`17:21`).
  - **Magma (Dung nham)**: tàn lửa, khói tro núi lửa dọc 2 bờ sông + dải ráng đỏ trên bầu trời (`18:39`).
  - **Frozen (Bão tuyết)**: tuyết rơi xiên theo gió + bụi băng lấp lánh + lớp tuyết phủ trên cầu tàu/sàn (`16:30`).
  - **Cosmic (Vũ trụ)**: rèm tinh vân tím-lam trên trời đêm `00:45` + 4 sao băng bay chéo.
  - **Abyssal (Vực thẳm)**: bóng sinh vật phát quang (bioluminescence) nổi từ mặt sông + dải quang học đại dương sâu (`01:24`).
- **`StarterPlayer.StarterPlayerScripts.World.EnvironmentController`**: thêm `EVENT_CLOCK` và `EVENT_ATMOS` để các sự kiện đêm thực sự tối bầu trời thay vì kẹt ở `13:00` giữa trưa.
- **`ReplicatedStorage.Modules.Config.MutationConfig`**: chuyển `C.Schedule` sang hoán vị ngẫu nhiên theo từng chu kỳ 8 sự kiện (kiểm tra 200 slot liên tiếp: **0 lần lặp kề nhau**, phân bố đều 24–26 lần/sự kiện).
- **`StarterPlayer.StarterPlayerScripts.Fish.AuraController` & `MutationLayers`**:
  - Cá thường bậc 1–5 (không đột biến): **không còn khói mờ / highlight / vòng hào quang** (chỉ giữ bong bóng đuôi nhỏ, model PBR sắc nét).
  - Cá thường bậc 6–9 (Sea God+): chỉ giữ vòng mảnh thanh thoát + 2–4 tinh thể nhỏ + viền mảnh `OutlineTransparency = 0.72`.
  - Cá đột biến: hiệu ứng rõ nét hơn, giảm mờ sương (`0.64 → 0.84`), kích thước gọn trong lòng sông.
- **2 loài dựng lại chuẩn sinh học (v5)** — ảnh kiểm chứng: `MarineArt/V5_Mandarin_Hammerhead.jpg` & `MarineArt/V5_Mandarin_PixelCheck.jpg`:
  - `reef_mandarin_dragonet` (*Synchiropus splendidus*) trong `PBR_Set05_v5` (`124383957247430`, `ColorMap: 127263817358841`, `NormalMap: 92929144068780`, 4.024 tris): bỏ hẳn hoa văn ô vuông kiểu Minecraft, vẽ trực tiếp vân xoáy cam-xanh điện viền đen mượt trên tile 341×341, gai vây lưng đực cao vuốt cong, vây bụng quạt rộng, môi vểnh cam, mắt cam đỏ nổi bật.
  - `hammerhead_shark` (*Sphyrna mokarran*) trong `PBR_Hero3_v5` (`134096951950949`, `ColorMap: 125251147042064`, `NormalMap: 138636747414194`, 5.312 tris): đầu búa chữ T dẹt có khía lõm nhẹ chính giữa, mắt đặt sát hai đầu mút bên ngoài, vây lưng đầu tiên cao lưỡi liềm đặc trưng, 5 khe mang rõ nét, chuyển sắc lưng xám-oliu mượt xuống bụng trắng.
- Kiểm chứng live Play: 150/150 cá đủ `SurfaceAppearance` và xương hợp lệ (`blue_shark` giữ nguyên `130958081649924`), console 0 lỗi Lua. Đã lưu Cloud **version 100** (chưa Publish).
