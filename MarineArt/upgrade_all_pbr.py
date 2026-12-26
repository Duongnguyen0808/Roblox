import json, math, os, random, struct, sys, zlib
import numpy as np
from math import cos, pi, sin, sqrt

os.chdir(os.path.dirname(os.path.abspath(__file__)))
import marine as M
import fix_species as FX
import hero_anatomy as HA

ids = json.load(open('ids.json'))
A = np.array

HERO_IDS = [
    'blue_whale', 'orca', 'great_white_shark', 'megalodon',
    'mosasaurus', 'leviathan', 'kraken_giant_octopus', 'giant_sea_serpent',
    'abyssal_sea_dragon', 'whale_shark', 'hammerhead_shark', 'tiger_shark',
]

def species_family(sid):
  s = sid.lower()
  if any(k in s for k in ('shark', 'megalodon', 'sawfish')):
    if 'frilled' in s:
      return 'reptile'
    return 'shark'
  if any(k in s for k in ('whale', 'orca', 'narwhal', 'beluga', 'dugong')):
    return 'whale'
  if any(k in s for k in ('anchovy', 'sardine', 'herring', 'mullet', 'sprat', 'capelin', 'mackerel', 'tuna', 'barracuda', 'swordfish', 'sailfish', 'marlin', 'oarfish', 'sand_lance')):
    return 'silver'
  if any(k in s for k in ('ray', 'manta', 'turtle')):
    return 'ray'
  if any(k in s for k in ('jelly', 'man_o_war', 'siphonophore')):
    return 'jelly'
  if any(k in s for k in ('squid', 'octopus', 'cuttlefish', 'kraken')):
    return 'ceph'
  if any(k in s for k in ('crab', 'lobster', 'shrimp', 'krill', 'isopod')):
    return 'crust'
  if any(k in s for k in ('urchin', 'sand_dollar', 'starfish', 'mussel', 'oyster', 'cockle', 'scallop', 'snail', 'limpet', 'barnacle', 'coral', 'nautilus', 'ammonite', 'feather_star', 'basket_star')):
    return 'shell'
  if any(k in s for k in ('eel', 'serpent', 'leviathan', 'mosasaurus', 'pliosaurus', 'ichthyosaurus', 'basilosaurus', 'kronosaurus', 'dunkleosteus', 'dragonfish', 'sea_dragon')):
    return 'reptile'
  if any(k in s for k in ('cucumber', 'seahorse', 'anemone', 'sea_pen', 'slug', 'nudibranch', 'sea_hare')):
    return 'soft'
  return 'reef'


def encode_png(arr):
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


def catmull_rom(rows, steps):
  if len(rows) < 3 or steps <= 1:
    return A(rows, float)
  a = A(rows, float)
  b = np.vstack((a[0], a, a[-1]))
  out = []
  for j in range(len(a) - 1):
    p, q, r, s = b[j:j + 4]
    for k in range(steps):
      t = k / steps
      out.append(q + 0.5 * t * (r - p + t * (2 * p - 5 * q + 4 * r - s + t * (-p + 3 * q - 3 * r + s))))
  out.append(a[-1])
  return A(out, float)


def norm_rows(v):
  return v / np.maximum(1e-10, np.linalg.norm(v, axis=1, keepdims=True))


# Intercepted geometry collector so every marine.py species builder produces smooth UVs + part types
class SpeciesCollector:
  def __init__(self, sid):
    self.sid = sid
    self.pts = []
    self.colors = []
    self.uvs = []      # local [0, 1] x [0, 1] inside this species' tile
    self.kinds = []    # 0=body (ONLY main loft!), 1=fin, 2=eye, 3=detail/tube/secondary ball
    self.faces = []
    self.eye_counter = 0
    self.main_body_done = False

  def add(self, p, c, uv=(0.5, 0.5), kind=0):
    self.pts.append(p)
    self.colors.append(M.rgb(c) if isinstance(c, str) else A(c, float))
    self.uvs.append(uv)
    self.kinds.append(kind)

  def loft(self, rows, c, n=20, kind=0, smooth_steps=1):
    if smooth_steps > 1 and len(rows) >= 4:
      rows = catmull_rom(rows, smooth_steps)
    nr = min(32, max(n, 24 if kind == 0 else n))
    start = len(self.pts)
    n_rows = len(rows)
    for i, (x, y, z, h, w) in enumerate(rows):
      u = i / max(1, n_rows - 1)
      for j in range(nr):
        a = 2 * pi * j / nr
        v = min(j, nr - j) / (nr / 2)
        col = c(x, cos(a), sin(a)) if callable(c) else c
        self.add((x, y + h * cos(a), z + w * sin(a)), col, (u, v), kind)
        if i:
          u0 = start + i * nr + j
          v0 = start + i * nr + (j + 1) % nr
          self.faces.extend([(u0 - nr, v0 - nr, u0), (v0 - nr, v0, u0)])
    for i in range(1, nr - 1):
      last = start + (n_rows - 1) * nr
      self.faces.extend([(start, start + i + 1, start + i), (last, last + i, last + i + 1)])

  def ball(self, p, r, c, n=12, k=8):
    x, y, z = p
    u, v, w = r
    # Eye balls -> kind=2; secondary spots/patches/organs after main body -> kind=3 (swatch strip!)
    if self.eye_counter > 0:
      kind = 2
    elif self.main_body_done:
      kind = 3
    else:
      kind = 0
    rows = [
        (x - u * cos(pi * j / k), y, z, v * max(0.002, sin(pi * j / k)), w * max(0.002, sin(pi * j / k)))
        for j in range(k + 1)
    ]
    self.loft(rows, c, max(n, 14) if kind == 0 else max(n, 12), kind=kind, smooth_steps=1)
    if kind == 0 and max(u, v, w) > 0.12:
      self.main_body_done = True

  def tube(self, path, r, c, n=7):
    start = len(self.pts)
    old = None
    nn = max(n, 7)
    n_p = len(path)
    for i, p in enumerate(path):
      axis = M.norm(A(path[min(i + 1, n_p - 1)]) - A(path[max(0, i - 1)]))
      if old is None:
        old = A([0., 1., 0.]) if abs(axis[1]) < 0.92 else A([0., 0., 1.])
      b = M.norm(np.cross(axis, old))
      a = np.cross(b, axis)
      old = a
      u = i / max(1, n_p - 1)
      for j in range(nn):
        ang = j * 2 * pi / nn
        v = min(j, nn - j) / (nn / 2)
        col = c[i] if isinstance(c, list) else c
        self.add(A(p) + r[i] * (a * cos(ang) + b * sin(ang)), col, (u, v), 3)
        if i:
          u0 = start + i * nn + j
          v0 = start + i * nn + (j + 1) % nn
          self.faces.extend([(u0 - nn, v0 - nn, u0), (v0 - nn, v0, u0)])
    for i in range(1, nn - 1):
      last = start + (n_p - 1) * nn
      self.faces.extend([(start, start + i + 1, start + i), (last, last + i, last + i + 1)])

  def fin(self, root, mid, tip, w, c, end=None):
    # Smooth cambered airfoil fin with feathered trailing edge
    n_span = 11
    n_ch = 12
    path = []
    for j in range(n_span):
      t = j / (n_span - 1)
      path.append(A(root) * (1 - t) ** 2 + 2 * t * (1 - t) * A(mid) + A(tip) * t * t)
    d = M.norm(path[-1] - path[0])
    side = M.norm(np.cross(d, [1., 0., 0.]))
    start = len(self.pts)
    for i, p in enumerate(path):
      t = i / (n_span - 1)
      chord = w * (1 - 0.97 * t ** 1.55)
      for j in range(n_ch):
        a = 2 * pi * j / n_ch
        cu, su = cos(a), sin(a)
        th = chord * 0.14 * (1.0 + 0.25 * cu) * (1.0 - 0.35 * t)
        col = M.mix(c, end or c, max(0, (t - 0.58) * 2.4))
        self.add(p + A([cu * chord, 0, 0]) + side * th * su, col, (0.5 + 0.5 * cu, t), 1)
        if i:
          u0 = start + i * n_ch + j
          v0 = start + i * n_ch + (j + 1) % n_ch
          self.faces.extend([(u0 - n_ch, v0 - n_ch, u0), (v0 - n_ch, v0, u0)])
    for i in range(1, n_ch - 1):
      last = start + (n_span - 1) * n_ch
      self.faces.extend([(start, start + i + 1, start + i), (last, last + i, last + i + 1)])

  def eye(self, x, y, z, r, iris='BD9953'):
    # Tight local surface seating using 92nd percentile so curved flanks/whales NEVER bury eyes!
    # Plus rich natural cornea dome (0.48) + GUARANTEED outward triangle winding!
    is_slender = any(k in self.sid for k in ('dragon', 'eel', 'oarfish', 'serpent', 'frilled'))
    is_big = any(k in self.sid for k in ('whale', 'shark', 'orca', 'megalodon', 'narwhal', 'beluga', 'dugong'))
    if is_slender:
      r_use = min(max(r, 0.015), 0.019)
    elif is_big:
      r_use = max(r, 0.018)
    else:
      r_use = max(r, 0.016)
    z_out = abs(z)
    if len(self.pts) > 20:
      arr = A(self.pts, float)
      kk = A(self.kinds, int)
      # Tight patch right around the eye center using 92nd percentile to match real outer skin crest!
      mask = (kk == 0) & (np.abs(arr[:, 0] - x) < 0.026) & (np.abs(arr[:, 1] - y) < 0.026)
      if not mask.any():
        mask = (kk == 0) & (np.abs(arr[:, 0] - x) < 0.048) & (np.abs(arr[:, 1] - y) < 0.048)
      if mask.any():
        z_surf = float(np.percentile(np.abs(arr[mask, 2]), 92))
        # Seat eye flush ON outer skin crest so it NEVER sinks inside boxy whale/shark heads!
        z_out = max(0.01, z_surf - r_use * 0.02)
    self.eye_counter += 1
    for s in (-1, 1):
      start = len(self.pts)
      eye_center = A([x, y, s * z_out], float)
      lat, lon = 8, 16
      for i in range(lat + 1):
        a = pi * i / lat
        for j in range(lon):
          q = 2 * pi * j / lon
          u = -cos(a)
          v = sin(a) * cos(q)
          h = sin(a) * sin(q)
          px = x + u * r_use * 1.02
          py = y + v * r_use * 1.02
          # Crisp natural glossy cornea dome (0.48) — clearly visible from side & 3/4 angles!
          pz = s * (z_out + h * r_use * 0.48)
          eu = 0.5 + u * 0.45
          ev = 0.5 - v * 0.45
          self.add((px, py, pz), iris, (eu, ev), 2)
      for i in range(lat):
        for j in range(lon):
          nj = (j + 1) % lon
          a0 = start + i * lon + j
          b0 = start + (i + 1) * lon + j
          c0 = start + (i + 1) * lon + nj
          d0 = start + i * lon + nj
          for t0, t1, t2 in ((a0, b0, c0), (a0, c0, d0)):
            p0, p1, p2 = A(self.pts[t0]), A(self.pts[t1]), A(self.pts[t2])
            fn = np.cross(p1 - p0, p2 - p0)
            cen = (p0 + p1 + p2) / 3.0
            # Strictly enforce outward normal so eyes NEVER cull or disappear from ANY angle!
            if float(np.dot(fn, cen - eye_center)) < 0.0:
              self.faces.append((t0, t2, t1))
            else:
              self.faces.append((t0, t1, t2))
    self.eye_counter -= 1

  def body(self, rows, c, n=24):
    # Convert 4-tuple (x, y, h, w) to 5-tuple (x, y, 0, h, w) with Catmull-Rom smoothing
    rows5 = [(x, y, 0.0, h, w) for x, y, h, w in rows]
    self.loft(rows5, c, max(n, 28), kind=0, smooth_steps=2)
    self.main_body_done = True


def build_species_geometry(sid):
  random.seed(sid)
  col = SpeciesCollector(sid)

  # Monkey-patch marine module's primitives cleanly for this build call
  old_funcs = (M.add, M.loft, M.ball, M.tube, M.fin, M.eye, M.body)
  old_lists = (getattr(M, 'pts', None), getattr(M, 'colors', None), getattr(M, 'faces', None))
  M.pts, M.colors, M.faces = col.pts, col.colors, col.faces
  M.add = lambda p, c: col.add(p, c, (0.5, 0.5), 0)
  M.loft = lambda rows, c, n=20: col.loft(rows, c, n, 0, 1)
  M.ball = col.ball
  M.tube = col.tube
  M.fin = col.fin
  M.eye = col.eye
  M.body = col.body
  try:
    if HA.build_hero_anatomy(sid, col, M):
      pass
    elif FX.build_fixed_species(sid, col, M):
      pass
    elif sid == 'blue_whale':
      M.predator(True)
    elif sid == 'shore_crab':
      M.crab()
    elif sid == 'pufferfish':
      M.puff()
    else:
      M.species(sid)
  finally:
    M.add, M.loft, M.ball, M.tube, M.fin, M.eye, M.body = old_funcs
    if old_lists[0] is not None:
      M.pts, M.colors, M.faces = old_lists

  pts = A(col.pts, dtype=float)
  colors = A(col.colors, dtype=float)
  uvs = A(col.uvs, dtype=float)
  kinds = A(col.kinds, dtype=int)
  faces = A(col.faces, dtype=int)
  # Give ultra-thin eels/oarfish/serpents richer 3D lateral thickness WITHOUT stretching eye caps!
  if sid in ('moray_eel', 'ribbon_eel', 'conger_eel', 'reef_oarfish', 'giant_oarfish_titan',
             'frilled_shark', 'dragonfish', 'abyssal_sea_dragon', 'giant_sea_serpent'):
    m_non_eye = kinds != 2
    pts[m_non_eye, 2] *= 1.55
    m_eye = kinds == 2
    if m_eye.any():
      # Shift each eye side center out cleanly by 1.55x while keeping sleek natural thickness!
      for sgn in (1, -1):
        side = m_eye & (pts[:, 2] * sgn > 0)
        if side.any():
          zc = float(np.median(pts[side, 2]))
          pts[side, 2] = pts[side, 2] + (zc * 0.55)
  pts -= 0.5 * (pts.min(0) + pts.max(0))
  # Enforce valid triangle indices & remove degenerate zero-area faces
  a, b, c = pts[faces].transpose(1, 0, 2)
  area = np.linalg.norm(np.cross(b - a, c - a), axis=1)
  valid = area > 1e-10
  faces = faces[valid]
  return pts, colors, uvs, kinds, faces


def make_noise(rng, size, step):
  y, x = np.mgrid[0:size, 0:size].astype(float)
  g = rng.normal(size=(size // step + 3, size // step + 3))
  ix = (x / step).astype(int)
  iy = (y / step).astype(int)
  fx = x / step - ix
  fy = y / step - iy
  fx = fx * fx * (3 - 2 * fx)
  fy = fy * fy * (3 - 2 * fy)
  return (g[iy, ix] * (1 - fx) + g[iy, ix + 1] * fx) * (1 - fy) + (g[iy + 1, ix] * (1 - fx) + g[iy + 1, ix + 1] * fx) * fy


def fill_unpainted_nearest(img, mask):
  """Fast multi-pass dilation so UV seam padding never turns black."""
  out = img.copy()
  m = mask.copy()
  for _ in range(14):
    if m.all():
      break
    # Shift in 4 directions and average painted neighbors
    acc = np.zeros_like(out)
    cnt = np.zeros(m.shape, dtype=float)
    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
      sm = np.roll(np.roll(m, dy, axis=0), dx, axis=1)
      si = np.roll(np.roll(out, dy, axis=0), dx, axis=1)
      acc += si * sm[:, :, None]
      cnt += sm
    fill = (~m) & (cnt > 0)
    if not fill.any():
      break
    out[fill] = acc[fill] / cnt[fill, None]
    m[fill] = True
  return out


def bake_species_tile(sid, pts, colors, uvs, kinds, faces, tile_px):
  """
  Bake a rich procedural PBR tile (BaseColor, Normal, ORM) for ONE species.
  Tile layout (with margin inside [0, 1]):
    - Body (kind=0):     v in [0.02, 0.48], u in [0.02, 0.98]
    - Fin (kind=1):      v in [0.51, 0.72], u in [0.02, 0.98]
    - Eye (kind=2):      v in [0.75, 0.97], u in [0.02, 0.24]
    - Detail (kind=3):   v in [0.75, 0.97], u in [0.27, 0.98]
  """
  rng = np.random.default_rng(abs(hash(sid)) & 0xFFFFFFFF)
  fam = species_family(sid)
  S = tile_px

  # Remap local UVs into tile sub-regions
  final_uv = np.empty_like(uvs)
  m0 = kinds == 0
  m1 = kinds == 1
  m2 = kinds == 2
  m3 = kinds == 3

  # Body: continuous smooth (u=tail..nose, v=dorsal..ventral)
  final_uv[m0, 0] = 0.02 + np.clip(uvs[m0, 0], 0, 1) * 0.96
  final_uv[m0, 1] = 0.02 + np.clip(uvs[m0, 1], 0, 1) * 0.46
  # Fin: (u=lead..trail, v=root..tip)
  final_uv[m1, 0] = 0.02 + np.clip(uvs[m1, 0], 0, 1) * 0.96
  final_uv[m1, 1] = 0.51 + np.clip(uvs[m1, 1], 0, 1) * 0.21
  # Eye: circular iris region
  final_uv[m2, 0] = 0.02 + np.clip(uvs[m2, 0], 0, 1) * 0.22
  final_uv[m2, 1] = 0.75 + np.clip(uvs[m2, 1], 0, 1) * 0.22

  # Compute mean body/fin/detail/eye colors from species geometry for clean background fallback
  def safe_mean(mask, fallback):
    return colors[mask].mean(0) if mask.any() else A(fallback, float)

  mean_body = safe_mean(m0, [90, 140, 180])
  mean_fin = safe_mean(m1, mean_body * 0.85)
  iris_col = A([165, 138, 86], float)
  if m2.any():
    iris_col = colors[m2][0]

  # Splat vertex colors smoothly for body & fin (continuous UV preserves organic stripes/gradients)
  def splat_region(mask, u_lo, u_hi, v_lo, v_hi, gw, gh, default_col):
    acc = np.zeros((gh, gw, 3), dtype=float)
    wgt = np.zeros((gh, gw), dtype=float)
    if mask.any():
      ru = np.clip((final_uv[mask, 0] - u_lo) / (u_hi - u_lo), 0, 0.9999) * (gw - 1)
      rv = np.clip((final_uv[mask, 1] - v_lo) / (v_hi - v_lo), 0, 0.9999) * (gh - 1)
      iu = np.round(ru).astype(int)
      iv = np.round(rv).astype(int)
      np.add.at(acc, (iv, iu), colors[mask])
      np.add.at(wgt, (iv, iu), 1.0)
    painted = wgt > 0
    grid = np.where(painted[:, :, None], acc / np.maximum(wgt[:, :, None], 1.0), default_col[None, None, :])
    if painted.any() and not painted.all():
      grid = fill_unpainted_nearest(grid, painted)
    x0, x1 = int(round(u_lo * S)), int(round(u_hi * S))
    y0, y1 = int(round(v_lo * S)), int(round(v_hi * S))
    rw, rh = max(1, x1 - x0), max(1, y1 - y0)
    ys = np.linspace(0, gh - 1, rh)
    xs = np.linspace(0, gw - 1, rw)
    iy0 = np.floor(ys).astype(int); iy1 = np.minimum(gh - 1, iy0 + 1); fy = (ys - iy0)[:, None, None]
    ix0 = np.floor(xs).astype(int); ix1 = np.minimum(gw - 1, ix0 + 1); fx = (xs - ix0)[None, :, None]
    up = (grid[iy0][:, ix0] * (1 - fx) + grid[iy0][:, ix1] * fx) * (1 - fy) + (grid[iy1][:, ix0] * (1 - fx) + grid[iy1][:, ix1] * fx) * fy
    return y0, y1, x0, x1, up

  base = np.broadcast_to(mean_body, (S, S, 3)).copy()
  for args in [
      (m0, 0.02, 0.98, 0.02, 0.48, 84, 48, mean_body),
      (m1, 0.02, 0.98, 0.51, 0.72, 48, 22, mean_fin),
  ]:
    y0, y1, x0, x1, patch = splat_region(*args)
    base[y0:y1, x0:x1] = patch

  # Dedicated full-resolution procedural psychedelic swirl map for reef_mandarin_dragonet
  # (replaces marine.py's coarse checkerboard sin() > 0.23 with smooth real Synchiropus splendidus swirls!)
  if sid == 'reef_mandarin_dragonet':
    yy, xx = np.mgrid[0:S, 0:S].astype(float)
    tu = xx / S
    tv = yy / S
    # Body region: v in [0.02, 0.48], u in [0.02, 0.98]
    bm = (tv >= 0.02) & (tv < 0.49)
    bu = np.clip((tu - 0.02) / 0.96, 0, 1)  # 0=tail, 1=head/snout
    bv = np.clip((tv - 0.02) / 0.46, 0, 1)  # 0=dorsal top, 1=ventral belly
    # Domain-warped organic psychedelic wave field (smooth S-curves & looping bands!)
    w1 = np.sin(bu * 15.0 + bv * 7.5 + 1.35 * np.sin(bv * 12.0 - bu * 6.0))
    w2 = np.cos(bu * 9.5 - bv * 11.5 + 1.15 * np.sin(bu * 14.0 + bv * 8.0))
    swirl = 0.58 * w1 + 0.42 * w2
    # Concentric vibrant orange/cyan rings around the head/gill area (bu > 0.70)
    hd = np.sqrt(((bu - 0.80) * 3.8) ** 2 + ((bv - 0.42) * 3.1) ** 2)
    head_ring = np.sin(hd * 10.5)
    h_blend = np.clip((bu - 0.64) / 0.14, 0, 1)
    pat = swirl * (1.0 - h_blend) + head_ring * h_blend
    # Soft ventral cream-amber fade along belly
    belly_f = np.clip((bv - 0.80) / 0.18, 0, 1)
    # Anti-aliased organic layers: deep navy-black border between vivid electric cyan-blue & fiery orange!
    cyan_col = A([18, 178, 245], float)
    deep_blue = A([16, 86, 198], float)
    orange_col = A([250, 118, 26], float)
    gold_col = A([255, 182, 52], float)
    border_col = A([12, 22, 42], float)
    belly_col = A([238, 196, 118], float)
    # Electric blue -> teal dorsal shading + warm golden core inside orange ribbons
    blue_mix = cyan_col * (0.45 + 0.55 * np.clip(1.0 - bv * 0.75, 0, 1))[:, :, None] + deep_blue * (0.55 * np.clip(bv * 0.75, 0, 1))[:, :, None]
    org_t = np.clip((pat - 0.16) / 0.55, 0, 1)[:, :, None]
    org_mix = orange_col * (1.0 - 0.45 * org_t) + gold_col * (0.45 * org_t)
    # Smooth transition masks: orange inside pat > 0.18, crisp thin black ink outline around |pat - 0.18| < 0.10
    org_mask = np.clip((pat - 0.14) / 0.08, 0, 1)
    border_mask = np.exp(-(((pat - 0.14) / 0.085) ** 2)) * 0.92
    b_rgb = blue_mix * (1.0 - org_mask[:, :, None]) + org_mix * org_mask[:, :, None]
    b_rgb = b_rgb * (1.0 - border_mask[:, :, None]) + border_col[None, None, :] * border_mask[:, :, None]
    # Add a few electric-lime/turquoise cheeks & forehead dots
    b_rgb = b_rgb * (1.0 - belly_f[:, :, None] * 0.65) + belly_col[None, None, :] * (belly_f[:, :, None] * 0.65)
    base[bm] = b_rgb[bm]

    # Fin region (v in [0.51, 0.72]): radiating orange & electric cyan-blue stripes edged in dark navy!
    fm = (tv >= 0.50) & (tv < 0.74)
    fu = np.clip((tu - 0.02) / 0.96, 0, 1)
    fv_f = np.clip((tv - 0.51) / 0.21, 0, 1)
    f_wave = np.sin(fu * 30.0 + np.sin(fv_f * 6.0) * 1.4)
    f_org = np.clip((f_wave - 0.05) / 0.18, 0, 1)
    f_blk = np.exp(-(((f_wave - 0.05) / 0.12) ** 2)) * 0.85
    f_rgb = A([22, 132, 232], float) * (1.0 - f_org[:, :, None]) + A([252, 128, 30], float) * f_org[:, :, None]
    f_rgb = f_rgb * (1.0 - f_blk[:, :, None]) + border_col[None, None, :] * f_blk[:, :, None]
    # Electric neon-turquoise outer margin rim along fin tips!
    rim = np.clip((fv_f - 0.80) / 0.16, 0, 1)[:, :, None]
    f_rgb = f_rgb * (1.0 - rim) + A([32, 224, 255], float) * rim
    base[fm] = f_rgb[fm]

  # Detail strip (m3): color-bucketed micro-swatch columns so white teeth, black gills,
  # orca patches, glowing lures & colorful crab joints NEVER muddy together!
  dx0, dx1 = int(round(0.27 * S)), int(round(0.98 * S))
  dy0, dy1 = int(round(0.75 * S)), int(round(0.97 * S))
  if m3.any():
    dc = colors[m3]
    # Quantize to 24 steps per channel only for bucketing, store EXACT mean RGB per bucket
    keys = np.round(dc / 24.0).astype(int)
    uniq, inv, cnt = np.unique(keys, axis=0, return_inverse=True, return_counts=True)
    # Keep up to 12 most prominent distinct detail color buckets
    order = np.argsort(-cnt)[:12]
    palette_cols = np.array([dc[inv == oi].mean(0) for oi in order])
    # Assign each m3 vertex to nearest palette bucket
    dists = np.linalg.norm(dc[:, None, :] - palette_cols[None, :, :], axis=2)
    b_idx = np.argmin(dists, axis=1)
    nb = len(palette_cols)
    bw = (0.98 - 0.27) / nb
    final_uv[m3, 0] = 0.27 + (b_idx + 0.5) * bw
    final_uv[m3, 1] = 0.77 + np.clip(uvs[m3, 1], 0, 1) * 0.18
    for bi in range(nb):
      cx0 = int(round((0.27 + bi * bw) * S))
      cx1 = int(round((0.27 + (bi + 1) * bw) * S))
      base[dy0:dy1, cx0:cx1] = palette_cols[bi]
  else:
    base[dy0:dy1, dx0:dx1] = mean_body * 0.85

  # Procedural multi-octave organic texture fields
  y, x = np.mgrid[0:S, 0:S].astype(float)
  u = x / S
  v = y / S
  grain = rng.normal(size=(S, S))
  cloud = make_noise(rng, S, max(8, S // 14)) * 0.54 + make_noise(rng, S, max(4, S // 30)) * 0.28 + make_noise(rng, S, max(2, S // 64)) * 0.18

  # Heightfield, roughness, metalness
  height = grain * 0.75
  rough = np.full((S, S), 178.0)
  metal = np.zeros((S, S))
  light = cloud * 9.5 + grain * 2.6

  # Family-specific PBR micro-relief & optical response (matching PelagicBlue quality!)
  body_mask = (v < 0.50)
  fin_mask = (v >= 0.50) & (v < 0.74)
  eye_mask = (v >= 0.74) & (u < 0.26)
  det_mask = (v >= 0.74) & (u >= 0.26)

  # Smooth bilateral body projection keeps organic stripes sharp while smoothing gradients
  # Note: remove duplicate painted gill slits for species that already have 3D gill tubes
  if fam == 'shark':
    # Fine dermal denticles + lateral line + satin skin
    dent = np.sin((x + y * 0.6) * 1.15) * np.sin((x - y * 0.6) * 1.15)
    height += dent * 0.85 * body_mask
    lat_line = np.exp(-(((v - 0.23 - 0.012 * np.sin(u * 11)) / 0.004) ** 2)) * (u < 0.78) * body_mask
    light += lat_line * 8.0
    height += lat_line * 1.6
    bv = np.clip((v - 0.02) / 0.46, 0, 1)
    light += ((1 - bv) * -10.0 + (bv ** 2) * 14.0) * body_mask
    rough[body_mask] = 172 + cloud[body_mask] * 12 + grain[body_mask] * 5
  elif fam == 'whale':
    # Smooth leathery skin + soft mottled patches; throat pleats only on rorqual whales
    rough[body_mask] = 166 + cloud[body_mask] * 15 + grain[body_mask] * 4
    height += cloud * 1.4 * body_mask
    if any(k in sid for k in ('blue_whale', 'humpback', 'fin_whale', 'gray_whale')):
      bv = np.clip((v - 0.02) / 0.46, 0, 1)
      pleats = (np.sin(bv * 110) * 0.5 + 0.5) * (bv > 0.62) * (u > 0.42) * body_mask
      light -= pleats * 10.0
      height -= pleats * 1.8
  elif fam == 'silver':
    # Silvery pelagic baitfish/tuna/marlin/oarfish with crisp scales & subtle iridescence
    scales = np.sin(x * 0.9) * np.sin(y * 1.15)
    height += scales * 0.95 * body_mask
    light += scales * 3.8 * body_mask
    rough[body_mask] = 118 + cloud[body_mask] * 14 + grain[body_mask] * 4
    metal[body_mask] = 75 + (1 - np.abs(v[body_mask] - 0.25) * 3.5).clip(0, 1) * 42
  elif fam == 'reef':
    # Moist glistening scales + rich color depth
    scales = np.sin(x * 0.85) * np.sin(y * 1.0)
    height += scales * 1.15 * body_mask
    light += scales * 3.5 * body_mask
    rough[body_mask] = 142 + cloud[body_mask] * 14 + grain[body_mask] * 5
    metal[body_mask] = 18
  elif fam == 'ray':
    height += cloud * 1.1 * body_mask
    rough[body_mask] = 158 + cloud[body_mask] * 12
  elif fam == 'jelly':
    radial = np.sin(u * 48) * np.exp(-((v - 0.25) / 0.22) ** 2)
    height += radial * 1.3 * body_mask
    light += radial * 14.0 * body_mask
    rough[body_mask] = 96 + cloud[body_mask] * 18
  elif fam == 'ceph':
    # Papillae bumps + wet moist mantle
    height += (cloud * 1.6 + grain * 0.9) * body_mask
    rough[body_mask] = 136 + cloud[body_mask] * 18
  elif fam == 'crust':
    # Hard pitted chitin carapace
    pits = np.clip(make_noise(rng, S, max(2, S // 45)), -1.5, 1.5)
    height += (cloud * 2.0 + pits * 1.8) * body_mask
    rough[body_mask] = 154 + cloud[body_mask] * 18
    metal[body_mask] = 16
  elif fam == 'shell':
    # Crisp mineral growth ribs & ridges
    ribs = np.sin(u * 64 + cloud * 1.2)
    height += (ribs * 2.6 + cloud * 1.5) * body_mask
    light += ribs * 11.0 * body_mask
    rough[body_mask] = 212 + cloud[body_mask] * 16
  else:  # reptile / soft
    scales = np.sin(x * 0.72 + y * 0.35) * np.sin(y * 0.88 - x * 0.25)
    height += (scales * 1.2 + cloud * 1.2) * body_mask
    rough[body_mask] = 156 + cloud[body_mask] * 16

  # Fin ray striations & translucent edge gradient across ALL families
  fv = np.clip((v - 0.51) / 0.21, 0, 1)
  rays = np.sin(u * 135) * 0.5 + 0.5
  light += (rays * 7.5 - fv * 14.0) * fin_mask
  height += rays * 1.8 * fin_mask
  rough[fin_mask] = 148 + rays[fin_mask] * 18

  # Detail strip (limbs, claws, teeth, shells, stalks, spines)
  height += (cloud * 1.4 + grain * 0.8) * det_mask
  rough[det_mask] = 168 + cloud[det_mask] * 14

  base = base + light[:, :, None]

  # High-resolution glossy Eye cap tile (u in [0.02, 0.24], v in [0.75, 0.97])
  ecx, ecy, er = 0.13, 0.86, 0.095
  er_dist = np.sqrt(((u - ecx) / er) ** 2 + ((v - ecy) / er) ** 2)
  e_ang = np.arctan2(v - ecy, u - ecx)
  iris_rgb = iris_col
  # Build multi-ring eye: deep pupil -> glowing radial iris -> dark limbal ring -> sclera edge
  pupil_c = A([6, 12, 18], float)
  limbal_c = iris_rgb * 0.32
  sclera_c = A([22, 34, 46], float)
  stops = [0.0, 0.44, 0.48, 0.68, 0.77, 0.88, 1.0]
  cols_e = [pupil_c, pupil_c, iris_rgb * 0.75, iris_rgb, limbal_c, sclera_c, sclera_c * 1.3]
  ec = np.stack([np.interp(er_dist, stops, [ce[k] for ce in cols_e]) for k in range(3)], 2)
  # Radial iris fibers
  fibers = np.exp(-(((er_dist - 0.58) / 0.11) ** 2)) * (np.sin(48 * e_ang) * 16 + grain * 5)
  ec += fibers[:, :, None]
  # Double corneal specular highlights
  glint1 = np.exp(-(((u - (ecx + er * 0.28)) / (er * 0.18)) ** 2) - (((v - (ecy - er * 0.28)) / (er * 0.14)) ** 2)) * 235
  glint2 = np.exp(-(((u - (ecx + er * 0.42)) / (er * 0.07)) ** 2) - (((v - (ecy - er * 0.36)) / (er * 0.07)) ** 2)) * 110
  ec += (glint1 + glint2)[:, :, None]
  base[eye_mask] = ec[eye_mask]
  rough[eye_mask] = np.clip(48 + er_dist[eye_mask] * 55, 48, 145)
  metal[eye_mask] = 0
  height[eye_mask] = 0.0

  # Compute tangent-space Normal map from heightfield
  dy, dx = np.gradient(height)
  strength = 0.14
  normal = np.stack([-dx * strength, dy * strength, np.ones_like(dx)], 2)
  normal /= np.linalg.norm(normal, axis=2, keepdims=True)
  norm_u8 = np.clip((normal + 1.0) * 127.5, 0, 255).astype(np.uint8)
  base_u8 = np.clip(base, 0, 255).astype(np.uint8)
  orm_u8 = np.stack([np.full((S, S), 255), np.clip(rough, 0, 255), np.clip(metal, 0, 255)], 2).astype(np.uint8)
  return final_uv, base_u8, norm_u8, orm_u8


def export_pbr_batch(batch_ids, out_name, grid_n, atlas_size=1024):
  """Export a batch of species sharing one crisp 1024x1024 PBR atlas (BaseColor, Normal, ORM)."""
  tile_px = atlas_size // grid_n
  atlas_base = np.zeros((atlas_size, atlas_size, 3), dtype=np.uint8)
  atlas_norm = np.full((atlas_size, atlas_size, 3), [128, 128, 255], dtype=np.uint8)
  atlas_orm = np.full((atlas_size, atlas_size, 3), [255, 180, 0], dtype=np.uint8)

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
    entry = dict(bufferView=view(a.tobytes()), componentType=ctype, count=len(a), type=kind)
    if kind == 'VEC3':
      entry.update(min=a.min(0).tolist(), max=a.max(0).tolist())
    D['accessors'].append(entry)
    return len(D['accessors']) - 1

  def node(**kw):
    D['nodes'].append(kw)
    return len(D['nodes']) - 1

  built = []
  for k, sid in enumerate(batch_ids):
    pts, colors, uvs, kinds, faces = build_species_geometry(sid)
    assert len(faces) <= 20000, f"{sid} has {len(faces)} tris (>20k limit)"
    local_uv, tb, tn, to = bake_species_tile(sid, pts, colors, uvs, kinds, faces, tile_px)
    gx, gy = k % grid_n, k // grid_n
    px0, py0 = gx * tile_px, gy * tile_px
    atlas_base[py0:py0 + tile_px, px0:px0 + tile_px] = tb
    atlas_norm[py0:py0 + tile_px, px0:px0 + tile_px] = tn
    atlas_orm[py0:py0 + tile_px, px0:px0 + tile_px] = to

    # Map local tile UV [0..1] into atlas UV with small half-texel inset
    pad = 1.0 / atlas_size
    au = (px0 + pad + local_uv[:, 0] * (tile_px - 2 * pad)) / atlas_size
    av = (py0 + pad + local_uv[:, 1] * (tile_px - 2 * pad)) / atlas_size
    atlas_uv = np.column_stack((np.clip(au, 0, 1), np.clip(av, 0, 1)))
    built.append((sid, pts, faces, atlas_uv))
    print(f"  [{out_name}] {sid}: {len(faces)} tris, size={np.round(np.ptp(pts, axis=0), 3)}, fam={species_family(sid)}")

  # Embed the 3 PBR atlas textures into glTF
  for i, (tname, arr) in enumerate([(f'{out_name}_Color', atlas_base), (f'{out_name}_Normal', atlas_norm), (f'{out_name}_ORM', atlas_orm)]):
    png_bytes = encode_png(arr)
    if out_name == 'PBR_Hero1' and i == 0:
      with open('PBR_Hero1_Color.png', 'wb') as pf:
        pf.write(png_bytes)
    D['images'].append(dict(bufferView=view(png_bytes), mimeType='image/png', name=tname))
    D['textures'].append(dict(source=i))

  D['materials'].append(dict(
      name=f'{out_name}_PBR',
      normalTexture={'index': 1, 'scale': 0.82},
      doubleSided=True,
      pbrMetallicRoughness=dict(
          baseColorTexture={'index': 0},
          metallicFactor=1.0,
          roughnessFactor=1.0,
          metallicRoughnessTexture={'index': 2},
      ),
  ))

  for num, (sid, pts, faces, uv) in enumerate(built):
    n = np.zeros_like(pts, dtype=float)
    a, b, c = pts[faces].transpose(1, 0, 2)
    fn = np.cross(b - a, c - a)
    for i in range(3):
      np.add.at(n, faces[:, i], fn)
    n = norm_rows(n)
    assert np.isfinite(pts).all() and np.isfinite(n).all() and np.isfinite(uv).all()
    assert uv.min() >= 0 and uv.max() <= 1

    bones = [0, -0.145, -0.28, -0.398]
    joints = [node(name=f'{sid}_Spine{j}', translation=[x - (bones[j - 1] if j else 0), 0, 0]) for j, x in enumerate(bones)]
    for j in range(3):
      D['nodes'][joints[j]]['children'] = [joints[j + 1]]
    mat = np.tile(np.eye(4), (4, 1, 1))
    mat[:, 3, 0] = -A(bones)
    D['skins'].append(dict(joints=joints, inverseBindMatrices=acc(mat.reshape(4, 16), 'MAT4'), skeleton=joints[0]))

    t = np.interp(-pts[:, 0], -A(bones), np.arange(4))
    index = ids.index(sid)
    if index in (60, 61, 62, 63, 64, 125, 127):
      t = np.clip((np.abs(pts[:, 2]) / max(1e-5, np.max(np.abs(pts[:, 2]))) - 0.21) * 3.7, 0, 3)
    if index in (45, 46, 47, 48, 49, 142, 143, 147):
      t = np.clip(1.45 - pts[:, 1] * 3 / max(1e-5, np.ptp(pts[:, 1])), 0, 3)
    if index in (55, 56, 68, 69, 70, 71, 72, 117, 118, 139):
      t = np.clip((pts[:, 0] / max(1e-5, np.ptp(pts[:, 0])) + 0.02) * 6, 0, 3)
    j = np.minimum(2, t.astype(int))
    z = np.zeros(len(j))

    attrs = dict(
        POSITION=acc(pts),
        NORMAL=acc(n),
        TEXCOORD_0=acc(uv, 'VEC2'),
        JOINTS_0=acc(np.column_stack((j, j + 1, z, z)), 'VEC4', 5123),
        WEIGHTS_0=acc(np.column_stack((1 - t + j, t - j, z, z)), 'VEC4'),
    )
    D['meshes'].append(dict(
        name=sid,
        primitives=[dict(attributes=attrs, indices=acc(faces.ravel(), 'SCALAR', 5123), material=0)],
    ))
    mesh_node = node(name=sid, mesh=num, skin=num)
    D['scenes'][0]['nodes'].append(node(name=f'Rig_{sid}', children=[mesh_node, joints[0]], translation=[0, 0, 0]))

  while len(buf) % 4:
    buf.append(0)
  D['buffers'] = [dict(byteLength=len(buf))]
  meta = json.dumps(D, separators=(',', ':')).encode()
  meta += b' ' * (-len(meta) % 4)
  out_path = os.path.join('pbr_batches', out_name + '.glb')
  os.makedirs('pbr_batches', exist_ok=True)
  with open(out_path, 'wb') as f:
    f.write(struct.pack('<4sIIII', b'glTF', 2, 28 + len(meta) + len(buf), len(meta), 0x4E4F534A))
    f.write(meta)
    f.write(struct.pack('<II', len(buf), 0x004E4942))
    f.write(buf)
  sz = os.path.getsize(out_path)
  assert sz < 20 * 1024 * 1024, f"{out_path} exceeds 20 MB ({sz})"
  print(f"Wrote {out_path} ({sz:,} bytes, {len(batch_ids)} species, {tile_px}x{tile_px}px PBR/species)")
  return out_path, sz


def make_batches():
  # Skip blue_shark (already upgraded by PelagicBlue.glb)
  hero_set = set(HERO_IDS)
  remaining = [sid for sid in ids if sid != 'blue_shark' and sid not in hero_set]
  batches = []
  # 3 hero batches of 4 species each -> 2x2 1024x1024 atlas = 512x512 native PBR per hero species!
  for i in range(0, len(HERO_IDS), 4):
    batches.append((f'PBR_Hero{1 + i // 4}', HERO_IDS[i:i + 4], 2))
  # 16 standard batches of <=9 species each -> 3x3 1024x1024 atlas = 341x341 native PBR per species!
  for i in range(0, len(remaining), 9):
    batches.append((f'PBR_Set{1 + i // 9:02d}', remaining[i:i + 9], 3))
  return batches


if __name__ == '__main__':
  batches = make_batches()
  total = sum(len(b[1]) for b in batches)
  assert total == 149, f"Expected 149 remaining species, got {total}"
  targets = set(sys.argv[1:]) if len(sys.argv) > 1 else None
  manifest = []
  for name, b_ids, gn in batches:
    if targets and name not in targets:
      continue
    p, sz = export_pbr_batch(b_ids, name, gn, atlas_size=1024)
    manifest.append(dict(name=name, file=p, bytes=sz, grid=gn, species=b_ids))
  if not targets:
    with open(os.path.join('pbr_batches', 'manifest.json'), 'w') as mf:
      json.dump(manifest, mf, indent=2)
    print(f"DONE: Generated {len(manifest)} PBR batches covering {total} species.")
