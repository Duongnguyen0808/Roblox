---
name: game-3d-pbr
description: "Diagnose mesh, shading, material and texture import issues. Use for plastic-looking assets, UV errors, PBR maps, lighting or geometry budgets."
---

# Diagnose one asset under controlled conditions

1. Confirm ownership and whether the source is a DCC file, imported mesh, prefab, linked package or editor object. Record dimensions, collision, sockets, pivot and the closest normal camera distance. Work on an isolated approved variant. Keep a reversible source.
2. Inspect an untextured silhouette first. Fix proportion, contact with ground, repeated shapes and bevel scale. Use a neutral test light, then the existing level light. Do not change the whole scene to flatter one prop. Compare a neutral material under the same light to distinguish material issues from exposure.
3. Inspect UV stretch, seam placement, texel density, smoothing and tangent basis. Verify expected normal orientation, color-space interpretation, alpha mode and roughness versus gloss. Keep stylized variation deliberate. Do not invent texture or asset IDs.
4. Roblox uses SurfaceAppearance on a MeshPart for per-mesh PBR. Match ColorMap, NormalMap in OpenGL Y+ tangent space, RoughnessMap and MetalnessMap. Separate packed channels before applying them when needed. Wood, painted nonmetal surfaces and leaves are generally nonmetal. Use roughness variation tied to wear, grain or moisture. Check normal direction with light from both sides.
5. Choose the smallest sufficient texture at intended viewing distance. Reuse materials and simple collision shapes. Validate orientation, scale, collision, pivots, attachment alignment, asset rights and memory on import. Check distance transitions and lower quality. Record paths, creator, source, license, transform and in-engine ID in `gamekit/templates/ASSETS.md`.

| Symptom | Discriminating check | First remedy |
|---|---|---|
| Wet-looking wood | Swap only roughness for a known matte value | Check inverted gloss and channel packing |
| Dents look raised | Rotate a side light across the normal map | Verify Y convention and tangent basis |
| Toy-like outline | Hide textures and compare at play distance | Vary silhouette and edge width |
| Foliage shimmers | Compare close and distant alpha edges | Check padding, mip behavior and layer count |
| Asset looks fine only in preview | Match exposure, scale and renderer | Compare the actual target scene before editing |
