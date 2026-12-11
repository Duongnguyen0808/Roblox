# Steal a Fish (Roblox)

Dự án game Roblox **Steal a Fish** (Ocean Simulator + Idle + Sưu tầm + PvP).

## Cấu trúc thư mục
- `StealAFish.rbxl` — File place Roblox Studio hoàn chỉnh (bao gồm Map Đại Dương, 6 căn cứ, 180 bể cá, UI và toàn bộ Script). Tải file này về mở bằng Roblox Studio là chạy ngay.
- `src/` — Toàn bộ mã nguồn Luau (`ReplicatedStorage`, `ServerScriptService`, `StarterGui`, `StarterPlayer`).
- `default.project.json` — File cấu hình Rojo để đồng bộ `src/` vào Roblox Studio nếu làm việc bằng VS Code / Git.
- `StealAFish_BlenderPipeline/` — Pipeline Python `bpy` dựng & xuất FBX 27 loài cá bằng Blender.
