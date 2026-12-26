"""
Build 3 stylized-realistic 3D PBR GLB assets for Steal A Fish:
  1. CoastalTeakBench3D.glb       - Architectural boardwalk bench: curved cast-bronze/navy-iron legs & armrests + contoured slatted tropical teak wood seat & backrest
  2. TropicalFlowerPlanter3D.glb  - Raised stepped travertine & cedar planter box + dark potting soil bed + lush 3D tropical hibiscus/bougainvillea flower bushes & feathered foliage (100% contained inside the box!)
  3. ExpeditionSkiffRaft3D.glb    - Coastal diving & expedition timber raft/skiff designed per 06-can-cu.md & 08-tham-hiem.md:
                                    * Multi-log catamaran/skiff timber hull + slatted drainage deck + tarred hemp rope bumpers
                                    * Stern fold-down bronze/wood Dive Ladder ("thang sau tàu")
                                    * Bow brass nautical lantern on stanchion ("đèn mũi")
                                    * Lashed expedition cargo crates, live-well fish box ("khoang cá"), coiled anchor rope & rudder/oars

Every solid mesh verifies outward triangle winding (`ensure_outward_winding`).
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
    v0 = v[tris[:, 0]]
    v1 = v[tris[:, 1]]
    v2 = v[tris[:, 2]]
    return float(np.sum(np.einsum("ij,ij->i", v0, np.cross(v1, v2))) / 6.0)


def ensure_outward_winding(verts, tris, name):
    vol = signed_volume(verts, tris)
    if vol < 0:
        tris = tris[:, [0, 2, 1]].copy()
        vol = signed_volume(verts, tris)
    assert vol > 0, f"{name}: signed_volume <= 0 ({vol})"
    print(f"  [OK]  {name}: verified OUTWARD solid, vol={vol:.4f}, tris={len(tris)}")
    return tris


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


def img_to_png_bytes(arr_rgb):
    arr = np.clip(arr_rgb * 255.0, 0, 255).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(arr, mode="RGB").save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def pad4(b):
    rem = len(b) % 4
    return b + (b"\x00" * (4 - rem) if rem else b"")


def write_multi_glb(path, parts):
    bin_chunks, buffer_views, accessors, images, textures, materials, meshes, nodes = [], [], [], [], [], [], [], []
    cur_offset = 0

    def push_bytes(raw_bytes, target=None):
        nonlocal cur_offset
        bv_idx = len(buffer_views)
        bv = {"buffer": 0, "byteOffset": cur_offset, "byteLength": len(raw_bytes)}
        if target is not None:
            bv["target"] = target
        buffer_views.append(bv)
        padded = pad4(raw_bytes)
        bin_chunks.append(padded)
        cur_offset += len(padded)
        return bv_idx

    total_tris = 0
    for p in parts:
        verts = np.ascontiguousarray(p["verts"], dtype=np.float32)
        uvs = np.ascontiguousarray(p["uvs"], dtype=np.float32)
        tris = np.ascontiguousarray(p["tris"], dtype=np.uint32)
        if p.get("check_solid", True):
            tris = ensure_outward_winding(verts, tris, p["name"])
        else:
            print(f"  [OK]  {p['name']}: open mesh, verts={len(verts)}, tris={len(tris)}")
        norms = compute_normals(verts, tris)
        total_tris += len(tris)

        bv_pos = push_bytes(verts.tobytes(), 34962)
        bv_nrm = push_bytes(norms.tobytes(), 34962)
        bv_uv  = push_bytes(uvs.tobytes(), 34962)
        bv_idx = push_bytes(tris.tobytes(), 34963)
        bv_img = push_bytes(p["png_bytes"], None)

        acc_pos = len(accessors)
        accessors.append({"bufferView": bv_pos, "componentType": 5126, "count": len(verts), "type": "VEC3",
                          "min": verts.min(axis=0).tolist(), "max": verts.max(axis=0).tolist()})
        acc_nrm = len(accessors)
        accessors.append({"bufferView": bv_nrm, "componentType": 5126, "count": len(norms), "type": "VEC3"})
        acc_uv = len(accessors)
        accessors.append({"bufferView": bv_uv, "componentType": 5126, "count": len(uvs), "type": "VEC2"})
        acc_idx = len(accessors)
        accessors.append({"bufferView": bv_idx, "componentType": 5125, "count": int(tris.size), "type": "SCALAR"})

        img_i = len(images); images.append({"bufferView": bv_img, "mimeType": "image/png"})
        tex_i = len(textures); textures.append({"sampler": 0, "source": img_i})
        mat_i = len(materials)
        materials.append({
            "name": p["name"] + "_Mat",
            "pbrMetallicRoughness": {
                "baseColorTexture": {"index": tex_i},
                "metallicFactor": float(p.get("metallic", 0.0)),
                "roughnessFactor": float(p.get("roughness", 0.7)),
            },
            "doubleSided": bool(p.get("double_sided", False)),
        })
        mesh_i = len(meshes)
        meshes.append({
            "name": p["name"],
            "primitives": [{"attributes": {"POSITION": acc_pos, "NORMAL": acc_nrm, "TEXCOORD_0": acc_uv}, "indices": acc_idx, "material": mat_i}],
        })
        nodes.append({"mesh": mesh_i, "name": p["name"]})

    bin_blob = b"".join(bin_chunks)
    gltf = {
        "asset": {"version": "2.0", "generator": "StealAFish-PlazaAndBoatV1"},
        "scene": 0, "scenes": [{"nodes": list(range(len(nodes)))}],
        "nodes": nodes, "meshes": meshes, "materials": materials,
        "textures": textures, "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}],
        "images": images, "bufferViews": buffer_views, "accessors": accessors,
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
    print(f"Wrote {os.path.basename(path)}: {len(parts)} nodes, {total_tris} total tris, {os.path.getsize(path)//1024} KB")


# ---- Primitive builders (always strict outward-winding closed solids!) ----
def add_box(verts, uvs, tris, cx, cy, cz, sx, sy, sz, rot_x=0.0, rot_y=0.0, rot_z=0.0, uv_rect=(0, 0, 1, 1)):
    hx, hy, hz = sx * 0.5, sy * 0.5, sz * 0.5
    u0, v0, u1, v1 = uv_rect
    # Build rotation matrix R = Ry * Rx * Rz
    cxr, sxr = math.cos(rot_x), math.sin(rot_x)
    cyr, syr = math.cos(rot_y), math.sin(rot_y)
    czr, szr = math.cos(rot_z), math.sin(rot_z)
    Rx = np.array([[1, 0, 0], [0, cxr, -sxr], [0, sxr, cxr]])
    Ry = np.array([[cyr, 0, syr], [0, 1, 0], [-syr, 0, cyr]])
    Rz = np.array([[czr, -szr, 0], [szr, czr, 0], [0, 0, 1]])
    R = Ry @ Rx @ Rz
    center = np.array([cx, cy, cz], dtype=np.float64)

    # 6 faces with CCW outward vertex order
    faces = [
        # +Z
        ([(-hx, -hy, hz), (hx, -hy, hz), (hx, hy, hz), (-hx, hy, hz)], [(u0, v1), (u1, v1), (u1, v0), (u0, v0)]),
        # -Z
        ([(hx, -hy, -hz), (-hx, -hy, -hz), (-hx, hy, -hz), (hx, hy, -hz)], [(u0, v1), (u1, v1), (u1, v0), (u0, v0)]),
        # +X
        ([(hx, -hy, hz), (hx, -hy, -hz), (hx, hy, -hz), (hx, hy, hz)], [(u0, v1), (u1, v1), (u1, v0), (u0, v0)]),
        # -X
        ([(-hx, -hy, -hz), (-hx, -hy, hz), (-hx, hy, hz), (-hx, hy, -hz)], [(u0, v1), (u1, v1), (u1, v0), (u0, v0)]),
        # +Y
        ([(-hx, hy, hz), (hx, hy, hz), (hx, hy, -hz), (-hx, hy, -hz)], [(u0, v1), (u1, v1), (u1, v0), (u0, v0)]),
        # -Y
        ([(-hx, -hy, -hz), (hx, -hy, -hz), (hx, -hy, hz), (-hx, -hy, hz)], [(u0, v1), (u1, v1), (u1, v0), (u0, v0)]),
    ]
    for fpts, fuvs in faces:
        b = len(verts)
        for pt, uv in zip(fpts, fuvs):
            wp = center + R @ np.array(pt, dtype=np.float64)
            verts.append(wp.tolist())
            uvs.append(list(uv))
        tris.append([b, b + 1, b + 2])
        tris.append([b, b + 2, b + 3])


def add_cylinder(verts, uvs, tris, p0, p1, r0, r1=None, segs=16, uv_rect=(0, 0, 1, 1)):
    if r1 is None:
        r1 = r0
    p0 = np.array(p0, dtype=np.float64)
    p1 = np.array(p1, dtype=np.float64)
    axis = p1 - p0
    length = np.linalg.norm(axis)
    if length < 1e-6:
        return
    T = axis / length
    ref = np.array([0.0, 1.0, 0.0]) if abs(T[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
    N = np.cross(ref, T); N /= np.linalg.norm(N)
    B = np.cross(T, N)
    u0, v0, u1, v1 = uv_rect

    base = len(verts)
    for ir, (pt, rad, vv) in enumerate([(p0, r0, v0), (p1, r1, v1)]):
        for ia in range(segs + 1):
            f = ia / segs
            ang = f * 2.0 * math.pi
            pos = pt + (N * math.cos(ang) + B * math.sin(ang)) * rad
            verts.append(pos.tolist())
            uvs.append([u0 + f * (u1 - u0), vv])
    stride = segs + 1
    for ia in range(segs):
        a = base + ia
        b = base + stride + ia
        c = base + stride + ia + 1
        d = base + ia + 1
        tris.append([a, c, b])
        tris.append([a, d, c])

    # Caps
    c0 = len(verts); verts.append(p0.tolist()); uvs.append([(u0+u1)*0.5, v0])
    for ia in range(segs):
        tris.append([c0, base + ia, base + ia + 1])
    c1 = len(verts); verts.append(p1.tolist()); uvs.append([(u0+u1)*0.5, v1])
    for ia in range(segs):
        tris.append([c1, base + stride + ia + 1, base + stride + ia])


def add_tube(verts, uvs, tris, pts, radii, segs=12, uv_rect=(0, 0, 1, 1)):
    # Smooth closed tube along polyline `pts` with per-point radius `radii`
    n = len(pts)
    u0, v0, u1, v1 = uv_rect
    base = len(verts)
    prev_N = None
    for i in range(n):
        p = np.array(pts[i], dtype=np.float64)
        if i == 0:
            T = np.array(pts[1]) - p
        elif i == n - 1:
            T = p - np.array(pts[i - 1])
        else:
            T = np.array(pts[i + 1]) - np.array(pts[i - 1])
        T = T / max(np.linalg.norm(T), 1e-8)
        if prev_N is None:
            ref = np.array([1.0, 0.0, 0.0]) if abs(T[0]) < 0.9 else np.array([0.0, 1.0, 0.0])
            N = np.cross(ref, T); N /= np.linalg.norm(N)
        else:
            N = prev_N - T * np.dot(prev_N, T)
            N /= max(np.linalg.norm(N), 1e-8)
        prev_N = N
        B = np.cross(T, N)
        r = radii[i]
        vv = v0 + (i / (n - 1)) * (v1 - v0)
        for ia in range(segs + 1):
            f = ia / segs
            ang = f * 2.0 * math.pi
            pos = p + (N * math.cos(ang) + B * math.sin(ang)) * r
            verts.append(pos.tolist())
            uvs.append([u0 + f * (u1 - u0), vv])
    stride = segs + 1
    for i in range(n - 1):
        for ia in range(segs):
            a = base + i * stride + ia
            b = base + (i + 1) * stride + ia
            c = base + (i + 1) * stride + ia + 1
            d = base + i * stride + ia + 1
            tris.append([a, c, b])
            tris.append([a, d, c])
    c0 = len(verts); verts.append(list(pts[0])); uvs.append([(u0+u1)*0.5, v0])
    for ia in range(segs):
        tris.append([c0, base + ia, base + ia + 1])
    c1 = len(verts); verts.append(list(pts[-1])); uvs.append([(u0+u1)*0.5, v1])
    top = base + (n - 1) * stride
    for ia in range(segs):
        tris.append([c1, top + ia + 1, top + ia])


def make_wood_png(base_rgb, dark_rgb, seed=11, W=512, H=512):
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]
    n1 = fbm2(uu * 6.0, vv * 42.0, octaves=4, seed=seed)
    n2 = fbm2(uu * 24.0, vv * 90.0, octaves=3, seed=seed + 19)
    grain = 0.5 + 0.5 * np.sin((vv * 28.0 + n1 * 4.5) * math.pi)
    t = np.clip(n1 * 0.65 + grain * 0.25 + n2 * 0.20 - 0.12, 0, 1)[..., None]
    col = np.array(dark_rgb) * (1 - t) + np.array(base_rgb) * t
    return img_to_png_bytes(col)


def make_metal_png(base_rgb, accent_rgb, seed=41, W=256, H=256):
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]
    n1 = fbm2(uu * 14.0, vv * 14.0, octaves=4, seed=seed)[..., None]
    col = np.array(base_rgb) * (0.85 + 0.28 * n1) + np.array(accent_rgb) * (np.clip(n1 - 0.55, 0, 1) * 0.45)
    return img_to_png_bytes(col)


# ===========================================================================
# 1. COASTAL TEAK & WROUGHT-IRON PARK BENCH (8.4 x 3.2 x 2.6 ratio)
# ===========================================================================
def build_coastal_teak_bench():
    w_verts, w_uvs, w_tris = [], [], []
    m_verts, m_uvs, m_tris = [], [], []

    # 5 contoured slatted teak seat planks (gently ergonomically curved front lip -> back!)
    seat_len = 2.60
    seat_profile = [
        (-0.34, 0.43,  0.14),  # rolled front comfort edge
        (-0.19, 0.46,  0.04),
        (-0.03, 0.45, -0.02),
        ( 0.13, 0.44, -0.05),
        ( 0.28, 0.43, -0.08),
    ]
    for z, y, rx in seat_profile:
        add_box(w_verts, w_uvs, w_tris, 0.0, y, z, seat_len, 0.055, 0.13, rot_x=rx)

    # 4 gracefully reclined slatted teak backrest planks!
    back_profile = [
        (0.41, 0.68, -0.22),
        (0.45, 0.84, -0.22),
        (0.49, 1.00, -0.22),
        (0.53, 1.15, -0.20),
    ]
    for z, y, rx in back_profile:
        add_box(w_verts, w_uvs, w_tris, 0.0, y, z, seat_len, 0.125, 0.052, rot_x=rx)

    # 3 cast-metal coastal arch leg frames (Left, Center support, Right) + scrolled armrests + lower stretcher!
    for idx, lx in enumerate([-1.12, 0.0, 1.12]):
        is_end = (idx != 1)
        # Front & back swept legs grounded flat at Y = 0.0
        add_tube(m_verts, m_uvs, m_tris, [
            [lx, 0.00, -0.36],
            [lx, 0.22, -0.34],
            [lx, 0.42, -0.32],
        ], [0.042, 0.036, 0.036], segs=10)
        add_tube(m_verts, m_uvs, m_tris, [
            [lx, 0.00,  0.38],
            [lx, 0.22,  0.34],
            [lx, 0.42,  0.32],
            [lx, 0.72,  0.40],
            [lx, 1.16,  0.52],
        ], [0.044, 0.038, 0.036, 0.034, 0.030], segs=10)
        # Foot pads sitting flush on Y = 0.0
        add_box(m_verts, m_uvs, m_tris, lx, 0.02, -0.36, 0.12, 0.04, 0.14)
        add_box(m_verts, m_uvs, m_tris, lx, 0.02,  0.38, 0.12, 0.04, 0.14)
        # Seat cradle bar
        add_tube(m_verts, m_uvs, m_tris, [
            [lx, 0.41, -0.34],
            [lx, 0.42,  0.00],
            [lx, 0.41,  0.32],
        ], [0.032, 0.032, 0.032], segs=10)
        # Decorative scrolled coastal arch brace under seat
        add_tube(m_verts, m_uvs, m_tris, [
            [lx, 0.18, -0.34],
            [lx, 0.30, -0.15],
            [lx, 0.34,  0.00],
            [lx, 0.30,  0.16],
            [lx, 0.18,  0.35],
        ], [0.024, 0.024, 0.026, 0.024, 0.024], segs=8)
        if is_end:
            # Elegant curved armrest looping from front seat up & back into backrest stanchion!
            add_tube(m_verts, m_uvs, m_tris, [
                [lx, 0.42, -0.30],
                [lx, 0.60, -0.34],
                [lx, 0.70, -0.22],
                [lx, 0.72,  0.12],
                [lx, 0.72,  0.40],
            ], [0.028, 0.030, 0.032, 0.032, 0.028], segs=10)
            # Teak wood armrest top pad!
            add_box(w_verts, w_uvs, w_tris, lx, 0.745, 0.04, 0.095, 0.032, 0.54)

    # Cross tie-bar underneath
    add_cylinder(m_verts, m_uvs, m_tris, [-1.12, 0.24, 0.0], [1.12, 0.24, 0.0], 0.026, 0.026, segs=10)

    teak_png = make_wood_png([0.74, 0.49, 0.26], [0.44, 0.25, 0.11], seed=101)
    iron_png = make_metal_png([0.11, 0.20, 0.30], [0.68, 0.56, 0.32], seed=202)

    write_multi_glb(os.path.join(OUT_DIR, "CoastalTeakBench3D.glb"), [
        {"name": "BenchTeakSlats",  "verts": w_verts, "uvs": w_uvs, "tris": w_tris, "png_bytes": teak_png, "roughness": 0.66, "metallic": 0.02, "check_solid": True},
        {"name": "BenchIronFrame",  "verts": m_verts, "uvs": m_uvs, "tris": m_tris, "png_bytes": iron_png, "roughness": 0.38, "metallic": 0.72, "check_solid": True},
    ])


# ===========================================================================
# 2. TROPICAL FLOWER PLANTER 3D (STEPPED STONE/TEAK PLANTER + LUSH 3D FLOWERS!)
# ===========================================================================
def build_tropical_flower_planter():
    # Outer raised planter footprint: X in [-1.50, +1.50] (width 3.0), Z in [-0.72, +0.72] (depth 1.44), H = 0.58
    st_verts, st_uvs, st_tris = [], [], []
    wd_verts, wd_uvs, wd_tris = [], [], []
    lf_verts, lf_uvs, lf_tris = [], [], []
    fl_verts, fl_uvs, fl_tris = [], [], []

    # A. Stepped coastal limestone plinth + recessed stone body + upper mitered coping lip
    add_box(st_verts, st_uvs, st_tris, 0.0, 0.06, 0.0, 3.10, 0.12, 1.54)       # ground plinth
    add_box(st_verts, st_uvs, st_tris, 0.0, 0.30, 0.0, 2.92, 0.36, 1.36)       # main body
    # 4 raised rim coping beams forming a real hollow planter cavity!
    add_box(st_verts, st_uvs, st_tris,  0.00, 0.52,  0.65, 3.06, 0.10, 0.18)   # front rim
    add_box(st_verts, st_uvs, st_tris,  0.00, 0.52, -0.65, 3.06, 0.10, 0.18)   # back rim
    add_box(st_verts, st_uvs, st_tris, -1.44, 0.52,  0.00, 0.18, 0.10, 1.14)   # left rim
    add_box(st_verts, st_uvs, st_tris,  1.44, 0.52,  0.00, 0.18, 0.10, 1.14)   # right rim
    # Corner stone pilasters for classic architectural detail
    for sx in (-1.40, 1.40):
        for sz in (-0.62, 0.62):
            add_box(st_verts, st_uvs, st_tris, sx, 0.30, sz, 0.22, 0.44, 0.22)

    # B. Warm cedar-slat side inlays + rich dark raised potting soil mound inside the cavity!
    add_box(wd_verts, wd_uvs, wd_tris, 0.0, 0.30,  0.69, 2.52, 0.26, 0.04, uv_rect=(0.0, 0.0, 0.48, 1.0))
    add_box(wd_verts, wd_uvs, wd_tris, 0.0, 0.30, -0.69, 2.52, 0.26, 0.04, uv_rect=(0.0, 0.0, 0.48, 1.0))
    add_box(wd_verts, wd_uvs, wd_tris, -1.47, 0.30, 0.0, 0.04, 0.26, 0.96, uv_rect=(0.0, 0.0, 0.48, 1.0))
    add_box(wd_verts, wd_uvs, wd_tris,  1.47, 0.30, 0.0, 0.04, 0.26, 0.96, uv_rect=(0.0, 0.0, 0.48, 1.0))
    # Dark soil bed strictly inside rim (X in [-1.32, 1.32], Z in [-0.54, 0.54], Y = 0.46..0.54)
    add_box(wd_verts, wd_uvs, wd_tris, 0.0, 0.49, 0.0, 2.66, 0.09, 1.10, uv_rect=(0.54, 0.0, 1.0, 1.0))

    # C. Lush 3D tropical foliage leaves + multi-petal 3D blooms strictly INSIDE the soil cavity!
    rng = np.random.default_rng(7741)

    def add_leaf_blade(bx, by, bz, yaw, pitch, length, width):
        # Arched 3D V-cupped tropical leaf blade (4 quads, double-sided foliage)
        ca, sa = math.cos(yaw), math.sin(yaw)
        F = np.array([ca, 0.0, sa])
        R = np.array([-sa, 0.0, ca])
        U = np.array([0.0, 1.0, 0.0])
        p0 = np.array([bx, by, bz])
        cp, sp = math.cos(pitch), math.sin(pitch)
        pts_c = [
            p0,
            p0 + F * (length * 0.38 * cp) + U * (length * 0.42 * sp),
            p0 + F * (length * 0.74 * cp) + U * (length * 0.56 * sp - 0.04),
            p0 + F * (length * 1.00 * cp) + U * (length * 0.48 * sp - 0.14),
        ]
        ws = [width * 0.25, width * 0.55, width * 0.46, 0.01]
        base = len(lf_verts)
        for i, (pc, w) in enumerate(zip(pts_c, ws)):
            v = i / 3.0
            lf_verts.append((pc - R * w + U * (w * 0.18)).tolist()); lf_uvs.append([0.05, v])
            lf_verts.append((pc).tolist());                          lf_uvs.append([0.50, v])
            lf_verts.append((pc + R * w + U * (w * 0.18)).tolist()); lf_uvs.append([0.95, v])
        for i in range(3):
            a = base + i * 3; b = base + (i + 1) * 3
            lf_tris.append([a, b, b + 1]); lf_tris.append([a, b + 1, a + 1])
            lf_tris.append([a + 1, b + 1, b + 2]); lf_tris.append([a + 1, b + 2, a + 2])

    def add_bloom(cx, cy, cz, radius, color_band, tilt_x, tilt_z):
        # 5-petal sculpted 3D hibiscus/plumeria blossom with golden stamen center!
        # color_band: 0=coral-pink, 1=sunset-gold, 2=orchid-violet (mapped to U slices in flower texture!)
        u_lo = color_band * 0.28 + 0.02
        u_hi = u_lo + 0.24
        u_mid = (u_lo + u_hi) * 0.5
        center = np.array([cx, cy, cz])
        Rx = np.array([[1, 0, 0], [0, math.cos(tilt_x), -math.sin(tilt_x)], [0, math.sin(tilt_x), math.cos(tilt_x)]])
        Rz = np.array([[math.cos(tilt_z), -math.sin(tilt_z), 0], [math.sin(tilt_z), math.cos(tilt_z), 0], [0, 0, 1]])
        R = Rx @ Rz

        for pi in range(5):
            ang = (pi / 5.0) * 2.0 * math.pi + rng.uniform(-0.1, 0.1)
            ca, sa = math.cos(ang), math.sin(ang)
            f = np.array([ca, 0.0, sa])
            s = np.array([-sa, 0.0, ca])
            u = np.array([0.0, 1.0, 0.0])
            # Cupped petal with 5 verts (root, midL, midR, tipL, tipR, apex)
            loc = [
                f * (radius * 0.10),
                f * (radius * 0.52) - s * (radius * 0.42) + u * (radius * 0.20),
                f * (radius * 0.52) + s * (radius * 0.42) + u * (radius * 0.20),
                f * (radius * 0.92) - s * (radius * 0.28) + u * (radius * 0.26),
                f * (radius * 0.92) + s * (radius * 0.28) + u * (radius * 0.26),
                f * (radius * 1.08) + u * (radius * 0.18),
            ]
            b = len(fl_verts)
            for idx_p, lp in enumerate(loc):
                fl_verts.append((center + R @ lp).tolist())
                fl_uvs.append([u_mid if idx_p in (0, 5) else (u_lo if idx_p in (1, 3) else u_hi), 0.10 + (idx_p / 5.0) * 0.85])
            fl_tris.append([b, b + 1, b + 2])
            fl_tris.append([b + 1, b + 3, b + 4]); fl_tris.append([b + 1, b + 4, b + 2])
            fl_tris.append([b + 3, b + 5, b + 4])
        # Golden-yellow pollen center bud (mapped to U in [0.88, 0.98])
        add_box(fl_verts, fl_uvs, fl_tris, cx, cy + radius * 0.14, cz, radius * 0.28, radius * 0.22, radius * 0.28,
                rot_x=tilt_x, rot_z=tilt_z, uv_rect=(0.88, 0.1, 0.98, 0.9))

    # 3 lush floral clusters strictly inside the soil bed (left=-0.88, center=0.0, right=+0.88)
    clusters = [
        (-0.88, 0.00, 0),  # coral-pink hibiscus cluster
        ( 0.00, 0.00, 1),  # sunset-gold tropical cluster (taller centerpiece!)
        ( 0.88, 0.00, 2),  # orchid-violet hibiscus cluster
    ]
    for ci, (gx, gz, cband) in enumerate(clusters):
        is_mid = (ci == 1)
        # 14 radiating lush leaves per cluster (tight footprint so zero leaves clip far outside!)
        for li in range(14):
            ang = (li / 14.0) * 2.0 * math.pi + rng.uniform(-0.2, 0.2)
            tier = li % 2
            l_len = (0.48 if is_mid else 0.40) * (1.0 if tier == 0 else 0.78)
            l_pitch = (0.68 if tier == 0 else 1.10) + rng.uniform(-0.1, 0.1)
            add_leaf_blade(gx + math.cos(ang) * 0.12, 0.52, gz + math.sin(ang) * 0.10, ang, l_pitch, l_len, 0.16)
        # 5 vibrant 3D flowers rising cleanly out of each leafy bush!
        n_fl = 6 if is_mid else 5
        for fi in range(n_fl):
            fang = (fi / n_fl) * 2.0 * math.pi + 0.4
            frad = 0.0 if fi == 0 else rng.uniform(0.18, 0.32)
            fx = gx + math.cos(fang) * frad
            fz = gz + math.sin(fang) * frad * 0.78
            fy = (0.98 if is_mid else 0.86) + (0.12 if fi == 0 else rng.uniform(-0.10, 0.06))
            # Stem connecting flower down to soil
            add_cylinder(lf_verts, lf_uvs, lf_tris, [gx + (fx-gx)*0.4, 0.50, gz + (fz-gz)*0.4], [fx, fy - 0.02, fz], 0.020, 0.014, segs=6, uv_rect=(0.42, 0.0, 0.58, 0.35))
            b_rad = rng.uniform(0.14, 0.19) if fi > 0 else 0.21
            add_bloom(fx, fy, fz, b_rad, (cband if fi < 4 else (cband + 1) % 3), rng.uniform(-0.35, 0.35), rng.uniform(-0.35, 0.35))

    # Textures
    stone_png = make_metal_png([0.84, 0.81, 0.75], [0.66, 0.63, 0.57], seed=303, W=512, H=512)
    # Split wood/soil atlas: left half cedar wood (U < 0.5), right half rich dark soil (U >= 0.5)
    W, H = 512, 512
    uu = np.linspace(0, 1, W)[None, :]; vv = np.linspace(0, 1, H)[:, None]
    n_w = fbm2(uu * 14.0, vv * 44.0, octaves=4, seed=401)[..., None]
    n_s = fbm2(uu * 36.0, vv * 36.0, octaves=4, seed=409)[..., None]
    wood_c = np.array([0.48, 0.28, 0.14]) * (1 - n_w) + np.array([0.74, 0.50, 0.27]) * n_w
    soil_c = np.array([0.14, 0.09, 0.06]) * (1 - n_s) + np.array([0.28, 0.19, 0.12]) * n_s
    ws_col = np.where((uu < 0.50)[..., None], wood_c, soil_c)
    wood_soil_png = img_to_png_bytes(ws_col)

    # Rich tropical foliage texture
    n_l = fbm2(uu * 16.0, vv * 24.0, octaves=4, seed=505)[..., None]
    midrib = np.exp(-(((uu - 0.5) / 0.06) ** 2))[..., None]
    leaf_c = np.array([0.08, 0.36, 0.12]) * (1 - vv[..., None]) + np.array([0.22, 0.62, 0.18]) * vv[..., None]
    leaf_c = np.clip(leaf_c * (0.85 + 0.25 * n_l) + np.array([0.22, 0.34, 0.06]) * midrib, 0, 1)
    leaf_png = img_to_png_bytes(leaf_c)

    # Multi-color flower petal atlas: 3 color bands (coral-pink, sunset-gold, orchid-violet) + yellow pollen center
    fl_col = np.zeros((H, W, 3), dtype=np.float64)
    bands = [
        (0.00, 0.28, [0.98, 0.24, 0.44], [1.00, 0.64, 0.72]),  # hibiscus coral-pink
        (0.28, 0.56, [0.98, 0.52, 0.08], [1.00, 0.88, 0.24]),  # sunset marigold-gold
        (0.56, 0.85, [0.58, 0.20, 0.92], [0.92, 0.62, 1.00]),  # tropical orchid-violet
        (0.85, 1.00, [0.98, 0.82, 0.12], [1.00, 0.96, 0.55]),  # bright golden pollen
    ]
    for u0, u1, c_base, c_tip in bands:
        mask = ((uu >= u0) & (uu <= u1))[..., None]
        grad = np.array(c_base) * (1 - vv[..., None]) + np.array(c_tip) * vv[..., None]
        fl_col = np.where(mask, grad, fl_col)
    fl_col = np.clip(fl_col * (0.90 + 0.16 * n_l), 0, 1)
    flower_png = img_to_png_bytes(fl_col)

    write_multi_glb(os.path.join(OUT_DIR, "TropicalFlowerPlanter3D.glb"), [
        {"name": "PlanterStone",   "verts": st_verts, "uvs": st_uvs, "tris": st_tris, "png_bytes": stone_png,     "roughness": 0.78, "metallic": 0.02, "check_solid": True},
        {"name": "PlanterWoodSoil","verts": wd_verts, "uvs": wd_uvs, "tris": wd_tris, "png_bytes": wood_soil_png, "roughness": 0.82, "metallic": 0.00, "check_solid": True},
        {"name": "PlanterFoliage", "verts": lf_verts, "uvs": lf_uvs, "tris": lf_tris, "png_bytes": leaf_png,      "roughness": 0.56, "metallic": 0.00, "double_sided": True, "check_solid": False},
        {"name": "PlanterBlooms",  "verts": fl_verts, "uvs": fl_uvs, "tris": fl_tris, "png_bytes": flower_png,    "roughness": 0.45, "metallic": 0.00, "double_sided": True, "check_solid": False},
    ])


# ===========================================================================
# 3. EXPEDITION SKIFF / DIVING RAFT 3D (Per 06-can-cu.md & 08-tham-hiem.md!)
#    Local +X = Bow (front facing open ocean), -X = Stern (with fold-down Dive Ladder!)
#    Fits cleanly in 16x10 mooring slip (~4.5 x 2.6 x 2.4 units -> scaled ~3.2x -> 14.5 x 8.4 x 7.8 studs!)
# ===========================================================================
def build_expedition_skiff_raft():
    hull_v, hull_u, hull_t = [], [], []
    gear_v, gear_u, gear_t = [], [], []
    met_v,  met_u,  met_t  = [], [], []

    # A. Multi-log catamaran pontoon base + upturned curved timber bow logs (rugged expedition raft/skiff!)
    for lz in (-0.86, -0.44, 0.0, 0.44, 0.86):
        is_outer = abs(lz) > 0.7
        r = 0.24 if is_outer else 0.19
        bow_x = 1.92 if abs(lz) < 0.5 else 1.65
        stern_x = -1.78
        add_tube(hull_v, hull_u, hull_t, [
            [stern_x,        0.02, lz],
            [stern_x * 0.4,  0.00, lz],
            [bow_x * 0.55,   0.02, lz],
            [bow_x * 0.88,   0.18, lz],
            [bow_x + 0.14,   0.40, lz * 0.82],
        ], [r * 0.85, r, r, r * 0.86, r * 0.48], segs=12)

    # Cross timber beams tying logs together
    for bx in (-1.45, -0.75, 0.0, 0.75, 1.38):
        w = 2.08 if bx < 1.2 else 1.72
        add_box(hull_v, hull_u, hull_t, bx, 0.22, 0.0, 0.18, 0.12, w)

    # Slatted teak drainage deck planks (13 cross planks for authentic diving raft workspace!)
    for i in range(13):
        px = -1.56 + i * 0.255
        w = 1.98 if px < 1.15 else (1.98 - (px - 1.15) * 0.85)
        add_box(hull_v, hull_u, hull_t, px, 0.31, 0.0, 0.21, 0.06, w)

    # Low sculpted timber gunwale rails along port & starboard + raised bow coaming!
    for side in (-1.0, 1.0):
        add_tube(hull_v, hull_u, hull_t, [
            [-1.62, 0.52, side * 0.96],
            [-0.40, 0.52, side * 0.96],
            [ 0.95, 0.54, side * 0.94],
            [ 1.68, 0.64, side * 0.66],
            [ 1.96, 0.70, 0.00],
        ], [0.07, 0.07, 0.07, 0.065, 0.055], segs=8)
        # Gunwale stanchion posts
        for sx in (-1.45, -0.65, 0.15, 0.95):
            add_box(hull_v, hull_u, hull_t, sx, 0.42, side * 0.95, 0.08, 0.22, 0.08)

    # B. Stern Dive Ladder ("thang sau tàu" — 08-tham-hiem.md: "Chọn Lặn ở thang sau tàu")!
    # Two vertical bronze/iron rails descending from stern deck (-1.78) down into the water (Y = -0.58)
    for lz in (-0.34, 0.34):
        add_tube(met_v, met_u, met_t, [
            [-1.62, 0.64, lz],
            [-1.82, 0.58, lz],
            [-1.92, 0.15, lz],
            [-1.94, -0.56, lz],
        ], [0.032, 0.032, 0.030, 0.028], segs=8)
    # 4 wide non-slip wooden dive steps
    for sy in (-0.42, -0.14, 0.14, 0.40):
        add_box(hull_v, hull_u, hull_t, -1.91, sy, 0.0, 0.09, 0.045, 0.64)

    # C. Bow Brass Nautical Lantern Stanchion ("đèn mũi" — 06-can-cu.md & 08-tham-hiem.md)!
    add_cylinder(hull_v, hull_u, hull_t, [1.56, 0.34, 0.0], [1.62, 1.38, 0.0], 0.065, 0.050, segs=10)
    add_box(hull_v, hull_u, hull_t, 1.76, 1.32, 0.0, 0.36, 0.06, 0.07)  # angled bow lantern arm
    # Hanging brass nautical lantern housing (top cap + cage + glowing lantern core)
    add_cylinder(met_v, met_u, met_t, [1.90, 1.28, 0.0], [1.90, 1.18, 0.0], 0.06, 0.12, segs=10)
    add_cylinder(met_v, met_u, met_t, [1.90, 0.94, 0.0], [1.90, 0.88, 0.0], 0.11, 0.08, segs=10)
    add_cylinder(gear_v, gear_u, gear_t, [1.90, 1.18, 0.0], [1.90, 0.94, 0.0], 0.09, 0.09, segs=10, uv_rect=(0.76, 0.05, 0.98, 0.48))

    # D. Expedition Cargo Crates, Live-Well Fish Box ("khoang cá"), Hemp Rope Coils, Anchor & Oars!
    # 1. Live-Well Fish Box (center-port deck, cool turquoise-trimmed marine cooler/tank!)
    add_box(gear_v, gear_u, gear_t, -0.25, 0.56, -0.42, 0.92, 0.46, 0.62, uv_rect=(0.02, 0.02, 0.46, 0.46))
    add_box(gear_v, gear_u, gear_t, -0.25, 0.81, -0.42, 0.96, 0.06, 0.66, uv_rect=(0.02, 0.02, 0.46, 0.46))
    # 2. Forward Expedition Supply Crate (weathered slatted crate)
    add_box(gear_v, gear_u, gear_t,  0.64, 0.55,  0.40, 0.62, 0.44, 0.56, rot_y=0.14, uv_rect=(0.02, 0.52, 0.48, 0.98))
    add_box(gear_v, gear_u, gear_t,  0.68, 0.87,  0.38, 0.40, 0.24, 0.36, rot_y=-0.22, uv_rect=(0.02, 0.52, 0.48, 0.98))
    # 3. Helm / Rudder Tiller Seat + Rudder at stern-starboard
    add_box(hull_v, hull_u, hull_t, -1.08, 0.52,  0.46, 0.48, 0.38, 0.58)
    add_cylinder(hull_v, hull_u, hull_t, [-1.58, 0.68, 0.64], [-0.95, 0.78, 0.54], 0.032, 0.026, segs=8)
    # 4. Pair of Wooden Oars lashed along the starboard gunwale!
    for oi, oz in enumerate([0.82, 0.90]):
        add_cylinder(hull_v, hull_u, hull_t, [-1.25, 0.58 + oi * 0.06, oz], [1.15, 0.60 + oi * 0.06, oz - 0.06], 0.028, 0.024, segs=8)
        add_box(hull_v, hull_u, hull_t, 1.30, 0.60 + oi * 0.06, oz - 0.08, 0.48, 0.028, 0.14)
    # 5. Coiled Hemp Anchor Rope & Wrought-Iron Anchor on bow deck!
    for ri in range(3):
        rad = 0.24 - ri * 0.04
        pts = [[1.15 + math.cos(a) * rad, 0.38 + ri * 0.045, -0.35 + math.sin(a) * rad] for a in np.linspace(0, 2 * math.pi, 17)]
        add_tube(gear_v, gear_u, gear_t, pts, [0.032] * len(pts), segs=6, uv_rect=(0.52, 0.52, 0.98, 0.98))
    # Iron Anchor resting beside rope coil
    add_cylinder(met_v, met_u, met_t, [1.28, 0.39, -0.05], [1.55, 0.44, -0.25], 0.028, 0.028, segs=8)
    add_tube(met_v, met_u, met_t, [
        [1.18, 0.39, -0.18], [1.28, 0.39, -0.05], [1.34, 0.39, 0.12]
    ], [0.026, 0.030, 0.026], segs=8)
    # Tarred hemp rope lashings around outer log joints!
    for bx in (-1.45, -0.75, 0.0, 0.75, 1.38):
        for side in (-1.0, 1.0):
            add_cylinder(gear_v, gear_u, gear_t, [bx, 0.10, side * 0.86], [bx, 0.36, side * 0.86], 0.085, 0.085, segs=8, uv_rect=(0.52, 0.52, 0.98, 0.98))

    # Paint textures
    hull_png = make_wood_png([0.66, 0.44, 0.24], [0.36, 0.21, 0.10], seed=601, W=512, H=512)
    met_png  = make_metal_png([0.56, 0.44, 0.22], [0.24, 0.22, 0.18], seed=611, W=256, H=256)

    # Gear 4-quadrant texture atlas:
    # TL: marine turquoise live-well box | BL: weathered expedition crate
    # BR: tan hemp rope | TR: warm amber glowing lantern glass!
    W, H = 512, 512
    uu = np.linspace(0, 1, W)[None, :]; vv = np.linspace(0, 1, H)[:, None]
    ng = fbm2(uu * 20.0, vv * 20.0, octaves=4, seed=623)[..., None]
    gcol = np.zeros((H, W, 3), dtype=np.float64)
    # TL (live-well)
    tl = np.array([0.14, 0.54, 0.68]) * (0.86 + 0.24 * ng)
    # BL (supply crate)
    slat = 0.82 + 0.18 * np.sin(vv * 32.0 * math.pi)[..., None]
    bl = np.array([0.62, 0.46, 0.28]) * slat * (0.88 + 0.20 * ng)
    # BR (hemp rope)
    twist = 0.80 + 0.20 * np.sin((uu * 40.0 + vv * 40.0) * math.pi)[..., None]
    br = np.array([0.74, 0.62, 0.38]) * twist * (0.88 + 0.20 * ng)
    # TR (warm glowing lantern amber)
    tr = np.array([1.00, 0.86, 0.42]) * (0.92 + 0.14 * ng)
    gcol = np.where((uu < 0.5)[..., None] & (vv < 0.5)[..., None], tl, gcol)
    gcol = np.where((uu < 0.5)[..., None] & (vv >= 0.5)[..., None], bl, gcol)
    gcol = np.where((uu >= 0.5)[..., None] & (vv >= 0.5)[..., None], br, gcol)
    gcol = np.where((uu >= 0.5)[..., None] & (vv < 0.5)[..., None], tr, gcol)
    gear_png = img_to_png_bytes(gcol)

    write_multi_glb(os.path.join(OUT_DIR, "ExpeditionSkiffRaft3D.glb"), [
        {"name": "SkiffTimberHull", "verts": hull_v, "uvs": hull_u, "tris": hull_t, "png_bytes": hull_png, "roughness": 0.74, "metallic": 0.02, "check_solid": True},
        {"name": "SkiffGearCrates", "verts": gear_v, "uvs": gear_u, "tris": gear_t, "png_bytes": gear_png, "roughness": 0.68, "metallic": 0.04, "check_solid": True},
        {"name": "SkiffBronzeTrim", "verts": met_v,  "uvs": met_u,  "tris": met_t,  "png_bytes": met_png,  "roughness": 0.34, "metallic": 0.78, "check_solid": True},
    ])


if __name__ == "__main__":
    build_coastal_teak_bench()
    build_tropical_flower_planter()
    build_expedition_skiff_raft()
    print("ALL 3 PLAZA & EXPEDITION BOAT GLBS GENERATED!")
