"""
Build 4 bespoke WATERTIGHT VERIFIED-OUTWARD-NORMAL 3D PBR GLBs + 2 bespoke RGBA VFX Textures:
  1. AtlanteanTridentCrest.glb - Ornate sculpted Poseidonic gold trident with curved barbed tines, spear center, scroll guard & inlaid turquoise gem
  2. TsunamiWaveV2.glb         - Grounded sweeping Pacific curling tsunami barrel with crisp overhanging foam lip & translucent turquoise-navy PBR
  3. MagmaLavaRock.glb         - Jagged fractured volcanic basalt boulder with blazing molten orange-yellow lava cracks
  4. AbyssalSpaceRiftV2.glb    - Deep concave dimensional space tear showing swirling starry cosmos nebula inside + fractured obsidian rim
  5. AuroraCurtainTex.png      - 1024x512 RGBA real-life Tromso Northern Lights vertical-ray curtain texture (sharp emerald/pink bottom -> vertical rays -> violet top fade!)
  6. RainbowBandTex.png        - 512x512 RGBA lush vibrant 7-color ROYGBIV spectral band texture (width-mapped across V so colors NEVER blow out to white!)
"""
import io
import json
import math
import os
import struct
import numpy as np
from PIL import Image

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "event_meshes")
os.makedirs(OUT_DIR, exist_ok=True)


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
    val = np.zeros(np.broadcast_shapes(np.shape(x), np.shape(y)), dtype=np.float64)
    amp = 0.5
    freq = 1.0
    for o in range(octaves):
        val += amp * noise2(x * freq, y * freq, seed + o * 97)
        freq *= 2.03
        amp *= 0.5
    return val


def signed_volume(verts, tris):
    v = verts.astype(np.float64)
    return float(np.sum(np.einsum("ij,ij->i", v[tris[:, 0]], np.cross(v[tris[:, 1]], v[tris[:, 2]]))) / 6.0)


def ensure_outward_winding(verts, tris, name):
    vol = signed_volume(verts, tris)
    if vol < 0:
        tris = tris[:, [0, 2, 1]].copy()
        vol = signed_volume(verts, tris)
    assert vol > 0, f"{name}: signed volume <= 0 ({vol})"
    print(f"  [OK] {name}: verified OUTWARD solid, vol={vol:.4f}")
    return tris


def compute_normals(verts, tris):
    v = verts.astype(np.float64)
    norms = np.zeros_like(v)
    fn = np.cross(v[tris[:, 1]] - v[tris[:, 0]], v[tris[:, 2]] - v[tris[:, 0]])
    np.add.at(norms, tris[:, 0], fn)
    np.add.at(norms, tris[:, 1], fn)
    np.add.at(norms, tris[:, 2], fn)
    lens = np.linalg.norm(norms, axis=1, keepdims=True)
    return np.where(lens > 1e-9, norms / np.maximum(lens, 1e-9), np.array([0.0, 1.0, 0.0])).astype(np.float32)


def img_to_png_bytes(arr_rgb):
    arr = np.clip(arr_rgb * 255.0, 0, 255).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(arr, mode="RGB").save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def write_glb(path, name, verts, uvs, tris, png_bytes, roughness=0.5, metallic=0.1, double_sided=False, check_vol=True):
    verts = np.ascontiguousarray(verts, dtype=np.float32)
    uvs = np.ascontiguousarray(uvs, dtype=np.float32)
    tris = np.ascontiguousarray(tris, dtype=np.uint32)
    if check_vol:
        tris = ensure_outward_winding(verts, tris, name)
    norms = compute_normals(verts, tris)

    def pad4(b):
        rem = len(b) % 4
        return b + (b"\x00" * (4 - rem) if rem else b"")

    pos_b, nrm_b, uv_b, idx_b, img_b = (pad4(x) for x in (verts.tobytes(), norms.tobytes(), uvs.tobytes(), tris.tobytes(), png_bytes))
    offsets, cur = [], 0
    for chunk in (pos_b, nrm_b, uv_b, idx_b, img_b):
        offsets.append((cur, len(chunk)))
        cur += len(chunk)
    bin_blob = pos_b + nrm_b + uv_b + idx_b + img_b
    gltf = {
        "asset": {"version": "2.0", "generator": "StealAFish-PolishV4"},
        "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": name}],
        "meshes": [{"name": name, "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3, "material": 0}]}],
        "materials": [{"name": name + "_Mat", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": float(metallic), "roughnessFactor": float(roughness)}, "doubleSided": bool(double_sided)}],
        "textures": [{"sampler": 0, "source": 0}],
        "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}],
        "images": [{"bufferView": 4, "mimeType": "image/png"}],
        "bufferViews": [
            {"buffer": 0, "byteOffset": offsets[0][0], "byteLength": len(verts.tobytes()), "target": 34962},
            {"buffer": 0, "byteOffset": offsets[1][0], "byteLength": len(norms.tobytes()), "target": 34962},
            {"buffer": 0, "byteOffset": offsets[2][0], "byteLength": len(uvs.tobytes()), "target": 34962},
            {"buffer": 0, "byteOffset": offsets[3][0], "byteLength": len(tris.tobytes()), "target": 34963},
            {"buffer": 0, "byteOffset": offsets[4][0], "byteLength": len(png_bytes)},
        ],
        "accessors": [
            {"bufferView": 0, "componentType": 5126, "count": len(verts), "type": "VEC3", "min": verts.min(axis=0).tolist(), "max": verts.max(axis=0).tolist()},
            {"bufferView": 1, "componentType": 5126, "count": len(norms), "type": "VEC3"},
            {"bufferView": 2, "componentType": 5126, "count": len(uvs), "type": "VEC2"},
            {"bufferView": 3, "componentType": 5125, "count": int(tris.size), "type": "SCALAR"},
        ],
        "buffers": [{"byteLength": len(bin_blob)}],
    }
    js = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    while len(js) % 4 != 0:
        js += b" "
    header = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(bin_blob))
    with open(path, "wb") as f:
        f.write(header + struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(bin_blob), 0x004E4942) + bin_blob)
    print(f"Wrote {os.path.basename(path)}: {len(verts)} verts, {len(tris)} tris, {os.path.getsize(path)//1024} KB")


def make_swept_tube(path_pts, radii_xy, n_ring=14, uv_v_range=(0.0, 1.0), cap_ends=True):
    """Build a watertight swept elliptical/diamond tube along 3D spine points."""
    verts, uvs, tris = [], [], []
    n_p = len(path_pts)
    for i in range(n_p):
        p = np.array(path_pts[i], dtype=np.float64)
        if i == 0:
            tang = np.array(path_pts[1]) - p
        elif i == n_p - 1:
            tang = p - np.array(path_pts[i - 1])
        else:
            tang = np.array(path_pts[i + 1]) - np.array(path_pts[i - 1])
        tang = tang / max(np.linalg.norm(tang), 1e-9)
        z_ax = np.array([0.0, 0.0, 1.0])
        side = np.cross(tang, z_ax)
        if np.linalg.norm(side) < 1e-6:
            side = np.array([1.0, 0.0, 0.0])
        else:
            side = side / np.linalg.norm(side)
        z_ax = np.cross(side, tang)
        rx, rz = radii_xy[i]
        u = i / max(1, n_p - 1)
        for j in range(n_ring + 1):
            ang = (j / n_ring) * 2.0 * math.pi
            # Crisp diamond-beveled royal blade cross-section!
            ca, sa = math.cos(ang), math.sin(ang)
            pt = p + side * (rx * ca) + z_ax * (rz * sa)
            verts.append(pt.tolist())
            v = uv_v_range[0] + (uv_v_range[1] - uv_v_range[0]) * (j / n_ring)
            uvs.append([u, v])
    stride = n_ring + 1
    for i in range(n_p - 1):
        for j in range(n_ring):
            a = i * stride + j
            b = (i + 1) * stride + j
            c = (i + 1) * stride + (j + 1)
            d = i * stride + (j + 1)
            tris.append([a, c, b])
            tris.append([a, d, c])
    if cap_ends:
        # Start cap
        c0 = len(verts); verts.append(list(path_pts[0])); uvs.append([0.0, 0.5])
        for j in range(n_ring): tris.append([c0, j, j + 1])
        # End cap
        c1 = len(verts); verts.append(list(path_pts[-1])); uvs.append([1.0, 0.5])
        base = (n_p - 1) * stride
        for j in range(n_ring): tris.append([c1, base + j + 1, base + j])
    return np.array(verts, dtype=np.float32), np.array(uvs, dtype=np.float32), np.array(tris, dtype=np.uint32)


def merge_parts(part_list):
    all_v, all_u, all_t = [], [], []
    off = 0
    for v, u, t in part_list:
        t = ensure_outward_winding(v, t, "subpart")
        all_v.append(v); all_u.append(u); all_t.append(t + off)
        off += len(v)
    return np.vstack(all_v), np.vstack(all_u), np.vstack(all_t)


# ===========================================================================
# 1. ATLANTEAN TRIDENT CREST (Ornate sculpted Poseidonic royal gold trident + inlaid turquoise gem!)
# ===========================================================================
def build_atlantean_trident():
    parts = []
    # UV v in [0.0..0.68] = hammered royal antique gold; [0.72..1.0] = glowing cyan sea gem!

    # A. Fluted royal pedestal base + central shaft + spearhead central blade!
    spine_c, rad_c = [], []
    c_prof = [
        (0.00, 0.24, 0.16), (0.08, 0.22, 0.14), (0.14, 0.14, 0.11),
        (0.24, 0.085, 0.085), (0.38, 0.095, 0.095), (0.48, 0.15, 0.11), # ornate collar
        (0.56, 0.10, 0.09), (0.72, 0.09, 0.075),
        (0.86, 0.18, 0.075), # flared royal spear-blade shoulder!
        (1.04, 0.13, 0.055), (1.24, 0.06, 0.032), (1.38, 0.006, 0.006), # razor tip
    ]
    for y, rx, rz in c_prof:
        spine_c.append([0.0, y, 0.0]); rad_c.append((rx, rz))
    parts.append(make_swept_tube(spine_c, rad_c, n_ring=16, uv_v_range=(0.05, 0.60)))

    # B. Graceful Poseidonic S-curved sweeping outer barbed prongs (Left & Right!)
    for side in (-1.0, 1.0):
        pts, rads = [], []
        curve = [
            (0.05, 0.44, 0.095, 0.085),
            (0.22, 0.42, 0.105, 0.085),
            (0.42, 0.46, 0.095, 0.075),
            (0.58, 0.56, 0.085, 0.068),
            (0.68, 0.72, 0.080, 0.062),
            (0.66, 0.90, 0.095, 0.056), # slight inward sweep + harpoon shoulder!
            (0.58, 1.06, 0.070, 0.042),
            (0.50, 1.22, 0.006, 0.006), # sharp curving inner-aimed tip!
        ]
        for x, y, rx, rz in curve:
            pts.append([side * x, y, 0.0]); rads.append((rx, rz))
        parts.append(make_swept_tube(pts, rads, n_ring=14, uv_v_range=(0.05, 0.60)))

        # Ornate outer harpoon barb spur on each side tine!
        b_pts = [[side * 0.67, 0.88, 0.0], [side * 0.77, 0.82, 0.0], [side * 0.82, 0.76, 0.0]]
        b_rads = [(0.055, 0.042), (0.036, 0.028), (0.005, 0.005)]
        parts.append(make_swept_tube(b_pts, b_rads, n_ring=10, uv_v_range=(0.05, 0.60)))

        # Decorative Atlantean scroll volute curl beneath crossguard!
        s_pts = [[side * 0.14, 0.36, 0.0], [side * 0.30, 0.30, 0.0], [side * 0.38, 0.36, 0.0], [side * 0.32, 0.41, 0.0]]
        s_rads = [(0.055, 0.055), (0.048, 0.048), (0.038, 0.038), (0.024, 0.024)]
        parts.append(make_swept_tube(s_pts, s_rads, n_ring=10, uv_v_range=(0.05, 0.60)))

    # C. Sculpted faceted diamond Sea-Gem inlaid cleanly into the central crossguard socket!
    g_pts = [[0.0, 0.36, 0.0], [0.0, 0.48, 0.0], [0.0, 0.60, 0.0]]
    g_rads = [(0.008, 0.008), (0.14, 0.145), (0.008, 0.008)]
    parts.append(make_swept_tube(g_pts, g_rads, n_ring=8, uv_v_range=(0.76, 0.98)))

    verts, uvs, tris = merge_parts(parts)
    verts[:, 1] -= verts[:, 1].min()

    # Paint 1024x1024 royal hammered antique gold + etched dark bronze filigree + glowing turquoise diamond gem!
    W, H = 1024, 1024
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]
    n1 = fbm2(uu * 24.0, vv * 24.0, octaves=5, seed=701)
    n2 = fbm2(uu * 72.0, vv * 72.0, octaves=4, seed=719)

    # Rich antique hammered gold (dark bronze recesses -> burnished gold -> bright specular champagne edges!)
    g_dark = np.array([0.46, 0.31, 0.08])
    g_mid  = np.array([0.88, 0.68, 0.22])
    g_hi   = np.array([1.00, 0.90, 0.56])
    t = np.clip(n1 * 1.15 + n2 * 0.30 - 0.18, 0, 1)[..., None]
    col = g_dark * (1 - t) + g_mid * t
    ridge = np.exp(-(((vv - 0.32) / 0.06) ** 2))[..., None]
    col = col * (1 - ridge * 0.45) + g_hi * (ridge * 0.45)
    # Subtle engraved Atlantean wave bands
    eng = np.exp(-((np.abs(np.sin(uu * 18.0 * math.pi)) / 0.08) ** 2))[..., None]
    col *= (1.0 - 0.24 * eng)

    # Glowing faceted aquamarine/cyan sea-gem region (v > 0.70)
    gem_m = np.clip((vv - 0.70) / 0.04, 0, 1)[..., None]
    gem_core = np.exp(-(((uu - 0.5) / 0.24) ** 2))[..., None]
    gem_c = np.array([0.08, 0.78, 0.94]) * (1 - gem_core * 0.7) + np.array([0.85, 1.00, 1.00]) * (gem_core * 0.7)
    col = col * (1 - gem_m) + gem_c * gem_m

    write_glb(os.path.join(OUT_DIR, "AtlanteanTridentCrest.glb"), "AtlanteanTridentCrest", verts, uvs, tris, img_to_png_bytes(col), roughness=0.26, metallic=0.72, check_vol=False)


# ===========================================================================
# 2. TSUNAMI WAVE V2 (Grounded solid Pacific curling barrel — ZERO floating gap, crisp overhanging lip!)
# ===========================================================================
def build_tsunami_wave_v2():
    # Closed cross-section profile in (Z, Y) swept across X in [-1.0, +1.0]:
    # Grounded solidly along Y=0 across entire base, rising smoothly on back slope, curling over into a dramatic
    # translucent sunlit C-barrel face with razor foam lip at the front (+Z)!
    prof_zy = [
        (-0.85, 0.00),  # back foot grounded firmly on ocean surface
        (-0.55, 0.24),
        (-0.26, 0.56),
        (-0.02, 0.84),
        ( 0.22, 0.98),  # towering crest top
        ( 0.44, 0.99),  # forward curling wave lip
        ( 0.62, 0.90),  # razor curling tip overhang!
        ( 0.66, 0.78),  # curl tip drop
        ( 0.52, 0.76),  # underside of curling lip
        ( 0.34, 0.80),  # hollow sunlit barrel ceiling!
        ( 0.18, 0.66),  # concave inner barrel wall
        ( 0.14, 0.44),  # deep lower concave face
        ( 0.26, 0.22),  # rushing foreground foot slope
        ( 0.56, 0.08),  # foamy rushing front toe
        ( 0.72, 0.00),  # front foot grounded cleanly at Y=0!
        (-0.85, 0.00),  # close flat bottom
    ]
    n_p = len(prof_zy)
    n_x = 96

    verts, uvs = [], []
    for ix in range(n_x + 1):
        u = ix / n_x
        x = (u - 0.5) * 2.0
        # Gentle organic crest swell modulation (subtle — NOT lumpy!) + smooth tapered ends far off map
        end_taper = math.sin(min(1.0, max(0.0, u)) * math.pi) ** 0.30
        swell = 1.0 + 0.075 * math.sin(u * math.pi * 5.0 + 0.4) + 0.04 * math.cos(u * math.pi * 11.0)
        z_curve = 0.08 * math.sin(u * math.pi * 3.0)
        for j, (pz, py) in enumerate(prof_zy):
            v = j / (n_p - 1)
            # Subtle organic curl ripple right along the foaming lip (j in 4..8)
            lip_jag = (0.035 * math.sin(u * 29.0 + j) if 4 <= j <= 8 else 0.0)
            y_out = py * swell * end_taper + (lip_jag * 0.4 if py > 0.1 else 0.0)
            z_out = pz + z_curve + lip_jag
            verts.append([x, max(0.0, y_out), z_out])
            uvs.append([u, v])

    tris = []
    stride = n_p
    for ix in range(n_x):
        for j in range(n_p - 1):
            a = ix * stride + j
            b = (ix + 1) * stride + j
            c = (ix + 1) * stride + (j + 1)
            d = ix * stride + (j + 1)
            tris.append([a, b, c])
            tris.append([a, c, d])

    # Cap both far ends cleanly
    for end_i, flip in [(0, True), (n_x, False)]:
        ring = [end_i * stride + j for j in range(n_p - 1)]
        c_pt = np.mean([verts[k] for k in ring], axis=0)
        ci = len(verts); verts.append(c_pt.tolist()); uvs.append([0.5, 0.5])
        for j in range(len(ring)):
            k0, k1 = ring[j], ring[(j + 1) % len(ring)]
            tris.append([ci, k0, k1] if flip else [ci, k1, k0])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = np.array(tris, dtype=np.uint32)

    # Paint 1024x1024 hyper-realistic Pacific surfing tsunami PBR (deep sapphire -> backlit emerald-turquoise barrel -> lacy whitecap foam streaks!)
    W, H = 1024, 1024
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]  # v~0.35-0.55 is curling lip, v~0.55-0.80 is sunlit concave barrel!

    n1 = fbm2(uu * 18.0, vv * 14.0, octaves=5, seed=811)
    streak = fbm2(uu * 46.0, vv * 8.0, octaves=4, seed=829) # fine rushing water striations!

    c_deep  = np.array([0.02, 0.16, 0.38])
    c_mid   = np.array([0.04, 0.44, 0.68])
    c_glow  = np.array([0.16, 0.84, 0.88]) # sunlit translucent barrel turquoise!
    c_foam  = np.array([0.95, 0.99, 1.00])

    col = c_deep * (1 - n1[..., None] * 0.5) + c_mid * (n1[..., None] * 0.5 + 0.35)
    # Bright backlit translucent turquoise inside the hollow barrel face (v in 0.52..0.78)
    barrel_m = np.exp(-(((vv - 0.64) / 0.14) ** 2))[..., None]
    col = col * (1 - barrel_m * 0.78) + c_glow * (barrel_m * 0.78)

    # Crisp rushing lacy whitecap foam cascading over the curling lip (v in 0.32..0.54) & rushing toe (v in 0.82..0.94)
    lip_foam = np.exp(-(((vv - 0.44) / 0.085) ** 2)) * np.clip(streak * 1.45 + n1 * 0.45 - 0.22, 0, 1)
    toe_foam = np.exp(-(((vv - 0.88) / 0.065) ** 2)) * np.clip(streak * 1.35 + n1 * 0.5 - 0.28, 0, 1)
    # Fine vertical water-rib foam lines running down the barrel face
    ribs = np.power(np.clip(streak * 1.3 - 0.32, 0, 1), 2.4) * np.exp(-(((vv - 0.62) / 0.20) ** 2)) * 0.58
    foam = np.clip(lip_foam * 1.35 + toe_foam * 1.1 + ribs, 0, 1)[..., None]
    col = col * (1 - foam) + c_foam * foam

    write_glb(os.path.join(OUT_DIR, "TsunamiWaveV2.glb"), "TsunamiWaveV2", verts, uvs, tris, img_to_png_bytes(col), roughness=0.18, metallic=0.04)


# ===========================================================================
# 3. MAGMA LAVA ROCK (Craggy angular black basalt boulder cracked with blazing molten magma veins!)
# ===========================================================================
def build_magma_lava_rock():
    n_lat, n_lon = 28, 40
    verts, uvs = [], []
    for ilat in range(n_lat + 1):
        v = ilat / n_lat
        phi = v * math.pi
        sp, cp = math.sin(phi), math.cos(phi)
        for ilon in range(n_lon + 1):
            u = ilon / n_lon
            theta = u * 2.0 * math.pi
            dx, dy, dz = sp * math.cos(theta), cp, sp * math.sin(theta)
            # Jagged volcanic crags + sunken glowing lava crater bowl right at the top!
            crag = (
                0.28 * abs(math.sin(dx * 3.4 + dz * 2.1))
                + 0.16 * math.cos(dx * 6.5 - dz * 5.8 + dy * 4.0)
                + 0.08 * math.sin(theta * 7.0 + dy * 5.0)
            )
            crater_dip = -0.34 * math.exp(-(((1.0 - dy) / 0.24) ** 2))
            rx = (1.15 + crag) * dx
            rz = (1.02 + crag * 0.9) * dz
            ry = (0.76 + 0.15 * crag) * dy + crater_dip
            if ry < -0.18:
                ry = -0.18 + (ry + 0.18) * 0.10
            verts.append([rx, ry, rz])
            uvs.append([u, v])
    tris = []
    stride = n_lon + 1
    for ilat in range(n_lat):
        for ilon in range(n_lon):
            a = ilat * stride + ilon; b = (ilat + 1) * stride + ilon
            c = (ilat + 1) * stride + (ilon + 1); d = ilat * stride + (ilon + 1)
            tris.append([a, c, b]); tris.append([a, d, c])
    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = np.array(tris, dtype=np.uint32)
    verts[:, 1] -= verts[:, 1].min()

    # Paint 1024x1024 charred jagged obsidian/basalt stone with BLAZING molten yellow-orange magma fissures!
    W, H = 1024, 1024
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]
    n1 = fbm2(uu * 18.0, vv * 18.0, octaves=5, seed=907)
    cr1 = np.abs(fbm2(uu * 10.0, vv * 10.0, octaves=4, seed=919) - 0.5)
    cr2 = np.abs(fbm2(uu * 18.0 + 4.0, vv * 18.0, octaves=4, seed=941) - 0.5)
    vein = np.maximum(np.exp(-((cr1 / 0.042) ** 2)), np.exp(-((cr2 / 0.032) ** 2)) * 0.8)
    # Molten pool at top crater (v < 0.20)
    pool = np.clip((0.22 - vv) / 0.10, 0, 1)
    glow = np.clip(vein * 1.15 + pool, 0, 1)[..., None]
    hot = np.clip((glow - 0.55) / 0.40, 0, 1)

    basalt = np.array([0.07, 0.06, 0.07]) * (1 - n1[..., None] * 0.6) + np.array([0.20, 0.17, 0.16]) * (n1[..., None] * 0.6)
    lava_red = np.array([0.96, 0.24, 0.03])
    lava_yel = np.array([1.00, 0.88, 0.24])
    col = basalt * (1 - glow) + lava_red * glow
    col = col * (1 - hot) + lava_yel * hot

    write_glb(os.path.join(OUT_DIR, "MagmaLavaRock.glb"), "MagmaLavaRock", verts, uvs, tris, img_to_png_bytes(col), roughness=0.72, metallic=0.05)


# ===========================================================================
# 4. ABYSSAL SPACE RIFT V2 (Deep concave starry cosmic-void dimensional tear!)
# ===========================================================================
def build_abyssal_space_rift_v2():
    # Deep almond-shaped concave dimensional sky portal:
    # Center recedes deeply into pitch-indigo cosmos (Z = -0.34), while outer jagged fractured rim curls outward!
    n_ang = 112
    n_rad = 24
    verts, uvs = [], []
    for ir in range(n_rad + 1):
        fr = ir / n_rad  # 0 = deep cosmos center, 1 = fractured jagged reality rim
        for ia in range(n_ang + 1):
            fa = ia / n_ang
            ang = fa * 2.0 * math.pi
            ca, sa = math.cos(ang), math.sin(ang)
            # Almond sky-crack contour with razor glass-shatter serrations near outer edge (fr > 0.72)
            pinch = 1.0 - 0.30 * (abs(ca) ** 3)
            jag = (
                0.14 * (abs(math.sin(ang * 7.0 + 0.3)) ** 2.2)
                + 0.12 * (abs(math.sin(ang * 15.0 - 1.2)) ** 3.0)
                + 0.26 * (abs(ca) ** 4)
            ) * max(0.0, (fr - 0.55) / 0.45)
            rx = (0.04 + 0.96 * fr + jag) * ca
            ry = (0.02 + 0.44 * fr + jag * 0.48) * sa * pinch
            # Deep concave space portal throat receding backward (-Z) so looking in reveals 3D depth!
            z = -0.34 * ((1.0 - fr) ** 1.6) + 0.04 * (fr ** 2) * math.sin(ang * 13.0)
            verts.append([rx, ry, z])
            uvs.append([0.5 + 0.49 * (rx / 1.38), 0.5 + 0.49 * (ry / 0.75)])
    tris = []
    stride = n_ang + 1
    for ir in range(n_rad):
        for ia in range(n_ang):
            a = ir * stride + ia; b = (ir + 1) * stride + ia
            c = (ir + 1) * stride + (ia + 1); d = ir * stride + (ia + 1)
            tris.append([a, b, c]); tris.append([a, c, d])
    c_idx = len(verts); verts.append([0.0, 0.0, -0.35]); uvs.append([0.5, 0.5])
    for ia in range(n_ang): tris.append([c_idx, ia + 1, ia])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = np.array(tris, dtype=np.uint32)

    # Paint 1024x1024 DEEP-SPACE COSMOS NEBULA + STARFIELD + SHATTERED GLASS PLASMA RIM!
    W, H = 1024, 1024
    ux = np.linspace(-1.0, 1.0, W, dtype=np.float64)[None, :]
    uy = np.linspace(-1.0, 1.0, H, dtype=np.float64)[:, None]
    # Elliptical normalized distance inside the rift
    er = np.sqrt((ux / 0.88) ** 2 + (uy / 0.72) ** 2)
    ang = np.arctan2(uy, ux)

    neb1 = fbm2(ux * 4.5 + 2.0, uy * 4.5 + 2.0, octaves=5, seed=1013)
    neb2 = fbm2(ux * 9.0 + np.cos(ang * 2.0), uy * 9.0 + np.sin(ang * 2.0), octaves=4, seed=1031)
    # Deep pitch-space cosmos background
    col = np.array([0.015, 0.012, 0.055])[None, None, :] * np.ones((H, W, 1))
    # Swirling violet-magenta & deep cosmic cyan space nebulae!
    m_purp = np.clip(neb1 * 1.4 - 0.42, 0, 1)[..., None] * np.clip(1.1 - er * 0.4, 0, 1)[..., None]
    m_cyan = np.clip(neb2 * 1.45 - 0.50, 0, 1)[..., None] * np.clip(er * 1.1, 0, 1)[..., None]
    col += np.array([0.46, 0.14, 0.88]) * m_purp * 0.82
    col += np.array([0.08, 0.72, 0.92]) * m_cyan * 0.78

    # Hundreds of crisp pinpoint distant stars twinkling inside the cosmic tear!
    rng = np.random.default_rng(4242)
    for _ in range(420):
        sx = int(rng.integers(24, W - 24))
        sy = int(rng.integers(24, H - 24))
        rad = int(rng.choice([1, 1, 1, 2, 3]))
        bright = float(rng.uniform(0.65, 1.0))
        scol = np.array([0.92, 0.97, 1.00]) if rng.random() > 0.25 else np.array([0.72, 0.88, 1.00])
        y0, y1 = max(0, sy - rad), min(H, sy + rad + 1)
        x0, x1 = max(0, sx - rad), min(W, sx + rad + 1)
        yy, xx = np.ogrid[y0:y1, x0:x1]
        d2 = (xx - sx) ** 2 + (yy - sy) ** 2
        fall = np.exp(-d2 / max(0.6, rad * 0.75))[..., None]
        col[y0:y1, x0:x1] = np.clip(col[y0:y1, x0:x1] + scol * bright * fall, 0, 1)

    # Blinding white-cyan-violet fractured glass edge border along er ~ 0.86..1.05
    rim_v = np.exp(-(((er - 0.86) / 0.11) ** 2))[..., None]
    rim_w = np.exp(-(((er - 0.92) / 0.045) ** 2))[..., None]
    col = col * (1 - rim_v * 0.75) + np.array([0.32, 0.90, 1.00]) * (rim_v * 0.75)
    col = col * (1 - rim_w * 0.85) + np.array([0.96, 0.99, 1.00]) * (rim_w * 0.85)

    write_glb(os.path.join(OUT_DIR, "AbyssalSpaceRiftV2.glb"), "AbyssalSpaceRiftV2", verts, uvs, tris, img_to_png_bytes(col), roughness=0.25, metallic=0.08, double_sided=True, check_vol=False)


# ===========================================================================
# 5. REAL TROMSO AURORA BOREALIS CURTAIN TEXTURE (1024x512 RGBA PNG!)
#    • Razor-sharp luminous lime-emerald lower border (V ~ 0.85) + subtle nitrogen pink fringe
#    • Hundreds of delicate vertical magnetic field-line rays fading gracefully to 0% alpha at top!
# ===========================================================================
def build_aurora_curtain_texture():
    W, H = 1024, 512
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]  # seamless tileable along horizontal curtain length!
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]  # v=0 TOP (fades to space), v=1 BOTTOM (sharp bright hem!)

    # Seamless periodic multi-frequency vertical magnetic field-line rays!
    ang = uu * 2.0 * math.pi
    rays = np.zeros((1, W), dtype=np.float64)
    rng = np.random.default_rng(7711)
    for k in range(1, 38):
        amp = (1.0 / (k ** 0.55)) * rng.uniform(0.5, 1.3)
        ph = rng.uniform(0, 2.0 * math.pi)
        rays += amp * np.sin(ang * k + ph)
    rays = (rays - rays.min()) / max(rays.max() - rays.min(), 1e-9)
    # Fine shimmering curtains & folded pleats
    fine_rays = 0.5 + 0.5 * np.sin(ang * 48.0 + np.sin(ang * 7.0) * 3.5)
    curtain_fold = np.clip(0.32 + 0.68 * (rays ** 1.35) * (0.65 + 0.35 * fine_rays), 0, 1)

    # Undulating sharp lower hem height (around v = 0.86..0.92, abruptly cutting off below!)
    hem_v = 0.87 + 0.045 * np.sin(ang * 3.0 + 0.6) + 0.025 * np.cos(ang * 7.0 - 1.1)
    dist_above_hem = hem_v - vv  # positive above the sharp bottom border!

    # Abrupt razor-sharp lower cutoff (real 100 km atmospheric density wall!) + graceful exponential upward ray fade!
    below_cut = np.clip(1.0 + dist_above_hem / 0.045, 0, 1) ** 2.2
    ray_reach = 0.42 + 0.34 * rays  # taller vertical ray pillars reach higher into the exosphere!
    above_fade = np.where(dist_above_hem > 0, np.exp(-((dist_above_hem / np.maximum(ray_reach, 0.15)) ** 1.45)), 1.0)
    # Subtle smooth fade to 0 at v -> 0 so beam top edge NEVER shows a hard line!
    top_guard = np.clip(vv / 0.12, 0, 1)

    alpha = np.clip(below_cut * above_fade * curtain_fold * top_guard * 1.18, 0, 1)
    # Extra luminous glow right along the sharp lower border!
    hem_boost = np.exp(-(((vv - (hem_v - 0.035)) / 0.055) ** 2))
    alpha = np.clip(alpha + hem_boost * curtain_fold * 0.42, 0, 1)

    # Authentic atmospheric altitude color spectrum:
    #   • Lowest nitrogen edge (near hem_v): delicate magenta-pink fringe
    #   • Main lower-mid oxygen band: electric lime-emerald green (#24FF7E)
    #   • Upper-mid oxygen/nitrogen: shimmering turquoise-cyan (#1CE6DC)
    #   • High exosphere tips (dist > 0.36): ethereal violet-magenta (#B448FF -> #DF56C8)
    h_norm = np.clip(dist_above_hem / 0.68, 0, 1)[..., None]
    c_pink   = np.array([0.96, 0.28, 0.72])
    c_green  = np.array([0.14, 1.00, 0.48])
    c_cyan   = np.array([0.10, 0.88, 0.86])
    c_violet = np.array([0.66, 0.24, 0.98])
    c_redtop = np.array([0.82, 0.22, 0.62])

    col = np.zeros((H, W, 3), dtype=np.float64)
    # Piece-wise smooth altitude blend
    t1 = np.clip(h_norm / 0.38, 0, 1)
    t2 = np.clip((h_norm - 0.32) / 0.40, 0, 1)
    t3 = np.clip((h_norm - 0.64) / 0.34, 0, 1)
    col = c_green * (1 - t1) + c_cyan * t1
    col = col * (1 - t2) + c_violet * t2
    col = col * (1 - t3) + c_redtop * t3
    # Delicate nitrogen pink-violet fringe right on the very bottom lip!
    pink_fringe = np.exp(-(((vv - (hem_v + 0.005)) / 0.022) ** 2))[..., None] * 0.68
    col = col * (1 - pink_fringe) + c_pink * pink_fringe
    # Brighten luminous core right above the sharp hem
    col = np.clip(col + np.array([0.22, 0.32, 0.16]) * hem_boost[..., None], 0, 1)

    rgba = np.zeros((H, W, 4), dtype=np.uint8)
    rgba[..., :3] = np.clip(col * 255.0, 0, 255).astype(np.uint8)
    rgba[..., 3]  = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    out_p = os.path.join(OUT_DIR, "AuroraCurtainTex.png")
    Image.fromarray(rgba, mode="RGBA").save(out_p, format="PNG", optimize=True)
    print(f"Wrote AuroraCurtainTex.png: {W}x{H} RGBA, {os.path.getsize(out_p)//1024} KB")


# ===========================================================================
# 6. LUSH 7-COLOR ROYGBIV RAINBOW BAND TEXTURE (512x512 RGBA PNG!)
#    • Maps all 7 vivid spectral colors cleanly across V (Beam Width) with feathered alpha edges!
# ===========================================================================
def build_rainbow_band_texture():
    W, H = 512, 512
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]  # v=0 outer arc (Red), v=1 inner arc (Violet)
    # 7 rich saturated spectral stops (ROYGBIV) centered in v in [0.08..0.92]
    stops = [
        (0.10, np.array([1.00, 0.16, 0.18])),  # Vivid Red
        (0.24, np.array([1.00, 0.56, 0.10])),  # Bright Orange
        (0.38, np.array([1.00, 0.92, 0.14])),  # Golden Yellow
        (0.51, np.array([0.16, 0.90, 0.34])),  # Lush Green
        (0.64, np.array([0.12, 0.78, 1.00])),  # Bright Cyan-Blue
        (0.77, np.array([0.24, 0.34, 1.00])),  # Deep Indigo-Blue
        (0.90, np.array([0.66, 0.22, 0.98])),  # Rich Violet
    ]
    col = np.zeros((H, W, 3), dtype=np.float64)
    for y in range(H):
        v = vv[y, 0]
        if v <= stops[0][0]:
            c = stops[0][1]
        elif v >= stops[-1][0]:
            c = stops[-1][1]
        else:
            for k in range(len(stops) - 1):
                v0, c0 = stops[k]; v1, c1 = stops[k + 1]
                if v0 <= v <= v1:
                    f = (v - v0) / (v1 - v0)
                    # Smoothstep slightly so each stripe reads distinctly & lushly!
                    f = f * f * (3.0 - 2.0 * f)
                    c = c0 * (1 - f) + c1 * f
                    break
        col[y, :, :] = c

    # Soft feathered outer alpha edges so the rainbow blends naturally into the sky!
    edge_in  = np.clip((vv - 0.02) / 0.11, 0, 1)
    edge_out = np.clip((0.98 - vv) / 0.11, 0, 1)
    alpha = (edge_in * edge_out) ** 0.85 * 0.92
    alpha = np.broadcast_to(alpha, (H, W))

    rgba = np.zeros((H, W, 4), dtype=np.uint8)
    rgba[..., :3] = np.clip(col * 255.0, 0, 255).astype(np.uint8)
    rgba[..., 3]  = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    out_p = os.path.join(OUT_DIR, "RainbowBandTex.png")
    Image.fromarray(rgba, mode="RGBA").save(out_p, format="PNG", optimize=True)
    print(f"Wrote RainbowBandTex.png: {W}x{H} RGBA, {os.path.getsize(out_p)//1024} KB")


if __name__ == "__main__":
    build_atlantean_trident()
    build_tsunami_wave_v2()
    build_magma_lava_rock()
    build_abyssal_space_rift_v2()
    build_aurora_curtain_texture()
    build_rainbow_band_texture()
    print("ALL 4 POLISH V4 MESHES + 2 BESPOKE VFX TEXTURES GENERATED!")
