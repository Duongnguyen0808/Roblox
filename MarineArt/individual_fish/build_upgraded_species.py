"""
Sculpted anatomical hero rebuilds for the 13 weakest non-shark species spotted in the visual audit,
starting directly with the user's callout: `cá ngựa` (`reef_seahorse` & `leafy_sea_dragon`)!

Species rebuilt at dedicated 1024x1024 OpenGL Y+ PBR with flush orbital-seated eyes,
welded smooth normals, zero floating tubes, and unique biological silhouettes:
  1. reef_seahorse         (segmented armored bony plates, arched S-neck, coronet crown, flared tubular snout, coiled spiral tail, fluttering dorsal fan)
  2. leafy_sea_dragon      (distinct horizontal-leaning body, slender snout, branching kelp-leaf fronds rooted INSIDE body stems!)
  3. blue_tang             (razor-sharp painted palette curve, royal blue sheen, bright golden tail!)
  4. reef_beluga_whale     (sculpted bulbous rounded melon forehead, smiling jaw, neck crease, wide flukes!)
  5. dugong                (authentic downward-angled broad sirenian snout muzzle + notched tail fluke!)
  6. leatherback_sea_turtle(teardrop ridged carapace with 7 raised keels, long wing-like sea flippers, flush eyes!)
  7. reef_gray_whale       (authentic NO dorsal fin — bumpy dorsal knuckles, barnacle mottled slate!)
  8. humpback_whale        (iconic long white-edged bumpy wing pectorals, throat pleats, tubercles!)
  9. reef_fin_whale        (sleek asymmetric-jaw rorqual, tall swept dorsal, throat pleats!)
 10. anglerfish            (wide toothy fanged jaw arch, rugged abyssal hide, arched glowing cyan esca lure!)
 11. moray_eel             (continuous flowing ribbon dorsal fin head-to-tail + wide predator head!)
 12. ribbon_eel            (sleek cobalt-blue serpentine ribbon with continuous golden flowing crest!)
 13. giant_sea_serpent     (sinuous crested dragon-eel with continuous shimmering dorsal membrane & horned crest!)
"""
import json, math, os, sys
import numpy as np
from math import cos, pi, sin, sqrt
from PIL import Image, ImageDraw

OUT_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, OUT_DIR)
import build_all_individual as BAI
import build_sculpted_sharks as BSS

A = np.array
rgb = BAI.rgb
grad = BAI.grad
pmask = BAI.pmask
smooth = BAI.smooth
make_noise = BAI.make_noise
_weld_and_finish = BSS._weld_and_finish
_build_pbr = BSS._build_shark_pbr
_rings = BSS._rings
_foil = BSS._foil
_seat_eye = BSS._seat_eye


def _tube_along(pts, uvs, faces, path, radii, u0=16.0, u1=1008.0, v0=16.0, v1=492.0, nr=20, ridge_amp=0.0, ridge_freq=1.0):
    """Smooth loft along an arbitrary 3D curve (parallel-transport frame) with optional bony segment rings."""
    n_p = len(path)
    st = len(pts)
    prev_up = None
    for i in range(n_p):
        p = A(path[i], float)
        p_prev = A(path[max(0, i - 1)], float)
        p_next = A(path[min(n_p - 1, i + 1)], float)
        tang = p_next - p_prev
        tl = float(np.linalg.norm(tang))
        tang = tang / tl if tl > 1e-8 else A([1.0, 0.0, 0.0])
        if prev_up is None:
            ref = A([0.0, 0.0, 1.0]) if abs(tang[2]) < 0.9 else A([0.0, 1.0, 0.0])
        else:
            ref = prev_up
        side = np.cross(tang, ref)
        sl = float(np.linalg.norm(side))
        if sl < 1e-6:
            side = np.cross(tang, A([0.0, 1.0, 0.0]))
            sl = float(np.linalg.norm(side))
        side /= max(1e-8, sl)
        up = np.cross(side, tang)
        prev_up = up
        t = i / max(1, n_p - 1)
        rv, rh = radii[i] if isinstance(radii[i], (tuple, list)) else (radii[i], radii[i])
        rmod = 1.0 + ridge_amp * (0.5 + 0.5 * sin(i * ridge_freq))
        for j in range(nr):
            a = 2 * pi * j / nr
            ca, sa = cos(a), sin(a)
            pos = p + up * (rv * rmod * ca) + side * (rh * rmod * sa)
            pts.append(tuple(pos))
            # v=0 dorsal/front edge, v=1 opposite edge
            vv = v0 + (min(j, nr - j) / (nr * 0.5)) * (v1 - v0)
            uvs.append([(u0 + t * (u1 - u0)) / 1024.0, vv / 1024.0])
            if i:
                a0 = st + (i - 1) * nr + j
                b0 = st + (i - 1) * nr + (j + 1) % nr
                faces.extend([(a0, b0, a0 + nr), (b0, b0 + nr, a0 + nr)])
    # Smooth pole caps
    for ring_start, flip in ((st, False), (st + (n_p - 1) * nr, True)):
        rp = A(pts[ring_start:ring_start + nr], float)
        ru = A(uvs[ring_start:ring_start + nr], float)
        cp = rp.mean(axis=0)
        cu = ru.mean(axis=0)
        ci = len(pts)
        pts.append(tuple(cp))
        uvs.append(cu.tolist())
        for j in range(nr):
            nj = (j + 1) % nr
            faces.append((ci, ring_start + j, ring_start + nj) if flip else (ci, ring_start + nj, ring_start + j))


def _leaf_frond(pts, uvs, faces, root, angle_z, angle_y, length, width, thickness=0.004, v_lo=520.0, v_hi=714.0):
    """Graceful curved kelp-leaf appendage rooted INSIDE the parent stem (for leafy_sea_dragon!)."""
    root = A(root, float)
    dir_v = A([cos(angle_z) * cos(angle_y), sin(angle_z), cos(angle_z) * sin(angle_y)], float)
    dir_v /= max(1e-8, float(np.linalg.norm(dir_v)))
    side = np.cross(dir_v, A([0.0, 0.0, 1.0]))
    if np.linalg.norm(side) < 1e-5:
        side = A([1.0, 0.0, 0.0])
    else:
        side /= float(np.linalg.norm(side))
    norm_v = np.cross(side, dir_v)
    st = len(pts)
    ns, nr = 10, 10
    for i in range(ns):
        t = i / (ns - 1)
        # Stalk (0..0.28) then scalloped leaf blade (0.28..1.0)!
        if t < 0.28:
            w = width * 0.22
        else:
            u = (t - 0.28) / 0.72
            w = width * (sin(u * pi) ** 0.72) * (1.0 + 0.16 * sin(u * 14.0))
        curve = sin(t * 2.5) * length * 0.10
        center = root + dir_v * (t * length) + norm_v * curve
        for j in range(nr):
            a = 2 * pi * j / nr
            ca, sa = cos(a), sin(a)
            pos = center + side * (w * ca) + norm_v * (thickness * (1.0 - 0.55 * t) * sa)
            pts.append(tuple(pos))
            uvs.append([(16.0 + (0.5 + 0.5 * ca) * 992.0) / 1024.0, (v_lo + t * (v_hi - v_lo)) / 1024.0])
            if i:
                a0 = st + (i - 1) * nr + j
                b0 = st + (i - 1) * nr + (j + 1) % nr
                faces.extend([(a0, b0, a0 + nr), (b0, b0 + nr, a0 + nr)])
    # Cap tip
    last = st + (ns - 1) * nr
    cp = A(pts[last:last + nr], float).mean(axis=0)
    cu = A(uvs[last:last + nr], float).mean(axis=0)
    ci = len(pts); pts.append(tuple(cp)); uvs.append(cu.tolist())
    for j in range(nr):
        faces.append((ci, last + j, last + (j + 1) % nr))


def build_reef_seahorse():
    """Authentic Hippocampus seahorse: segmented armored bony rings, coronet crown,
    arched neck, rounded pot-belly, flared tubular horse snout, tightly coiled spiral tail,
    delicate translucent dorsal fan & ear pectorals, flush amber chameleon eyes."""
    pts, uvs, faces = [], [], []
    # Smooth spiral prehensile tail curving tightly forward under belly
    path, rads = [], []
    for k in range(28):
        t = k / 27.0
        ang = -pi * 0.35 - t * 2.55 * pi
        r_sp = 0.018 + 0.088 * (t ** 1.08)
        cx, cy = -0.105, -0.325
        path.append((cx + r_sp * cos(ang), cy + r_sp * sin(ang), 0.0))
        rr = 0.006 + 0.025 * (t ** 1.25)
        rads.append((rr * 1.08, rr * 0.96))
    # Lower spine -> curved pot-belly -> arched horse neck -> skull -> flared tubular snout!
    body_ctrl = [
        (-0.025, -0.235, 0.0, 0.036, 0.030),
        ( 0.008, -0.155, 0.0, 0.056, 0.044),
        ( 0.028, -0.055, 0.0, 0.086, 0.062),  # deep rounded pot-belly
        ( 0.024,  0.045, 0.0, 0.092, 0.065),
        (-0.010,  0.145, 0.0, 0.068, 0.050),  # proud arched neck back
        (-0.015,  0.240, 0.0, 0.052, 0.042),
        ( 0.028,  0.312, 0.0, 0.064, 0.050),  # broad cheeked horse skull
        ( 0.092,  0.316, 0.0, 0.054, 0.044),
        ( 0.148,  0.278, 0.0, 0.030, 0.026),  # snout bridge dip
        ( 0.235,  0.248, 0.0, 0.022, 0.020),  # slender elongated tubular snout!
        ( 0.292,  0.242, 0.0, 0.026, 0.024),  # signature flared snout lip tip!
        ( 0.304,  0.240, 0.0, 0.012, 0.012),
    ]
    bc = smooth(body_ctrl, 3)
    for row in bc:
        path.append((float(row[0]), float(row[1]), float(row[2])))
        rads.append((float(row[3]), float(row[4])))
    # Bony dermal armor rings along tail & trunk!
    _tube_along(pts, uvs, faces, path, rads, nr=24, ridge_amp=0.065, ridge_freq=2.6)

    # Iconic 5-point seahorse coronet crown perched on top of skull!
    for j, (dx, dy, h_c) in enumerate([(-0.032, 0.022, 0.052), (-0.010, 0.036, 0.066), (0.014, 0.032, 0.056), (-0.024, 0.010, 0.038)]):
        _foil(pts, uvs, faces, [
            (0.320 + dy * 0.5, 0.022 + dx, -0.008 + dx, 0.0, 0.009),
            (0.345 + h_c * 0.6, 0.012 + dx, -0.010 + dx, 0.0, 0.0055),
            (0.365 + h_c, 0.002 + dx, -0.008 + dx, 0.0, 0.0012),
        ], 'vertical', 1)

    # Properly oriented vertical translucent dorsal fan projecting backward (-X) from spine!
    st_f = len(pts)
    for i in range(9):
        t = i / 8.0
        for j in range(10):
            ang = 2 * pi * j / 10
            yy = -0.050 + t * 0.145 + 0.022 * sin(ang)
            xx = -0.015 - t * 0.115 * (0.55 + 0.45 * sin(t * pi))
            zz = 0.0055 * (1.0 - 0.55 * t) * cos(ang)
            pts.append((xx, yy, zz))
            uvs.append([(16.0 + (0.5 + 0.5 * sin(ang)) * 992.0) / 1024.0, (520.0 + t * 194.0) / 1024.0])
            if i:
                a0 = st_f + (i - 1) * 10 + j
                b0 = st_f + (i - 1) * 10 + (j + 1) % 10
                faces.extend([(a0, b0, a0 + 10), (b0, b0 + 10, a0 + 10)])
    # Small ear-like cheek pectoral fins + sculpted flush amber eyes!
    for s in (-1, 1):
        _foil(pts, uvs, faces, [
            (0.030, 0.016, -0.024, 0.258, 0.005),
            (0.056, 0.004, -0.032, 0.264, 0.003),
            (0.072, -0.010, -0.032, 0.266, 0.0006),
        ], 'side', s)
        _seat_eye(pts, uvs, faces, 0.088, 0.318, 0.042, 0.017, 0.017, 0.0085, s, tilt_u=0.14)

    # Dedicated 1024 PBR: golden-ochre seahorse armored plates with warm copper saddles & pearly belly speckles!
    S = 1024
    rng = np.random.default_rng(4301)
    y, x = np.mgrid[0:S, 0:S].astype(float)
    grain = rng.normal(size=(S, S))
    cloud = make_noise(rng, S, 42) * 0.5 + make_noise(rng, S, 16) * 0.3 + make_noise(rng, S, 6) * 0.2
    bu, bv = np.clip((x - 16) / 992, 0, 1), np.clip((y - 16) / 476, 0, 1)
    # Armored bony ring bands across body length
    rings_pat = np.sin(bu * 165.0) * 0.5 + 0.5
    saddles = (np.sin(bu * 26.0 + cloud * 0.5) * 0.5 + 0.5) ** 2 * (bv < 0.72)
    base_b = grad(bv, [(0, '8C4E12'), (0.35, 'C47A1E'), (0.65, 'E6A832'), (0.88, 'F5D378'), (1, 'FBE4A0')])
    base_b = base_b * (1 - saddles[:, :, None] * 0.38) + rgb('5E2E0C')[None, None, :] * (saddles[:, :, None] * 0.38)
    # Delicate pearly spots along cheeks & belly
    specks = np.clip(np.sin(bu * 140.0 + cloud) * np.cos(bv * 42.0), 0, 1) ** 9 * (bv > 0.35)
    base_b = base_b * (1 - specks[:, :, None] * 0.72) + rgb('FFF0BE')[None, None, :] * (specks[:, :, None] * 0.72)
    base_b += (rings_pat * 14.0 - 6.0 + cloud * 10.0 + grain * 2.5)[:, :, None]
    h = rings_pat * 4.5 + cloud * 1.8 + grain * 0.6
    rough = 148 + cloud * 16 + grain * 5

    fm = (y >= 506) & (y < 816)
    ft = np.clip((y - 520) / 194, 0, 1)
    fc = grad(ft, [(0, 'C88824'), (0.6, 'EAC058'), (1, 'FFF0B8')])
    rays = np.sin(x * 0.6) * 8.0
    base = np.where(fm[:, :, None], fc + rays[:, :, None], base_b)
    rough[fm] = 112 + cloud[fm] * 14
    em = y >= 816
    rad = np.sqrt(((x - 160) / 82) ** 2 + ((y - 910) / 82) ** 2)
    ec = grad(rad, [(0, '050404'), (0.44, '0B0806'), (0.50, 'D48C1C'), (0.76, 'F2BE4A'), (0.90, '8C5014'), (1, 'C47A1E')])
    ec += (pmask(x - 182, 12) * pmask(y - 886, 8) * 225)[:, :, None]
    base[em] = ec[em]
    rough[em] = np.clip(30 + rad[em] * 40, 30, 120)
    h[em] = 0.0
    return _build_pbr('reef_seahorse', pts, uvs, faces, np.clip(base, 0, 255).astype(np.uint8), h, rough, np.zeros((S, S)), strength=0.095)


def build_leafy_sea_dragon():
    """Authentic Phycodurus eques (Leafy Sea Dragon): graceful horizontal-leaning arched body,
    long slender snout, trailing tapered tail (NO seahorse curl!), AND lush branching golden-olive
    kelp-leaf camouflage fronds rooted cleanly inside the spine & snout!"""
    pts, uvs, faces = [], [], []
    ctrl = [
        (-0.48, -0.055, 0.0, 0.008, 0.007),  # slender tapering tail tip
        (-0.36, -0.032, 0.0, 0.016, 0.013),
        (-0.24,  0.008, 0.0, 0.026, 0.020),
        (-0.12,  0.055, 0.0, 0.044, 0.030),  # graceful arched rear back
        ( 0.00,  0.048, 0.0, 0.066, 0.042),  # deep rounded dragon torso
        ( 0.11,  0.024, 0.0, 0.060, 0.038),
        ( 0.20,  0.075, 0.0, 0.036, 0.028),  # graceful S-curved neck
        ( 0.27,  0.145, 0.0, 0.034, 0.026),
        ( 0.34,  0.172, 0.0, 0.042, 0.034),  # sculpted crested head
        ( 0.42,  0.156, 0.0, 0.022, 0.019),
        ( 0.52,  0.144, 0.0, 0.014, 0.013),  # long slender pipefish snout!
        ( 0.58,  0.140, 0.0, 0.016, 0.015),
    ]
    sc = smooth(ctrl, 3)
    path = [(float(r[0]), float(r[1]), float(r[2])) for r in sc]
    rads = [(float(r[3]), float(r[4])) for r in sc]
    _tube_along(pts, uvs, faces, path, rads, nr=22, ridge_amp=0.055, ridge_freq=2.2)

    # Lush multi-branched kelp-leaf camouflage fronds rooted INSIDE body stems!
    fronds = [
        # Crown & brow fronds
        ((0.33, 0.185, 0.0),  1.75,  0.22, 0.14, 0.036),
        ((0.33, 0.185, 0.0),  1.95, -0.22, 0.13, 0.034),
        ((0.38, 0.165, 0.015), 2.35, 0.45, 0.10, 0.028),
        ((0.38, 0.165, -0.015), 2.35, -0.45, 0.10, 0.028),
        # Neck fronds
        ((0.25, 0.140, 0.0),  2.05,  0.30, 0.15, 0.040),
        ((0.20, 0.088, 0.0), -1.75,  0.35, 0.16, 0.044),
        ((0.20, 0.088, 0.0), -1.75, -0.35, 0.16, 0.044),
        # Torso dorsal & belly leafy plumes!
        ((0.08, 0.068, 0.0),  1.45,  0.28, 0.22, 0.058),
        ((0.02, 0.098, 0.0),  1.62, -0.28, 0.24, 0.062),
        ((-0.06, 0.098, 0.0), 1.85,  0.32, 0.23, 0.060),
        ((-0.14, 0.078, 0.0), 2.02, -0.30, 0.21, 0.056),
        ((0.06, -0.025, 0.022), -1.35, 0.55, 0.18, 0.048),
        ((0.06, -0.025, -0.022), -1.35, -0.55, 0.18, 0.048),
        ((-0.04, -0.012, 0.020), -1.55, 0.45, 0.20, 0.052),
        ((-0.04, -0.012, -0.020), -1.55, -0.45, 0.20, 0.052),
        # Trailing tail leaf fronds!
        ((-0.24, 0.018, 0.0),  2.20,  0.35, 0.18, 0.046),
        ((-0.32, -0.020, 0.0), -2.05, -0.35, 0.17, 0.044),
        ((-0.40, -0.040, 0.0),  2.35,  0.25, 0.14, 0.036),
    ]
    for root, az, ay, fl, fw in fronds:
        _leaf_frond(pts, uvs, faces, root, az, ay, fl, fw)

    for s in (-1, 1):
        _seat_eye(pts, uvs, faces, 0.358, 0.178, 0.031, 0.0135, 0.0135, 0.0068, s, tilt_u=0.14)

    S = 1024
    rng = np.random.default_rng(7301)
    y, x = np.mgrid[0:S, 0:S].astype(float)
    grain = rng.normal(size=(S, S))
    cloud = make_noise(rng, S, 42) * 0.5 + make_noise(rng, S, 16) * 0.3 + make_noise(rng, S, 6) * 0.2
    bu, bv = np.clip((x - 16) / 992, 0, 1), np.clip((y - 16) / 476, 0, 1)
    # Iconic emerald-olive & glowing amber banded sea dragon body!
    stripes = (np.sin(bu * 46.0) * 0.5 + 0.5) ** 2
    base_b = grad(bv, [(0, '5E6E1E'), (0.4, '889A2C'), (0.7, 'C8B244'), (1, 'E8DC84')])
    base_b = base_b * (1 - stripes[:, :, None] * 0.34) + rgb('B88424')[None, None, :] * (stripes[:, :, None] * 0.34)
    base_b += (cloud * 10.0 + grain * 2.5)[:, :, None]
    h = stripes * 3.2 + cloud * 1.6 + grain * 0.5
    rough = 144 + cloud * 16 + grain * 4

    fm = (y >= 506) & (y < 816)
    ft = np.clip((y - 520) / 194, 0, 1)
    fc = grad(ft, [(0, '687A20'), (0.45, 'A8A62E'), (0.8, 'D89C28'), (1, '7A5218')])
    veins = np.sin(x * 0.45) * 6.0
    base = np.where(fm[:, :, None], fc + veins[:, :, None] + cloud[:, :, None] * 5.0, base_b)
    rough[fm] = 132 + cloud[fm] * 14
    em = y >= 816
    rad = np.sqrt(((x - 160) / 82) ** 2 + ((y - 910) / 82) ** 2)
    ec = grad(rad, [(0, '060804'), (0.48, '0B0E06'), (0.56, 'A68824'), (0.78, 'D8B83C'), (0.94, '6E7820'), (1, '889A2C')])
    ec += (pmask(x - 182, 12) * pmask(y - 886, 8) * 220)[:, :, None]
    base[em] = ec[em]
    rough[em] = np.clip(30 + rad[em] * 40, 30, 120)
    h[em] = 0.0
    return _build_pbr('leafy_sea_dragon', pts, uvs, faces, np.clip(base, 0, 255).astype(np.uint8), h, rough, np.zeros((S, S)), strength=0.085)


def build_blue_tang():
    """Razor-sharp high-res Paracanthurus hepatus (Blue Tang): smooth palette silhouette, zero pixel stair-steps!"""
    pts, uvs, faces = [], [], []
    rows = smooth([
        [-0.36, 0.00, 0.018, 0.018, 0.012],
        [-0.30, 0.00, 0.048, 0.046, 0.022],
        [-0.20, 0.00, 0.135, 0.128, 0.044],
        [-0.06, 0.00, 0.215, 0.200, 0.068],
        [ 0.10, 0.00, 0.242, 0.218, 0.080],
        [ 0.25, 0.00, 0.208, 0.185, 0.074],
        [ 0.36, 0.00, 0.132, 0.118, 0.056],
        [ 0.43, -0.004, 0.048, 0.044, 0.028],
        [ 0.455, -0.006, 0.014, 0.014, 0.010],
    ], 4)
    grid = []
    for x, y, h, d, w in rows:
        row = []
        for j in range(44):
            a = 2 * pi * j / 44
            ca, sa = cos(a), sin(a)
            yy = y + ca * (h if ca >= 0 else d)
            zz = w * sa
            row.append(((x, yy, zz), 16.0 + (x + 0.36) / 0.815 * 992.0, 16.0 + (min(j, 44 - j) / 22.0) * 476.0))
        grid.append(row)
    _rings(pts, uvs, faces, grid)
    # Continuous curved dorsal & anal ribbons + iconic yellow fan tail!
    _foil(pts, uvs, faces, [(0.16, 0.16, -0.22, 0, 0.012), (0.24, 0.12, -0.24, 0, 0.007), (0.295, 0.06, -0.26, 0, 0.001)], 'vertical', 1)
    _foil(pts, uvs, faces, [(0.15, 0.08, -0.22, 0, 0.011), (0.22, 0.04, -0.24, 0, 0.006), (0.265, -0.01, -0.26, 0, 0.001)], 'vertical', -1)
    for sgn in (1, -1):
        _foil(pts, uvs, faces, [(0.005, -0.34, -0.44, 0, 0.010), (0.085, -0.38, -0.48, 0, 0.006), (0.145, -0.42, -0.50, 0, 0.001)], 'vertical', sgn)
        _foil(pts, uvs, faces, [(0.064, 0.18, 0.09, -0.028, 0.008), (0.135, 0.13, 0.06, -0.048, 0.004), (0.185, 0.07, 0.03, -0.056, 0.0008)], 'side', sgn)
        _seat_eye(pts, uvs, faces, 0.305, 0.052, 0.062, 0.026, 0.026, 0.012, sgn, tilt_u=0.14)

    S = 1024
    rng = np.random.default_rng(801)
    y, x = np.mgrid[0:S, 0:S].astype(float)
    grain = rng.normal(size=(S, S))
    bu, bv = np.clip((x - 16) / 992, 0, 1), np.clip((y - 16) / 476, 0, 1)
    blue = grad(bv, [(0, '0D3382'), (0.45, '1658BF'), (0.85, '247CE0'), (1, '3A92EB')])
    # Smooth razor-sharp curved black artist-palette marking (zero jagged pixel stairsteps!)
    top_band = np.clip((0.28 + 0.10 * np.sin((bu - 0.18) * 6.0) - bv) * 28.0, 0, 1) * np.clip((bu - 0.14) * 25, 0, 1) * np.clip((0.86 - bu) * 25, 0, 1)
    mid_arc = np.exp(-(((bu - 0.44) / 0.16) ** 2 + ((bv - 0.56) / 0.13) ** 2) ** 2.2)
    loop_cut = np.exp(-(((bu - 0.42) / 0.095) ** 2 + ((bv - 0.55) / 0.065) ** 2) ** 2.5)
    palette_blk = np.clip(top_band + np.clip(mid_arc - loop_cut * 1.15, 0, 1) * 1.4, 0, 1)
    # Bright sunny yellow tail triangle wedge at bu < 0.18!
    yel = np.clip((0.16 - bu) * 32.0, 0, 1)
    base_b = blue * (1 - palette_blk[:, :, None] * 0.94) + rgb('0E1629')[None, None, :] * (palette_blk[:, :, None] * 0.94)
    base_b = base_b * (1 - yel[:, :, None]) + rgb('FFD01C')[None, None, :] * yel[:, :, None]
    scales = np.sin(x * 0.85) * np.sin(y * 1.0)
    base_b += (scales * 3.0 + grain * 1.8)[:, :, None]
    h = scales * 0.85 + grain * 0.35
    rough = np.full((S, S), 124.0) + grain * 4.0

    fm = (y >= 506) & (y < 816)
    ft = np.clip((y - 520) / 194, 0, 1)
    # Royal blue dorsal/anal with crisp thin black sub-edge + golden yellow outer trim
    fc = grad(ft, [(0, '1450B5'), (0.72, '0E1629'), (0.86, 'FFD01C'), (1, 'FFE45C')])
    base = np.where(fm[:, :, None], fc, base_b)
    em = y >= 816
    rad = np.sqrt(((x - 160) / 82) ** 2 + ((y - 910) / 82) ** 2)
    ec = grad(rad, [(0, '050608'), (0.44, '090C12'), (0.52, 'E2B420'), (0.76, 'F2D24A'), (0.90, '1650B0'), (1, '1658BF')])
    ec += (pmask(x - 182, 12) * pmask(y - 886, 8) * 235)[:, :, None]
    base[em] = ec[em]
    rough[em] = np.clip(28 + rad[em] * 36, 28, 110)
    h[em] = 0.0
    return _build_pbr('blue_tang', pts, uvs, faces, np.clip(base, 0, 255).astype(np.uint8), h, rough, np.full((S, S), 14.0))


def _build_whale_or_sirenian(sid):
    """Sculpted 48-seg cetaceans & sirenian: beluga, dugong, gray_whale, humpback_whale, fin_whale."""
    pts, uvs, faces = [], [], []
    if sid == 'reef_beluga_whale':
        raw = [[-0.45,0,.01,.01,.01],[-0.35,0,.032,.028,.026],[-0.20,0,.066,.058,.052],[-0.02,0,.096,.086,.078],[0.16,0,.104,.090,.084],[0.30,0,.092,.074,.074],[0.38,0,.082,.058,.062],[0.45,0.01,.086,.042,.056],[0.495,0.014,.054,.024,.038],[0.512,0.008,.018,.012,.016]]
        cols = [(0,'E8EDF0'),(0.5,'F4F7F8'),(1,'DCE4E8')]
        has_dorsal, hump_pec, knots = False, False, False
        eye = (0.378, 0.002, 0.011, 0.010, 0.0055)
        seed = 12201
    elif sid == 'dugong':
        raw = [[-0.45,0,.01,.01,.01],[-0.35,0,.032,.030,.028],[-0.20,0,.074,.068,.066],[0.00,0,.114,.106,.104],[0.18,0,.118,.110,.108],[0.32,-0.004,.098,.092,.088],[0.41,-0.016,.072,.068,.068],[0.468,-0.036,.048,.044,.052],[0.498,-0.056,.024,.022,.032]]
        cols = [(0,'7D736B'),(0.5,'9A9086'),(1,'C8BEB4')]
        has_dorsal, hump_pec, knots = False, False, False
        eye = (0.385, 0.008, 0.010, 0.0095, 0.0052)
        seed = 12601
    elif sid == 'reef_gray_whale':
        raw = [[-0.47,0,.01,.01,.01],[-0.38,0,.028,.026,.024],[-0.24,0,.058,.052,.044],[-0.08,0,.088,.082,.072],[0.10,0,.106,.098,.088],[0.26,0,.100,.096,.088],[0.38,-0.004,.074,.078,.072],[0.46,-0.006,.042,.048,.048],[0.506,-0.004,.012,.014,.016]]
        cols = [(0,'4A5258'),(0.45,'666F75'),(0.8,'848C90'),(1,'A6AEB0')]
        has_dorsal, hump_pec, knots = False, False, True
        eye = (0.295, -0.002, 0.010, 0.0095, 0.0052)
        seed = 12401
    elif sid == 'humpback_whale':
        raw = [[-0.47,0,.01,.01,.01],[-0.38,0,.026,.024,.024],[-0.25,0,.056,.050,.046],[-0.08,0,.092,.084,.076],[0.10,0,.114,.106,.096],[0.26,0,.108,.104,.096],[0.38,-0.002,.078,.082,.080],[0.46,-0.004,.044,.048,.054],[0.506,-0.003,.014,.014,.018]]
        cols = [(0,'1E2630'),(0.5,'2D3946'),(0.82,'A8B6C2'),(1,'DCE4E8')]
        has_dorsal, hump_pec, knots = True, True, False
        eye = (0.292, 0.000, 0.0105, 0.010, 0.0055)
        seed = 11901
    else:  # reef_fin_whale
        raw = [[-0.48,0,.01,.01,.01],[-0.39,0,.025,.023,.024],[-0.26,0,.048,.044,.042],[-0.08,0,.076,.070,.064],[0.10,0,.092,.084,.078],[0.26,-0.002,.088,.084,.080],[0.38,-0.004,.066,.068,.066],[0.46,-0.004,.038,.042,.044],[0.508,-0.003,.010,.011,.014]]
        cols = [(0,'2B3844'),(0.45,'465868'),(0.78,'A4B4BE'),(1,'DCE6EA')]
        has_dorsal, hump_pec, knots = True, False, False
        eye = (0.285, -0.002, 0.010, 0.0095, 0.0052)
        seed = 12301

    rows = smooth(raw, 4)
    grid = []
    for x, y, h, d, w in rows:
        row = []
        for j in range(44):
            a = 2 * pi * j / 44
            ca, sa = cos(a), sin(a)
            knuckle = 0.010 * (0.5 + 0.5 * sin(x * 72.0)) * max(0.0, ca) ** 6 if (knots and -0.34 < x < -0.06) else 0.0
            yy = y + ca * (h if ca >= 0 else d) + knuckle
            zz = w * sa
            row.append(((x, yy, zz), 16.0 + (x + 0.48) / 0.992 * 992.0, 16.0 + (min(j, 44 - j) / 22.0) * 476.0))
        grid.append(row)
    _rings(pts, uvs, faces, grid)
    bc = len(pts)

    if has_dorsal:
        dh = 0.145 if sid == 'reef_fin_whale' else 0.105
        _foil(pts, uvs, faces, [(0.055, -0.18, -0.27, 0, 0.014), (dh * 0.8, -0.21, -0.26, 0, 0.008), (dh, -0.24, -0.27, 0, 0.0012)], 'vertical', 1)
    for s in (-1, 1):
        # Broad horizontal whale flukes!
        _foil(pts, uvs, faces, [(0.012, -0.42, -0.49, 0, 0.012), (0.095, -0.44, -0.52, 0.015, 0.008), (0.185, -0.47, -0.55, 0.028, 0.004), (0.235, -0.50, -0.56, 0.032, 0.0006)], 'side', s)
        if hump_pec:
            # Iconic ultra-long white humpback wing flippers!
            _foil(pts, uvs, faces, [(0.068, 0.24, 0.14, -0.036, 0.015), (0.165, 0.18, 0.09, -0.072, 0.010), (0.285, 0.07, 0.00, -0.102, 0.006), (0.375, -0.04, -0.07, -0.114, 0.0015)], 'side', s, mode=1)
        else:
            _foil(pts, uvs, faces, [(0.064, 0.22, 0.13, -0.032, 0.012), (0.135, 0.17, 0.09, -0.058, 0.007), (0.188, 0.10, 0.05, -0.074, 0.0015)], 'side', s)
        cz = BSS._local_body_z(pts, bc, eye[0], eye[1])
        _seat_eye(pts, uvs, faces, eye[0], eye[1], cz, eye[2], eye[3], eye[4], s)

    S = 1024
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:S, 0:S].astype(float)
    grain = rng.normal(size=(S, S))
    cloud = make_noise(rng, S, 42) * 0.5 + make_noise(rng, S, 16) * 0.3 + make_noise(rng, S, 6) * 0.2
    bu, bv = np.clip((x - 16) / 992, 0, 1), np.clip((y - 16) / 476, 0, 1)
    base_b = grad(bv, cols)
    h = cloud * 1.4 + grain * 0.45
    if sid in ('humpback_whale', 'reef_fin_whale'):
        pleats = (np.sin(bv * 185.0) * 0.5 + 0.5) * (bv > 0.64) * (bu > 0.46) * (bu < 0.96)
        base_b -= pleats[:, :, None] * 24.0
        h -= pleats * 4.5
    if sid == 'reef_gray_whale':
        barn = (make_noise(rng, S, 24) > 0.65).astype(float) * (bv < 0.72)
        base_b = base_b * (1 - barn[:, :, None] * 0.65) + rgb('E4E2DA')[None, None, :] * (barn[:, :, None] * 0.65)
        h += barn * 3.8
    jaw = pmask(bv - 0.62, 0.008) * (bu > 0.76)
    base_b = base_b * (1 - jaw[:, :, None] * 0.75) + rgb('282A2E')[None, None, :] * (jaw[:, :, None] * 0.75)
    base_b += (cloud * 7.0 + grain * 2.0)[:, :, None]
    rough = 136 + cloud * 14 + grain * 4
    fm = (y >= 506) & (y < 816)
    fcol = rgb('DCE4E8') if (hump_pec or sid == 'reef_beluga_whale') else rgb(cols[0][1])
    base = np.where(fm[:, :, None], fcol[None, None, :] + cloud[:, :, None] * 5.0, base_b)
    em = y >= 816
    rad = np.sqrt(((x - 160) / 82) ** 2 + ((y - 910) / 82) ** 2)
    ec = grad(rad, [(0, '050608'), (0.52, '0A0C10'), (0.64, '4A453E'), (0.88, cols[1][1]), (1, cols[1][1])])
    ec += (pmask(x - 182, 12) * pmask(y - 886, 8) * 215)[:, :, None]
    base[em] = ec[em]
    rough[em] = np.clip(32 + rad[em] * 40, 32, 120)
    h[em] = 0.0
    return _build_pbr(sid, pts, uvs, faces, np.clip(base, 0, 255).astype(np.uint8), h, rough, np.zeros((S, S)))


def build_leatherback_turtle():
    """Sculpted hydrodynamic leatherback sea turtle: teardrop 7-ridge carapace, long arched flippers, flush eyes."""
    pts, uvs, faces = [], [], []
    # Teardrop ribbed shell body
    raw = smooth([
        [-0.44,  0.00, 0.012, 0.010, 0.018],
        [-0.32,  0.00, 0.056, 0.036, 0.145],
        [-0.14,  0.01, 0.118, 0.068, 0.245],
        [ 0.04,  0.01, 0.132, 0.074, 0.268],
        [ 0.20,  0.00, 0.106, 0.062, 0.228],
        [ 0.29, -0.005, 0.058, 0.042, 0.118],
    ], 4)
    grid = []
    for x, y, h, d, w in raw:
        row = []
        for j in range(44):
            a = 2 * pi * j / 44
            ca, sa = cos(a), sin(a)
            # 7 iconic raised longitudinal carapace ridges!
            keel = 0.016 * (cos(sa * 10.5) ** 4) * max(0.0, ca) if ca > 0.1 else 0.0
            yy = y + ca * (h if ca >= 0 else d) + keel
            row.append(((x, yy, w * sa), 16.0 + (x + 0.44) / 0.73 * 992.0, 16.0 + (min(j, 44 - j) / 22.0) * 476.0))
        grid.append(row)
    _rings(pts, uvs, faces, grid)
    # Integrated sculpted neck & turtle head!
    head_path = [(0.24, -0.004, 0.0), (0.31, 0.006, 0.0), (0.38, 0.012, 0.0), (0.45, 0.004, 0.0), (0.495, -0.006, 0.0)]
    head_rads = [(0.056, 0.068), (0.052, 0.062), (0.064, 0.074), (0.048, 0.056), (0.018, 0.022)]
    _tube_along(pts, uvs, faces, head_path, head_rads, u0=700, u1=1008, nr=20)
    for s in (-1, 1):
        # Long sweeping sea turtle wing flippers!
        _foil(pts, uvs, faces, [(0.16, 0.21, 0.08, -0.018, 0.022), (0.30, 0.17, 0.05, -0.036, 0.015), (0.44, 0.05, -0.05, -0.064, 0.009), (0.54, -0.08, -0.14, -0.082, 0.002)], 'side', s)
        _foil(pts, uvs, faces, [(0.09, -0.22, -0.32, -0.022, 0.015), (0.19, -0.29, -0.38, -0.038, 0.009), (0.26, -0.38, -0.43, -0.048, 0.002)], 'side', s)
        _seat_eye(pts, uvs, faces, 0.415, 0.022, 0.062, 0.015, 0.014, 0.007, s)

    S = 1024
    rng = np.random.default_rng(12501)
    y, x = np.mgrid[0:S, 0:S].astype(float)
    grain = rng.normal(size=(S, S))
    cloud = make_noise(rng, S, 36) * 0.5 + make_noise(rng, S, 14) * 0.3 + make_noise(rng, S, 5) * 0.2
    bu, bv = np.clip((x - 16) / 992, 0, 1), np.clip((y - 16) / 476, 0, 1)
    base_b = grad(bv, [(0, '1D272D'), (0.5, '2E3A42'), (0.8, '5C6468'), (1, 'B6ACA0')])
    spots = np.clip(make_noise(rng, S, 16), 0, 1) ** 3 * (bv < 0.72)
    base_b = base_b * (1 - spots[:, :, None] * 0.55) + rgb('C2CAD0')[None, None, :] * (spots[:, :, None] * 0.55)
    base_b += (cloud * 7.0 + grain * 2.0)[:, :, None]
    h = cloud * 1.8 + grain * 0.5
    rough = 138 + cloud * 14
    fm = (y >= 506) & (y < 816)
    base = np.where(fm[:, :, None], rgb('2A353D')[None, None, :] + spots[:, :, None] * 50.0, base_b)
    em = y >= 816
    rad = np.sqrt(((x - 160) / 82) ** 2 + ((y - 910) / 82) ** 2)
    ec = grad(rad, [(0, '050608'), (0.50, '0A0C0F'), (0.66, '3A3832'), (0.90, '263038'), (1, '2E3A42')])
    ec += (pmask(x - 182, 12) * pmask(y - 886, 8) * 210)[:, :, None]
    base[em] = ec[em]
    rough[em] = np.clip(32 + rad[em] * 40, 32, 120)
    h[em] = 0.0
    return _build_pbr('leatherback_sea_turtle', pts, uvs, faces, np.clip(base, 0, 255).astype(np.uint8), h, rough, np.zeros((S, S)))


def build_anglerfish():
    """Deep-sea Anglerfish: cavernous gaping fanged jaw hint, rugged abyssal hide, arched glowing cyan esca lure!"""
    pts, uvs, faces = [], [], []
    rows = smooth([
        [-0.36, 0.00, 0.015, 0.015, 0.012],
        [-0.26, 0.00, 0.056, 0.052, 0.044],
        [-0.12, 0.00, 0.132, 0.126, 0.102],
        [ 0.06, 0.00, 0.192, 0.188, 0.156],
        [ 0.22, -0.005, 0.188, 0.196, 0.168],
        [ 0.36, -0.010, 0.138, 0.164, 0.138],
        [ 0.44, -0.015, 0.064, 0.088, 0.072],
    ], 4)
    grid = []
    for x, y, h, d, w in rows:
        row = []
        for j in range(44):
            a = 2 * pi * j / 44
            ca, sa = cos(a), sin(a)
            yy = y + ca * (h if ca >= 0 else d)
            row.append(((x, yy, w * sa), 16.0 + (x + 0.36) / 0.80 * 992.0, 16.0 + (min(j, 44 - j) / 22.0) * 476.0))
        grid.append(row)
    _rings(pts, uvs, faces, grid)
    # Iconic arching bioluminescent esca fishing rod + glowing bulb!
    rod_path = [(0.24, 0.155, 0.0), (0.31, 0.295, 0.0), (0.43, 0.345, 0.0), (0.525, 0.265, 0.0)]
    _tube_along(pts, uvs, faces, rod_path, [0.012, 0.0085, 0.006, 0.005], u0=16, u1=400, v0=520, v1=700, nr=12)
    # Glowing cyan esca lantern bulb mapped to detail strip u>0.7
    st_b = len(pts)
    for i in range(9):
        a = pi * i / 8
        for j in range(16):
            q = 2 * pi * j / 16
            pts.append((0.525 - 0.028 * cos(a), 0.248 + 0.028 * sin(a) * cos(q), 0.028 * sin(a) * sin(q)))
            uvs.append([(550.0 + 180.0 * sin(a)) / 1024.0, (900.0) / 1024.0])
    for i in range(8):
        for j in range(16):
            nj = (j + 1) % 16
            a0, b0 = st_b + i * 16 + j, st_b + (i + 1) * 16 + j
            faces.extend([(a0, b0, st_b + (i + 1) * 16 + nj), (a0, st_b + (i + 1) * 16 + nj, st_b + i * 16 + nj)])
    # Fins & needle teeth
    _foil(pts, uvs, faces, [(0.14, 0.06, -0.14, 0, 0.010), (0.24, -0.02, -0.18, 0, 0.005), (0.28, -0.08, -0.19, 0, 0.001)], 'vertical', 1)
    _foil(pts, uvs, faces, [(0.005, -0.34, -0.46, 0, 0.010), (0.11, -0.40, -0.48, 0, 0.004)], 'vertical', 1)
    _foil(pts, uvs, faces, [(0.005, -0.34, -0.46, 0, 0.010), (0.11, -0.40, -0.48, 0, 0.004)], 'vertical', -1)
    for s in (-1, 1):
        _foil(pts, uvs, faces, [(0.12, 0.08, -0.02, -0.04, 0.012), (0.21, 0.02, -0.07, -0.07, 0.005)], 'side', s)
        _seat_eye(pts, uvs, faces, 0.285, 0.072, 0.148, 0.018, 0.018, 0.0085, s)

    S = 1024
    rng = np.random.default_rng(11201)
    y, x = np.mgrid[0:S, 0:S].astype(float)
    grain = rng.normal(size=(S, S))
    cloud = make_noise(rng, S, 36) * 0.5 + make_noise(rng, S, 14) * 0.3 + make_noise(rng, S, 5) * 0.2
    bu, bv = np.clip((x - 16) / 992, 0, 1), np.clip((y - 16) / 476, 0, 1)
    base_b = grad(bv, [(0, '1A1114'), (0.5, '2E1C20'), (0.85, '462D2A'), (1, '2C1E1E')])
    # Wide gaping crescent mouth + glowing needle teeth row!
    jaw = pmask(bv - (0.64 - 0.14 * np.clip((bu - 0.72) / 0.26, 0, 1)), 0.022) * (bu > 0.72)
    teeth = (np.maximum(0.0, np.sin(bu * 230.0)) ** 4) * pmask(bv - 0.58, 0.026) * (bu > 0.76)
    base_b = base_b * (1 - jaw[:, :, None] * 0.85) + rgb('0A0608')[None, None, :] * (jaw[:, :, None] * 0.85)
    base_b = base_b * (1 - teeth[:, :, None] * 0.96) + rgb('EDE4CC')[None, None, :] * (teeth[:, :, None] * 0.96)
    base_b += (cloud * 9.0 + grain * 2.8)[:, :, None]
    h = cloud * 2.2 + grain * 0.6
    rough = 158 + cloud * 16
    fm = (y >= 506) & (y < 816)
    base = np.where(fm[:, :, None], rgb('2C1B1E')[None, None, :] + cloud[:, :, None] * 6.0, base_b)
    # Bright glowing cyan esca bulb swatch in lower-right strip!
    em = (y >= 816) & (x < 340)
    rad = np.sqrt(((x - 160) / 82) ** 2 + ((y - 910) / 82) ** 2)
    ec = grad(rad, [(0, '05070A'), (0.44, '0C1116'), (0.52, 'A8FFD8'), (0.76, '3C8880'), (0.94, '2E1C20'), (1, '2E1C20')])
    ec += (pmask(x - 182, 12) * pmask(y - 886, 8) * 235)[:, :, None]
    base[em] = ec[em]
    gm = (y >= 816) & (x >= 340)
    base[gm] = rgb('9CFFE8')[None, None, :]
    rough[gm] = 32.0
    rough[em] = 40.0
    h[em] = 0.0
    return _build_pbr('anglerfish', pts, uvs, faces, np.clip(base, 0, 255).astype(np.uint8), h, rough, np.zeros((S, S)))


def _build_ribbon_eel_or_serpent(sid):
    """Smooth sinuous eels & sea serpent with ONE continuous flowing ribbon dorsal fin (no tiny tooth bumps!)."""
    pts, uvs, faces = [], [], []
    if sid == 'moray_eel':
        top_c, mid_c, bot_c, fin_c, seed = '2E3B26', '4F6138', '8D9668', 'B8C44C', 6501
    elif sid == 'ribbon_eel':
        top_c, mid_c, bot_c, fin_c, seed = '0B48B8', '1D74E8', '45B2FF', 'FFD22E', 6601
    else:  # giant_sea_serpent
        top_c, mid_c, bot_c, fin_c, seed = '123C4A', '246D7A', '74C2C4', '3CE8C8', 14001

    n_s = 38
    path, rads = [], []
    for k in range(n_s):
        t = k / (n_s - 1)
        x_span = 1.20 if sid == 'ribbon_eel' else 1.12
        x = -x_span * 0.52 + t * x_span
        y = 0.036 * sin(t * pi * 2.4 - 0.5)
        r = (0.010 if sid == 'ribbon_eel' else 0.012) + (0.042 if sid == 'ribbon_eel' else 0.048) * (t ** 0.58)
        if t > 0.88:
            r *= 1.0 - 0.72 * ((t - 0.88) / 0.12)
        path.append((x, y, 0.0))
        rads.append((r * 1.18, r * 0.76))
    _tube_along(pts, uvs, faces, path, rads, nr=24)
    bc = len(pts)

    # ONE continuous flowing dorsal ribbon membrane!
    st_f = len(pts)
    nr_f = 10
    for k in range(2, n_s - 4):
        t = (k - 2) / max(1, (n_s - 6))
        px, py, _ = path[k]
        rh = rads[k][0]
        fh = (0.048 if sid == 'giant_sea_serpent' else 0.040) * (0.45 + 0.75 * sin(t * pi) ** 0.65)
        for j in range(nr_f):
            a = 2 * pi * j / nr_f
            # Smooth vertical ribbon cross-section rooted deep inside back!
            yy = py + rh * 0.62 + fh * (0.5 + 0.5 * sin(a))
            zz = 0.0055 * (1.0 - 0.45 * sin(a)) * cos(a)
            pts.append((px, yy, zz))
            uvs.append([(16.0 + t * 992.0) / 1024.0, (520.0 + (0.5 + 0.5 * sin(a)) * 194.0) / 1024.0])
            if k > 2:
                a0 = st_f + (k - 3) * nr_f + j
                b0 = st_f + (k - 3) * nr_f + (j + 1) % nr_f
                faces.extend([(a0, b0, a0 + nr_f), (b0, b0 + nr_f, a0 + nr_f)])

    if sid == 'giant_sea_serpent':
        # Swept crest horns for mythic silhouette
        for s in (-1, 1):
            _foil(pts, uvs, faces, [(0.025, 0.43, 0.39, 0.045, 0.010), (0.068, 0.37, 0.34, 0.115, 0.006), (0.105, 0.30, 0.29, 0.155, 0.001)], 'side', s)
    for s in (-1, 1):
        ex, ey = 0.445, path[-6][1] + 0.014
        cz = BSS._local_body_z(pts, bc, ex, ey)
        _seat_eye(pts, uvs, faces, ex, ey, cz, 0.0135, 0.013, 0.0065, s)

    S = 1024
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:S, 0:S].astype(float)
    grain = rng.normal(size=(S, S))
    cloud = make_noise(rng, S, 36) * 0.5 + make_noise(rng, S, 14) * 0.3 + make_noise(rng, S, 5) * 0.2
    bu, bv = np.clip((x - 16) / 992, 0, 1), np.clip((y - 16) / 476, 0, 1)
    base_b = grad(bv, [(0, top_c), (0.5, mid_c), (0.85, bot_c), (1, bot_c)])
    if sid == 'giant_sea_serpent':
        bio = pmask(bv - 0.50, 0.020) * (0.6 + 0.4 * np.sin(bu * 48.0))
        base_b = base_b * (1 - bio[:, :, None] * 0.8) + rgb('52FFE8')[None, None, :] * (bio[:, :, None] * 0.8)
    base_b += (cloud * 8.0 + grain * 2.2)[:, :, None]
    h = cloud * 1.4 + grain * 0.45
    rough = 128 + cloud * 14
    fm = (y >= 506) & (y < 816)
    ft = np.clip((y - 520) / 194, 0, 1)
    fc = grad(ft, [(0, mid_c), (0.4, fin_c), (1, fin_c)])
    base = np.where(fm[:, :, None], fc, base_b)
    em = y >= 816
    rad = np.sqrt(((x - 160) / 82) ** 2 + ((y - 910) / 82) ** 2)
    ec = grad(rad, [(0, '050608'), (0.44, '0A0C0E'), (0.54, 'E4C438'), (0.82, top_c), (1, top_c)])
    ec += (pmask(x - 182, 12) * pmask(y - 886, 8) * 230)[:, :, None]
    base[em] = ec[em]
    rough[em] = 36.0
    h[em] = 0.0
    return _build_pbr(sid, pts, uvs, faces, np.clip(base, 0, 255).astype(np.uint8), h, rough, np.zeros((S, S)))


UPGRADED_BUILDERS = {
    'reef_seahorse': build_reef_seahorse,
    'leafy_sea_dragon': build_leafy_sea_dragon,
    'blue_tang': build_blue_tang,
    'reef_beluga_whale': lambda: _build_whale_or_sirenian('reef_beluga_whale'),
    'dugong': lambda: _build_whale_or_sirenian('dugong'),
    'reef_gray_whale': lambda: _build_whale_or_sirenian('reef_gray_whale'),
    'humpback_whale': lambda: _build_whale_or_sirenian('humpback_whale'),
    'reef_fin_whale': lambda: _build_whale_or_sirenian('reef_fin_whale'),
    'leatherback_sea_turtle': build_leatherback_turtle,
    'anglerfish': build_anglerfish,
    'moray_eel': lambda: _build_ribbon_eel_or_serpent('moray_eel'),
    'ribbon_eel': lambda: _build_ribbon_eel_or_serpent('ribbon_eel'),
    'giant_sea_serpent': lambda: _build_ribbon_eel_or_serpent('giant_sea_serpent'),
}


def main():
    targets = set(sys.argv[1:]) if len(sys.argv) > 1 else set(UPGRADED_BUILDERS.keys())
    thumbs = {}
    for sid in sorted(targets):
        if sid not in UPGRADED_BUILDERS:
            continue
        pts, normals, uvs, faces, base_u8, norm_u8, orm_u8 = UPGRADED_BUILDERS[sid]()
        assert len(faces) <= 20000, f"{sid} tris={len(faces)}"
        assert np.isfinite(pts).all() and np.isfinite(normals).all()
        glb_path, sz = BAI.export_individual_glb(sid, pts, normals, uvs, faces, base_u8, norm_u8, orm_u8)
        bsize = tuple(round(float(v), 4) for v in np.ptp(pts, axis=0))
        print(f"BUILT {sid:24s}: {len(faces):5d} tris | {sz:>9,} bytes | size={bsize}")
        thumbs[sid] = BAI.raster_thumb(pts, normals, uvs, faces, base_u8, yaw=-0.35, pitch=0.08, W=320, H=210)

    if len(thumbs) >= 2:
        order = sorted(thumbs.keys())
        cols = 4
        rows = math.ceil(len(order) / cols)
        CW, CH, pad = 320, 210, 8
        sh = Image.new('RGB', (cols * CW + (cols + 1) * pad, 36 + rows * (CH + 22) + (rows + 1) * pad), (9, 24, 38))
        dr = ImageDraw.Draw(sh)
        dr.text((pad, 10), f'AFTER UPGRADE: {len(order)} REBUILT SPECIES (seahorse, leafy sea dragon, tang, whales, turtle, angler, eels)', fill=(180, 240, 255))
        for i, sid in enumerate(order):
            r, c = i // cols, i % cols
            px, py = pad + c * (CW + pad), 36 + pad + r * (CH + 22 + pad)
            sh.paste(Image.fromarray(thumbs[sid]), (px, py + 18))
            dr.text((px + 4, py + 2), sid, fill=(225, 244, 252))
        out = os.path.join(OUT_DIR, 'upgraded_13_species_after.png')
        sh.save(out)
        print('Saved:', out)


if __name__ == '__main__':
    main()
