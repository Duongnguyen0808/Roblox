"""
Sculpted 48-seg anatomical builders for ALL 16 non-hero `large()` sharks in OceanWildlife.
Fixes every defect captured in the user's screenshots of `blacktip_reef_shark`:
  1. Recessed orbital sockets + flush curved glossy eyes (zero protruding black wheel/disc eyes!)
  2. Painted recessed ventral mouth gape + subtle delicate gill slits with OpenGL normal grooves
     (zero floating 3D black mouth bars or bulging 3D gill pipes!)
  3. Rounded multi-station snout + welded wrap-around vertex normals (zero white nose midline crease!)
  4. Deeply rooted airfoil fins & smooth tail-peduncle overlap (zero blunt flat-cut tail seam!)
  5. Crisp high-contrast species-accurate markings at 1024x1024 PBR
     (including bold jet-black fin tips + white sub-band on `blacktip_reef_shark`!)
  6. Preserves exact 4-bone spine rig contract (<id>_Spine0..3) & unique (bbox, tris) per species.
"""
import json, math, os, sys
import numpy as np
from math import cos, pi, sin
from PIL import Image, ImageDraw

OUT_DIR = os.path.dirname(os.path.abspath(__file__))
MARINE_DIR = os.path.dirname(OUT_DIR)
sys.path.insert(0, OUT_DIR)
import build_all_individual as BAI

A = np.array
rgb = BAI.rgb
grad = BAI.grad
pmask = BAI.pmask
smooth = BAI.smooth
make_noise = BAI.make_noise


def _weld_and_finish(pts, uvs, faces, rad_groups=None):
    """Center mesh, drop degenerate tris, compute smooth normals with welded wrap-seam groups."""
    pts = A(pts, dtype=float)
    uvs = np.clip(A(uvs, dtype=float), 0.0, 1.0)
    faces = A(faces, dtype=int)
    pts -= 0.5 * (pts.min(0) + pts.max(0))
    a, b, c = pts[faces].transpose(1, 0, 2)
    valid = np.linalg.norm(np.cross(b - a, c - a), axis=1) > 1e-10
    faces = faces[valid]
    n = np.zeros_like(pts, dtype=float)
    a, b, c = pts[faces].transpose(1, 0, 2)
    fn = np.cross(b - a, c - a)
    for i in range(3):
        np.add.at(n, faces[:, i], fn)
    # Average normals for coincident vertices (eliminates j=0 / nose seam lighting creases!)
    key_pts = np.round(pts * 20000).astype(np.int64)
    buckets = {}
    for idx in range(len(pts)):
        k = (int(key_pts[idx, 0]), int(key_pts[idx, 1]), int(key_pts[idx, 2]))
        if k in buckets:
            buckets[k].append(idx)
        else:
            buckets[k] = [idx]
    for grp in buckets.values():
        if len(grp) > 1:
            avg = n[grp].sum(axis=0)
            n[grp] = avg
    n /= np.maximum(1e-10, np.linalg.norm(n, axis=1, keepdims=True))
    return pts, n, uvs, faces


def _build_shark_pbr(sid, pts, uvs, faces, base_u8, height_f, rough_f, metal_f, strength=0.068):
    pts, normals, uvs, faces = _weld_and_finish(pts, uvs, faces)
    S = base_u8.shape[0]
    dy, dx = np.gradient(height_f)
    # True OpenGL Y+ tangent space for top-down PNG UV rows
    n_gl = np.stack([-dx * strength, -dy * strength, np.ones_like(dx)], axis=-1)
    n_gl /= np.linalg.norm(n_gl, axis=2, keepdims=True)
    norm_u8 = np.clip((n_gl + 1.0) * 127.5, 0, 255).astype(np.uint8)
    rough_u8 = np.clip(rough_f, 0, 255).astype(np.uint8)
    metal_u8 = np.clip(metal_f, 0, 255).astype(np.uint8)
    orm_u8 = np.stack([np.full((S, S), 255, dtype=np.uint8), rough_u8, metal_u8], axis=-1)
    return pts, normals, uvs, faces, base_u8, norm_u8, orm_u8


def _rings(pts, uvs, faces, grid):
    st = len(pts)
    n = len(grid[0])
    for i, row in enumerate(grid):
        for j, (p, u, v) in enumerate(row):
            pts.append(p)
            uvs.append([u / 1024.0, v / 1024.0])
            if i:
                a = st + (i - 1) * n + j
                b = st + (i - 1) * n + (j + 1) % n
                faces.extend([(a, b, a + n), (b, b + n, a + n)])
    # Smooth pole vertex cap so snout tip has ZERO harsh triangular crease!
    def _cap_pole(ring_start, flip):
        ring_pts = A(pts[ring_start:ring_start + n], float)
        ring_uvs = A(uvs[ring_start:ring_start + n], float)
        center_p = ring_pts.mean(axis=0)
        # Push tip gently outward along X so rounded nose closes smoothly
        if flip:
            center_p[0] += 0.0025
        else:
            center_p[0] -= 0.0020
        center_uv = ring_uvs.mean(axis=0)
        ci = len(pts)
        pts.append(tuple(center_p))
        uvs.append(center_uv.tolist())
        for j in range(n):
            nj = (j + 1) % n
            if flip:
                faces.append((ci, ring_start + j, ring_start + nj))
            else:
                faces.append((ci, ring_start + nj, ring_start + j))
    _cap_pole(st, flip=False)
    _cap_pole(st + (len(grid) - 1) * n, flip=True)


def _foil(pts, uvs, faces, stations, kind, sgn, mode=0, v_tip_scale=1.0):
    fg = []
    r = smooth(stations, 3)
    for k, (span, lead, trail, y, th) in enumerate(r):
        row = []
        t = k / max(1, len(r) - 1)
        for j in range(18):
            ang = 2 * pi * j / 18
            u, v = cos(ang), sin(ang)
            x = (lead + trail) * 0.5 + max(0.0005, lead - trail) * u * 0.5
            z = th * v * (1.0 + 0.28 * u)
            p = (x, y + sgn * z, sgn * span) if kind == 'side' else (x, sgn * span, y - sgn * z)
            uu = 16.0 + (0.5 + 0.5 * u) * 992.0
            # Map t=0 (root) -> v=520, t=1 (tip) -> v=714; mode=1 uses underside band 734..802 for lighter belly side
            if mode and v * sgn < 0 and t < 0.72:
                vv = 732.0 + (t / 0.72) * 68.0
            else:
                vv = 520.0 + min(1.0, t * v_tip_scale) * 194.0
            row.append((p, uu, vv))
        fg.append(row)
    _rings(pts, uvs, faces, fg)


def _local_body_z(pts, body_count, ex, ey):
    arr = A(pts[:body_count], float)
    m = (np.abs(arr[:, 0] - ex) < 0.022) & (np.abs(arr[:, 1] - ey) < 0.016) & (arr[:, 2] > 0)
    if not m.any():
        m = (np.abs(arr[:, 0] - ex) < 0.040) & (np.abs(arr[:, 1] - ey) < 0.028) & (arr[:, 2] > 0)
    if m.any():
        return float(np.median(arr[m, 2]))
    return 0.055


def _seat_eye(pts, uvs, faces, ex, ey, cz_surface, rx, ry, rz, sgn, tilt_u=0.22):
    """Seat a sleek glossy curved eye deeply into the sculpted orbital recess (zero floating tire!)."""
    # Center pulled cleanly INSIDE the skull so only the smooth curved cornea dome peeks out!
    eye_center = A([ex, ey, sgn * (cz_surface - rz * 0.32)], float)
    st = len(pts)
    lat, lon = 10, 20
    for i in range(lat + 1):
        a = pi * i / lat
        for j in range(lon):
            q = 2 * pi * j / lon
            u, v, h = -cos(a), sin(a) * cos(q), sin(a) * sin(q)
            px = ex + u * rx * 1.15
            py = ey + v * ry * 1.15
            pz = sgn * (cz_surface - rz * 0.32 + h * rz - u * rx * tilt_u)
            pts.append((px, py, pz))
            # Map tightly inside iris/cornea region (avoid harsh dark outer wheel ring!)
            uvs.append([(160.0 + u * 78.0) / 1024.0, (910.0 - v * 78.0) / 1024.0])
    for i in range(lat):
        for j in range(lon):
            nj = (j + 1) % lon
            a0, b0 = st + i * lon + j, st + (i + 1) * lon + j
            c0, d0 = st + (i + 1) * lon + nj, st + i * lon + nj
            for t0, t1, t2 in ((a0, b0, c0), (a0, c0, d0)):
                p0, p1, p2 = A(pts[t0]), A(pts[t1]), A(pts[t2])
                fn = np.cross(p1 - p0, p2 - p0)
                cen = (p0 + p1 + p2) / 3.0
                faces.append((t0, t2, t1) if float(np.dot(fn, cen - eye_center)) < 0 else (t0, t1, t2))


# Per-species anatomical & PBR specification
SHARK_SPECS = {
    'blacktip_reef_shark': dict(
        seed=9501,
        # Sleek graceful tropical reef shark (pointed snout, crisp jet-black fin tips with white sub-band!)
        body_scale=(1.02, 0.90, 0.92),
        dorsal_h=0.220, dorsal_lead=0.140, dorsal_trail=-0.025,
        tail_up=0.225, tail_dn=0.140, tail_x_end=-0.545,
        pec_span=0.265, pec_back=-0.005,
        eye=(0.392, 0.018, 0.0115, 0.0108, 0.0062),
        dorsal_cols=[(0, '566764'), (0.35, '6E807B'), (0.72, '8D9D97'), (1, 'B2BDB8')],
        ventral_cols=[(0, 'DCE1DC'), (0.55, 'E8ECE7'), (1, 'D4DAD3')],
        fin_cols=[(0, '6D7F7A'), (0.52, '859691'), (0.60, 'E8EEEB'), (0.72, 'E2E8E5'), (0.76, '0F1319'), (1.0, '080B0F')],
        fin_under='DCE2DE',
        border=0.56,
        gill_x=0.225, mouth_x=0.355, mouth_y_v=0.66,
        iris='28231E', iris_outer='6C6A5B',
        flank_band=True,
        markings='blacktip',
        rough=160.0,
    ),
    'whitetip_reef_shark': dict(
        seed=9601,
        body_scale=(1.04, 0.84, 0.88),
        dorsal_h=0.195, dorsal_lead=0.132, dorsal_trail=-0.030,
        tail_up=0.210, tail_dn=0.125, tail_x_end=-0.545,
        pec_span=0.240, pec_back=0.005,
        eye=(0.396, 0.018, 0.0115, 0.0108, 0.0060),
        dorsal_cols=[(0, '555D5C'), (0.40, '6B7371'), (0.75, '878F8C'), (1, 'A5ABA7')],
        ventral_cols=[(0, 'D5D9D3'), (0.55, 'E3E6DF'), (1, 'CDD1CA')],
        fin_cols=[(0, '67706E'), (0.64, '767F7D'), (0.72, 'ECF0EC'), (1.0, 'F7FAF6')],
        fin_under='DDE1DA',
        border=0.58,
        gill_x=0.222, mouth_x=0.358, mouth_y_v=0.66,
        iris='3B3228', iris_outer='766E5E',
        markings='whitetip',
        rough=164.0,
    ),
    'oceanic_whitetip_shark': dict(
        seed=10201,
        body_scale=(1.02, 0.96, 0.96),
        dorsal_h=0.248, dorsal_lead=0.155, dorsal_trail=-0.048,
        tail_up=0.228, tail_dn=0.152, tail_x_end=-0.535,
        pec_span=0.335, pec_back=-0.020,  # iconic huge rounded paddle pectorals!
        eye=(0.388, 0.020, 0.0118, 0.0110, 0.0062),
        dorsal_cols=[(0, '4F564A'), (0.40, '696E5D'), (0.75, '878976'), (1, 'A7A796')],
        ventral_cols=[(0, 'DFDFD6'), (0.55, 'ECECE4'), (1, 'D4D4CB')],
        fin_cols=[(0, '696D5D'), (0.58, '7B7E6E'), (0.68, 'D8DCD4'), (0.78, 'F2F4EE'), (1.0, 'FAFCF8')],
        fin_under='E4E6DC',
        border=0.58,
        gill_x=0.222, mouth_x=0.352, mouth_y_v=0.66,
        iris='2B2620', iris_outer='6C6658',
        markings='whitetip_mottle',
        rough=162.0,
    ),
    'tiger_shark': dict(
        seed=9101,
        body_scale=(1.05, 0.95, 0.96),
        blunt=True,
        dorsal_h=0.215, dorsal_lead=0.145, dorsal_trail=-0.032,
        tail_up=0.245, tail_dn=0.130, tail_x_end=-0.560,
        pec_span=0.280, pec_back=-0.010,
        eye=(0.398, 0.022, 0.0120, 0.0112, 0.0064),
        dorsal_cols=[(0, '3E4B49'), (0.40, '566560'), (0.75, '72817B'), (1, '95A29B')],
        ventral_cols=[(0, 'DDD7C8'), (0.55, 'ECE7DA'), (1, 'D5CEBE')],
        fin_cols=[(0, '54625D'), (0.55, '46534F'), (1.0, '2F3936')],
        fin_under='D8D3C6',
        border=0.58,
        gill_x=0.220, mouth_x=0.362, mouth_y_v=0.64,
        iris='211E1C', iris_outer='524B42',
        markings='tiger',
        rough=164.0,
    ),
    'bull_shark': dict(
        seed=9701,
        body_scale=(0.98, 1.06, 1.08),
        blunt=True,
        dorsal_h=0.228, dorsal_lead=0.155, dorsal_trail=-0.025,
        tail_up=0.225, tail_dn=0.148, tail_x_end=-0.528,
        pec_span=0.275, pec_back=-0.008,
        eye=(0.388, 0.022, 0.0110, 0.0105, 0.0058),
        dorsal_cols=[(0, '4C5557'), (0.40, '687273'), (0.75, '87908E'), (1, 'ABB2AE')],
        ventral_cols=[(0, 'DDDED8'), (0.55, 'EBEBE5'), (1, 'D4D5CF')],
        fin_cols=[(0, '667070'), (0.65, '505959'), (1.0, '2C3334')],
        fin_under='D8DAD4',
        border=0.60,
        gill_x=0.215, mouth_x=0.355, mouth_y_v=0.65,
        iris='1E1D1B', iris_outer='4C4B48',
        markings='subtle_mottle',
        rough=168.0,
    ),
    'lemon_shark': dict(
        seed=9801,
        body_scale=(1.03, 0.94, 0.95),
        dorsal_h=0.205, dorsal_lead=0.135, dorsal_trail=-0.022,
        dorsal2_scale=1.55,
        tail_up=0.222, tail_dn=0.135, tail_x_end=-0.542,
        pec_span=0.268, pec_back=0.0,
        eye=(0.394, 0.020, 0.0118, 0.0112, 0.0062),
        dorsal_cols=[(0, '7E7640'), (0.40, '9E9454'), (0.75, 'BCB170'), (1, 'D5CA94')],
        ventral_cols=[(0, 'E5DEC0'), (0.55, 'F1EBD2'), (1, 'DDD4B4')],
        fin_cols=[(0, '9B9052'), (0.65, '837942'), (1.0, '645C31')],
        fin_under='DFD7B6',
        border=0.58,
        gill_x=0.222, mouth_x=0.356, mouth_y_v=0.65,
        iris='3B321C', iris_outer='8B7A3B',
        markings='none',
        rough=164.0,
    ),
    'mako_shark': dict(
        seed=9201,
        body_scale=(1.06, 0.92, 0.90),
        pointed=True,
        dorsal_h=0.238, dorsal_lead=0.140, dorsal_trail=-0.018,
        tail_up=0.222, tail_dn=0.195, tail_x_end=-0.525,  # iconic near-symmetrical lunate sprint tail!
        pec_span=0.248, pec_back=0.012,
        eye=(0.398, 0.022, 0.0138, 0.0130, 0.0072),
        dorsal_cols=[(0, '102D54'), (0.38, '1B4A7C'), (0.74, '3470A3'), (1, '689CC0')],
        ventral_cols=[(0, 'DDE6EC'), (0.55, 'EDF2F5'), (1, 'D2DCE2')],
        fin_cols=[(0, '1C4C7C'), (0.65, '143960'), (1.0, '0B2038')],
        fin_under='C8D8E4',
        border=0.56,
        gill_x=0.222, mouth_x=0.358, mouth_y_v=0.65,
        iris='080C12', iris_outer='183450',
        markings='sheen',
        rough=132.0,
    ),
    'thresher_shark': dict(
        seed=9301,
        body_scale=(0.98, 0.92, 0.90),
        dorsal_h=0.215, dorsal_lead=0.125, dorsal_trail=-0.022,
        tail_up=0.285, tail_dn=0.112, tail_x_end=-0.765,  # iconic ultra-long sweeping scythe tail!
        pec_span=0.295, pec_back=-0.012,
        eye=(0.392, 0.024, 0.0152, 0.0145, 0.0078),  # famously large expressive thresher eyes
        dorsal_cols=[(0, '243B4D'), (0.40, '35546B'), (0.74, '54778F'), (1, '82A0B2')],
        ventral_cols=[(0, 'DDE4E6'), (0.55, 'EEF2F3'), (1, 'D4DCE0')],
        fin_cols=[(0, '36566C'), (0.65, '243B4C'), (1.0, '152632')],
        fin_under='CBD7DC',
        border=0.56,
        gill_x=0.225, mouth_x=0.362, mouth_y_v=0.66,
        iris='080D14', iris_outer='324E64',
        markings='sheen',
        rough=142.0,
    ),
    'hammerhead_shark': dict(
        seed=9001,
        hammer=True,
        body_scale=(1.04, 0.96, 0.94),
        dorsal_h=0.278, dorsal_lead=0.155, dorsal_trail=-0.032,  # tall iconic great hammerhead sickle dorsal!
        tail_up=0.245, tail_dn=0.140, tail_x_end=-0.565,
        pec_span=0.285, pec_back=-0.012,
        eye=(0.395, 0.014, 0.0135, 0.0125, 0.0075),  # placed at tips of sculpted cephalofoil!
        dorsal_cols=[(0, '495A62'), (0.40, '60737C'), (0.75, '7F929A'), (1, 'A6B4B8')],
        ventral_cols=[(0, 'DEE2E0'), (0.55, 'ECEDEB'), (1, 'D2D6D4')],
        fin_cols=[(0, '5E717A'), (0.65, '495A62'), (1.0, '2A353B')],
        fin_under='D4D9D8',
        border=0.58,
        gill_x=0.215, mouth_x=0.352, mouth_y_v=0.66,
        iris='14171A', iris_outer='4C5459',
        markings='none',
        rough=160.0,
    ),
    'goblin_shark': dict(
        seed=10501,
        body_scale=(1.04, 0.90, 0.88),
        goblin_snout=True,
        dorsal_h=0.185, dorsal_lead=0.118, dorsal_trail=-0.032,
        tail_up=0.235, tail_dn=0.092, tail_x_end=-0.580,
        pec_span=0.235, pec_back=0.0,
        eye=(0.365, 0.022, 0.0105, 0.0100, 0.0056),
        dorsal_cols=[(0, '9D5E62'), (0.40, 'BA787A'), (0.75, 'D49898'), (1, 'E8BABA')],
        ventral_cols=[(0, 'EBD2CF'), (0.55, 'F5E2DF'), (1, 'DEC2BE')],
        fin_cols=[(0, 'B4767A'), (0.55, '8A606A'), (1.0, '58445A')],
        fin_under='E4C6C6',
        border=0.58,
        gill_x=0.205, mouth_x=0.335, mouth_y_v=0.64,
        iris='0F161E', iris_outer='6E3E44',
        markings='subtle_mottle',
        rough=154.0,
    ),
    'nurse_shark': dict(
        seed=10001,
        body_scale=(1.04, 0.88, 1.02),
        blunt=True,
        dorsal_h=0.175, dorsal_lead=-0.035, dorsal_trail=-0.165,  # iconic rear-set twin rounded dorsals!
        dorsal2_scale=1.65,
        tail_up=0.172, tail_dn=0.092, tail_x_end=-0.555,
        pec_span=0.255, pec_back=-0.010,
        eye=(0.392, 0.020, 0.0105, 0.0100, 0.0056),
        dorsal_cols=[(0, '5E4A32'), (0.40, '7C6344'), (0.75, '9B815D'), (1, 'BEA682')],
        ventral_cols=[(0, 'DCCBB0'), (0.55, 'E8DAC2'), (1, 'CFC0A4')],
        fin_cols=[(0, '7A6142'), (0.65, '624C34'), (1.0, '483826')],
        fin_under='D4C3A6',
        border=0.60,
        gill_x=0.228, mouth_x=0.365, mouth_y_v=0.68,
        iris='281E14', iris_outer='68523A',
        markings='subtle_mottle',
        rough=182.0,
    ),
    'zebra_shark': dict(
        seed=10101,
        body_scale=(1.05, 0.90, 0.98),
        blunt=True,
        dorsal_h=0.185, dorsal_lead=0.045, dorsal_trail=-0.088,
        tail_up=0.215, tail_dn=0.090, tail_x_end=-0.620,
        pec_span=0.265, pec_back=-0.010,
        eye=(0.392, 0.020, 0.0110, 0.0105, 0.0058),
        dorsal_cols=[(0, '8C6C3E'), (0.40, 'B28F56'), (0.75, 'CCA970'), (1, 'E2C99A')],
        ventral_cols=[(0, 'EFE2C4'), (0.55, 'F7EED8'), (1, 'E4D5B2')],
        fin_cols=[(0, 'B08E56'), (0.65, '8A6B3C'), (1.0, '5E4826')],
        fin_under='E4D4B0',
        border=0.62,
        gill_x=0.225, mouth_x=0.365, mouth_y_v=0.67,
        iris='241A10', iris_outer='7C6038',
        markings='leopard_spots',
        rough=174.0,
    ),
    'whale_shark': dict(
        seed=10601,
        body_scale=(1.04, 1.12, 1.16),
        whale_shark=True,
        dorsal_h=0.215, dorsal_lead=0.060, dorsal_trail=-0.082,
        tail_up=0.245, tail_dn=0.165, tail_x_end=-0.535,
        pec_span=0.315, pec_back=-0.025,
        eye=(0.415, 0.008, 0.0105, 0.0100, 0.0056),
        dorsal_cols=[(0, '1E3346'), (0.40, '2F4B62'), (0.75, '4A687E'), (1, '7890A0')],
        ventral_cols=[(0, 'DCE2E4'), (0.55, 'ECEFEE'), (1, 'D2D8DA')],
        fin_cols=[(0, '2F4A60'), (0.65, '243A4C'), (1.0, '182836')],
        fin_under='D4DCE0',
        border=0.62,
        gill_x=0.220, mouth_x=0.455, mouth_y_v=0.72,
        iris='0E161E', iris_outer='344E64',
        markings='whale_spots',
        rough=166.0,
    ),
    'basking_shark': dict(
        seed=10701,
        body_scale=(1.05, 1.08, 1.10),
        whale_shark=True,
        dorsal_h=0.245, dorsal_lead=0.135, dorsal_trail=-0.032,
        tail_up=0.235, tail_dn=0.185, tail_x_end=-0.525,
        pec_span=0.295, pec_back=-0.012,
        eye=(0.398, 0.018, 0.0105, 0.0100, 0.0056),
        dorsal_cols=[(0, '3E3934'), (0.40, '565048'), (0.75, '726B62'), (1, '948D84')],
        ventral_cols=[(0, 'C8C2B8'), (0.55, 'D8D3C9'), (1, 'BDB7AC')],
        fin_cols=[(0, '544E46'), (0.65, '403B35'), (1.0, '2A2622')],
        fin_under='C4BEB4',
        border=0.62,
        gill_x=0.200, mouth_x=0.395, mouth_y_v=0.66,
        gill_tall=True,
        iris='141210', iris_outer='48423C',
        markings='subtle_mottle',
        rough=178.0,
    ),
    'megamouth_shark': dict(
        seed=10801,
        body_scale=(1.04, 1.06, 1.12),
        whale_shark=True,
        dorsal_h=0.182, dorsal_lead=0.095, dorsal_trail=-0.055,
        tail_up=0.228, tail_dn=0.118, tail_x_end=-0.555,
        pec_span=0.285, pec_back=-0.010,
        eye=(0.405, 0.016, 0.0110, 0.0105, 0.0058),
        dorsal_cols=[(0, '2A2729'), (0.40, '403C3E'), (0.75, '5A5456'), (1, '7B7476')],
        ventral_cols=[(0, 'BEB8B6'), (0.55, 'CFC9C7'), (1, 'B2ACAA')],
        fin_cols=[(0, '3E3A3C'), (0.65, '2E2B2D'), (1.0, '1D1A1C')],
        fin_under='B8B2B0',
        border=0.62,
        gill_x=0.215, mouth_x=0.440, mouth_y_v=0.68,
        iris='0E0D0F', iris_outer='3E393B',
        markings='subtle_mottle',
        rough=172.0,
    ),
    'greenland_shark': dict(
        seed=11001,
        body_scale=(1.04, 1.08, 1.06),
        blunt=True,
        dorsal_h=0.165, dorsal_lead=0.045, dorsal_trail=-0.090,
        tail_up=0.205, tail_dn=0.125, tail_x_end=-0.540,
        pec_span=0.238, pec_back=0.005,
        eye=(0.388, 0.016, 0.0102, 0.0098, 0.0054),
        dorsal_cols=[(0, '3A3838'), (0.40, '504C4B'), (0.75, '6A6563'), (1, '8A8480')],
        ventral_cols=[(0, '9D9894'), (0.55, 'B2ADA8'), (1, '8F8A86')],
        fin_cols=[(0, '4C4847'), (0.65, '3A3736'), (1.0, '262322')],
        fin_under='9C9692',
        border=0.64,
        gill_x=0.218, mouth_x=0.355, mouth_y_v=0.66,
        iris='28302A', iris_outer='525852',
        markings='heavy_mottle',
        rough=188.0,
    ),
}


def build_sculpted_shark(sid):
    sp = SHARK_SPECS[sid]
    bsx, bsy, bsz = sp['body_scale']
    blunt = sp.get('blunt', False)
    pointed = sp.get('pointed', False)
    ws = sp.get('whale_shark', False)
    is_hammer = sp.get('hammer', False)
    is_goblin = sp.get('goblin_snout', False)

    pts, uvs, faces = [], [], []
    # 16 sculpted smooth stations: [x, y_c, dorsal_h, ventral_d, half_beam]
    if ws:
        raw = [
            [-0.415,  0.006, 0.007, 0.007, 0.007],
            [-0.370,  0.004, 0.020, 0.019, 0.025],
            [-0.310,  0.002, 0.032, 0.030, 0.038],
            [-0.220,  0.000, 0.056, 0.052, 0.056],
            [-0.100, -0.002, 0.084, 0.078, 0.076],
            [ 0.050,  0.000, 0.102, 0.094, 0.094],
            [ 0.190,  0.002, 0.104, 0.096, 0.098],
            [ 0.310,  0.002, 0.092, 0.086, 0.094],
            [ 0.405,  0.000, 0.072, 0.068, 0.086],
            [ 0.468, -0.002, 0.048, 0.044, 0.068],
            [ 0.500, -0.002, 0.028, 0.024, 0.048],
            [ 0.512, -0.002, 0.012, 0.010, 0.022],
        ]
    elif blunt:
        raw = [
            [-0.410,  0.006, 0.006, 0.006, 0.006],
            [-0.365,  0.004, 0.018, 0.017, 0.022],
            [-0.305,  0.002, 0.028, 0.027, 0.034],
            [-0.215, -0.001, 0.052, 0.048, 0.049],
            [-0.095, -0.002, 0.076, 0.072, 0.066],
            [ 0.045,  0.000, 0.090, 0.086, 0.078],
            [ 0.175,  0.002, 0.092, 0.086, 0.080],
            [ 0.285,  0.004, 0.080, 0.074, 0.074],
            [ 0.368,  0.006, 0.064, 0.056, 0.064],
            [ 0.432,  0.006, 0.048, 0.040, 0.052],
            [ 0.476,  0.006, 0.030, 0.024, 0.036],
            [ 0.502,  0.005, 0.014, 0.011, 0.019],
            [ 0.512,  0.004, 0.005, 0.004, 0.008],
        ]
    else:
        raw = [
            [-0.415,  0.006, 0.006, 0.006, 0.006],
            [-0.370,  0.004, 0.017, 0.016, 0.020],
            [-0.310,  0.002, 0.027, 0.026, 0.032],
            [-0.215, -0.001, 0.048, 0.046, 0.046],
            [-0.095, -0.002, 0.070, 0.068, 0.062],
            [ 0.045,  0.000, 0.082, 0.078, 0.071],
            [ 0.170,  0.002, 0.082, 0.076, 0.072],
            [ 0.275,  0.004, 0.070, 0.064, 0.065],
            [ 0.355,  0.006, 0.056, 0.049, 0.056],
            [ 0.418,  0.007, 0.042, 0.035, 0.046],
            [ 0.464,  0.008, 0.028, 0.022, 0.033],
            [ 0.494,  0.008, 0.015, 0.011, 0.018],
            [ 0.510,  0.007, 0.005, 0.004, 0.007],
        ]
    if pointed:
        raw[-2] = [0.506, 0.008, 0.014, 0.010, 0.016]
        raw[-1] = [0.530, 0.008, 0.004, 0.003, 0.005]
    if is_goblin:
        raw.extend([
            [0.575, 0.014, 0.012, 0.006, 0.016],
            [0.648, 0.018, 0.007, 0.003, 0.011],
            [0.695, 0.020, 0.003, 0.002, 0.004],
        ])

    scaled_raw = [[x * bsx, y * bsy, h * bsy, d * bsy, w * bsz] for x, y, h, d, w in raw]
    rows = smooth(scaled_raw, 4)
    x_min, x_max = float(rows[:, 0].min()), float(rows[:, 0].max())
    ex0, ey0, erx, ery, erz = sp['eye']
    ex, ey = ex0 * bsx, ey0 * bsy

    n_rad = 48
    grid = []
    for x, y, h, d, w in rows:
        row = []
        for j in range(n_rad):
            a = 2 * pi * j / n_rad
            u, v = cos(a), sin(a)
            yy = y + u * (h if u >= 0 else d)
            keel = 0.22 * math.exp(-((x + 0.32 * bsx) / (0.075 * bsx)) ** 2)
            zz = w * v * (1.0 + (0.03 + keel) * math.exp(-(u / 0.22) ** 2))
            # Soft concave orbital recess at eye site (prevents eye sticking out!)
            if not is_hammer:
                zz *= 1.0 - 0.08 * math.exp(-((x - ex) / 0.020) ** 2 - ((yy - ey) / 0.016) ** 2)
            # Subtle tucked lower jaw contour under overhanging snout
            if x > 0.31 * bsx and u < -0.15:
                yy += 0.0055 * bsy * math.exp(-((x - 0.40 * bsx) / (0.035 * bsx)) ** 2) * (-u)
            uu = 16.0 + (x - x_min) / max(1e-5, x_max - x_min) * 992.0
            vv = 16.0 + (min(j, n_rad - j) / (n_rad / 2.0)) * 476.0
            row.append(((x, yy, zz), uu, vv))
        grid.append(row)
    _rings(pts, uvs, faces, grid)
    body_count = len(pts)

    # Hammerhead cephalofoil (sculpted continuous airfoil hammer wing!)
    if is_hammer:
        for s in (-1, 1):
            _foil(pts, uvs, faces, [
                (0.022, 0.450 * bsx, 0.355 * bsx, 0.014 * bsy, 0.028 * bsy),
                (0.095, 0.440 * bsx, 0.360 * bsx, 0.014 * bsy, 0.024 * bsy),
                (0.168, 0.422 * bsx, 0.355 * bsx, 0.014 * bsy, 0.020 * bsy),
                (0.220, 0.404 * bsx, 0.355 * bsx, 0.014 * bsy, 0.016 * bsy),
                (0.236, 0.392 * bsx, 0.364 * bsx, 0.014 * bsy, 0.006 * bsy),
            ], 'side', s, mode=0, v_tip_scale=0.55)
            # Eyes seated cleanly on outer ends of cephalofoil!
            _seat_eye(pts, uvs, faces, 0.408 * bsx, 0.014 * bsy, 0.224, erx, ery, erz, s, tilt_u=0.05)

    # First dorsal fin (root deeply seated inside back at y = 0.062*bsy!)
    dh = sp['dorsal_h'] * bsy
    dl = sp['dorsal_lead'] * bsx
    dt = sp['dorsal_trail'] * bsx
    d_base = 0.060 * bsy
    _foil(pts, uvs, faces, [
        (d_base,                  dl,                         dt,                         0, 0.015 * bsz),
        (d_base + (dh - d_base) * 0.26, dl - 0.018 * bsx,     dt + 0.004 * bsx,           0, 0.012 * bsz),
        (d_base + (dh - d_base) * 0.56, dl - 0.056 * bsx,     dt + 0.008 * bsx,           0, 0.0085 * bsz),
        (d_base + (dh - d_base) * 0.84, dl - 0.106 * bsx,     dt + 0.002 * bsx,           0, 0.0042 * bsz),
        (dh,                      dl - 0.132 * bsx,           dt - 0.006 * bsx,           0, 0.0005),
    ], 'vertical', 1)

    # Second dorsal & anal fins (rooted deep inside spine!)
    d2s = sp.get('dorsal2_scale', 1.0)
    _foil(pts, uvs, faces, [
        (0.018 * bsy, -0.215 * bsx, -0.278 * bsx, 0, 0.006 * bsz),
        (0.044 * bsy * d2s, -0.236 * bsx, -0.274 * bsx, 0, 0.0038 * bsz),
        (0.064 * bsy * d2s, -0.262 * bsx, -0.272 * bsx, 0, 0.0005),
    ], 'vertical', 1)
    _foil(pts, uvs, faces, [
        (0.016 * bsy, -0.228 * bsx, -0.285 * bsx, 0, 0.0055 * bsz),
        (0.038 * bsy * min(d2s, 1.3), -0.248 * bsx, -0.282 * bsx, 0, 0.0032 * bsz),
        (0.054 * bsy * min(d2s, 1.3), -0.274 * bsx, -0.280 * bsx, 0, 0.0005),
    ], 'vertical', -1)

    # Smooth continuous caudal fin rooted deep inside tapering tail stock (-0.340 -> overlapping body!)
    tup = sp['tail_up'] * bsy
    tdn = sp['tail_dn'] * bsy
    tx = sp['tail_x_end'] * bsx
    _foil(pts, uvs, faces, [
        (-0.006 * bsy, -0.342 * bsx, -0.432 * bsx, 0, 0.013 * bsz),
        (tup * 0.16,   -0.358 * bsx, -0.434 * bsx, 0, 0.012 * bsz),
        (tup * 0.42,   -0.398 * bsx * 0.72 + tx * 0.28 + 0.016, -0.452 * bsx * 0.72 + tx * 0.28 - 0.008, 0, 0.009 * bsz),
        (tup * 0.72,   -0.398 * bsx * 0.36 + tx * 0.64 + 0.022, -0.452 * bsx * 0.36 + tx * 0.64 - 0.010, 0, 0.0055 * bsz),
        (tup * 0.94,   tx + 0.016, tx - 0.006, 0, 0.0020 * bsz),
        (tup,          tx + 0.003, tx - 0.010, 0, 0.0005),
    ], 'vertical', 1)
    _foil(pts, uvs, faces, [
        (0.004 * bsy,  -0.346 * bsx, -0.428 * bsx, 0, 0.011 * bsz),
        (tdn * 0.25,   -0.368 * bsx, -0.432 * bsx, 0, 0.010 * bsz),
        (tdn * 0.58,   -0.415 * bsx, -0.460 * bsx, 0, 0.0065 * bsz),
        (tdn * 0.88,   -0.466 * bsx, -0.492 * bsx, 0, 0.0030 * bsz),
        (tdn,          -0.486 * bsx, -0.498 * bsx, 0, 0.0005),
    ], 'vertical', -1)

    pspan = sp['pec_span'] * bsz
    pback = sp['pec_back'] * bsx
    for s in (-1, 1):
        # Swept falcate pectoral fins deeply rooted into lower flank!
        _foil(pts, uvs, faces, [
            (0.044 * bsz, 0.252 * bsx, 0.108 * bsx, -0.026 * bsy, 0.013 * bsy),
            (0.092 * bsz, 0.228 * bsx, 0.112 * bsx, -0.036 * bsy, 0.011 * bsy),
            (0.145 * bsz, 0.184 * bsx, 0.086 * bsx, -0.052 * bsy, 0.008 * bsy),
            (pspan * 0.78, 0.112 * bsx + pback * 0.4, 0.048 * bsx + pback * 0.5, -0.072 * bsy, 0.0045 * bsy),
            (pspan * 0.94, 0.042 * bsx + pback * 0.8, 0.016 * bsx + pback * 0.9, -0.082 * bsy, 0.0018 * bsy),
            (pspan,        0.010 * bsx + pback,       0.002 * bsx + pback,       -0.078 * bsy, 0.0004),
        ], 'side', s, mode=1)
        # Pelvic fins rooted inside lower belly
        _foil(pts, uvs, faces, [
            (0.014 * bsz, -0.072 * bsx, -0.156 * bsx, -0.048 * bsy, 0.008 * bsy),
            (0.048 * bsz, -0.098 * bsx, -0.156 * bsx, -0.062 * bsy, 0.0055 * bsy),
            (0.082 * bsz, -0.132 * bsx, -0.166 * bsx, -0.074 * bsy, 0.0030 * bsy),
            (0.098 * bsz, -0.160 * bsx, -0.168 * bsx, -0.078 * bsy, 0.0005),
        ], 'side', s)
        if not is_hammer:
            cz_surf = _local_body_z(pts, body_count, ex, ey)
            _seat_eye(pts, uvs, faces, ex, ey, cz_surf, erx, ery, erz, s)

    # Dedicated 1024x1024 PBR Maps (OpenGL Y+ NormalMap!)
    S = 1024
    rng = np.random.default_rng(sp['seed'])
    y, x = np.mgrid[0:S, 0:S].astype(float)
    grain = rng.normal(size=(S, S))
    cloud = make_noise(rng, S, 48) * 0.50 + make_noise(rng, S, 18) * 0.30 + make_noise(rng, S, 7) * 0.20

    X = (x - 16.0) / 992.0 * (x_max - x_min) + x_min
    V = np.clip((y - 16.0) / 476.0, 0.0, 1.0)
    border = sp['border'] + 0.024 * np.sin(X * 22.0) + 0.015 * cloud
    T = np.clip((V - border) * 9.0 + 0.5, 0.0, 1.0)

    dorsal = grad(np.clip(V / 0.65, 0, 1), sp['dorsal_cols'])
    ventral = grad(np.clip((V - 0.52) / 0.48, 0, 1), sp['ventral_cols'])
    body = dorsal * (1 - T[:, :, None]) + ventral * T[:, :, None]

    mark = sp.get('markings', 'none')
    if mark == 'blacktip':
        # Classic dark-edged flank wedge stripe of Carcharhinus melanopterus!
        wedge = np.exp(-(((V - (0.50 - 0.07 * np.clip((X + 0.08) / 0.40, 0, 1))) / 0.036) ** 2)) * np.clip((X + 0.25) / 0.14, 0, 1) * np.clip((0.30 - X) / 0.12, 0, 1)
        body = body * (1 - wedge[:, :, None] * 0.32) + rgb('ECEFE9')[None, None, :] * (wedge[:, :, None] * 0.32)
    elif mark == 'tiger':
        bars = np.clip(np.sin(X * 52.0 + 0.7 * np.sin(V * 9.0) + cloud * 0.5), 0, 1) ** 3
        bm_t = bars * np.clip((0.62 - V) * 6.0, 0, 1) * np.clip((0.32 - X) * 8.0, 0, 1) * np.clip((X + 0.36) * 8.0, 0, 1)
        body = body * (1 - bm_t[:, :, None] * 0.72) + rgb('1E2628')[None, None, :] * (bm_t[:, :, None] * 0.72)
    elif mark == 'whale_spots':
        # Crisp iconic whale-shark checkerboard ivory spots + vertical bars!
        grid_x = np.cos((X + 0.35) * 95.0)
        grid_y = np.cos((V - 0.04) * 38.0)
        spots = np.clip(grid_x * grid_y, 0, 1) ** 5
        bars = np.clip(np.cos((X + 0.35) * 47.5), 0, 1) ** 14
        wm = np.clip(spots * 1.6 + bars * 0.45, 0, 1) * np.clip((0.64 - V) * 8.0, 0, 1) * np.clip((0.39 - X) * 10.0, 0, 1)
        body = body * (1 - wm[:, :, None] * 0.85) + rgb('ECEEEB')[None, None, :] * (wm[:, :, None] * 0.85)
    elif mark == 'leopard_spots':
        spots = np.zeros_like(X)
        for _ in range(95):
            sx_p, sy_p = rng.uniform(-0.34, 0.38) * bsx, rng.uniform(0.02, 0.62)
            rr = rng.uniform(0.012, 0.026)
            d = np.sqrt(((X - sx_p) / (rr * 1.25)) ** 2 + ((V - sy_p) / (rr * 2.1)) ** 2)
            spots = np.maximum(spots, np.clip(1.0 - (d - 0.75) * 4.5, 0, 1))
        body = body * (1 - spots[:, :, None] * 0.80) + rgb('332414')[None, None, :] * (spots[:, :, None] * 0.80)
    elif mark in ('subtle_mottle', 'heavy_mottle'):
        amp = 0.28 if mark == 'heavy_mottle' else 0.14
        body += (cloud * 255.0 * amp * 0.22 * (1 - T * 0.6))[:, :, None]

    # Seamless dermal denticle micro-normal relief (zero sharp seam at V=0!)
    dent_amp = np.clip(V * 8.0, 0.0, 1.0)
    h = (np.sin((x + y * 0.5) * 1.25) * np.sin((x - y * 0.5) * 1.25) * 0.62 * dent_amp
         + cloud * 1.3 + grain * 0.48)
    light = cloud * 7.5 + grain * 2.2

    # 5 delicate curved recessed gill slits (NO protruding 3D black tubes!)
    gx0 = sp['gill_x'] * bsx
    gh = 0.175 if sp.get('gill_tall') else 0.125
    for j in range(5):
        ug = (V - 0.48) / (gh - 0.005 * j)
        gx = gx0 + j * 0.016 * bsx + 0.004 * ug * ug
        fade = np.clip((1.0 - ug * ug) * 3.5, 0.0, 1.0)
        slit = pmask(X - gx, 0.0014 * bsx) * fade
        body = body * (1 - slit[:, :, None] * 0.82) + rgb('1B2022')[None, None, :] * (slit[:, :, None] * 0.82)
        light += pmask(X - (gx + 0.0028 * bsx), 0.0022 * bsx) * fade * 10.0
        h -= slit * 18.0

    # Recessed painted ventral mouth gape (zero floating 3D bar!)
    mx0 = sp['mouth_x'] * bsx
    mv0 = sp['mouth_y_v']
    mx = mx0 + 0.092 * bsx * (1.0 - np.exp(-5.5 * np.maximum(V - mv0, 0.0)))
    mf = np.clip((V - (mv0 - 0.008)) * 45.0, 0.0, 1.0)
    gape = pmask(X - mx, 0.0042 * bsx) * mf
    body = body * (1 - gape[:, :, None] * 0.88) + rgb('231819')[None, None, :] * (gape[:, :, None] * 0.88)
    h -= gape * 16.0
    if not ws:
        teeth = (np.maximum(0.0, np.sin((V - mv0) * 260.0)) ** 4
                 * pmask(X - (mx + 0.002 * bsx), 0.0018 * bsx) * mf * (V < 0.90))
        body = body * (1 - teeth[:, :, None] * 0.72) + rgb('F2EBDC')[None, None, :] * (teeth[:, :, None] * 0.72)

    base = body + light[:, :, None]
    rough = sp['rough'] + cloud * 14.0 + grain * 4.5

    # Fin top/side band (v in [506..726]) — crisp unmistakable blacktip / whitetip!
    fm = (y >= 506) & (y < 726)
    ft = np.clip((y - 520.0) / 194.0, 0.0, 1.0)
    fc = grad(ft, sp['fin_cols'])
    if mark == 'whitetip_mottle':
        # Slightly ragged natural edge on oceanic whitetip
        mottle_tip = np.clip((ft - 0.60 + cloud * 0.08) * 14.0, 0.0, 1.0)[:, :, None]
        fc = fc * (1 - mottle_tip * 0.35) + rgb('F6F8F3')[None, None, :] * (mottle_tip * 0.35)
    base[fm] = fc[fm] + (cloud[fm] * 4.0 + grain[fm] * 2.0)[:, None]
    rough[fm] = sp['rough'] - 6.0 + cloud[fm] * 10.0

    # Pectoral underside pale band (v in [726..814])
    um = (y >= 726) & (y < 814)
    base[um] = rgb(sp['fin_under'])[None, None, :] + (cloud[um] * 4.0 + grain[um] * 1.8)[:, None]
    rough[um] = sp['rough'] + 4.0

    # Eye texture (v >= 814): natural sleek iris fading softly into socket (no black tire ring!)
    em = y >= 814
    rad = np.sqrt(((x - 160.0) / 84.0) ** 2 + ((y - 910.0) / 84.0) ** 2)
    ec = grad(rad, [
        (0.00, '050608'),
        (0.50, '090B0E'),
        (0.58, sp['iris']),
        (0.76, sp['iris_outer']),
        (0.92, sp['dorsal_cols'][1][1]),
        (1.00, sp['dorsal_cols'][1][1]),
    ])
    ec += (pmask(x - 182.0, 13.0) * pmask(y - 886.0, 8.5) * 215.0)[:, :, None]
    base[em] = ec[em]
    rough[em] = np.clip(30.0 + rad[em] * 42.0, 30.0, 128.0)
    h[em] = 0.0

    return _build_shark_pbr(sid, pts, uvs, faces, np.clip(base, 0, 255).astype(np.uint8), h, rough, np.zeros((S, S)))


def main():
    os.makedirs(BAI.GLB_DIR, exist_ok=True)
    targets = set(sys.argv[1:]) if len(sys.argv) > 1 else set(SHARK_SPECS.keys())
    thumbs = {}
    out_manifest = []
    for sid in sorted(targets):
        if sid not in SHARK_SPECS:
            continue
        pts, normals, uvs, faces, base_u8, norm_u8, orm_u8 = build_sculpted_shark(sid)
        assert len(faces) <= 20000, f"{sid} tris={len(faces)}"
        assert np.isfinite(pts).all() and np.isfinite(normals).all()
        glb_path, sz = BAI.export_individual_glb(sid, pts, normals, uvs, faces, base_u8, norm_u8, orm_u8)
        bsize = tuple(round(float(v), 4) for v in np.ptp(pts, axis=0))
        out_manifest.append(dict(id=sid, file=glb_path, bytes=sz, tris=int(len(faces)), size=list(bsize)))
        print(f"BUILT {sid:24s}: {len(faces):5d} tris | {sz:>9,} bytes | size={bsize}")

        # Save detailed BEFORE/AFTER comparison for blacktip_reef_shark
        if sid == 'blacktip_reef_shark':
            p_side = BAI.raster_thumb(pts, normals, uvs, faces, base_u8, yaw=0.0, pitch=0.0, W=360, H=240)
            p_front = BAI.raster_thumb(pts, normals, uvs, faces, base_u8, yaw=-pi * 0.5, pitch=0.05, W=360, H=240)
            p_34 = BAI.raster_thumb(pts, normals, uvs, faces, base_u8, yaw=-0.52, pitch=0.10, W=360, H=240)
            sh = Image.new('RGB', (3 * 360, 264), (10, 24, 38))
            sh.paste(Image.fromarray(p_side), (0, 24))
            sh.paste(Image.fromarray(p_front), (360, 24))
            sh.paste(Image.fromarray(p_34), (720, 24))
            ImageDraw.Draw(sh).text((10, 5), 'AFTER blacktip_reef_shark — SIDE | FRONT | 3/4 (1024 PBR, recessed eyes, black tips)', fill=(180, 240, 255))
            sp_out = os.path.join(OUT_DIR, 'blacktip_after_views.png')
            sh.save(sp_out)
            print('Saved:', sp_out)

        thumbs[sid] = BAI.raster_thumb(pts, normals, uvs, faces, base_u8, yaw=-0.38, pitch=0.08, W=320, H=200)

    # Save 4x4 contact sheet of all 16 rebuilt sharks
    if len(thumbs) >= 4:
        order = sorted(thumbs.keys())
        cols = 4
        rows = math.ceil(len(order) / cols)
        CW, CH, pad = 320, 200, 8
        sheet = Image.new('RGB', (cols * CW + (cols + 1) * pad, 36 + rows * (CH + 22) + (rows + 1) * pad), (9, 24, 38))
        dr = ImageDraw.Draw(sheet)
        dr.text((pad, 10), f'ALL {len(order)} SCULPTED SHARKS (1024 PBR, recessed eyes, painted mouth/gills, no tubes)', fill=(180, 240, 255))
        for i, sid in enumerate(order):
            r, c = i // cols, i % cols
            px, py = pad + c * (CW + pad), 36 + pad + r * (CH + 22 + pad)
            sheet.paste(Image.fromarray(thumbs[sid]), (px, py + 18))
            dr.text((px + 4, py + 2), sid, fill=(225, 244, 252))
        cp = os.path.join(OUT_DIR, 'sharks_16_rebuilt_sheet.png')
        sheet.save(cp)
        print('Saved:', cp)

    mp = os.path.join(OUT_DIR, 'sharks_rebuilt_manifest.json')
    with open(mp, 'w') as mf:
        json.dump(out_manifest, mf, indent=2)


if __name__ == '__main__':
    main()
