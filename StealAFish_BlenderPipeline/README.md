# Steal a Fish — Blender `bpy` 3D Modeling & FBX Pipeline

## Yêu cầu
- Blender 3.6+ hoặc 4.x đã cài trên máy (có lệnh `blender` trong PATH).

## Cách chạy xuất hàng loạt 27 mô hình cá + Armature + Animation
```bash
blender --background --python procedural_fish_builder.py
```
Hoặc chạy file `run_export.bat`.

## Kết quả sinh ra (`exports_fbx/`)
- 27 file `.fbx` (`ca_com.fbx`, `ca_he.fbx`, `leviathan.fbx`, `ca_map_trang.fbx`, `orca.fbx`, `ca_voi_xanh.fbx`, ...) kèm xương `Spine_0..N`, trọng số tự động và keyframe animation.
- `asset_manifest.json`: Danh sách toàn bộ `FishId`, `Rarity`, `AnimationProfile`, `ModelScale`, `FBXFile` để import vào Roblox Studio (**Asset Manager -> Import 3D**), sau đó điền Asset ID thực tế vào `ReplicatedStorage.Modules.FishRegistry`.
