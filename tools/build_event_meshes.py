"""
Build 5 bespoke high-detail 3D PBR GLB meshes for Steal A Fish Tide Events:
  1. TsunamiWave.glb     - True curling C-profile ocean tsunami wave with undulating crest & lacy foam PBR
  2. OceanVolcano.glb    - Rugged craggy volcanic island mountain with sunken crater & carved glowing lava veins
  3. AbyssalEye.glb      - Detailed cosmic/dragon eye sphere with radiating bioluminescent iris & vertical slit pupil
  4. FluffyCloudBank.glb - Organic sculpted multi-lobe cumulus cloud bank with warm sunlit top & cool belly
  5. BandedPlanet.glb    - Swirling banded atmospheric gas-giant planet with storm vortex PBR

Every GLB embeds its own 1024x1024 (or 1024x512) PNG texture, has smooth outward normals,
clean UVs, and stays well under Roblox's 20,000-triangle MeshPart limit (~3k-7.5k tris each).
"""
import io
import json
import math
import os
import struct
import numpy as np
from PIL import Image, ImageFilter

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "event_meshes")
os.makedirs(OUT_DIR, exist_ok=True)


# ---------------------------------------------------------------------------
# Fast deterministic 2D / 3D value noise (pure numpy, zero external deps)
# ---------------------------------------------------------------------------
def hash2(ix, iy, seed=0):
    n = (ix * 374761393 + iy * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFFFF) / float(0xFFFFFF)


def noise2(x, y, seed=0):
    ix = np.floor(x).astype(np.int64)
    iy = np.floor(y).astype(np.int64)
    fx = x - ix
    fy = y - iy
    ux = fx * fx * (3.0 - 2.0 * fx)
    uy = fy * fy * (3.0 - 2.0 * fy)
    a = hash2(ix, iy, seed)
    b = hash2(ix + 1, iy, seed)
    c = hash2(ix, iy + 1, seed)
    d = hash2(ix + 1, iy + 1, seed)
    return (a * (1 - ux) + b * ux) * (1 - uy) + (c * (1 - ux) + d * ux) * uy


def fbm2(x, y, octaves=4, seed=0):
    val = np.zeros_like(x, dtype=np.float64)
    amp = 0.5
    freq = 1.0
    for o in range(octaves):
        val += amp * noise2(x * freq, y * freq, seed + o * 97)
        freq *= 2.03
        amp *= 0.5
    return val


def ridged2(x, y, octaves=4, seed=0):
    val = np.zeros_like(x, dtype=np.float64)
    amp = 0.55
    freq = 1.0
    for o in range(octaves):
        n = 1.0 - np.abs(noise2(x * freq, y * freq, seed + o * 131) * 2.0 - 1.0)
        val += amp * (n * n)
        freq *= 2.1
        amp *= 0.5
    return val


# ---------------------------------------------------------------------------
# Smooth vertex normals & minimal self-contained GLB 2.0 writer
# ---------------------------------------------------------------------------
def compute_normals(verts, tris):
    v = verts.astype(np.float64)
    norms = np.zeros_like(v)
    v0 = v[tris[:, 0]]
    v1 = v[tris[:, 1]]
    v2 = v[tris[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    np.add.at(norms, tris[:, 0], fn)
    np.add.at(norms, tris[:, 1], fn)
    np.add.at(norms, tris[:, 2], fn)
    lens = np.linalg.norm(norms, axis=1, keepdims=True)
    norms = np.where(lens > 1e-9, norms / np.maximum(lens, 1e-9), np.array([0.0, 1.0, 0.0]))
    return norms.astype(np.float32)


def write_glb(path, name, verts, uvs, tris, png_bytes, roughness=0.7, metallic=0.0, double_sided=False, alpha_mode="OPAQUE"):
    verts = np.ascontiguousarray(verts, dtype=np.float32)
    uvs = np.ascontiguousarray(uvs, dtype=np.float32)
    tris = np.ascontiguousarray(tris, dtype=np.uint32)
    norms = compute_normals(verts, tris)

    def pad4(b):
        rem = len(b) % 4
        return b + (b"\x00" * (4 - rem) if rem else b"")

    pos_b = pad4(verts.tobytes())
    nrm_b = pad4(norms.tobytes())
    uv_b = pad4(uvs.tobytes())
    idx_b = pad4(tris.tobytes())
    img_b = pad4(png_bytes)

    offsets = []
    cur = 0
    for chunk in (pos_b, nrm_b, uv_b, idx_b, img_b):
        offsets.append((cur, len(chunk)))
        cur += len(chunk)
    bin_blob = pos_b + nrm_b + uv_b + idx_b + img_b

    pmin = verts.min(axis=0).tolist()
    pmax = verts.max(axis=0).tolist()

    mat = {
        "name": name + "_Mat",
        "pbrMetallicRoughness": {
            "baseColorTexture": {"index": 0},
            "metallicFactor": float(metallic),
            "roughnessFactor": float(roughness),
        },
        "doubleSided": bool(double_sided),
    }
    if alpha_mode != "OPAQUE":
        mat["alphaMode"] = alpha_mode

    gltf = {
        "asset": {"version": "2.0", "generator": "StealAFish-EventSculptor"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": name, "mesh": 0}],
        "meshes": [{
            "name": name + "_Mesh",
            "primitives": [{
                "attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2},
                "indices": 3,
                "material": 0,
            }],
        }],
        "materials": [mat],
        "textures": [{"sampler": 0, "source": 0}],
        "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}],
        "images": [{"bufferView": 4, "mimeType": "image/png"}],
        "buffers": [{"byteLength": len(bin_blob)}],
        "bufferViews": [
            {"buffer": 0, "byteOffset": offsets[0][0], "byteLength": len(verts.tobytes()), "target": 34962},
            {"buffer": 0, "byteOffset": offsets[1][0], "byteLength": len(norms.tobytes()), "target": 34962},
            {"buffer": 0, "byteOffset": offsets[2][0], "byteLength": len(uvs.tobytes()), "target": 34962},
            {"buffer": 0, "byteOffset": offsets[3][0], "byteLength": len(tris.tobytes()), "target": 34963},
            {"buffer": 0, "byteOffset": offsets[4][0], "byteLength": len(png_bytes)},
        ],
        "accessors": [
            {"bufferView": 0, "componentType": 5126, "count": len(verts), "type": "VEC3", "min": pmin, "max": pmax},
            {"bufferView": 1, "componentType": 5126, "count": len(norms), "type": "VEC3"},
            {"bufferView": 2, "componentType": 5126, "count": len(uvs), "type": "VEC2"},
            {"bufferView": 3, "componentType": 5125, "count": tris.size, "type": "SCALAR"},
        ],
    }

    jbytes = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    jpad = (4 - len(jbytes) % 4) % 4
    jbytes += b" " * jpad

    total_len = 12 + 8 + len(jbytes) + 8 + len(bin_blob)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total_len))
        f.write(struct.pack("<II", len(jbytes), 0x4E4F534A))
        f.write(jbytes)
        f.write(struct.pack("<II", len(bin_blob), 0x004E4942))
        f.write(bin_blob)
    print(f"  WROTE {os.path.basename(path):22s} verts={len(verts):5d} tris={len(tris):5d} size={total_len/1024:6.1f} KB bounds=({pmax[0]-pmin[0]:.2f}x{pmax[1]-pmin[1]:.2f}x{pmax[2]-pmin[2]:.2f})")


def img_to_png_bytes(arr_rgb_or_rgba):
    mode = "RGBA" if arr_rgb_or_rgba.shape[2] == 4 else "RGB"
    im = Image.fromarray(np.clip(arr_rgb_or_rgba, 0, 255).astype(np.uint8), mode=mode)
    buf = io.BytesIO()
    im.save(buf, format="PNG", optimize=True)
    return buf.getvalue()


# ---------------------------------------------------------------------------
# 1. TSUNAMI WAVE: True curling C-profile ocean wave with organic crest & foam
# ---------------------------------------------------------------------------
def build_tsunami_wave():
    # Closed-profile parametric curling wave ribbon (nx across width X, nv around cross-section)
    # Wave travels toward +Z; front face is concave C-curve curling forward over +Z!
    nx, nv = 72, 42
    us = np.linspace(0.0, 1.0, nx)
    vs = np.linspace(0.0, 1.0, nv)  # 0..0.52 = back slope -> crest -> curling lip; 0.52..0.85 = concave barrel; 0.85..1.0 = flat bottom return

    verts = []
    uvs = []
    width = 24.0
    for i, u in enumerate(us):
        x = (u - 0.5) * width
        # Organic wave-crest modulation along the width so it looks like real surging ocean water, NOT a straight pipe!
        crest_mod = 1.0 + 0.14 * math.sin(u * math.pi * 6.0) + 0.08 * math.cos(u * math.pi * 13.0 + 0.7)
        curl_mod = 1.0 + 0.12 * math.sin(u * math.pi * 8.0 + 1.2)
        z_bow = math.sin(u * math.pi) * 1.4  # slight sweeping arc forward in center

        for j, v in enumerate(vs):
            # Parametric curling wave cross-section in (y, z)
            if v <= 0.36:
                # Smooth rising ocean back slope (-Z -> crest)
                t = v / 0.36
                z = -6.2 + t * 5.6
                y = (t ** 1.45) * 6.4 * crest_mod
            elif v <= 0.58:
                # Dramatic overhanging curling wave crest & lip (+Z hook!)
                t = (v - 0.36) / 0.22
                ang = math.pi * 0.5 - t * math.pi * 1.08  # +90deg -> -104deg curling down
                rad = 2.05 * curl_mod
                z = -0.6 + math.cos(ang) * rad * 1.35 + 1.8 * t
                y = (4.55 + math.sin(ang) * rad * 0.92) * crest_mod
            elif v <= 0.86:
                # Deep sweeping concave tube face curving down into the forward surge!
                t = (v - 0.58) / 0.28
                z = (1.15 - math.sin(t * math.pi * 0.82) * 1.55) + t * 3.4
                y = ((2.45 * (1.0 - t) ** 1.25) + 0.18) * crest_mod
            else:
                # Bottom closure back to trailing base
                t = (v - 0.86) / 0.14
                z = 4.55 * (1.0 - t) + (-6.2) * t
                y = 0.05

            # Add organic multi-scale surface water chop ripples (stronger on slopes/barrel, calmer at bottom)
            chop = (0.22 * math.sin(u * 28.0 + v * 19.0) + 0.14 * math.cos(u * 47.0 - v * 31.0)) * min(1.0, y / 1.5)
            verts.append([x, max(0.0, y + chop * 0.55), z + z_bow + chop * 0.45])
            uvs.append([u * 3.0, v])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = []
    for i in range(nx - 1):
        for j in range(nv - 1):
            a = i * nv + j
            b = (i + 1) * nv + j
            c = (i + 1) * nv + (j + 1)
            d = i * nv + (j + 1)
            tris.append([a, c, b])
            tris.append([a, d, c])
    tris = np.array(tris, dtype=np.uint32)

    # Paint rich 1024x1024 ocean wave + frothy whitecap lace texture!
    H, W = 1024, 1024
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    u = xx / W
    v = yy / H  # matches mesh v: 0=back base, 0.36..0.58=curling foam crest, 0.58..0.86=turquoise concave barrel

    # Tileable-ish water streaks & foam lace
    swirl = fbm2(u * 14.0, v * 10.0, octaves=4, seed=11)
    lace = ridged2(u * 26.0 + swirl * 2.2, v * 22.0 + swirl * 1.8, octaves=4, seed=29)
    streaks = ridged2(u * 36.0, v * 8.0 + swirl * 1.4, octaves=3, seed=41)

    # Base deep-to-turquoise ocean gradient
    deep = np.array([10.0, 56.0, 118.0])
    mid = np.array([18.0, 128.0, 184.0])
    aqua = np.array([62.0, 206.0, 232.0])
    foam = np.array([242.0, 252.0, 255.0])

    # Crest glow factor peaks around curling lip & upper barrel (v ~ 0.34..0.72)
    turq_mask = np.clip(np.exp(-((v - 0.56) / 0.24) ** 2), 0.0, 1.0)
    rgb = deep[None, None, :] * (1 - turq_mask[..., None]) + mid[None, None, :] * turq_mask[..., None]
    barrel_glow = np.clip(np.exp(-((v - 0.62) / 0.14) ** 2) * (0.65 + 0.35 * swirl), 0.0, 1.0)
    rgb = rgb * (1 - barrel_glow[..., None] * 0.72) + aqua[None, None, :] * (barrel_glow[..., None] * 0.72)

    # Frothy whitecap breaking lip (strongest at v = 0.42..0.58 + frothy foam veins running down barrel!)
    crest_foam = np.clip(np.exp(-((v - 0.49) / 0.085) ** 2) * (0.55 + 0.85 * lace), 0.0, 1.0)
    vein_foam = np.clip((lace ** 2.2) * np.exp(-((v - 0.52) / 0.26) ** 2) * 1.15, 0.0, 0.88)
    streak_foam = np.clip((streaks ** 2.6) * np.exp(-((v - 0.70) / 0.18) ** 2) * 0.75, 0.0, 0.65)
    base_spray = np.clip(np.exp(-((v - 0.83) / 0.06) ** 2) * (0.4 + 0.8 * lace), 0.0, 0.85)
    f_mask = np.clip(np.maximum.reduce([crest_foam, vein_foam, streak_foam, base_spray]), 0.0, 1.0)
    rgb = rgb * (1 - f_mask[..., None]) + foam[None, None, :] * f_mask[..., None]

    write_glb(
        os.path.join(OUT_DIR, "TsunamiWave.glb"),
        "TsunamiWave",
        verts, uvs, tris,
        img_to_png_bytes(rgb),
        roughness=0.22, metallic=0.04, double_sided=True,
    )


# ---------------------------------------------------------------------------
# 2. OCEAN VOLCANO: Rugged craggy mountain with sunken crater & carved lava veins
# ---------------------------------------------------------------------------
def build_ocean_volcano():
    # Polar grid from summit crater center (r=0) out to ragged rocky ocean coastline (r=1)
    n_ang = 76
    n_rad = 44
    angs = np.linspace(0.0, math.pi * 2.0, n_ang)
    rads = np.linspace(0.0, 1.0, n_rad)

    verts = []
    uvs = []
    # 5 organic lava river channel angles
    vein_angles = [0.35, 1.48, 2.62, 3.95, 5.20]

    for j, r in enumerate(rads):
        for i, a in enumerate(angs):
            ca, sa = math.cos(a), math.sin(a)
            # Jagged rocky coastline radius perturbation
            coast_r = 12.0 * (1.0 + 0.16 * math.sin(a * 3.0 + 0.4) + 0.10 * math.cos(a * 5.0 - 0.8) + 0.06 * math.sin(a * 9.0))
            wx = ca * r * coast_r
            wz = sa * r * coast_r

            # Mountain profile: sunken caldera bowl at r < 0.17, jagged rim at r ~ 0.19, sweeping steep slopes out to sea cliffs
            if r < 0.175:
                # Deep sunken glowing lava caldera crater!
                t = r / 0.175
                h = 7.4 + (t ** 2.4) * 2.4
            else:
                t = (r - 0.175) / 0.825
                # Classic concave stratovolcano profile (steep near top, flaring gracefully at sea level!)
                h = 9.8 * ((1.0 - t) ** 1.55)
                # Craggy radial ridges & erosion gullies!
                nx_s = ca * r * 3.8 + 10.0
                nz_s = sa * r * 3.8 + 10.0
                crag = float(ridged2(np.array([nx_s]), np.array([nz_s]), octaves=4, seed=71)[0])
                rough = float(fbm2(np.array([nx_s * 1.8]), np.array([nz_s * 1.8]), octaves=3, seed=93)[0])
                ridge_amp = math.sin(min(1.0, t * 1.15) * math.pi) * 2.15
                h += (crag - 0.35) * ridge_amp + (rough - 0.5) * 0.9 * (1.0 - t * 0.4)
                # Carve slight gullies where lava streams flow!
                for va in vein_angles:
                    da = abs(math.atan2(math.sin(a - va - 0.22 * math.sin(r * 9.0)), math.cos(a - va - 0.22 * math.sin(r * 9.0))))
                    if da < 0.14:
                        h -= (1.0 - da / 0.14) * 0.45 * math.sin(t * math.pi)
                # Jagged volcanic rim peaks around caldera
                rim_bump = math.exp(-((r - 0.20) / 0.05) ** 2) * (0.65 * math.sin(a * 5.0 + 1.1) + 0.45 * math.cos(a * 8.0))
                h += rim_bump
            if j == n_rad - 1:
                h = -0.5  # tuck cleanly below water surface

            verts.append([wx, h, wz])
            uvs.append([0.5 + ca * r * 0.49, 0.5 + sa * r * 0.49])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = []
    for j in range(n_rad - 1):
        for i in range(n_ang - 1):
            a = j * n_ang + i
            b = j * n_ang + (i + 1)
            c = (j + 1) * n_ang + (i + 1)
            d = (j + 1) * n_ang + i
            tris.append([a, b, c])
            tris.append([a, c, d])
    tris = np.array(tris, dtype=np.uint32)

    # Paint rich 1024x1024 basalt + weathered volcanic ash + glowing molten caldera & lava rivers!
    H, W = 1024, 1024
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    dx = (xx / W - 0.5) / 0.49
    dy = (yy / H - 0.5) / 0.49
    r = np.sqrt(dx * dx + dy * dy)
    ang = np.arctan2(dy, dx)

    rock_n = fbm2(dx * 7.5 + 5.0, dy * 7.5 + 5.0, octaves=5, seed=101)
    crag_n = ridged2(dx * 11.0 + 3.0, dy * 11.0 + 3.0, octaves=4, seed=149)

    basalt_dark = np.array([34.0, 26.0, 25.0])
    basalt_warm = np.array([68.0, 50.0, 44.0])
    ash_grey = np.array([92.0, 78.0, 72.0])
    lava_red = np.array([235.0, 52.0, 12.0])
    lava_gold = np.array([255.0, 210.0, 72.0])

    rgb = basalt_dark[None, None, :] * (1 - rock_n[..., None]) + basalt_warm[None, None, :] * rock_n[..., None]
    ridge_hi = np.clip((crag_n - 0.38) * 1.4, 0.0, 0.75)
    rgb = rgb * (1 - ridge_hi[..., None]) + ash_grey[None, None, :] * ridge_hi[..., None]

    # Glowing molten crater interior (r < 0.175)
    crater_m = np.clip((0.185 - r) / 0.055, 0.0, 1.0)
    crater_hot = np.clip((0.135 - r) / 0.075 + (rock_n - 0.45) * 0.5, 0.0, 1.0)
    c_col = lava_red[None, None, :] * (1 - crater_hot[..., None]) + lava_gold[None, None, :] * crater_hot[..., None]
    rgb = rgb * (1 - crater_m[..., None]) + c_col * crater_m[..., None]

    # Glowing magma streams snaking down the carved gullies!
    vein_mask = np.zeros_like(r)
    for va in vein_angles:
        wiggle = 0.22 * np.sin(r * 9.0) + (rock_n - 0.5) * 0.10
        da = np.abs(np.arctan2(np.sin(ang - va - wiggle), np.cos(ang - va - wiggle)))
        w = 0.045 * np.clip(1.1 - r * 0.55, 0.35, 1.0)
        in_r = (r > 0.16) & (r < 0.90)
        vm = np.where(in_r, np.clip(1.0 - da / w, 0.0, 1.0) ** 1.5, 0.0)
        vein_mask = np.maximum(vein_mask, vm)
    hot_v = np.clip(vein_mask * 1.35 - 0.25, 0.0, 1.0)
    v_col = lava_red[None, None, :] * (1 - hot_v[..., None]) + lava_gold[None, None, :] * hot_v[..., None]
    rgb = rgb * (1 - vein_mask[..., None]) + v_col * vein_mask[..., None]

    write_glb(
        os.path.join(OUT_DIR, "OceanVolcano.glb"),
        "OceanVolcano",
        verts, uvs, tris,
        img_to_png_bytes(rgb),
        roughness=0.88, metallic=0.02,
    )


# ---------------------------------------------------------------------------
# 3. ABYSSAL EYE: High-detail cosmic/dragon eye sphere with intricate iris
# ---------------------------------------------------------------------------
def build_abyssal_eye():
    # UV sphere with front (+Z) facing iris pole so standard CFrame.lookAt aims the iris straight at the player!
    nu, nv = 64, 40
    verts, uvs = [], []
    for j in range(nv):
        # v=0 is front (+Z, iris center!), v=1 is back (-Z)
        phi = (j / (nv - 1)) * math.pi
        sp, cp = math.sin(phi), math.cos(phi)
        for i in range(nu):
            theta = (i / (nu - 1)) * math.pi * 2.0
            x = sp * math.cos(theta) * 3.0
            y = sp * math.sin(theta) * 2.85
            z = cp * 2.85
            verts.append([x, y, z])
            # Planar front-projected UV around the front hemisphere for distortion-free intricate iris painting!
            r_uv = (phi / math.pi) * 0.49
            uvs.append([0.5 + math.cos(theta) * r_uv, 0.5 + math.sin(theta) * r_uv])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = []
    for j in range(nv - 1):
        for i in range(nu - 1):
            a = j * nu + i
            b = j * nu + (i + 1)
            c = (j + 1) * nu + (i + 1)
            d = (j + 1) * nu + i
            tris.append([a, c, b])
            tris.append([a, d, c])
    tris = np.array(tris, dtype=np.uint32)

    # Paint razor-sharp 1024x1024 cosmic abyssal eye (radiating teal-cyan-gold iris fibers, dark limbal ring, glowing veins, obsidian vertical slit pupil!)
    H, W = 1024, 1024
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    dx = (xx / W - 0.5) / 0.49
    dy = (yy / H - 0.5) / 0.49
    r = np.sqrt(dx * dx + dy * dy)
    ang = np.arctan2(dy, dx)

    # Sclera: deep midnight cosmic indigo with glowing violet-teal abyssal capillaries
    sclera_bg = np.array([14.0, 18.0, 48.0])
    vein_n = ridged2(dx * 9.0 + 4.0, dy * 9.0 + 4.0, octaves=4, seed=211)
    vein_m = np.clip((vein_n - 0.58) * 2.8 * np.clip((r - 0.24) / 0.14, 0.0, 1.0), 0.0, 1.0)
    rgb = sclera_bg[None, None, :] * (1 - vein_m[..., None]) + np.array([76.0, 46.0, 185.0])[None, None, :] * vein_m[..., None]

    # Intricate radiating iris fibers (r < 0.28)
    fibers = ridged2(np.cos(ang) * 4.5 + r * 5.0, np.sin(ang) * 4.5 + r * 5.0, octaves=4, seed=223)
    fine_rays = 0.5 + 0.5 * np.sin(ang * 44.0 + fibers * 6.0)
    iris_edge = np.clip((0.285 - r) / 0.02, 0.0, 1.0)
    limbal = np.clip(np.exp(-((r - 0.272) / 0.022) ** 2), 0.0, 1.0)

    outer_iris = np.array([18.0, 155.0, 215.0])
    mid_iris = np.array([40.0, 252.0, 232.0])
    inner_gold = np.array([210.0, 255.0, 220.0])

    t_in = np.clip((0.26 - r) / 0.18, 0.0, 1.0)
    iris_col = outer_iris[None, None, :] * (1 - t_in[..., None]) + mid_iris[None, None, :] * t_in[..., None]
    fiber_boost = np.clip(fibers * 0.65 + fine_rays * 0.45, 0.0, 1.0)
    iris_col = iris_col * (0.58 + 0.55 * fiber_boost[..., None])
    ring_glow = np.clip(np.exp(-((r - 0.12) / 0.055) ** 2), 0.0, 1.0)
    iris_col = iris_col * (1 - ring_glow[..., None] * 0.65) + inner_gold[None, None, :] * (ring_glow[..., None] * 0.65)
    # Dark mystical limbal ring framing the iris
    iris_col = iris_col * (1 - limbal[..., None] * 0.78) + np.array([18.0, 10.0, 52.0])[None, None, :] * (limbal[..., None] * 0.78)

    rgb = rgb * (1 - iris_edge[..., None]) + iris_col * iris_edge[..., None]

    # Razor-sharp vertical dragon/abyssal obsidian slit pupil!
    slit_d = np.sqrt((dx / 0.042) ** 2 + (dy / 0.215) ** 2)
    pupil_m = np.clip((1.0 - slit_d) / 0.12, 0.0, 1.0)
    pupil_rim = np.clip(np.exp(-((slit_d - 1.06) / 0.14) ** 2), 0.0, 1.0)
    rgb = rgb * (1 - pupil_rim[..., None] * 0.6) + np.array([255.0, 255.0, 240.0])[None, None, :] * (pupil_rim[..., None] * 0.6)
    rgb = rgb * (1 - pupil_m[..., None]) + np.array([4.0, 2.0, 10.0])[None, None, :] * pupil_m[..., None]

    # Crisp specular eye catchlights (gives instant living depth!)
    g1 = np.exp(-(((dx - 0.085) ** 2 + (dy + 0.085) ** 2) / (0.032 ** 2)))
    g2 = np.exp(-(((dx + 0.065) ** 2 + (dy - 0.075) ** 2) / (0.016 ** 2))) * 0.75
    glint = np.clip(g1 + g2, 0.0, 1.0)
    rgb = rgb * (1 - glint[..., None]) + np.array([255.0, 255.0, 255.0])[None, None, :] * glint[..., None]

    write_glb(
        os.path.join(OUT_DIR, "AbyssalEye.glb"),
        "AbyssalEye",
        verts, uvs, tris,
        img_to_png_bytes(rgb),
        roughness=0.18, metallic=0.05,
    )


# ---------------------------------------------------------------------------
# 4. FLUFFY CLOUD BANK: Organic multi-lobe sculpted cumulus cloud bank
# ---------------------------------------------------------------------------
def build_fluffy_cloud():
    # Single unified displaced sphere sculpted into a fluffy multi-dome cumulus cloud bank!
    nu, nv = 56, 36
    lobes = [
        (0.0,  0.55,  0.0,  2.6),
        (-2.2, 0.20,  0.4,  2.0),
        (2.3,  0.25, -0.3,  2.1),
        (-1.1, 1.15, -0.4,  1.9),
        (1.2,  1.05,  0.5,  1.8),
        (-3.6, -0.15, 0.0,  1.5),
        (3.7,  -0.10, 0.2,  1.5),
        (0.0,  0.10,  1.5,  1.7),
        (0.2,  0.15, -1.5,  1.7),
    ]
    verts, uvs = [], []
    for j in range(nv):
        phi = (j / (nv - 1)) * math.pi
        sp, cp = math.sin(phi), math.cos(phi)
        for i in range(nu):
            theta = (i / (nu - 1)) * math.pi * 2.0
            dx = sp * math.cos(theta)
            dy = cp
            dz = sp * math.sin(theta)
            # Stretch wide & billowy, flatten base like real cumulus clouds!
            px, py, pz = dx * 5.2, dy * 2.4, dz * 3.1
            # Add organic multi-lobe cumulus puffs along surface direction
            puff = 0.0
            for lx, ly, lz, lr in lobes:
                d2 = (px - lx) ** 2 + (py - ly) ** 2 + (pz - lz) ** 2
                puff += math.exp(-d2 / (lr * lr * 1.45)) * 0.58
            bn = float(fbm2(np.array([dx * 3.2 + 7.0]), np.array([dz * 3.2 + dy * 2.4 + 7.0]), octaves=4, seed=313)[0])
            scale = 1.0 + puff * 0.42 + (bn - 0.5) * 0.34
            vx, vy, vz = px * scale, py * scale, pz * scale
            if vy < -0.55:
                vy = -0.55 + (vy + 0.55) * 0.22  # flat buoyant cumulus base!
            verts.append([vx, vy + 0.8, vz])
            uvs.append([i / (nu - 1), j / (nv - 1)])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = []
    for j in range(nv - 1):
        for i in range(nu - 1):
            a = j * nu + i
            b = j * nu + (i + 1)
            c = (j + 1) * nu + (i + 1)
            d = (j + 1) * nu + i
            tris.append([a, b, c])
            tris.append([a, c, d])
    tris = np.array(tris, dtype=np.uint32)

    # Soft sunlit cumulus shading texture (warm ivory sunlit top -> airy pale sky-blue underside)
    H, W = 512, 512
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    v = yy / H  # 0 = top crown, 1 = underside
    n = fbm2(xx / W * 8.0, yy / H * 6.0, octaves=4, seed=331)
    top_col = np.array([255.0, 253.0, 248.0])
    bot_col = np.array([204.0, 228.0, 250.0])
    t = np.clip(v * 0.95 + (n - 0.5) * 0.22, 0.0, 1.0)
    rgb = top_col[None, None, :] * (1 - t[..., None]) + bot_col[None, None, :] * t[..., None]

    write_glb(
        os.path.join(OUT_DIR, "FluffyCloudBank.glb"),
        "FluffyCloudBank",
        verts, uvs, tris,
        img_to_png_bytes(rgb),
        roughness=0.95, metallic=0.0,
    )


# ---------------------------------------------------------------------------
# 5. BANDED PLANET: Swirling Jupiter/Saturn atmospheric bands & storm vortex
# ---------------------------------------------------------------------------
def build_banded_planet():
    nu, nv = 56, 36
    verts, uvs = [], []
    for j in range(nv):
        phi = (j / (nv - 1)) * math.pi
        sp, cp = math.sin(phi), math.cos(phi)
        for i in range(nu):
            theta = (i / (nu - 1)) * math.pi * 2.0
            verts.append([sp * math.cos(theta) * 3.0, cp * 2.86, sp * math.sin(theta) * 3.0])
            uvs.append([i / (nu - 1), j / (nv - 1)])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = []
    for j in range(nv - 1):
        for i in range(nu - 1):
            a = j * nu + i
            b = j * nu + (i + 1)
            c = (j + 1) * nu + (i + 1)
            d = (j + 1) * nu + i
            tris.append([a, b, c])
            tris.append([a, c, d])
    tris = np.array(tris, dtype=np.uint32)

    # Neutral high-contrast swirling gas-giant bands so SurfaceAppearance.Color tints into Amethyst, Mars, or Neptune!
    H, W = 512, 1024
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    u = xx / W
    v = yy / H
    turb = fbm2(u * 12.0, v * 10.0, octaves=5, seed=401)
    swirl_v = v + (turb - 0.5) * 0.085
    bands = (
        0.52
        + 0.26 * np.sin(swirl_v * math.pi * 11.0)
        + 0.14 * np.cos(swirl_v * math.pi * 23.0 + turb * 3.0)
        + 0.12 * (turb - 0.5)
    )
    # Great swirling storm oval!
    sd = np.sqrt(((u - 0.38) / 0.085) ** 2 + ((v - 0.60) / 0.055) ** 2)
    spot = np.exp(-(sd ** 2) * 1.6)
    bands = np.clip(bands + spot * 0.28, 0.22, 1.0)
    # Warm-to-cool luminous silver-pearl base so tinting with Color3 looks rich & dimensional!
    c_dark = np.array([118.0, 128.0, 152.0])
    c_light = np.array([252.0, 248.0, 242.0])
    rgb = c_dark[None, None, :] * (1 - bands[..., None]) + c_light[None, None, :] * bands[..., None]

    write_glb(
        os.path.join(OUT_DIR, "BandedPlanet.glb"),
        "BandedPlanet",
        verts, uvs, tris,
        img_to_png_bytes(rgb),
        roughness=0.55, metallic=0.04,
    )


if __name__ == "__main__":
    print(f"Building 5 custom 3D PBR event meshes into {OUT_DIR} ...")
    build_tsunami_wave()
    build_ocean_volcano()
    build_abyssal_eye()
    build_fluffy_cloud()
    build_banded_planet()
    print("ALL 5 EVENT MESHES BUILT SUCCESSFULLY!")
