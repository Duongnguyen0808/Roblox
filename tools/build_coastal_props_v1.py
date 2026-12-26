"""
Build 3 high-craft, stylized-realistic coastal 3D PBR GLB assets for Steal A Fish:
  1. TropicalPalm3D.glb    - Multi-node 3D Coconut Palm Tree:
                               * Trunk: Gracefully S-curved ringed-bark trunk with wide root flare
                                 extending below Y=0 so it NEVER floats on sloped beaches!
                               * Coconuts: 6 realistic husked tropical coconuts tucked tightly under the crown
                               * Fronds: 13 arching 3D V-folded palm fronds with individual feathered leaflets!
  2. CraggyCoastalRockA.glb - Sharp angular stratified coastal granite/basalt cliff boulder (ZERO sphere look!)
  3. CraggyCoastalRockB.glb - Jagged twin-peak coastal reef outcrop & cliff formation (sharp facets + wet tide skirt!)

Every closed solid mesh verifies signed_volume > 0 (`ensure_outward_winding`) so normals NEVER flip inside-out!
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
        print(f"  [FIX] {name}: signed volume {vol:.4f} -> flipping winding!")
        tris = tris[:, [0, 2, 1]].copy()
        vol = signed_volume(verts, tris)
    assert vol > 0, f"{name}: signed volume still <= 0 ({vol})"
    print(f"  [OK]  {name}: verified OUTWARD solid, vol={vol:.4f}, tris={len(tris)}")
    return tris


def compute_normals(verts, tris, flat=False):
    v = verts.astype(np.float64)
    if flat:
        # Caller can split vertices for crisp flat rock facets; smooth average otherwise
        pass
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
    """
    Write a multi-node GLB where each entry in `parts` is a dict:
      { name, verts, uvs, tris, png_bytes, roughness, metallic, double_sided, check_solid }
    """
    bin_chunks = []
    buffer_views = []
    accessors = []
    images = []
    textures = []
    materials = []
    meshes = []
    nodes = []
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
    for idx, p in enumerate(parts):
        verts = np.ascontiguousarray(p["verts"], dtype=np.float32)
        uvs = np.ascontiguousarray(p["uvs"], dtype=np.float32)
        tris = np.ascontiguousarray(p["tris"], dtype=np.uint32)
        if p.get("check_solid", True):
            tris = ensure_outward_winding(verts, tris, p["name"])
        else:
            print(f"  [OK]  {p['name']}: open foliage mesh, verts={len(verts)}, tris={len(tris)}")
        norms = compute_normals(verts, tris)
        total_tris += len(tris)

        bv_pos = push_bytes(verts.tobytes(), 34962)
        bv_nrm = push_bytes(norms.tobytes(), 34962)
        bv_uv  = push_bytes(uvs.tobytes(), 34962)
        bv_idx = push_bytes(tris.tobytes(), 34963)
        bv_img = push_bytes(p["png_bytes"], None)

        acc_pos = len(accessors)
        accessors.append({
            "bufferView": bv_pos, "componentType": 5126, "count": len(verts), "type": "VEC3",
            "min": verts.min(axis=0).tolist(), "max": verts.max(axis=0).tolist(),
        })
        acc_nrm = len(accessors)
        accessors.append({"bufferView": bv_nrm, "componentType": 5126, "count": len(norms), "type": "VEC3"})
        acc_uv = len(accessors)
        accessors.append({"bufferView": bv_uv, "componentType": 5126, "count": len(uvs), "type": "VEC2"})
        acc_idx = len(accessors)
        accessors.append({"bufferView": bv_idx, "componentType": 5125, "count": int(tris.size), "type": "SCALAR"})

        img_i = len(images)
        images.append({"bufferView": bv_img, "mimeType": "image/png"})
        tex_i = len(textures)
        textures.append({"sampler": 0, "source": img_i})
        mat_i = len(materials)
        materials.append({
            "name": p["name"] + "_Mat",
            "pbrMetallicRoughness": {
                "baseColorTexture": {"index": tex_i},
                "metallicFactor": float(p.get("metallic", 0.0)),
                "roughnessFactor": float(p.get("roughness", 0.72)),
            },
            "doubleSided": bool(p.get("double_sided", False)),
        })
        mesh_i = len(meshes)
        meshes.append({
            "name": p["name"],
            "primitives": [{
                "attributes": {"POSITION": acc_pos, "NORMAL": acc_nrm, "TEXCOORD_0": acc_uv},
                "indices": acc_idx,
                "material": mat_i,
            }],
        })
        nodes.append({"mesh": mesh_i, "name": p["name"]})

    bin_blob = b"".join(bin_chunks)
    gltf = {
        "asset": {"version": "2.0", "generator": "StealAFish-CoastalPropsV1"},
        "scene": 0,
        "scenes": [{"nodes": list(range(len(nodes)))}],
        "nodes": nodes,
        "meshes": meshes,
        "materials": materials,
        "textures": textures,
        "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}],
        "images": images,
        "bufferViews": buffer_views,
        "accessors": accessors,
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


def unit(v):
    n = np.linalg.norm(v)
    return v / n if n > 1e-9 else np.array([0.0, 1.0, 0.0])


# ===========================================================================
# 1. TROPICAL PALM 3D (S-CURVED RINGED TRUNK + 6 HUSKED COCONUTS + 13 FEATHERED FRONDS!)
# ===========================================================================
def build_tropical_palm_3d():
    # Curve spine: graceful coastal lean from Y=-0.45 (deep root burial!) up to Y=5.20 (1 unit ~ 3.57 studs -> ~18.5 studs tall!)
    n_rings = 54
    n_ang = 20

    def spine_pos(t):
        # t in [0, 1]: gentle coastal S-arch leaning toward +X/+Z then curving upright at crown!
        y = -0.45 + 5.65 * t
        x = 0.72 * math.sin(t * math.pi * 0.78) + 0.14 * (t ** 2)
        z = 0.22 * math.sin(t * math.pi * 0.95)
        return np.array([x, y, z], dtype=np.float64)

    def spine_frame(t):
        eps = 1e-3
        p0 = spine_pos(max(0.0, t - eps))
        p1 = spine_pos(min(1.0, t + eps))
        T = unit(p1 - p0)
        ref = np.array([0.0, 0.0, 1.0]) if abs(T[2]) < 0.9 else np.array([1.0, 0.0, 0.0])
        N = unit(np.cross(ref, T))
        B = unit(np.cross(T, N))
        return T, N, B

    # --- A. TRUNK MESH ---
    t_verts, t_uvs, t_tris = [], [], []
    for ir in range(n_rings + 1):
        t = ir / n_rings
        c = spine_pos(t)
        T, N, B = spine_frame(t)
        # Wide root flare at bottom (t < 0.14), slender graceful trunk, slightly swollen fibrous crownshaft at top!
        root_flare = 0.26 * math.exp(-((t / 0.11) ** 1.8))
        crown_swell = 0.05 * math.exp(-(((t - 0.96) / 0.06) ** 2))
        base_r = 0.27 * (1.0 - 0.44 * (t ** 0.85)) + root_flare + crown_swell
        # Organic stepped annular palm-bark rings (22 rings along trunk)
        ring_phase = (t * 22.0) % 1.0
        bark_step = (0.018 * (1.0 - 0.3 * t)) * (ring_phase ** 0.65 - 0.45) if (0.08 < t < 0.92) else 0.0
        for ia in range(n_ang + 1):
            u = ia / n_ang
            ang = u * 2.0 * math.pi
            # Root buttress flutes near bottom
            buttress = (0.075 * math.exp(-((t / 0.10) ** 2))) * (0.5 + 0.5 * math.cos(ang * 5.0 + 0.4))
            r = base_r + bark_step + buttress
            pt = c + (N * math.cos(ang) + B * math.sin(ang)) * r
            t_verts.append(pt.tolist())
            t_uvs.append([u, t])

    stride = n_ang + 1
    for ir in range(n_rings):
        for ia in range(n_ang):
            a = ir * stride + ia
            b = (ir + 1) * stride + ia
            c_i = (ir + 1) * stride + (ia + 1)
            d = ir * stride + (ia + 1)
            t_tris.append([a, c_i, b])
            t_tris.append([a, d, c_i])

    # Cap bottom & top of trunk
    bot_c = len(t_verts)
    t_verts.append(spine_pos(0.0).tolist()); t_uvs.append([0.5, 0.0])
    for ia in range(n_ang):
        t_tris.append([bot_c, ia, ia + 1])
    top_c = len(t_verts)
    t_verts.append((spine_pos(1.0) + np.array([0, 0.06, 0])).tolist()); t_uvs.append([0.5, 1.0])
    top_row = n_rings * stride
    for ia in range(n_ang):
        t_tris.append([top_c, top_row + ia + 1, top_row + ia])

    # Paint 512x1024 realistic ringed coconut palm bark texture!
    W, H = 512, 1024
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]
    n_grain = fbm2(uu * 28.0, vv * 80.0, octaves=4, seed=31)
    n_broad = fbm2(uu * 8.0, vv * 16.0, octaves=4, seed=47)
    ring_f = (vv * 22.0) % 1.0
    ring_crease = np.exp(-((ring_f / 0.14) ** 2))
    ring_lip = np.exp(-(((ring_f - 0.85) / 0.14) ** 2))

    bark_dark = np.array([0.27, 0.17, 0.10])
    bark_mid  = np.array([0.46, 0.31, 0.19])
    bark_hi   = np.array([0.62, 0.47, 0.32])
    col = bark_dark * (1 - n_broad[..., None]) + bark_mid * n_broad[..., None]
    col = col * (1 - np.clip(n_grain - 0.45, 0, 1)[..., None] * 0.55) + bark_hi * np.clip(n_grain - 0.45, 0, 1)[..., None] * 0.55
    col *= (1.0 - 0.42 * ring_crease[..., None])
    col += np.array([0.08, 0.06, 0.04]) * ring_lip[..., None]
    # Sandy weathered base + lush olive-green fibrous crownshaft near top
    sand_m = np.clip((0.12 - vv) * 8.0, 0, 1)[..., None]
    col = col * (1 - sand_m * 0.45) + np.array([0.62, 0.55, 0.42]) * (sand_m * 0.45)
    crown_m = np.clip((vv - 0.90) * 10.0, 0, 1)[..., None]
    col = col * (1 - crown_m * 0.72) + np.array([0.28, 0.46, 0.18]) * (crown_m * 0.72)
    trunk_png = img_to_png_bytes(col)

    # --- B. COCONUTS MESH (6 realistic husked oval coconuts tucked right beneath the crown!) ---
    crown_pos = spine_pos(0.98)
    c_verts, c_uvs, c_tris = [], [], []
    n_clat, n_clon = 10, 14
    for ci in range(6):
        ang = (ci / 6.0) * 2.0 * math.pi + 0.35
        tier_y = -0.18 if ci % 2 == 0 else -0.32
        rad_out = 0.24 if ci % 2 == 0 else 0.21
        cc = crown_pos + np.array([math.cos(ang) * rad_out, tier_y, math.sin(ang) * rad_out])
        rx, ry, rz = 0.125, 0.155, 0.125
        base_v = len(c_verts)
        for ilat in range(n_clat + 1):
            v = ilat / n_clat
            phi = v * math.pi
            sp, cp = math.sin(phi), math.cos(phi)
            # Subtle 3-lobed husked coconut cross section
            for ilon in range(n_clon + 1):
                u = ilon / n_clon
                th = u * 2.0 * math.pi
                lobe = 1.0 + 0.06 * math.cos(th * 3.0)
                taper = 0.88 + 0.16 * sp
                px = cc[0] + rx * sp * math.cos(th) * lobe * taper
                py = cc[1] + ry * cp
                pz = cc[2] + rz * sp * math.sin(th) * lobe * taper
                c_verts.append([px, py, pz])
                c_uvs.append([u, v])
        cs = n_clon + 1
        for ilat in range(n_clat):
            for ilon in range(n_clon):
                a = base_v + ilat * cs + ilon
                b = base_v + (ilat + 1) * cs + ilon
                c_i = base_v + (ilat + 1) * cs + (ilon + 1)
                d = base_v + ilat * cs + (ilon + 1)
                c_tris.append([a, c_i, b])
                c_tris.append([a, d, c_i])

    # Paint 256x256 warm olive-gold & fibrous mahogany husked coconut texture
    Wc, Hc = 256, 256
    uc = np.linspace(0, 1, Wc, dtype=np.float64)[None, :]
    vc = np.linspace(0, 1, Hc, dtype=np.float64)[:, None]
    nc = fbm2(uc * 14.0, vc * 14.0, octaves=4, seed=83)
    coco_col = np.array([0.34, 0.42, 0.14]) * (1 - vc[..., None]) + np.array([0.46, 0.30, 0.12]) * vc[..., None]
    coco_col = np.clip(coco_col * (0.82 + 0.36 * nc[..., None]), 0, 1)
    coco_png = img_to_png_bytes(coco_col)

    # --- C. FEATHERED PALM FRONDS MESH (13 lush 3D arching fronds with V-folded rachis + individual leaflets!) ---
    f_verts, f_uvs, f_tris = [], [], []
    # 3 natural canopy tiers: 6 outer drooping fronds, 5 mid sweeping fronds, 2 inner rising sunlit shoots
    frond_specs = []
    for i in range(6):
        frond_specs.append((i * (2 * math.pi / 6.0) + 0.15, 2.75 + 0.25 * (i % 2), 0.30, 0.88, -0.08))
    for i in range(5):
        frond_specs.append((i * (2 * math.pi / 5.0) + 0.62, 2.35 + 0.20 * (i % 2), 0.62, 0.68, 0.06))
    for i in range(2):
        frond_specs.append((i * math.pi + 1.05, 1.55, 1.05, 0.42, 0.14))

    for yaw, length, lift_slope, droop, y_off in frond_specs:
        # Local frond frame: F = horizontal outward direction, R = horizontal side, U = world up
        F = np.array([math.cos(yaw), 0.0, math.sin(yaw)], dtype=np.float64)
        R = np.array([-math.sin(yaw), 0.0, math.cos(yaw)], dtype=np.float64)
        U = np.array([0.0, 1.0, 0.0], dtype=np.float64)
        origin = crown_pos + np.array([0.0, y_off, 0.0]) + F * 0.12

        def rachis_pt(s):
            # Arch gracefully up then cascade down under gravity
            dist = s * length
            h = lift_slope * dist - droop * (s ** 2.05) * length * 0.56
            sway = 0.08 * math.sin(s * math.pi) * length * 0.35
            return origin + F * dist + U * h + R * sway

        # 1. Sculpted 3D V-rib central stem (rachis)
        n_seg = 14
        r_base = len(f_verts)
        for iseg in range(n_seg + 1):
            s = iseg / n_seg
            p = rachis_pt(s)
            stem_w = 0.055 * (1.0 - 0.78 * s)
            stem_h = 0.040 * (1.0 - 0.78 * s)
            f_verts.append((p - R * stem_w).tolist());       f_uvs.append([0.06, s])
            f_verts.append((p + U * stem_h).tolist());       f_uvs.append([0.12, s])
            f_verts.append((p + R * stem_w).tolist());       f_uvs.append([0.06, s])
        for iseg in range(n_seg):
            a0 = r_base + iseg * 3
            b0 = r_base + (iseg + 1) * 3
            f_tris.append([a0, b0, b0 + 1]);     f_tris.append([a0, b0 + 1, a0 + 1])
            f_tris.append([a0 + 1, b0 + 1, b0 + 2]); f_tris.append([a0 + 1, b0 + 2, a0 + 2])

        # 2. 15 pairs of individual arched, tapered palm leaflets along both sides of the rachis!
        n_leaf = 15
        for il in range(n_leaf):
            s0 = 0.10 + (il / n_leaf) * 0.86
            s1 = min(0.99, s0 + 0.055)
            p_base = rachis_pt(s0)
            p_next = rachis_pt(s1)
            tang = unit(p_next - p_base)
            # Leaflet length envelope: longest in the middle of the frond, tapering at base & tip
            env = math.sin(((s0 - 0.06) / 0.94) * math.pi) ** 0.72
            l_len = (0.68 * env + 0.14) * (length / 2.6)
            l_w = 0.072 * (0.65 + 0.35 * env)

            for side in (-1.0, 1.0):
                # Sweep leaflet outward + slightly forward along frond + gracefully drooping down!
                out_dir = unit(R * side * 0.86 + tang * 0.44 + U * 0.12)
                mid_pt = p_base + out_dir * (l_len * 0.54) + U * (0.04 - 0.12 * env)
                tip_pt = p_base + out_dir * l_len - U * (0.28 * l_len + 0.10 * s0)
                # 4-quad tapered diamond/ribbon blade (base0, base1, midL, midR, tip)
                bv = len(f_verts)
                f_verts.append((p_base - tang * (l_w * 0.45)).tolist()); f_uvs.append([0.22, s0])
                f_verts.append((p_base + tang * (l_w * 0.45)).tolist()); f_uvs.append([0.22, min(1.0, s0 + 0.04)])
                f_verts.append((mid_pt - tang * (l_w * 0.62) - U * 0.02).tolist()); f_uvs.append([0.62, s0])
                f_verts.append((mid_pt + tang * (l_w * 0.62) + U * 0.02).tolist()); f_uvs.append([0.62, min(1.0, s0 + 0.04)])
                f_verts.append(tip_pt.tolist()); f_uvs.append([0.98, s0])
                f_tris.append([bv, bv + 2, bv + 3])
                f_tris.append([bv, bv + 3, bv + 1])
                f_tris.append([bv + 2, bv + 4, bv + 3])

    # Paint 512x512 lush tropical palm foliage texture (u=0..0.18 golden-lime rachis -> u=0.2..1.0 sunlit emerald blades!)
    Wf, Hf = 512, 512
    uf = np.linspace(0, 1, Wf, dtype=np.float64)[None, :]
    vf = np.linspace(0, 1, Hf, dtype=np.float64)[:, None]
    nf = fbm2(uf * 18.0, vf * 18.0, octaves=4, seed=129)
    vein = 0.5 + 0.5 * np.sin(vf * 90.0 * math.pi)
    stem_m = np.clip((0.18 - uf) / 0.05, 0, 1)[..., None]
    stem_c = np.array([0.48, 0.58, 0.16])
    leaf_base = np.array([0.10, 0.42, 0.13])
    leaf_mid  = np.array([0.19, 0.58, 0.16])
    leaf_tip  = np.array([0.44, 0.68, 0.19])
    lt = np.clip((uf - 0.18) / 0.82, 0, 1)[..., None]
    lcol = leaf_base * (1 - lt) + leaf_mid * lt
    tip_m = np.clip((uf - 0.72) / 0.28, 0, 1)[..., None]
    lcol = lcol * (1 - tip_m * 0.65) + leaf_tip * (tip_m * 0.65)
    lcol = lcol * (0.86 + 0.22 * nf[..., None] + 0.05 * vein[..., None])
    fcol = np.clip(lcol * (1 - stem_m) + stem_c * stem_m, 0, 1)
    frond_png = img_to_png_bytes(fcol)

    write_multi_glb(os.path.join(OUT_DIR, "TropicalPalm3D.glb"), [
        {"name": "PalmTrunk",    "verts": t_verts, "uvs": t_uvs, "tris": t_tris, "png_bytes": trunk_png, "roughness": 0.84, "metallic": 0.0, "double_sided": False, "check_solid": True},
        {"name": "PalmCoconuts", "verts": c_verts, "uvs": c_uvs, "tris": c_tris, "png_bytes": coco_png,  "roughness": 0.68, "metallic": 0.0, "double_sided": False, "check_solid": True},
        {"name": "PalmFronds",   "verts": f_verts, "uvs": f_uvs, "tris": f_tris, "png_bytes": frond_png, "roughness": 0.58, "metallic": 0.0, "double_sided": True,  "check_solid": False},
    ])


# ===========================================================================
# 2 & 3. CRAGGY ANGULAR COASTAL ROCKS A & B (FACETED CLIFF STONE — ZERO ROUND BALLS!)
# ===========================================================================
def build_craggy_rock(filename, mesh_name, seed, twin_peak=False):
    # Create an icosphere / dense UV mesh, then carve SHARP PLANAR CLIFF FACETS + STRATIFIED LEDGES
    # using random cutting planes (like real fractured basalt/granite boulders!) so it NEVER looks like a sphere!
    rng = np.random.default_rng(seed)
    n_lat, n_lon = 28, 38
    verts, uvs = [], []

    # Generate 18 sharp cleavage planes around the boulder!
    planes = []
    for _ in range(18):
        n = rng.normal(size=3)
        n[1] *= 0.85
        n = unit(n)
        d = rng.uniform(0.68, 1.04)
        planes.append((n, d))

    for ilat in range(n_lat + 1):
        v = ilat / n_lat
        phi = v * math.pi  # 0 = top (+Y), pi = bottom (-Y)
        sp, cp = math.sin(phi), math.cos(phi)
        for ilon in range(n_lon + 1):
            u = ilon / n_lon
            th = u * 2.0 * math.pi
            dvec = np.array([sp * math.cos(th), cp, sp * math.sin(th)], dtype=np.float64)

            # Base asymmetric cliff silhouette (wider base, dramatic angular peaks)
            sx = 1.28 if not twin_peak else 1.48
            sy = 0.92 if not twin_peak else 1.15
            sz = 1.02 if not twin_peak else 0.96
            p = np.array([dvec[0] * sx, dvec[1] * sy, dvec[2] * sz], dtype=np.float64)

            if twin_peak:
                # Carve dramatic saddle valley between two jagged sea-stack spires!
                ridge = 0.42 * math.exp(-(((dvec[0] - 0.52) / 0.36) ** 2)) + 0.28 * math.exp(-(((dvec[0] + 0.48) / 0.32) ** 2))
                saddle = -0.30 * math.exp(-((dvec[0] / 0.24) ** 2))
                if p[1] > -0.1:
                    p[1] += (ridge + saddle) * max(0.0, dvec[1] + 0.2)
            else:
                # Tilted stepped coastal cliff ledge
                p[1] += 0.26 * max(0.0, dvec[0] * 0.65 + dvec[2] * 0.35) * max(0.0, dvec[1] + 0.25)

            # Apply sharp cleavage plane slicing -> crisp chiseled angular rock faces!
            for pn, pd in planes:
                proj = float(np.dot(p, pn))
                if proj > pd:
                    # Smooth-sharp bevel clip onto fracture plane
                    excess = proj - pd
                    p -= pn * (excess * 0.86)

            # Horizontal sedimentary rock strata steps
            strata = 0.055 * math.sin(p[1] * 9.5 + dvec[0] * 2.2)
            p[0] += strata * dvec[0]
            p[2] += strata * dvec[2]

            # Broad heavy grounded skirt extending downward so the boulder NEVER floats!
            if p[1] < -0.25:
                p[1] = -0.52 + (p[1] + 0.25) * 0.35
                p[0] *= 1.12
                p[2] *= 1.12

            verts.append(p.tolist())
            uvs.append([u, v])

    tris = []
    stride = n_lon + 1
    for ilat in range(n_lat):
        for ilon in range(n_lon):
            a = ilat * stride + ilon
            b = (ilat + 1) * stride + ilon
            c = (ilat + 1) * stride + (ilon + 1)
            d = ilat * stride + (ilon + 1)
            tris.append([a, c, b])
            tris.append([a, d, c])

    verts = np.array(verts, dtype=np.float32)
    uvs = np.array(uvs, dtype=np.float32)
    tris = np.array(tris, dtype=np.uint32)
    verts[:, 1] -= verts[:, 1].min()

    # Paint 1024x1024 weathered coastal granite/basalt with strata veins, cracks, wet tide line & moss ledges!
    W, H = 1024, 1024
    uu = np.linspace(0, 1, W, dtype=np.float64)[None, :]
    vv = np.linspace(0, 1, H, dtype=np.float64)[:, None]  # v=0 top, v=1 bottom

    n1 = fbm2(uu * 14.0, vv * 16.0, octaves=5, seed=seed + 11)
    n2 = fbm2(uu * 46.0, vv * 46.0, octaves=4, seed=seed + 37)
    strata_tex = 0.5 + 0.5 * np.sin((vv * 16.0 + n1 * 1.4) * math.pi)
    crack = np.exp(-((np.abs(fbm2(uu * 24.0, vv * 20.0, octaves=4, seed=seed + 71) - 0.5) / 0.048) ** 2))

    c_dark = np.array([0.16, 0.19, 0.22])
    c_mid  = np.array([0.36, 0.39, 0.42])
    c_warm = np.array([0.52, 0.50, 0.45])
    t = np.clip(n1 * 0.9 + strata_tex * 0.32 - 0.12, 0, 1)[..., None]
    col = c_dark * (1 - t) + c_mid * t
    warm_m = np.clip((0.55 - vv) * 1.6 + n2 * 0.5 - 0.35, 0, 1)[..., None]
    col = col * (1 - warm_m * 0.48) + c_warm * (warm_m * 0.48)
    # Deep dark rock cracks
    col *= (1.0 - 0.52 * crack[..., None])
    # Tropical emerald sea-moss on sunlit top crevices (v < 0.38)
    moss = np.clip((0.36 - vv) * 3.0 + n1 * 0.72 - 0.52, 0, 1)[..., None]
    col = col * (1 - moss * 0.65) + np.array([0.18, 0.42, 0.24]) * (moss * 0.65)
    # Dark wet barnacle tide line near base (v > 0.66)
    wet = np.clip((vv - 0.64) * 3.2, 0, 1)[..., None]
    col = col * (1 - wet * 0.46) + np.array([0.07, 0.11, 0.13]) * (wet * 0.46)

    png_bytes = img_to_png_bytes(col)
    write_multi_glb(os.path.join(OUT_DIR, filename), [
        {"name": mesh_name, "verts": verts, "uvs": uvs, "tris": tris, "png_bytes": png_bytes, "roughness": 0.84, "metallic": 0.02, "double_sided": False, "check_solid": True},
    ])


if __name__ == "__main__":
    build_tropical_palm_3d()
    build_craggy_rock("CraggyCoastalRockA.glb", "CraggyCoastalRockA", seed=701, twin_peak=False)
    build_craggy_rock("CraggyCoastalRockB.glb", "CraggyCoastalRockB", seed=919, twin_peak=True)
    print("ALL 3 COASTAL PROPS GENERATED!")
