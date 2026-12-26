"""
Isolated game-3d-pbr single-prop test: great_white_shark (Carcharodon carcharias).
Does NOT modify PBR_Hero1.glb, Assets.csv, PelagicBlue.glb, src/, or any live Studio asset.
Preserves:
  - Mesh name & rig naming: great_white_shark, Rig_great_white_shark, great_white_shark_Spine0..3
  - Root/pivot centering & unit-length envelope (~1.056 length, X=forward/+nose, Y=up, Z=lateral)
  - 4-bone linear spine skinning weights compatible with FishModelService.luau
  - Collision/ownership untouched (non-colliding visual MeshPart driven by server-owned hitbox)

Outputs (all inside MarineArt/individual_test/):
  - great_white_shark_individual.glb       (standalone GLB, 1 mesh, 1 material, embedded PBR maps)
  - great_white_shark_Color.png            (1024x1024 sRGB ColorMap)
  - great_white_shark_Normal_OpenGL.png    (1024x1024 tangent-space OpenGL Y+ NormalMap)
  - great_white_shark_Roughness.png        (1024x1024 grayscale RoughnessMap)
  - great_white_shark_Metalness.png        (1024x1024 grayscale MetalnessMap - organic = 0)
  - great_white_shark_ORM.png              (1024x1024 glTF packed AO/Rough/Metal)
  - great_white_shark_matched_views.png    (matched-camera per-pixel diagnostic grid)
"""
import io, json, math, os, struct, zlib
import numpy as np
from math import cos, pi, sin
from PIL import Image, ImageDraw

OUT_DIR = os.path.dirname(os.path.abspath(__file__))
MARINE_DIR = os.path.dirname(OUT_DIR)
A = np.array


def encode_png_rgb(arr):
    def chunk(k, v):
        return struct.pack('>I', len(v)) + k + v + struct.pack('>I', zlib.crc32(k + v) & 0xFFFFFFFF)
    h, w, _ = arr.shape
    raw = b''.join(b'\0' + arr[r].tobytes() for r in range(h))
    return (
        b'\x89PNG\r\n\x1a\n'
        + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0))
        + chunk(b'IDAT', zlib.compress(raw, level=6))
        + chunk(b'IEND', b'')
    )


def save_gray_png(arr, path):
    Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode='L').save(path)


def smooth(a, steps):
    a = A(a, float)
    b = np.vstack((a[0], a, a[-1]))
    rows = []
    for j in range(len(a) - 1):
        p, q, r, s = b[j:j + 4]
        for k in range(steps):
            t = k / steps
            rows.append(q + 0.5 * t * (r - p + t * (2 * p - 5 * q + 4 * r - s + t * (-p + 3 * q - 3 * r + s))))
    return A(rows + [a[-1]])


def build_great_white_mesh():
    """
    Real Carcharodon carcharias proportions (heavier, deeper torpedo fuselage than blue_shark,
    conical-blunt snout, tall upright slightly curved dorsal, pronounced lateral caudal keel,
    broad sub-equal lunate crescent tail, deep orbit recess, high-res 48-seg body).
    """
    pts, uvs, faces = [], [], []

    def rings(grid, flip_winding=False):
        st = len(pts)
        n = len(grid[0])
        for i, row in enumerate(grid):
            for j, (p, u, v) in enumerate(row):
                pts.append(p)
                uvs.append([u / 1024.0, v / 1024.0])
                if i:
                    a = st + (i - 1) * n + j
                    b = st + (i - 1) * n + (j + 1) % n
                    if flip_winding:
                        faces.extend([(a, a + n, b), (b, a + n, b + n)])
                    else:
                        faces.extend([(a, b, a + n), (b, b + n, a + n)])
        # End caps
        last = st + (len(grid) - 1) * n
        for j in range(1, n - 1):
            if flip_winding:
                faces.extend([(st, st + j, st + j + 1), (last, last + j + 1, last + j)])
            else:
                faces.extend([(st, st + j + 1, st + j), (last, last + j, last + j + 1)])

    # Station: [x, y_center, dorsal_h, ventral_d, half_beam]
    # Robust Great White barrel chest peaking ~x=0.10-0.18, thicker caudal peduncle + keel
    rows = smooth([
        [-0.395,  0.008, 0.004, 0.004, 0.004],
        [-0.365,  0.006, 0.018, 0.017, 0.022],  # pre-caudal wide keel flare
        [-0.320,  0.003, 0.024, 0.023, 0.032],  # strong Great White lateral caudal keel
        [-0.255,  0.000, 0.038, 0.036, 0.042],
        [-0.175, -0.002, 0.058, 0.055, 0.055],
        [-0.075, -0.002, 0.078, 0.076, 0.069],
        [ 0.035,  0.000, 0.092, 0.090, 0.082],
        [ 0.135,  0.002, 0.096, 0.092, 0.086],  # deep barrel shoulder
        [ 0.220,  0.004, 0.088, 0.084, 0.082],
        [ 0.295,  0.006, 0.076, 0.072, 0.074],
        [ 0.355,  0.008, 0.062, 0.056, 0.064],
        [ 0.405,  0.010, 0.050, 0.042, 0.054],
        [ 0.445,  0.010, 0.040, 0.031, 0.044],
        [ 0.478,  0.010, 0.028, 0.021, 0.032],
        [ 0.498,  0.010, 0.016, 0.012, 0.019],
        [ 0.506,  0.009, 0.005, 0.004, 0.007],  # authentic blunt conical Great White snout
    ], 4)

    n_rad = 48
    grid = []
    for x, y, h, d, w in rows:
        row = []
        for j in range(n_rad):
            a = 2 * pi * j / n_rad
            u = cos(a)  # +1 dorsal, -1 ventral
            v = sin(a)  # +1 right, -1 left
            yy = y + u * (h if u >= 0 else d)
            # Subtle lateral keel ridge near tail stock, flatter jaw underside, orbit recess
            keel_amp = 0.24 * math.exp(-((x + 0.32) / 0.075) ** 2)
            zz = w * v * (1.0 + (0.04 + keel_amp) * math.exp(-((u - 0.0) / 0.22) ** 2))
            # Soft eye socket recess around x=0.385, y=0.024
            zz *= 1.0 - 0.07 * math.exp(-((x - 0.385) / 0.020) ** 2 - ((yy - 0.024) / 0.019) ** 2)
            # Subtle recessed ventral mouth contour under overhanging snout
            if x > 0.31 and u < -0.15:
                yy += 0.0065 * math.exp(-((x - 0.395) / 0.032) ** 2) * (-u)
            # UVs mapped smoothly into body region: u in [16..1008], v in [16..492] (top-down row coords)
            uu = 16.0 + (x + 0.395) / 0.901 * 992.0
            vv = 16.0 + (min(j, n_rad - j) / (n_rad / 2.0)) * 476.0
            row.append(((x, yy, zz), uu, vv))
        grid.append(row)
    rings(grid)

    def foil(stations, kind, sgn, mode=0):
        fg = []
        r = smooth(stations, 3)
        for k, (span, lead, trail, y, th) in enumerate(r):
            row = []
            t = k / max(1, len(r) - 1)
            for j in range(18):
                ang = 2 * pi * j / 18
                u = cos(ang)
                v = sin(ang)
                x = (lead + trail) * 0.5 + max(0.0005, lead - trail) * u * 0.5
                z = th * v * (1.0 + 0.28 * u)
                if kind == 'side':
                    p = (x, y + sgn * z, sgn * span)
                else:
                    p = (x, sgn * span, y - sgn * z)
                uu = 16.0 + (0.5 + 0.5 * u) * 992.0
                # Pectoral underside gets lighter band at v in [730..804]
                vv = 520.0 + min(1.0, t) * 194.0 + (78.0 if mode and v * sgn < 0 else 0.0)
                row.append((p, uu, vv))
            fg.append(row)
        rings(fg)

    # Tall upright triangular Great White first dorsal fin (iconic silhouette!)
    foil([
        (0.072,  0.145, -0.025, 0.0, 0.014),
        (0.095,  0.132, -0.022, 0.0, 0.012),
        (0.125,  0.106, -0.015, 0.0, 0.010),
        (0.165,  0.072, -0.012, 0.0, 0.0075),
        (0.205,  0.036, -0.016, 0.0, 0.0045),
        (0.232,  0.004, -0.020, 0.0, 0.0018),
        (0.242, -0.012, -0.022, 0.0, 0.0004),
    ], 'vertical', 1)
    # Small second dorsal & anal fin
    foil([
        (0.016, -0.220, -0.275, 0.0, 0.005),
        (0.038, -0.238, -0.268, 0.0, 0.0032),
        (0.056, -0.260, -0.266, 0.0, 0.0005),
    ], 'vertical', 1)
    foil([
        (0.016, -0.235, -0.285, 0.0, 0.005),
        (0.036, -0.252, -0.278, 0.0, 0.0030),
        (0.052, -0.272, -0.276, 0.0, 0.0005),
    ], 'vertical', -1)
    # Powerful lunate crescent Great White caudal fin (upper & lower lobes much closer in length than blue shark!)
    foil([
        (-0.002, -0.340, -0.425, 0.0, 0.011),
        ( 0.028, -0.352, -0.422, 0.0, 0.012),
        ( 0.068, -0.382, -0.440, 0.0, 0.010),
        ( 0.115, -0.422, -0.466, 0.0, 0.007),
        ( 0.162, -0.468, -0.494, 0.0, 0.004),
        ( 0.198, -0.506, -0.518, 0.0, 0.0018),
        ( 0.212, -0.522, -0.526, 0.0, 0.0004),
    ], 'vertical', 1)
    foil([
        (-0.004, -0.345, -0.422, 0.0, 0.010),
        ( 0.026, -0.358, -0.420, 0.0, 0.011),
        ( 0.064, -0.386, -0.436, 0.0, 0.008),
        ( 0.108, -0.424, -0.456, 0.0, 0.0055),
        ( 0.148, -0.464, -0.478, 0.0, 0.0028),
        ( 0.168, -0.486, -0.492, 0.0, 0.0004),
    ], 'vertical', -1)

    for s in (-1, 1):
        # Broad curved falcate pectoral fins (slightly shorter/broader than blue_shark!)
        foil([
            (0.055, 0.258, 0.105, -0.028, 0.014),
            (0.095, 0.236, 0.112, -0.036, 0.012),
            (0.140, 0.198, 0.092, -0.052, 0.009),
            (0.190, 0.148, 0.064, -0.070, 0.006),
            (0.232, 0.092, 0.038, -0.082, 0.0034),
            (0.262, 0.044, 0.018, -0.084, 0.0016),
            (0.278, 0.014, 0.008, -0.080, 0.0004),
        ], 'side', s, mode=1)
        # Pelvic fins
        foil([
            (0.018, -0.075, -0.162, -0.048, 0.008),
            (0.046, -0.098, -0.158, -0.060, 0.006),
            (0.076, -0.132, -0.168, -0.072, 0.0035),
            (0.094, -0.162, -0.168, -0.076, 0.0005),
        ], 'side', s)

        # Glossy obsidian-dark Great White eye dome seated flush in orbital recess (guaranteed outward winding!)
        eye_center = A([0.386, 0.024, s * 0.053], float)
        st = len(pts)
        lat, lon = 10, 20
        for i in range(lat + 1):
            a = pi * i / lat
            for j in range(lon):
                q = 2 * pi * j / lon
                u = -cos(a)
                v = sin(a) * cos(q)
                h = sin(a) * sin(q)
                px = 0.386 + u * 0.0145
                py = 0.024 + v * 0.0135
                pz = s * (0.0545 + h * 0.0072 - u * 0.0025)
                pts.append((px, py, pz))
                uvs.append([(160.0 + u * 88.0) / 1024.0, (910.0 - v * 88.0) / 1024.0])
        for i in range(lat):
            for j in range(lon):
                nj = (j + 1) % lon
                a0 = st + i * lon + j
                b0 = st + (i + 1) * lon + j
                c0 = st + (i + 1) * lon + nj
                d0 = st + i * lon + nj
                for t0, t1, t2 in ((a0, b0, c0), (a0, c0, d0)):
                    p0, p1, p2 = A(pts[t0]), A(pts[t1]), A(pts[t2])
                    fn = np.cross(p1 - p0, p2 - p0)
                    cen = (p0 + p1 + p2) / 3.0
                    if float(np.dot(fn, cen - eye_center)) < 0.0:
                        faces.append((t0, t2, t1))
                    else:
                        faces.append((t0, t1, t2))

    pts = A(pts, dtype=float)
    uvs = np.clip(A(uvs, dtype=float), 0.0, 1.0)
    faces = A(faces, dtype=int)
    pts -= 0.5 * (pts.min(0) + pts.max(0))

    # Drop degenerate triangles
    a, b, c = pts[faces].transpose(1, 0, 2)
    valid = np.linalg.norm(np.cross(b - a, c - a), axis=1) > 1e-10
    faces = faces[valid]

    # Smooth vertex normals
    n = np.zeros_like(pts, dtype=float)
    a, b, c = pts[faces].transpose(1, 0, 2)
    fn = np.cross(b - a, c - a)
    for i in range(3):
        np.add.at(n, faces[:, i], fn)
    n /= np.maximum(1e-10, np.linalg.norm(n, axis=1, keepdims=True))
    return pts, n, uvs, faces


def bake_great_white_pbr():
    """
    Dedicated 1024x1024 PBR texture set for great_white_shark.
    Includes sharp jagged countershading boundary (classic Carcharodon carcharias!),
    5 crisp sculpted gill slits, recessed mouth + serrated white teeth glimpse,
    subtle black pectoral axillary spot, dermal denticles, scars, sensory ampullae pores,
    glossy obsidian eye with subtle bronze iris ring & dual glint.
    """
    S = 1024
    rng = np.random.default_rng(2026)
    y, x = np.mgrid[0:S, 0:S].astype(float)
    grain = rng.normal(size=(S, S))

    def noise(step):
        g = rng.normal(size=(S // step + 3, S // step + 3))
        ix = (x / step).astype(int)
        iy = (y / step).astype(int)
        fx = x / step - ix
        fy = y / step - iy
        fx = fx * fx * (3 - 2 * fx)
        fy = fy * fy * (3 - 2 * fy)
        return (g[iy, ix] * (1 - fx) + g[iy, ix + 1] * fx) * (1 - fy) + (g[iy + 1, ix] * (1 - fx) + g[iy + 1, ix + 1] * fx) * fy

    cloud = noise(48) * 0.50 + noise(20) * 0.30 + noise(8) * 0.20

    def rgb(h):
        return A(list(bytes.fromhex(h)), float)

    def grad(t, stops):
        xs = [a for a, _ in stops]
        return np.stack([np.interp(t, xs, [rgb(b)[k] for _, b in stops]) for k in range(3)], axis=-1)

    def mask(t, w):
        return np.exp(-(t / w) ** 2)

    # Body coordinates matching UV mapping above
    X = (x - 16.0) / 992.0 * 0.901 - 0.395
    V = (y - 16.0) / 476.0  # 0=dorsal top, 1=ventral belly

    # Iconic sharp, slightly jagged Great White countershading line!
    jagged = 0.022 * np.sin(X * 26.0) + 0.016 * np.sin(X * 59.0 + 0.8) + 0.020 * cloud
    border = 0.575 + jagged + 0.055 * mask(X - 0.38, 0.13) - 0.045 * mask(X - 0.22, 0.08)
    T = np.clip((V - border) * 14.0 + 0.5, 0.0, 1.0)
    dorsal = grad(np.clip(V / 0.65, 0, 1), [(0.0, '2A343E'), (0.35, '46525C'), (0.72, '5C6870'), (1.0, '6C777E')])
    ventral = grad(np.clip((V - 0.52) / 0.48, 0, 1), [(0.0, 'E8E9E3'), (0.45, 'F3F3EE'), (1.0, 'E2E4DE')])
    body = dorsal * (1.0 - T[:, :, None]) + ventral * T[:, :, None]

    # Subtle micro-denticle height relief (fine shark skin, NOT blocky noise!)
    dent = np.sin((x + y * 0.55) * 1.4) * np.sin((x - y * 0.55) * 1.4) * 0.45
    h = dent + grain * 0.55 + cloud * 1.2
    light = cloud * 7.5 + grain * 2.4

    # Lateral line
    ll_v = 0.46 + 0.016 * np.sin(X * 10.0)
    ll = mask(V - ll_v, 0.0028) * (X < 0.22)
    light += ll * 9.0
    h += ll * 2.0

    # 5 crisp, deeply recessed Great White gill slits with raised anterior lip highlight
    for j in range(5):
        u_g = (V - 0.475) / (0.145 - 0.006 * j)
        gx = 0.232 + j * 0.016 + 0.006 * u_g * u_g - 0.002 * u_g
        fade = np.clip((1.0 - u_g * u_g) * 3.2, 0.0, 1.0)
        slit = mask(X - gx, 0.0018) * fade
        lip = mask(X - (gx + 0.0038), 0.0026) * fade
        light -= slit * 115.0 + mask(X - gx, 0.0055) * fade * 32.0
        light += lip * 24.0
        h -= slit * 28.0
        h += lip * 4.5

    # Classic dark axillary spot behind pectoral base
    spot = mask(X - 0.145, 0.018) * mask(V - 0.625, 0.030)
    body = body * (1.0 - spot[:, :, None] * 0.72) + rgb('1B2228')[None, None, :] * (spot[:, :, None] * 0.72)

    # Crescent mouth arch + dark gape + hint of white serrated triangular teeth!
    mouth_x = 0.340 + 0.095 * (1.0 - np.exp(-6.2 * np.maximum(V - 0.64, 0.0)))
    m_fade = np.clip((V - 0.635) * 44.0, 0.0, 1.0)
    gape = mask(X - mouth_x, 0.0046) * m_fade
    body = body * (1.0 - gape[:, :, None] * 0.90) + rgb('24181C')[None, None, :] * (gape[:, :, None] * 0.90)
    h -= gape * 26.0
    # Upper triangular tooth highlights peeking along the mouth lip
    tooth_wave = np.maximum(0.0, np.sin((V - 0.64) * 280.0)) ** 3
    tooth_band = mask(X - (mouth_x + 0.0025), 0.0022) * m_fade * (V < 0.88) * tooth_wave
    body = body * (1.0 - tooth_band[:, :, None] * 0.92) + rgb('F6F5EE')[None, None, :] * (tooth_band[:, :, None] * 0.92)

    # Nostril slit + orbit shadow + subtle brow ridge
    nostril = mask(X - 0.456, 0.0045) * mask(V - 0.67, 0.020)
    light -= nostril * 125.0
    h -= nostril * 14.0
    orbit = mask(X - 0.386, 0.018) * mask(V - 0.435, 0.088)
    light -= orbit * 40.0
    brow = mask(X - 0.386, 0.018) * mask(V - 0.355, 0.020)
    light += brow * 18.0
    h += brow * 3.5

    # Ampullae of Lorenzini sensory pores on snout
    for _ in range(95):
        cx = int(rng.uniform(865, 995))
        cy = int(rng.uniform(195, 420))
        light[cy:cy + 2, cx:cx + 2] -= rng.uniform(18, 48)
        h[cy:cy + 2, cx:cx + 2] -= 3.0

    # Subtle authentic Great White seal-bite/healed scars along flanks
    for _ in range(14):
        cx = int(rng.uniform(140, 660))
        cy = int(rng.uniform(90, 290))
        ln = int(rng.uniform(8, 30))
        for k in range(ln):
            ry = min(500, cy + k // 3)
            rx = min(1010, cx + k)
            light[ry, rx] += rng.uniform(10, 24)
            h[ry, rx] += 1.2

    base = body + light[:, :, None]
    # Satin shark skin roughness (0.58–0.69), non-metal (0)
    rough = 158.0 + cloud * 14.0 + grain * 4.5 + T * 8.0
    metal = np.zeros((S, S), dtype=float)

    # Fins region (y in [506..816]): slate-grey upper, dusky trailing edge, pale underside (y>=730)
    fin_mask = (y >= 506) & (y < 816)
    span = np.clip((y - 520.0) / 194.0, 0.0, 1.0)
    fc = grad(span, [(0.0, '56626B'), (0.35, '45515A'), (0.82, '2B353E'), (1.0, '1D252C')])
    under_mask = (y >= 730) & (y < 816)
    fc[under_mask] = grad(np.clip((y[under_mask] - 730.0) / 86.0, 0, 1), [(0.0, 'D8DCD8'), (0.65, 'CBD0CC'), (1.0, '1F2830')])
    fin_rays = np.sin(x * 0.55) * 2.2
    base[fin_mask] = fc[fin_mask] + (cloud[fin_mask] * 5.0 + grain[fin_mask] * 2.5 + fin_rays[fin_mask])[:, None]
    h[fin_mask] = fin_rays[fin_mask] * 0.5 + grain[fin_mask] * 0.4
    rough[fin_mask] = 152.0 + cloud[fin_mask] * 14.0

    # Eye region (y >= 816): deep iconic obsidian Great White eye with subtle sapphire-bronze ring & dual cornea glint
    eye_mask = y >= 816
    rad = np.sqrt(((x - 160.0) / 88.0) ** 2 + ((y - 910.0) / 88.0) ** 2)
    ang = np.arctan2(y - 910.0, x - 160.0)
    ec = grad(rad, [(0.0, '03060A'), (0.56, '050B14'), (0.62, '1C2E42'), (0.76, '2C3D4A'), (0.86, '0F1A24'), (1.0, '3D4B55')])
    ec += (mask(rad - 0.68, 0.08) * (np.sin(56 * ang) * 7.0 + grain * 3.0))[:, :, None]
    ec += (mask(x - 186.0, 14.0) * mask(y - 882.0, 9.0) * 215.0 + mask(x - 196.0, 5.0) * mask(y - 875.0, 5.0) * 85.0)[:, :, None]
    base[eye_mask] = ec[eye_mask]
    rough[eye_mask] = np.clip(32.0 + rad[eye_mask] * 35.0, 32.0, 110.0)  # glossy wet cornea!
    h[eye_mask] = 0.0

    # Normal map in OpenGL Y+ tangent space for glTF/Roblox SurfaceAppearance
    # Because row index increases DOWNWARD while V=0 is TOP in glTF (so row increases = +V),
    # flipping green sign (-dy) makes a bump's top slope point UP (+Y in OpenGL/Roblox)!
    dy, dx = np.gradient(h)
    strength = 0.075
    n_gl = np.stack([-dx * strength, -dy * strength, np.ones_like(dx)], 2)
    n_gl /= np.linalg.norm(n_gl, axis=2, keepdims=True)
    norm_u8 = np.clip((n_gl + 1.0) * 127.5, 0, 255).astype(np.uint8)

    base_u8 = np.clip(base, 0, 255).astype(np.uint8)
    rough_u8 = np.clip(rough, 0, 255).astype(np.uint8)
    metal_u8 = np.clip(metal, 0, 255).astype(np.uint8)
    orm_u8 = np.stack([np.full((S, S), 255, dtype=np.uint8), rough_u8, metal_u8], 2)
    return base_u8, norm_u8, rough_u8, metal_u8, orm_u8


def export_standalone_glb(sid, pts, normals, uvs, faces, base_u8, norm_u8, orm_u8, out_path):
    D = dict(
        asset={'version': '2.0'},
        scene=0,
        scenes=[{'nodes': []}],
        nodes=[],
        skins=[],
        meshes=[],
        materials=[],
        accessors=[],
        bufferViews=[],
        images=[],
        textures=[],
    )
    buf = bytearray()

    def view(data):
        while len(buf) % 4:
            buf.append(0)
        D['bufferViews'].append(dict(buffer=0, byteOffset=len(buf), byteLength=len(data)))
        buf.extend(data)
        return len(D['bufferViews']) - 1

    def acc(a, kind='VEC3', ctype=5126):
        a = A(a, dtype={5126: '<f4', 5123: '<u2'}[ctype])
        e = dict(bufferView=view(a.tobytes()), componentType=ctype, count=len(a), type=kind)
        if kind == 'VEC3':
            e.update(min=a.min(0).tolist(), max=a.max(0).tolist())
        D['accessors'].append(e)
        return len(D['accessors']) - 1

    def node(**kw):
        D['nodes'].append(kw)
        return len(D['nodes']) - 1

    for i, (tname, arr) in enumerate([
        (f'{sid}_Color', base_u8),
        (f'{sid}_Normal', norm_u8),
        (f'{sid}_ORM', orm_u8),
    ]):
        png_bytes = encode_png_rgb(arr)
        D['images'].append(dict(bufferView=view(png_bytes), mimeType='image/png', name=tname))
        D['textures'].append(dict(source=i))

    D['materials'].append(dict(
        name=f'{sid}_PBR',
        normalTexture={'index': 1, 'scale': 0.80},
        doubleSided=True,
        pbrMetallicRoughness=dict(
            baseColorTexture={'index': 0},
            metallicFactor=0.0,
            roughnessFactor=1.0,
            metallicRoughnessTexture={'index': 2},
        ),
    ))

    # Preserve exact 4-bone spine rig contract used by FishModelService.luau
    bones = [0.0, -0.145, -0.28, -0.398]
    joints = [node(name=f'{sid}_Spine{j}', translation=[x - (bones[j - 1] if j else 0.0), 0.0, 0.0]) for j, x in enumerate(bones)]
    for j in range(3):
        D['nodes'][joints[j]]['children'] = [joints[j + 1]]
    mat = np.tile(np.eye(4), (4, 1, 1))
    mat[:, 3, 0] = -A(bones)
    D['skins'].append(dict(joints=joints, inverseBindMatrices=acc(mat.reshape(4, 16), 'MAT4'), skeleton=joints[0]))

    t = np.interp(-pts[:, 0], -A(bones), np.arange(4))
    j = np.minimum(2, t.astype(int))
    z = np.zeros(len(j))

    attrs = dict(
        POSITION=acc(pts),
        NORMAL=acc(normals),
        TEXCOORD_0=acc(uvs, 'VEC2'),
        JOINTS_0=acc(np.column_stack((j, j + 1, z, z)), 'VEC4', 5123),
        WEIGHTS_0=acc(np.column_stack((1.0 - t + j, t - j, z, z)), 'VEC4'),
    )
    D['meshes'].append(dict(
        name=sid,
        primitives=[dict(attributes=attrs, indices=acc(faces.ravel(), 'SCALAR', 5123), material=0)],
    ))
    mesh_node = node(name=sid, mesh=0, skin=0)
    D['scenes'][0]['nodes'].append(node(name=f'Rig_{sid}', children=[mesh_node, joints[0]], translation=[0, 0, 0]))

    while len(buf) % 4:
        buf.append(0)
    D['buffers'] = [dict(byteLength=len(buf))]
    meta = json.dumps(D, separators=(',', ':')).encode()
    meta += b' ' * (-len(meta) % 4)
    with open(out_path, 'wb') as f:
        f.write(struct.pack('<4sIIII', b'glTF', 2, 28 + len(meta) + len(buf), len(meta), 0x4E4F534A))
        f.write(meta)
        f.write(struct.pack('<II', len(buf), 0x004E4942))
        f.write(buf)
    return os.path.getsize(out_path)


def load_glb_mesh(path, mesh_name):
    b = open(path, 'rb').read()
    jlen = struct.unpack_from('<I', b, 12)[0]
    D = json.loads(b[20:20 + jlen])
    bo = 20 + jlen + 8

    def acc(i):
        a = D['accessors'][i]
        bv = D['bufferViews'][a['bufferView']]
        dt = {5126: np.float32, 5123: np.uint16}[a['componentType']]
        k = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}[a['type']]
        arr = np.frombuffer(b, dtype=dt, count=a['count'] * k, offset=bo + bv['byteOffset'])
        return arr.reshape(a['count'], k) if k > 1 else arr

    imgs = []
    for im in D.get('images', []):
        bv = D['bufferViews'][im['bufferView']]
        imgs.append(np.asarray(Image.open(io.BytesIO(b[bo + bv['byteOffset']:bo + bv['byteOffset'] + bv['byteLength']])).convert('RGB'), dtype=np.float32))

    for m in D['meshes']:
        if m['name'] == mesh_name:
            q = m['primitives'][0]
            v = acc(q['attributes']['POSITION']).astype(float)
            n = acc(q['attributes']['NORMAL']).astype(float)
            uv = acc(q['attributes']['TEXCOORD_0']).astype(float)
            f = acc(q['indices']).reshape(-1, 3)
            return v, n, uv, f, imgs
    raise KeyError(mesh_name)


def raster_pbr(v, n, uv, f, base_img, rough_img=None, clay=None,
               yaw=0.0, pitch=0.0, light_dir=(0.35, 0.55, 0.75), W=480, H=280,
               bg=(22, 52, 74), matte_override=None):
    """True per-pixel barycentric UV + smooth normal + Blinn-Phong roughness rasterizer."""
    cy, sy = cos(yaw), sin(yaw)
    cp, sp = cos(pitch), sin(pitch)
    Ry = A([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Rx = A([[1, 0, 0], [0, cp, -sp], [0, sp, cp]])
    R = Rx @ Ry

    vr = v @ R.T
    nr = n @ R.T
    # Fit uniformly into viewport
    span_x = np.ptp(vr[:, 0])
    span_y = np.ptp(vr[:, 1])
    scale = min((W * 0.88) / max(1e-5, span_x), (H * 0.82) / max(1e-5, span_y))
    cx = 0.5 * (vr[:, 0].min() + vr[:, 0].max())
    cy_c = 0.5 * (vr[:, 1].min() + vr[:, 1].max())

    sx = (vr[:, 0] - cx) * scale + W * 0.5
    sy_scr = -(vr[:, 1] - cy_c) * scale + H * 0.5
    sz = vr[:, 2]

    img = np.full((H, W, 3), bg, dtype=np.float32)
    zbuf = np.full((H, W), -1e9, dtype=np.float32)

    ld = A(light_dir, dtype=float)
    ld /= np.linalg.norm(ld)
    view_d = A([0.0, 0.0, 1.0])
    half_v = ld + view_d
    half_v /= np.linalg.norm(half_v)

    th, tw = base_img.shape[:2]
    for tri in f:
        i0, i1, i2 = tri
        x0, y0, z0 = sx[i0], sy_scr[i0], sz[i0]
        x1, y1, z1 = sx[i1], sy_scr[i1], sz[i1]
        x2, y2, z2 = sx[i2], sy_scr[i2], sz[i2]
        denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
        if abs(denom) < 1e-6:
            continue
        minx = max(0, int(math.floor(min(x0, x1, x2))))
        maxx = min(W - 1, int(math.ceil(max(x0, x1, x2))))
        miny = max(0, int(math.floor(min(y0, y1, y2))))
        maxy = min(H - 1, int(math.ceil(max(y0, y1, y2))))
        if minx > maxx or miny > maxy:
            continue
        px, py = np.meshgrid(np.arange(minx, maxx + 1, dtype=np.float32), np.arange(miny, maxy + 1, dtype=np.float32))
        w0 = ((y1 - y2) * (px - x2) + (x2 - x1) * (py - y2)) / denom
        w1 = ((y2 - y0) * (px - x2) + (x0 - x2) * (py - y2)) / denom
        w2 = 1.0 - w0 - w1
        inside = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
        if not inside.any():
            continue
        z = w0 * z0 + w1 * z1 + w2 * z2
        sub_z = zbuf[miny:maxy + 1, minx:maxx + 1]
        hit = inside & (z > sub_z)
        if not hit.any():
            continue
        sub_z[hit] = z[hit]

        w0h, w1h, w2h = w0[hit], w1[hit], w2[hit]
        # Smooth interpolated normal (double-sided for thin caps)
        nn = w0h[:, None] * nr[i0] + w1h[:, None] * nr[i1] + w2h[:, None] * nr[i2]
        nn /= np.maximum(1e-8, np.linalg.norm(nn, axis=1, keepdims=True))
        # Flip toward camera if back-facing
        flip = (nn[:, 2] < 0)[:, None]
        nn = np.where(flip, -nn, nn)

        diff = np.clip(nn @ ld, 0.0, 1.0)
        ndh = np.clip(nn @ half_v, 0.0, 1.0)

        if clay is not None:
            albedo = np.broadcast_to(A(clay, dtype=np.float32), (len(w0h), 3))
            r_val = np.full(len(w0h), 0.72, dtype=np.float32)
        else:
            uu = w0h * uv[i0, 0] + w1h * uv[i1, 0] + w2h * uv[i2, 0]
            vv = w0h * uv[i0, 1] + w1h * uv[i1, 1] + w2h * uv[i2, 1]
            iu = np.clip((uu * (tw - 1)).astype(int), 0, tw - 1)
            iv = np.clip((vv * (th - 1)).astype(int), 0, th - 1)
            albedo = base_img[iv, iu]
            if matte_override is not None:
                r_val = np.full(len(w0h), matte_override, dtype=np.float32)
            elif rough_img is not None:
                r_val = np.clip(rough_img[iv, iu, 1] / 255.0, 0.08, 0.98)
            else:
                r_val = np.full(len(w0h), 0.65, dtype=np.float32)

        shin = np.clip(2.0 / (r_val ** 2) - 2.0, 2.0, 96.0)
        spec_strength = (1.0 - r_val) * 0.65
        spec = (ndh ** shin) * spec_strength * 255.0
        # Gentle sky/water hemi ambient + neutral key light
        hemi = 0.28 + 0.14 * np.clip(nn[:, 1], -1.0, 1.0)
        col = albedo * (hemi[:, None] + 0.78 * diff[:, None]) + spec[:, None]
        sub_img = img[miny:maxy + 1, minx:maxx + 1]
        sub_img[hit] = np.clip(col, 0, 255)

    return img.astype(np.uint8)


def main():
    pts, normals, uvs, faces = build_great_white_mesh()
    base_u8, norm_u8, rough_u8, metal_u8, orm_u8 = bake_great_white_pbr()

    # Save separated PBR maps ready for Roblox SurfaceAppearance
    Image.fromarray(base_u8).save(os.path.join(OUT_DIR, 'great_white_shark_Color.png'))
    Image.fromarray(norm_u8).save(os.path.join(OUT_DIR, 'great_white_shark_Normal_OpenGL.png'))
    save_gray_png(rough_u8, os.path.join(OUT_DIR, 'great_white_shark_Roughness.png'))
    save_gray_png(metal_u8, os.path.join(OUT_DIR, 'great_white_shark_Metalness.png'))
    Image.fromarray(orm_u8).save(os.path.join(OUT_DIR, 'great_white_shark_ORM.png'))

    glb_path = os.path.join(OUT_DIR, 'great_white_shark_individual.glb')
    sz = export_standalone_glb('great_white_shark', pts, normals, uvs, faces, base_u8, norm_u8, orm_u8, glb_path)
    print(f"Wrote {glb_path}: {sz:,} bytes | tris={len(faces)} | size={np.round(np.ptp(pts, axis=0), 4)} | verts={len(pts)}")

    # Load BEFORE (from PBR_Hero1.glb) for exact matched-view comparison
    b_v, b_n, b_uv, b_f, b_imgs = load_glb_mesh(os.path.join(MARINE_DIR, 'pbr_batches', 'PBR_Hero1.glb'), 'great_white_shark')
    b_base, _, b_orm = b_imgs
    print(f"Loaded BEFORE great_white_shark from PBR_Hero1.glb: tris={len(b_f)} | size={np.round(np.ptp(b_v, axis=0), 4)} | shared atlas images={len(b_imgs)}")

    # Build 3x4 matched-view diagnostic sheet
    CW, CH = 460, 260
    panels = [
        # Row 1: Silhouette isolation (neutral clay, matched cameras & light)
        ("BEFORE · Clay Side (PBR_Hero1)", raster_pbr(b_v, b_n, b_uv, b_f, b_base, clay=(178, 186, 192), yaw=0.0, pitch=0.06, W=CW, H=CH)),
        ("AFTER · Clay Side (Individual)", raster_pbr(pts, normals, uvs, faces, base_u8, clay=(178, 186, 192), yaw=0.0, pitch=0.06, W=CW, H=CH)),
        ("BEFORE · Clay 3/4 Front", raster_pbr(b_v, b_n, b_uv, b_f, b_base, clay=(178, 186, 192), yaw=-0.55, pitch=0.14, W=CW, H=CH)),
        ("AFTER · Clay 3/4 Front", raster_pbr(pts, normals, uvs, faces, base_u8, clay=(178, 186, 192), yaw=-0.55, pitch=0.14, W=CW, H=CH)),
        # Row 2: Material isolation (per-pixel UV, same neutral light)
        ("BEFORE · Atlas PBR Side (512px tile)", raster_pbr(b_v, b_n, b_uv, b_f, b_base, b_orm, yaw=0.0, pitch=0.06, W=CW, H=CH)),
        ("AFTER · Individual 1024 PBR Side", raster_pbr(pts, normals, uvs, faces, base_u8.astype(np.float32), orm_u8.astype(np.float32), yaw=0.0, pitch=0.06, W=CW, H=CH)),
        ("BEFORE · Atlas PBR 3/4 Front", raster_pbr(b_v, b_n, b_uv, b_f, b_base, b_orm, yaw=-0.55, pitch=0.14, W=CW, H=CH)),
        ("AFTER · Individual 1024 PBR 3/4 Front", raster_pbr(pts, normals, uvs, faces, base_u8.astype(np.float32), orm_u8.astype(np.float32), yaw=-0.55, pitch=0.14, W=CW, H=CH)),
        # Row 3: Lighting & Roughness isolation (AFTER only, matched angles)
        ("AFTER · Light LEFT (-X, +Y, +Z)", raster_pbr(pts, normals, uvs, faces, base_u8.astype(np.float32), orm_u8.astype(np.float32), yaw=-0.32, pitch=0.10, light_dir=(-0.82, 0.35, 0.45), W=CW, H=CH)),
        ("AFTER · Light RIGHT (+X, +Y, +Z)", raster_pbr(pts, normals, uvs, faces, base_u8.astype(np.float32), orm_u8.astype(np.float32), yaw=-0.32, pitch=0.10, light_dir=(0.82, 0.35, 0.45), W=CW, H=CH)),
        ("AFTER · Matte Roughness Override (0.90)", raster_pbr(pts, normals, uvs, faces, base_u8.astype(np.float32), orm_u8.astype(np.float32), yaw=-0.32, pitch=0.10, matte_override=0.90, W=CW, H=CH)),
        ("AFTER · Texture Map (1024x1024 Color)", np.asarray(Image.fromarray(base_u8).resize((CH, CH), Image.Resampling.BILINEAR))),
    ]

    pad = 12
    header = 54
    sheet = Image.new('RGB', (4 * CW + 5 * pad, header + 3 * (CH + 24) + 4 * pad), (10, 24, 38))
    draw = ImageDraw.Draw(sheet)
    draw.text((pad, 16), "game-3d-pbr Matched-View Test: great_white_shark (Isolated Individual GLB + 1024 PBR vs PBR_Hero1 Atlas)", fill=(180, 236, 255))

    for idx, (label, arr) in enumerate(panels):
        col_i = idx % 4
        row_i = idx // 4
        px = pad + col_i * (CW + pad)
        py = header + pad + row_i * (CH + 24 + pad)
        im = Image.fromarray(arr)
        if im.width < CW:
            canvas = Image.new('RGB', (CW, CH), (14, 34, 52))
            canvas.paste(im, ((CW - im.width) // 2, 0))
            im = canvas
        sheet.paste(im, (px, py + 20))
        draw.text((px + 4, py + 2), label, fill=(225, 242, 250))

    sheet_path = os.path.join(OUT_DIR, 'great_white_shark_matched_views.png')
    sheet.save(sheet_path)
    print(f"Wrote {sheet_path} ({sheet.size[0]}x{sheet.size[1]})")


if __name__ == '__main__':
    main()
