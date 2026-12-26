"""
Build 4 bespoke high-detail 3D PBR GLB meshes for Steal A Fish:
  1. AtlanteanPortalArch.glb  - Thick sculpted weathered Atlantean stone + gold filigree horseshoe portal arch with keystone crest & carved glowing runes
  2. PortalVortexFunnel.glb   - True 3D recessed spiraling ocean-portal funnel that locks flush INSIDE the arch (zero side-angle detachment!)
  3. AtlanteanColumn.glb      - Fluted classical sunken temple pillar with stepped plinth, gold collar, mossy limestone & carved glowing runes
  4. AbyssalRiftFrame.glb     - Organic razor-jagged shattered-reality sky-tear frame with dark obsidian shards & plasma edges for Abyssal event

Every GLB embeds its own 1024x1024 PNG texture, smooth outward normals, clean UVs, and stays well under Roblox's 20k-tri limit.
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


def write_glb(path, name, verts, uvs, tris, png_bytes, roughness=0.65, metallic=0.0, double_sided=False):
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

    gltf = {
        "asset": {"version": "2.0", "generator": "StealAFish-AtlanteanSculptor"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"mesh": 0, "name": name}],
        "meshes": [{
            "name": name,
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
            {"bufferView": 3, "componentType": 5125, "count": int(tris.size), "type": "SCALAR"},
        ],
        "buffers": [{"byteLength": len(bin_blob)}],
    }

    js = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    while len(js) % 4 != 0:
        js += b" "

    total_len = 12 + 8 + len(js) + 8 + len(bin_blob)
    header = struct.pack("<III", 0x46546C67, 2, total_len)
    c0 = struct.pack("<II", len(js), 0x4E4F534A) + js
    c1 = struct.pack("<II", len(bin_blob), 0x004E4942) + bin_blob

    with open(path, "wb") as f:
        f.write(header + c0 + c1)
    print(f"Wrote {os.path.basename(path)}: {len(verts)} verts, {len(tris)} tris, {os.path.getsize(path)//1024} KB")


def img_to_png_bytes(arr_rgb):
    arr = np.clip(arr_rgb * 255.0, 0, 255).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(arr, mode="RGB").save(buf, format="PNG", optimize=True)
    return buf.getvalue()


# ===========================================================================
# 1. ATLANTEAN PORTAL ARCH (thick carved stone + antique gold filigree + glowing runes)
# ===========================================================================
def build_atlantean_portal_arch():
    # Swept horseshoe arch from theta = -0.58*pi to +0.58*pi (theta=0 is top apex +Y)
    # Cross-section (dr, dz) in radial-depth plane: stepped Atlantean stone molding with deep inner tunnel!
    # dr in [-0.20, +0.24], dz in [-0.24, +0.24] -> total radial thickness 0.44, Z thickness 0.48!
    profile = [
        # Inner tunnel wall (v = 0.0 .. 0.25) - recessed dark stone channel where vortex locks inside!
        (-0.20, -0.20),
        (-0.22, -0.10),
        (-0.22,  0.10),
        (-0.20,  0.20),
        # Front face stepped molding (v = 0.25 .. 0.50): gold bevel -> rune channel -> stone shoulder -> gold outer rim
        (-0.14,  0.24),
        (-0.07,  0.25),
        ( 0.05,  0.23),
        ( 0.14,  0.24),
        ( 0.20,  0.19),
        # Outer crest spine (v = 0.50 .. 0.68)
        ( 0.24,  0.10),
        ( 0.25,  0.00),
        ( 0.24, -0.10),
        # Back face stepped molding (v = 0.68 .. 1.00) - symmetrical so BOTH sides look sculpted!
        ( 0.20, -0.19),
        ( 0.14, -0.24),
        ( 0.05, -0.23),
        (-0.07, -0.25),
        (-0.14, -0.24),
        (-0.20, -0.20),
    ]
    n_p = len(profile)
    n_arc = 72  # smooth sweeping curve

    verts = []
    uvs = []
    for i in range(n_arc + 1):
        u = i / n_arc
        # theta = -0.56*pi (left pier foot) -> 0 (top apex) -> +0.56*pi (right pier foot)
        theta = (u - 0.5) * 1.12 * math.pi
        # Base radius = 0.90, slight pointed Gothic/Atlantean lift at keystone apex, flared piers at feet
        apex = math.exp(-((theta / 0.16) ** 2))
        foot = math.exp(-(((abs(theta) - 0.56 * math.pi) / 0.14) ** 2))
        r_mid = 0.90 + 0.05 * apex
        # Carved voussoir block modulation + keystone bulge + flared base plinth
        block_bump = 0.012 * math.sin(u * 22.0 * math.pi)
        r_scale = 1.0 + 0.24 * apex + 0.34 * foot
        z_scale = 1.0 + 0.18 * apex + 0.28 * foot

        # Radial outward vector in XY plane (X = sin(theta), Y = cos(theta))
        rx = math.sin(theta)
        ry = math.cos(theta)
        cx = r_mid * rx
        cy = r_mid * ry + 0.08 * apex  # graceful crown lift at top

        for j, (dr, dz) in enumerate(profile):
            v = j / (n_p - 1)
            # Subtle chiseling along outer shoulders
            dr_eff = dr * r_scale + (block_bump if dr > 0 else 0.0)
            dz_eff = dz * z_scale
            # Add stepped pedestal flattening right at the very bottom ends
            x = cx + rx * dr_eff
            y = cy + ry * dr_eff
            z = dz_eff
            verts.append([x, y, z])
            uvs.append([u, v])

    tris = []
    stride = n_p
    for i in range(n_arc):
        for j in range(n_p - 1):
            a = i * stride + j
            b = (i + 1) * stride + j
            c = (i + 1) * stride + (j + 1)
            d = i * stride + (j + 1)
            # Ensure outward normals
            tris.append([a, c, b])
            tris.append([a, d, c])

    # Cap both bottom feet cleanly so there are zero hollow ends
    for end_i, flip in [(0, True), (n_arc, False)]:
        ring_idx = [end_i * stride + j for j in range(n_p - 1)]
        center = np.mean([verts[k] for k in ring_idx], axis=0)
        c_idx = len(verts)
        verts.append(center.tolist())
        uvs.append([0.5, 0.5])
        for j in range(len(ring_idx)):
            k0 = ring_idx[j]
            k1 = ring_idx[(j + 1) % len(ring_idx)]
            if flip:
                tris.append([c_idx, k0, k1])
            else:
                tris.append([c_idx, k1, k0])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = np.array(tris, dtype=np.uint32)

    # Shift Y so bottom sits cleanly at Y = 0
    verts[:, 1] -= verts[:, 1].min()

    # Paint 1024x1024 Atlantean stone + antique gold filigree + carved cyan rune PBR texture
    W, H = 1024, 1024
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]

    n1 = fbm2(uu * 24.0, vv * 18.0, octaves=5, seed=11)
    n2 = fbm2(uu * 64.0, vv * 48.0, octaves=4, seed=37)

    # Base carved Atlantean deep ocean-limestone stone (slate-teal grey, weathered & detailed)
    stone_dark = np.array([0.16, 0.25, 0.30])
    stone_mid  = np.array([0.30, 0.42, 0.46])
    stone_hi   = np.array([0.48, 0.56, 0.57])
    t_s = np.clip(n1 * 1.15 + n2 * 0.35 - 0.22, 0, 1)[..., None]
    col = stone_dark * (1 - t_s) + stone_mid * t_s
    col = col * (1 - np.clip(n2 - 0.55, 0, 1)[..., None] * 0.7) + stone_hi * np.clip(n2 - 0.55, 0, 1)[..., None] * 0.7

    # Carved voussoir masonry seams along arch (22 stone blocks!)
    seam_u = np.abs(np.sin(uu * 22.0 * math.pi))
    mortar = np.exp(-((seam_u / 0.055) ** 2))
    col *= (1.0 - 0.52 * mortar[..., None])
    # Subtle bevel highlight next to each block joint
    bevel_u = np.exp(-(((seam_u - 0.11) / 0.05) ** 2))
    col += np.array([0.07, 0.09, 0.10]) * bevel_u[..., None]

    # Sea-moss / turquoise patina creeping near the pier bases (u near 0 or 1)
    foot_prox = np.maximum(np.exp(-((uu / 0.18) ** 2)), np.exp(-(((1.0 - uu) / 0.18) ** 2)))
    moss_mask = np.clip((foot_prox * 1.15 + n1 * 0.55 - 0.62) * 2.4, 0, 1)[..., None]
    col = col * (1 - moss_mask * 0.72) + np.array([0.11, 0.36, 0.31]) * (moss_mask * 0.72)

    # Darken inner recessed tunnel (v < 0.20) for strong 3D depth contrast around the vortex
    inner_mask = np.clip((0.20 - vv) / 0.08, 0, 1)[..., None]
    col = col * (1 - inner_mask * 0.55) + np.array([0.04, 0.12, 0.19]) * (inner_mask * 0.55)

    # Antique brushed gold filigree trim bands on BOTH front & back moldings!
    gold_bands = (
        np.exp(-(((vv - 0.24) / 0.024) ** 2))
        + np.exp(-(((vv - 0.45) / 0.026) ** 2))
        + np.exp(-(((vv - 0.76) / 0.026) ** 2))
        + np.exp(-(((vv - 0.94) / 0.024) ** 2))
    )
    # Also golden keystone emblem at apex (u near 0.5)
    keystone = np.exp(-(((uu - 0.5) / 0.048) ** 2)) * np.exp(-(((vv - 0.35) / 0.14) ** 2))
    keystone += np.exp(-(((uu - 0.5) / 0.048) ** 2)) * np.exp(-(((vv - 0.85) / 0.14) ** 2))
    gold_mask = np.clip(gold_bands + keystone * 0.85, 0, 1)[..., None]
    gold_col = np.array([0.86, 0.67, 0.28]) * (0.82 + 0.30 * n2[..., None]) + np.array([0.12, 0.09, 0.02]) * (np.sin(uu * 90.0)[..., None] * 0.5 + 0.5)
    col = col * (1 - gold_mask) + gold_col * gold_mask

    # Glowing turquoise Atlantean rune sigils inlaid along center channels (v ~ 0.34 and v ~ 0.84)
    rune_band = np.exp(-(((vv - 0.345) / 0.032) ** 2)) + np.exp(-(((vv - 0.845) / 0.032) ** 2))
    # Geometric Atlantean wave/diamond rune glyph pattern repeating along u
    ru = (uu * 22.0) % 1.0
    rv = np.minimum(np.abs(vv - 0.345), np.abs(vv - 0.845)) / 0.032
    diamond = np.exp(-((np.abs(ru - 0.5) * 3.0 + rv * 0.9 - 0.72) ** 2) * 28.0)
    bar = np.exp(-(((ru - 0.5) / 0.24) ** 2)) * np.exp(-((rv / 0.32) ** 2))
    glyph = np.clip((diamond + bar * 0.75) * rune_band, 0, 1)[..., None]
    col = col * (1 - glyph * 0.92) + np.array([0.28, 0.98, 1.00]) * (glyph * 0.92)

    png_bytes = img_to_png_bytes(col)
    write_glb(os.path.join(OUT_DIR, "AtlanteanPortalArch.glb"), "AtlanteanPortalArch", verts, uvs, tris, png_bytes, roughness=0.52, metallic=0.18, double_sided=False)


# ===========================================================================
# 2. PORTAL VORTEX FUNNEL (3D recessed swirling ocean tunnel — locks flush INSIDE arch!)
# ===========================================================================
def build_portal_vortex_funnel():
    # Recessed parabolic/hyperbolic 3D funnel:
    # Outer rim r = 1.0 at z = 0.0 (locks flush INSIDE AtlanteanPortalArch inner wall!)
    # Curves backward into deep luminous throat at r = 0.04, z = -0.36 (NEVER pokes out!)
    n_ang = 56
    n_rad = 28

    verts = []
    uvs = []
    for ir in range(n_rad + 1):
        fr = ir / n_rad  # 0 = center throat, 1 = outer stone rim
        r = 0.03 + 0.97 * fr
        # Smooth recessed funnel depth (deepest at center, zero at outer rim so it hugs the stone arch)
        z = -0.36 * ((1.0 - fr) ** 1.45)
        # Subtle organic liquid ripple relief
        for ia in range(n_ang + 1):
            fa = ia / n_ang
            ang = fa * 2.0 * math.pi
            ripple = 0.018 * math.sin(ang * 4.0 + fr * 11.0) * math.sin(fr * math.pi)
            x = r * math.cos(ang)
            y = r * math.sin(ang)
            verts.append([x, y, z + ripple])
            # Planar polar-mapped UVs centered at (0.5, 0.5) for seamless spiral painting!
            uvs.append([0.5 + 0.49 * fr * math.cos(ang), 0.5 + 0.49 * fr * math.sin(ang)])

    tris = []
    stride = n_ang + 1
    for ir in range(n_rad):
        for ia in range(n_ang):
            a = ir * stride + ia
            b = (ir + 1) * stride + ia
            c = (ir + 1) * stride + (ia + 1)
            d = ir * stride + (ia + 1)
            tris.append([a, b, c])
            tris.append([a, c, d])

    # Cap tiny center throat cleanly
    c_idx = len(verts)
    verts.append([0.0, 0.0, -0.37])
    uvs.append([0.5, 0.5])
    for ia in range(n_ang):
        tris.append([c_idx, ia + 1, ia])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = np.array(tris, dtype=np.uint32)

    # Paint 1024x1024 luminous multi-arm ocean portal whirlpool PBR texture
    W, H = 1024, 1024
    ux = np.linspace(-1.0, 1.0, W, dtype=np.float64)[None, :]
    uy = np.linspace(-1.0, 1.0, H, dtype=np.float64)[:, None]
    rr = np.sqrt(ux * ux + uy * uy)
    ang = np.arctan2(uy, ux)

    # Multi-scale logarithmic spiral currents (4 primary arms + 8 fine secondary streams)
    twist = ang + 5.8 * np.power(np.clip(rr, 0.001, 1.5), 0.72)
    turb = fbm2(ux * 4.5 + 3.0, uy * 4.5 + 3.0, octaves=4, seed=71) * 0.9
    arm4 = 0.5 + 0.5 * np.sin(twist * 4.0 + turb * 2.2)
    arm8 = 0.5 + 0.5 * np.sin(twist * 8.0 - rr * 7.0 + turb * 3.0)
    caustic = np.power(arm4, 2.2) * 0.72 + np.power(arm8, 3.0) * 0.38

    # Deep abyssal sapphire throat -> vivid ocean teal -> bright aqua rim foam
    c_throat = np.array([0.02, 0.08, 0.24])
    c_mid    = np.array([0.04, 0.44, 0.78])
    c_aqua   = np.array([0.22, 0.92, 0.98])
    c_foam   = np.array([0.92, 0.99, 1.00])

    rad_t = np.clip(rr / 0.98, 0, 1)[..., None]
    col = c_throat * (1 - rad_t) + c_mid * rad_t
    col = col * (1 - caustic[..., None] * 0.75) + c_aqua * (caustic[..., None] * 0.75)

    # Bright luminous core eye swirl + lacy whitecap foam ribbons
    core_glow = np.exp(-((rr / 0.20) ** 2))[..., None]
    foam_ribbons = np.power(np.clip(arm4 * arm8 * 1.45, 0, 1), 3.2)[..., None] * np.clip(rr * 1.3, 0, 1)[..., None]
    rim_ring = np.exp(-(((rr - 0.92) / 0.065) ** 2))[..., None]
    col = col + np.array([0.16, 0.78, 0.96]) * core_glow * 0.85
    col = col * (1 - foam_ribbons * 0.82) + c_foam * (foam_ribbons * 0.82)
    col = col * (1 - rim_ring * 0.55) + np.array([0.35, 0.98, 1.00]) * (rim_ring * 0.55)

    # Subtle golden Atlantean magic sparks inside the spiral
    spark = np.power(fbm2(ux * 18.0 + twist * 0.6, uy * 18.0, octaves=3, seed=99), 5.0)[..., None]
    col += np.array([0.95, 0.85, 0.45]) * spark * 2.2

    png_bytes = img_to_png_bytes(col)
    write_glb(os.path.join(OUT_DIR, "PortalVortexFunnel.glb"), "PortalVortexFunnel", verts, uvs, tris, png_bytes, roughness=0.22, metallic=0.05, double_sided=True)


# ===========================================================================
# 3. ATLANTEAN COLUMN (fluted sunken temple pillar with plinth, gold collar & brazier bowl)
# ===========================================================================
def build_atlantean_column():
    # Lathe surface along Y in [0, 1.0], radius profile + 16 classical flutes on shaft!
    # (y, r, flute_weight)
    lathe = [
        (0.00, 0.44, 0.0),
        (0.06, 0.44, 0.0),  # wide square-ish plinth foot
        (0.09, 0.37, 0.0),
        (0.13, 0.35, 0.0),
        (0.16, 0.28, 0.0),  # base torus collar
        (0.19, 0.31, 0.0),
        (0.22, 0.26, 0.2),
        (0.26, 0.25, 1.0),  # start of fluted shaft
        (0.40, 0.24, 1.0),
        (0.55, 0.23, 1.0),
        (0.70, 0.22, 1.0),
        (0.78, 0.215, 0.4),
        (0.81, 0.26, 0.0),  # upper gold necking ring
        (0.84, 0.23, 0.0),
        (0.89, 0.33, 0.0),  # flared classical Atlantean capital
        (0.94, 0.39, 0.0),
        (0.97, 0.37, 0.0),  # brazier bowl rim
        (1.00, 0.27, 0.0),  # inner brazier lip
        (0.93, 0.14, 0.0),  # recessed brazier dish center
    ]
    n_y = len(lathe)
    n_ang = 48

    verts = []
    uvs = []
    for iy, (y, r0, fw) in enumerate(lathe):
        v = iy / (n_y - 1)
        for ia in range(n_ang + 1):
            u = ia / n_ang
            ang = u * 2.0 * math.pi
            # 16 smooth carved classical flutes on the shaft + subtle 4-sided squaring on base plinth
            flute = -0.018 * fw * (0.5 + 0.5 * math.cos(ang * 16.0))
            plinth_sq = (1.0 - fw) * (0.045 * (y < 0.14) * math.cos(ang * 4.0))
            r = r0 + flute + plinth_sq
            verts.append([r * math.cos(ang), y, r * math.sin(ang)])
            uvs.append([u, v])

    tris = []
    stride = n_ang + 1
    for iy in range(n_y - 1):
        for ia in range(n_ang):
            a = iy * stride + ia
            b = (iy + 1) * stride + ia
            c = (iy + 1) * stride + (ia + 1)
            d = iy * stride + (ia + 1)
            tris.append([a, c, b])
            tris.append([a, d, c])

    # Cap bottom and recessed brazier center
    bot_c = len(verts)
    verts.append([0.0, 0.0, 0.0]); uvs.append([0.5, 0.0])
    for ia in range(n_ang):
        tris.append([bot_c, ia, ia + 1])
    top_c = len(verts)
    verts.append([0.0, 0.92, 0.0]); uvs.append([0.5, 1.0])
    top_row = (n_y - 1) * stride
    for ia in range(n_ang):
        tris.append([top_c, top_row + ia + 1, top_row + ia])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = np.array(tris, dtype=np.uint32)

    # Paint 1024x1024 weathered limestone + sea moss + gold collar + glowing Atlantean runes
    W, H = 1024, 1024
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]

    n1 = fbm2(uu * 16.0, vv * 24.0, octaves=5, seed=201)
    n2 = fbm2(uu * 48.0, vv * 64.0, octaves=4, seed=219)

    col = np.array([0.24, 0.34, 0.39]) * (1 - n1[..., None]) + np.array([0.52, 0.59, 0.60]) * n1[..., None]
    # Flute ambient occlusion shading along shaft
    flute_ao = 0.86 + 0.14 * np.cos(uu * 16.0 * 2.0 * math.pi)
    shaft_mask = ((vv > 0.32) & (vv < 0.72)).astype(np.float64)
    col *= (1.0 - shaft_mask[..., None] * (1.0 - flute_ao[..., None]))

    # Moss / barnacle weathering near bottom plinth
    moss = np.clip((0.26 - vv) * 3.8 + n1 * 0.6 - 0.35, 0, 1)[..., None]
    col = col * (1 - moss * 0.72) + np.array([0.12, 0.38, 0.32]) * (moss * 0.72)

    # Antique gold bands on base collar (v~0.28) and upper capital collar (v~0.76 & v~0.88)
    gold_m = (
        np.exp(-(((vv - 0.28) / 0.025) ** 2))
        + np.exp(-(((vv - 0.74) / 0.026) ** 2))
        + np.exp(-(((vv - 0.87) / 0.024) ** 2))
    )[..., None]
    gold_c = np.array([0.86, 0.66, 0.26]) * (0.85 + 0.25 * n2[..., None])
    col = col * (1 - gold_m) + gold_c * gold_m

    # Glowing turquoise Atlantean rune ring mid-shaft (v ~ 0.52)
    rune_b = np.exp(-(((vv - 0.52) / 0.030) ** 2))
    ru = (uu * 8.0) % 1.0
    rv = np.abs(vv - 0.52) / 0.030
    glyph = np.clip((np.exp(-((np.abs(ru - 0.5) * 3.2 + rv - 0.75) ** 2) * 26.0)) * rune_b, 0, 1)[..., None]
    col = col * (1 - glyph * 0.90) + np.array([0.24, 0.98, 1.00]) * (glyph * 0.90)

    # Dark charred/glowing brazier interior at v > 0.94
    dish = np.clip((vv - 0.93) / 0.06, 0, 1)[..., None]
    col = col * (1 - dish * 0.8) + np.array([0.08, 0.35, 0.45]) * (dish * 0.8)

    png_bytes = img_to_png_bytes(col)
    write_glb(os.path.join(OUT_DIR, "AtlanteanColumn.glb"), "AtlanteanColumn", verts, uvs, tris, png_bytes, roughness=0.56, metallic=0.14, double_sided=False)


# ===========================================================================
# 4. ABYSSAL RIFT FRAME (organic razor-jagged shattered-glass dimensional sky tear)
# ===========================================================================
def build_abyssal_rift_frame():
    # Jagged eye-shaped dimensional tear ring:
    # Inner edge hugs the dark void cavity around AbyssalEye; outer edge rips into jagged asymmetric
    # lightning-shards in 3D space! No straight stick polygons!
    n_ang = 128
    n_rad = 10

    verts = []
    uvs = []
    # Deterministic multi-frequency jagged fracture contour
    angles = np.linspace(0, 2.0 * math.pi, n_ang + 1)
    # Eye almond aspect ratio: wide X (1.0), tapered Y (0.46), pinched at left/right corners
    for ir in range(n_rad + 1):
        fr = ir / n_rad  # 0 = inner void lip, 1 = razor-jagged outer tear tips
        for ia in range(n_ang + 1):
            ang = angles[ia]
            fa = ia / n_ang
            ca, sa = math.cos(ang), math.sin(ang)

            # Almond/eye opening shape (pinched horizontally like a torn fabric/glass crack!)
            pinch = 1.0 - 0.25 * (abs(ca) ** 3)
            rx_in = 0.52 * ca
            ry_in = 0.28 * sa * pinch

            # Sharp jagged shattered-glass spikes radiating outward!
            s1 = abs(math.sin(ang * 7.0 + 0.4)) ** 2.4
            s2 = abs(math.sin(ang * 13.0 - 1.1)) ** 3.2
            s3 = abs(math.cos(ang * 21.0 + 2.3)) ** 4.0
            corner_boost = 0.55 * (abs(ca) ** 4)  # long torn horizontal wing fissures!
            jag = 0.16 + 0.30 * s1 + 0.24 * s2 + 0.14 * s3 + corner_boost

            rx_out = (0.58 + jag) * ca
            ry_out = (0.30 + jag * 0.62) * sa * (0.85 + 0.35 * s2)

            x = rx_in * (1.0 - fr) + rx_out * fr
            y = ry_in * (1.0 - fr) + ry_out * fr
            # 3D curled obsidian shard relief (curls slightly forward toward viewer along jagged rim!)
            z = 0.08 * math.sin(fr * math.pi) + 0.07 * (fr ** 1.5) * math.sin(ang * 11.0 + 0.7)
            verts.append([x, y, z])
            uvs.append([fa, fr])

    tris = []
    stride = n_ang + 1
    for ir in range(n_rad):
        for ia in range(n_ang):
            a = ir * stride + ia
            b = (ir + 1) * stride + ia
            c = (ir + 1) * stride + (ia + 1)
            d = ir * stride + (ia + 1)
            tris.append([a, b, c])
            tris.append([a, c, d])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = np.array(tris, dtype=np.uint32)

    # Paint 1024x1024 shattered-void obsidian + blistering cyan/violet plasma fracture veins!
    W, H = 1024, 1024
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]  # v=0 inner void, v=1 outer jagged plasma edge

    n1 = fbm2(uu * 28.0, vv * 10.0, octaves=5, seed=409)
    crack = np.abs(fbm2(uu * 42.0, vv * 16.0, octaves=4, seed=433) - 0.5)
    vein = np.exp(-((crack / 0.045) ** 2))

    c_void   = np.array([0.02, 0.01, 0.06])
    c_violet = np.array([0.48, 0.16, 0.96])
    c_cyan   = np.array([0.14, 0.98, 0.94])
    c_hot    = np.array([0.92, 1.00, 1.00])

    # Inner void obsidian -> mid royal-violet shattered crystal -> razor-bright cyan/white outer tear!
    t_mid = np.clip((vv - 0.15) / 0.55, 0, 1)[..., None]
    t_tip = np.clip((vv - 0.62) / 0.34, 0, 1)[..., None]
    col = c_void * (1 - t_mid) + c_violet * t_mid * (0.65 + 0.55 * n1[..., None])
    col = col * (1 - t_tip) + c_cyan * t_tip
    # Add crackling cyan-white plasma veins running through the obsidian shards
    col = col * (1 - vein[..., None] * 0.78) + c_cyan * (vein[..., None] * 0.78)
    # Blazing hot edge right along inner tear lip (v ~ 0.14) and razor tips (v ~ 0.95)
    lip_hot = (np.exp(-(((vv - 0.12) / 0.05) ** 2)) * 0.75 + np.exp(-(((vv - 0.94) / 0.06) ** 2)) * 0.90)[..., None]
    col = col * (1 - lip_hot) + c_hot * lip_hot

    png_bytes = img_to_png_bytes(col)
    write_glb(os.path.join(OUT_DIR, "AbyssalRiftFrame.glb"), "AbyssalRiftFrame", verts, uvs, tris, png_bytes, roughness=0.35, metallic=0.10, double_sided=True)


if __name__ == "__main__":
    build_atlantean_portal_arch()
    build_portal_vortex_funnel()
    build_atlantean_column()
    build_abyssal_rift_frame()
    print("ALL 4 PORTAL & RIFT MESHES GENERATED SUCCESSFULLY!")
