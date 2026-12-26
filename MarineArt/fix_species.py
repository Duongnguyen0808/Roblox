"""
Hand-crafted watertight anatomy builders for all species flagged by the floating-part /
flat-silhouette audit (jellies, sea_anemone, fan_coral, sea_pen, cephalopods, starfish,
crustaceans, sea_urchin, nautilus, barnacle, sawfish, spotted_eagle_ray, blue_dragon_nudibranch).

Every single appendage, tentacle, spine, sucker, leg, claw, and branch is rooted INSIDE
its parent mesh (zero floating parts!) and given rich 3D volume.
"""
import math, random
import numpy as np
from math import cos, pi, sin, sqrt

A = np.array


def norm_v(v):
  return v / max(1e-9, float(np.linalg.norm(v)))


def build_fixed_species(sid, col, M):
  """Return True if a dedicated watertight builder handled `sid`, else False."""
  idx = M.ids.index(sid)
  if sid == 'blue_button_jelly':
    _blue_button_jelly(col, M)
    return True
  if sid in ('moon_jellyfish', 'box_jellyfish', 'sea_nettle', 'comb_jelly',
             'giant_lion_s_mane_jellyfish', 'portuguese_man_o_war', 'giant_deep_sea_siphonophore'):
    _drifter_fixed(sid, col, M)
    return True
  if sid == 'sea_anemone':
    _sea_anemone(col, M)
    return True
  if sid in ('sea_pen', 'fan_coral'):
    _coral_fixed(sid, col, M)
    return True
  if sid in ('reef_cuttlefish', 'common_squid', 'flamboyant_cuttlefish',
             'reef_giant_squid', 'colossal_squid',
             'giant_pacific_octopus', 'blue_ringed_octopus', 'vampire_squid',
             'dumbo_octopus', 'kraken_giant_octopus'):
    _ceph_fixed(sid, col, M)
    return True
  if sid in ('common_starfish', 'crown_of_thorns_starfish', 'feather_star', 'basket_star'):
    _star_fixed(sid, col, M)
    return True
  if sid == 'sea_urchin':
    _sea_urchin(col, M)
    return True
  if sid == 'barnacle':
    _barnacle(col, M)
    return True
  if sid == 'nautilus':
    _nautilus(col, M)
    return True
  if sid == 'blue_dragon_nudibranch':
    _blue_dragon(col, M)
    return True
  if sid == 'spotted_eagle_ray':
    _spotted_eagle_ray(col, M)
    return True
  if sid == 'sawfish':
    _sawfish(col, M)
    return True
  if idx in (15, 16, 28, 29, 57, 58, 59, 75, 76, 77, 78, 79, 80, 81, 82):
    _crust_fixed(sid, col, M)
    return True
  return False


# ---------------------------------------------------------------------------
# JELLYFISH & DRIFTERS (Porpita porpita blue button jelly fixed properly!)
# ---------------------------------------------------------------------------
def _blue_button_jelly(col, M):
  # Sculpted domed radial cobalt-blue float disc (NOT a flat pancake!)
  rows = [
      (0.0, -0.025, 0.0, 0.02, 0.02),
      (0.0, -0.005, 0.0, 0.075, 0.255),
      (0.0,  0.045, 0.0, 0.065, 0.275),
      (0.0,  0.095, 0.0, 0.055, 0.220),
      (0.0,  0.140, 0.0, 0.040, 0.130),
      (0.0,  0.165, 0.0, 0.018, 0.035),
  ]
  # Loft vertically along Y so radial symmetry is crisp and smooth
  start = len(col.pts)
  nr, ns = 36, 18
  for i in range(ns + 1):
    t = i / ns  # 0=bottom rim center, 1=top dome apex
    if t < 0.28:
      u = t / 0.28
      r = 0.285 * u
      y = 0.015 - 0.022 * sin(pi * u * 0.5)
    else:
      u = (t - 0.28) / 0.72
      r = 0.285 * cos(u * pi * 0.5) ** 0.78
      # Gentle concentric radial float dome with subtle raised knob at apex
      y = 0.015 + 0.145 * sin(u * pi * 0.5) + 0.012 * exp_ridge(u)
    for j in range(nr):
      a = 2 * pi * j / nr
      # Deep sapphire center -> bright cerulean rim -> pale turquoise lip
      ridge = 0.5 + 0.5 * cos(24 * a)
      if t < 0.28:
        c = M.mix('16407D', '2FA6E6', u * 0.75 + 0.15 * ridge)
      elif u > 0.75:
        c = M.mix('1A5BA8', '64D4F5', (u - 0.75) * 2.5 + 0.15 * ridge)
      else:
        c = M.mix('1A73C8', '0D3E7A', (0.45 * u + 0.2 * ridge))
      col.add((r * cos(a), y, r * sin(a)), c, (j / nr, t), 0)
      if i:
        u0 = start + i * nr + j
        v0 = start + i * nr + (j + 1) % nr
        col.faces.extend([(u0 - nr, v0 - nr, u0), (v0 - nr, v0, u0)])
  col.main_body_done = True

  # 36 lush, curved, graceful cobalt-blue & golden-tipped tentacles deeply rooted INSIDE disc underside
  rng = random.Random('blue_button_jelly')
  for ring_i, (n_t, r_base, length_base, thickness) in enumerate([
      (24, 0.225, 0.44, 0.013),
      (16, 0.150, 0.52, 0.011),
      (8,  0.075, 0.36, 0.010),
  ]):
    for j in range(n_t):
      a = (2 * pi * j / n_t) + ring_i * 0.24
      L = length_base * rng.uniform(0.84, 1.16)
      # Start cleanly INSIDE the disc underside (y = 0.045!) so ZERO gap exists!
      path, radii, cols = [], [], []
      c_root = M.rgb('1B6FD6')
      c_mid = M.rgb('38B4FF')
      c_tip = M.rgb('8CF0FF') if j % 3 else M.rgb('FFE699')
      steps = 12
      for k in range(steps):
        t = k / (steps - 1)
        out = r_base + (0.04 + 0.12 * (ring_i == 0)) * (t ** 1.15) + 0.018 * sin(t * 4.2 + j)
        y = 0.045 - L * (t ** 1.12)
        swirl = 0.06 * t * sin(t * 3.1 + j * 1.3)
        path.append((out * cos(a + swirl), y, out * sin(a + swirl)))
        radii.append(max(0.0022, thickness * (1.0 - 0.82 * (t ** 0.9))))
        cols.append(c_root * (1 - t) + c_mid * t if t < 0.65 else c_mid * (1 - (t - 0.65) / 0.35) + c_tip * ((t - 0.65) / 0.35))
      col.tube(path, radii, cols, 6)


def exp_ridge(u):
  return math.exp(-((u - 0.25) / 0.12) ** 2) + 0.6 * math.exp(-((u - 0.58) / 0.10) ** 2)


def _drifter_fixed(sid, col, M):
  rng = random.Random(sid)
  palette = {
      'moon_jellyfish': ('BBD4F0', 'E6F2FF', 'D8B2EC', 0.28, 0.18, 0.42, 24),
      'box_jellyfish': ('B5E6E4', 'E2FFFF', '8AC8D4', 0.20, 0.24, 0.64, 16),
      'sea_nettle': ('DE8A4F', 'FFD4A3', 'B54728', 0.26, 0.19, 0.58, 28),
      'comb_jelly': ('8AD6E8', 'D8FFFF', '58C8E8', 0.25, 0.26, 0.24, 8),
      'giant_lion_s_mane_jellyfish': ('B84B2A', 'F5A86E', 'E8D09E', 0.30, 0.20, 0.66, 36),
      'portuguese_man_o_war': ('4D78D8', 'C864D8', '2852A8', 0.26, 0.14, 0.62, 24),
      'giant_deep_sea_siphonophore': ('CC8464', 'FFE2B8', 'A8543C', 0.10, 0.10, 0.35, 18),
  }[sid]
  c1, c2, c3, w, h, tent_len, n_tent = palette

  if sid == 'giant_deep_sea_siphonophore':
    # Connected central stolon spine carrying every zooid bell seamlessly!
    stolon_path = [(-0.56 + 0.035 * k, 0.09 + 0.025 * sin(k * 0.45), 0.02 * cos(k * 0.45)) for k in range(33)]
    col.tube(stolon_path, [0.018] * 33, c2, 8)
    col.main_body_done = True
    for k in range(0, 33, 2):
      px, py, pz = stolon_path[k]
      col.ball((px, py, pz), (0.042, 0.046, 0.036), c1 if k % 4 else c3, 12, 8)
      # Every trailing filament rooted INSIDE the zooid center!
      path = [
          (px, py, pz),
          (px - 0.03, py - 0.11, pz + 0.025 * sin(k)),
          (px - 0.08, py - 0.24, pz - 0.02 * cos(k)),
      ]
      col.tube(path, [0.008, 0.0055, 0.0018], c2, 5)
    return

  # Proper full 3D hollow domed bell (arched top + scalloped rim + deep subumbrella!)
  nr = 16 if sid == 'box_jellyfish' else 32
  ns = 18
  start = len(col.pts)
  for i in range(ns + 1):
    t = i / ns  # 0=inner ceiling, 0.25=lower rim, 1=outer apex
    if t < 0.25:
      u = t / 0.25
      r = w * u
      y = 0.08 + 0.05 * (1 - u)
    else:
      u = (t - 0.25) / 0.75
      r = w * (1.0 + 0.08 * sin(u * pi * 0.5) * (1 - u)) * cos(u * pi * 0.5) ** 0.68
      y = 0.08 + h * sin(u * pi * 0.5)
    for j in range(nr):
      a = 2 * pi * j / nr + (pi / 4 if sid == 'box_jellyfish' else 0)
      box_mod = (1.0 / (max(abs(cos(a)), abs(sin(a))) * 0.28 + 0.72)) * 0.92 if sid == 'box_jellyfish' else 1.0
      scallop = 0.012 * sin(8 * a) * (1 - abs(t - 0.25) * 4) if sid != 'box_jellyfish' else 0
      col.add((r * box_mod * cos(a), y + scallop, r * box_mod * sin(a)), M.mix(c1, c2, 0.35 + 0.45 * sin(t * pi)), (j / nr, t), 0)
      if i:
        u0 = start + i * nr + j
        v0 = start + i * nr + (j + 1) % nr
        col.faces.extend([(u0 - nr, v0 - nr, u0), (v0 - nr, v0, u0)])
  col.main_body_done = True

  if sid == 'portuguese_man_o_war':
    # Sculpted curved sail crest rooted deep inside the float bladder!
    col.fin((-0.14, 0.16, 0), (0.0, 0.36, 0), (0.18, 0.26, 0), 0.16, '4D5ED8', 'D868C8')
  if sid == 'moon_jellyfish':
    # 4 classic translucent horseshoe gonads seated inside the dome
    for j in range(4):
      a = j * pi / 2
      col.ball((0.085 * cos(a), 0.17, 0.085 * sin(a)), (0.042, 0.022, 0.042), c3, 10, 6)
  if sid == 'comb_jelly':
    for j in range(8):
      a = j * pi / 4
      path = [(w * 0.96 * cos(a) * sin(k * 0.14 + 0.1), 0.09 + h * 0.96 * cos(k * 0.14 + 0.1), w * 0.96 * sin(a) * sin(k * 0.14 + 0.1)) for k in range(12)]
      col.tube(path, [0.008] * 12, '9CFFF2', 5)
    return

  # 4 ruffled oral arms hanging gracefully from the inner center (y=0.14 INSIDE bell!)
  for j in range(4):
    a = j * pi / 2 + 0.3
    L = tent_len * 0.85
    path = []
    for k in range(12):
      t = k / 11
      rad = 0.045 + 0.035 * sin(t * 5 + j)
      path.append((rad * cos(a) + 0.028 * sin(t * 6 + j), 0.13 - L * t, rad * sin(a) + 0.025 * cos(t * 5 + j)))
    col.tube(path, [0.026 * (1 - 0.78 * k / 11) + 0.004 for k in range(12)], M.mix(c2, c3, 0.5), 7)

  # Outer marginal tentacles deeply rooted INSIDE the bell rim (y = 0.115!)
  for j in range(n_tent):
    a = 2 * pi * j / n_tent
    r0 = w * 0.82
    L = tent_len * rng.uniform(0.75, 1.15)
    path = []
    for k in range(12):
      t = k / 11
      rad = r0 * (1.0 - 0.25 * t)
      path.append((rad * cos(a) + 0.022 * sin(t * 5.2 + j), 0.115 - L * t, rad * sin(a) + 0.022 * cos(t * 4.8 + j)))
    col.tube(path, [0.011 * (1 - 0.82 * k / 11) + 0.0018 for k in range(12)], c2 if j % 3 == 0 else c1, 6)


# ---------------------------------------------------------------------------
# SEA ANEMONE (Image 1 on the left!) + CORALS / SEA PEN
# ---------------------------------------------------------------------------
def _sea_anemone(col, M):
  # Sculpted organic flared fleshy column (NOT a hard cylinder!)
  start = len(col.pts)
  nr, ns = 28, 12
  profile = [
      (0.02, -0.22), (0.24, -0.22), (0.22, -0.17), (0.165, -0.10),
      (0.155, -0.02), (0.178, 0.06), (0.228, 0.125), (0.205, 0.145),
      (0.12, 0.130), (0.04, 0.118),
  ]
  for i, (r, y) in enumerate(profile):
    for j in range(nr):
      a = 2 * pi * j / nr
      rib = 1.0 + 0.045 * sin(14 * a) * (0.25 if i > 8 else 1.0)
      c = M.mix('8F2D3A', 'D95B5C', min(1.0, i / 7.0)) if i < 8 else M.mix('D95B5C', 'F2B6A6', (i - 7) / 3.0)
      col.add((r * rib * cos(a), y, r * rib * sin(a)), c, (j / nr, i / (len(profile) - 1)), 0)
      if i:
        u0 = start + i * nr + j
        v0 = start + i * nr + (j + 1) % nr
        col.faces.extend([(u0 - nr, v0 - nr, u0), (v0 - nr, v0, u0)])
  col.main_body_done = True

  # 52 lush curving bulb-tip tentacles in 3 concentric rings deeply rooted INSIDE oral disc!
  rng = random.Random('sea_anemone')
  for ring_i, (n_t, r0, spread, height, th) in enumerate([
      (22, 0.195, 0.16, 0.24, 0.020),
      (18, 0.135, 0.11, 0.28, 0.018),
      (12, 0.080, 0.06, 0.25, 0.016),
  ]):
    for j in range(n_t):
      a = (2 * pi * j / n_t) + ring_i * 0.27
      H = height * rng.uniform(0.82, 1.18)
      S = spread * rng.uniform(0.85, 1.2)
      path, radii, cols = [], [], []
      c0 = M.rgb('C44956')
      c1 = M.rgb('F09EA0')
      c2 = M.rgb('FFE0D0')
      for k in range(8):
        t = k / 7
        rad = r0 + S * (t ** 1.1) + 0.015 * sin(t * 3 + j)
        y = 0.095 + H * sin(t * pi * 0.52)
        sw = 0.06 * sin(j * 1.7) * t
        path.append((rad * cos(a + sw), y, rad * sin(a + sw)))
        # Smooth rounded bubble-tip dome like real Entacmaea quadricolor anemone!
        bulb = 1.05 if k == 5 else (0.92 if k == 6 else (0.28 if k == 7 else (1.0 - 0.18 * t)))
        radii.append(max(0.004, th * bulb))
        cols.append(c0 * (1 - t) + c1 * t if t < 0.7 else c2)
      col.tube(path, radii, cols, 7)


def _coral_fixed(sid, col, M):
  rng = random.Random(sid)
  if sid == 'sea_pen':
    # Solid tapered central stalk with EVERY feather vane deeply anchored into the stalk!
    stalk = [(0.0, -0.38 + 0.75 * k / 18, 0.0) for k in range(19)]
    col.tube(stalk, [0.036 * (1 - 0.78 * k / 18) for k in range(19)], 'B84F32', 10)
    col.main_body_done = True
    for s in (-1, 1):
      for j in range(14):
        y = -0.22 + j * 0.042
        span = 0.145 * (sin(pi * (j + 1) / 15) ** 0.7)
        path = [(0.0, y, 0.0), (s * span * 0.55, y + 0.025, 0.01 * s), (s * span, y + 0.065, 0.0)]
        col.tube(path, [0.016, 0.012, 0.003], 'EC8452', 6)
    return

  # Connected recursive branching sea fan (zero floating twigs!)
  c_base = M.rgb('7A243C')
  c_tip = M.rgb('DE5470')
  col.tube([(0.0, -0.34, 0.0), (0.0, -0.18, 0.0)], [0.042, 0.028], c_base, 10)
  col.main_body_done = True

  def branch(p0, dir_v, length, radius, depth):
    p1 = p0 + dir_v * length
    col.tube([p0, (p0 + p1) * 0.5 + A([0, 0, rng.uniform(-0.012, 0.012)]), p1],
             [radius, radius * 0.78, radius * 0.62],
             c_base * (depth / 3.0) + c_tip * (1 - depth / 3.0), 6)
    if depth <= 0:
      return
    for sgn in (-1, 1):
      ang = sgn * rng.uniform(0.32, 0.58)
      ca, sa = cos(ang), sin(ang)
      nd = norm_v(A([dir_v[0] * ca - dir_v[1] * sa, dir_v[0] * sa + dir_v[1] * ca, dir_v[2] * 0.5 + rng.uniform(-0.06, 0.06)]))
      # Start slightly INSIDE p1 so every child branch overlaps solidly with parent!
      branch(p1 - dir_v * (radius * 0.6), nd, length * rng.uniform(0.68, 0.80), radius * 0.66, depth - 1)

  for d in [(-0.55, 0.83, 0), (0.0, 1.0, 0), (0.55, 0.83, 0)]:
    branch(A([0.0, -0.20, 0.0]), norm_v(A(d)), 0.24, 0.022, 3)


# ---------------------------------------------------------------------------
# CEPHALOPODS (Octopus / Squid / Cuttlefish — suckers seated FLUSH on arms!)
# ---------------------------------------------------------------------------
def _ceph_fixed(sid, col, M):
  c = {
      'reef_cuttlefish': '927358', 'common_squid': 'D59C89',
      'giant_pacific_octopus': '9E4228', 'blue_ringed_octopus': 'BD8940',
      'flamboyant_cuttlefish': '91304B', 'vampire_squid': '762429',
      'dumbo_octopus': 'CA8290', 'reef_giant_squid': '943F34',
      'colossal_squid': '8D3B36', 'kraken_giant_octopus': '622236',
  }[sid]
  squid = sid in ('reef_cuttlefish', 'common_squid', 'flamboyant_cuttlefish', 'reef_giant_squid', 'colossal_squid')
  if squid:
    col.body([(-0.51, 0, 0.015, 0.015), (-0.38, 0, 0.09, 0.088), (-0.22, 0, 0.122, 0.118), (-0.07, 0, 0.122, 0.114), (0.05, 0, 0.10, 0.095)], M.skin(c, 'F2D5B9'))
    for s in (-1, 1):
      col.fin((-0.31, 0, s * 0.05), (-0.36, 0.02, s * 0.185), (-0.46, 0.02, s * 0.21), 0.185 if 'cuttlefish' in sid else 0.115, c, 'E9B891')
  else:
    col.body([(-0.34, 0.04, 0.05, 0.05), (-0.24, 0.09, 0.165, 0.165), (-0.12, 0.10, 0.195, 0.182), (0.02, 0.05, 0.15, 0.145), (0.11, 0.01, 0.11, 0.105)], M.skin(c, 'E8BFA0'))
  # Head overlaps deeply into mantle
  col.ball((0.055, 0.01, 0), (0.125, 0.108, 0.12), c, 16, 10)
  col.eye(0.095, 0.042, 0.106, 0.040, 'DCA252')

  if sid in ('reef_giant_squid', 'colossal_squid'):
    for s in (-1, 1):
      col.tube([(0.09, 0, 0.04 * s), (0.46, -0.025, 0.07 * s), (0.82, -0.09, 0.13 * s), (1.08, -0.13, 0.08 * s)],
               [0.024, 0.016, 0.012, 0.024], c, 8)
  if sid == 'dumbo_octopus':
    for s in (-1, 1):
      col.ball((-0.12, 0.185, s * 0.145), (0.088, 0.082, 0.06), 'C17583', 12, 8)
  if sid == 'kraken_giant_octopus':
    for s in (-1, 1):
      col.tube([(-0.08, 0.08, s * 0.13), (-0.26, 0.22, s * 0.21), (-0.34, 0.30, s * 0.17)],
               [0.055, 0.036, 0.012], c, 8)

  # 8/10 arms rooted deeply INSIDE head (x=0.04) with suckers seated FLUSH on arm axis!
  n_arms = 8 + (2 if squid else 0)
  for j in range(n_arms):
    a = 2 * pi * j / n_arms
    path, radii = [], []
    for k in range(14):
      t = k / 13
      if squid:
        px = 0.05 + t * (0.58 if j >= 8 else 0.34)
        py = (0.045 + 0.065 * t) * cos(a) + 0.032 * sin(t * 5.8 + j)
        pz = (0.05 + 0.06 * t) * sin(a)
        rad = 0.028 * (1 - 0.78 * t) + 0.004
      else:
        r_out = 0.44 * t
        px = 0.03 + r_out * cos(a)
        py = -0.02 - 0.21 * t + 0.048 * sin(t * 6.5 + j)
        pz = (0.05 + r_out) * sin(a)
        rad = 0.055 * (1 - 0.80 * t) + 0.006
      path.append((px, py, pz))
      radii.append(rad)
    col.tube(path, radii, c, 8)
    # Suckers embedded FLUSH inside the underside of each arm (ZERO floating!)
    for k in range(2, 12, 2):
      p = A(path[k])
      r_k = radii[k]
      p[1] -= r_k * 0.62
      col.ball(p, (r_k * 0.58, r_k * 0.42, r_k * 0.58), '194AD1' if sid == 'blue_ringed_octopus' else 'EBC0A2', 7, 5)

  if sid == 'blue_ringed_octopus':
    # Glowing blue rings seated flush on mantle surface!
    for j in range(22):
      a = j * 2.4
      yy = (j / 11 - 1) * 0.8
      rr = sqrt(max(0.01, 1 - yy * yy))
      col.ball((-0.12 + 0.19 * rr * cos(a), 0.10 + 0.182 * yy, 0.175 * rr * sin(a)), (0.020, 0.020, 0.020), '1C6BFF', 8, 5)


# ---------------------------------------------------------------------------
# STARFISH, URCHIN, BARNACLE, NAUTILUS
# ---------------------------------------------------------------------------
def _star_fixed(sid, col, M):
  c = {'common_starfish': 'D86837', 'crown_of_thorns_starfish': '804463', 'feather_star': 'AE633C', 'basket_star': '845535'}[sid]
  count = {'common_starfish': 5, 'crown_of_thorns_starfish': 14, 'feather_star': 10, 'basket_star': 5}[sid]
  col.ball((0, 0, 0), (0.16, 0.072, 0.16), c, 18, 10)
  for j in range(count):
    a = j * 2 * pi / count
    v = A([cos(a), 0, sin(a)])
    side = A([-sin(a), 0, cos(a)])
    path = [v * (0.07 + 0.095 * k) + side * (0.028 * sin(k * 1.2)) + A([0, 0.012 * sin(k), 0]) for k in range(6)]
    rads = [0.095, 0.088, 0.072, 0.052, 0.032, 0.008] if sid == 'common_starfish' else [0.042, 0.04, 0.035, 0.027, 0.02, 0.006]
    col.tube(path, rads, c, 10)
    # Spines/pinnules rooted directly ON each interpolated arm vertex (ZERO floating!)
    for k in range(1, 5):
      p = A(path[k])
      if sid == 'common_starfish':
        col.ball(p + A([0, rads[k] * 0.72, 0]), (0.014, 0.014, 0.014), 'E8B471', 7, 5)
      else:
        for s in (-1, 1):
          d = side * s * (0.095 if sid == 'basket_star' else 0.048)
          col.tube([p, p + d * 0.55 + A([0, 0.035, 0]), p + d + v * 0.035 + A([0, 0.09 if sid == 'crown_of_thorns_starfish' else 0.018, 0])],
                   [0.014, 0.009, 0.002], 'EFAC65' if sid == 'crown_of_thorns_starfish' else c, 6)


def _sea_urchin(col, M):
  col.ball((0, 0, 0), (0.34, 0.24, 0.31), '321736', 24, 14)
  rng = random.Random('sea_urchin')
  for j in range(180):
    a = j * 2.39996
    vv = (j / 90 - 1) * 0.94
    rr = sqrt(max(0.01, 1 - vv * vv))
    p_in = A([0.28 * rr * cos(a), 0.19 * vv, 0.25 * rr * sin(a)])
    p_out = p_in * rng.uniform(1.55, 2.05)
    col.tube([p_in, p_out], [0.014, 0.0015], '5B2852', 5)


def _barnacle(col, M):
  # Shared solid rocky base connecting ALL barnacle cones!
  col.ball((0, -0.14, 0), (0.34, 0.075, 0.32), '6E655A', 20, 8)
  for j in range(5):
    x = 0.14 * cos(2 * pi * j / 5) if j > 0 else 0
    z = 0.13 * sin(2 * pi * j / 5) if j > 0 else 0
    r = 0.14 if j > 0 else 0.175
    col.tube([(x, -0.14, z), (x, -0.04, z), (x, 0.10, z), (x, 0.125, z)],
             [r, r * 0.90, r * 0.52, r * 0.34], ['E1D6C3', '9A8A78', 'E1D6C3', '423731'], 16)


def _nautilus(col, M):
  # Solid chambered spiral shell
  M.spiral(-0.07, 0.06, 0, 0.26, 'EAD6B7')
  col.main_body_done = True
  # Every tentacle rooted deeply INSIDE the shell opening!
  for j in range(14):
    a = 2 * pi * j / 14
    z = cos(a) * 0.065
    y0 = -0.04 + sin(a) * 0.045
    col.tube([(0.12, y0, z), (0.28, y0 - 0.02 + sin(a) * 0.03, z * 1.1), (0.40, y0 - 0.07 + sin(a) * 0.06, z * 1.35)],
             [0.018, 0.012, 0.003], 'AE8060', 6)


# ---------------------------------------------------------------------------
# BLUE DRAGON, SPOTTED EAGLE RAY, SAWFISH
# ---------------------------------------------------------------------------
def _blue_dragon(col, M):
  col.body([(-0.42, 0, 0.02, 0.02), (-0.28, 0.01, 0.065, 0.068), (-0.08, 0.02, 0.085, 0.095), (0.14, 0.02, 0.082, 0.092), (0.30, 0.01, 0.048, 0.055), (0.40, 0, 0.012, 0.014)], M.skin('2D68B8', 'DFE8EE'))
  for s in (-1, 1):
    for j, x in enumerate([0.16, -0.04, -0.22]):
      # Cerata fan stalk rooted INSIDE body
      col.tube([(x, 0.02, s * 0.05), (x - 0.03, 0.04, s * 0.16)], [0.022, 0.014], '4A80C8', 7)
      for k in range(5):
        ang = (k - 2) * 0.28
        col.tube([(x - 0.03, 0.04, s * 0.15), (x - 0.14 + 0.02 * k, 0.045 + 0.02 * sin(ang), s * (0.26 + 0.025 * cos(ang)))],
                 [0.012, 0.002], '153AAE' if k % 2 else 'D6DFDD', 6)


def _spotted_eagle_ray(col, M):
  c = '2A4054'
  col.body([(-0.22, 0, 0.04, 0.08), (-0.04, 0, 0.082, 0.14), (0.16, 0, 0.08, 0.15), (0.32, 0.01, 0.055, 0.085), (0.40, 0.01, 0.018, 0.025)], M.skin(c, 'E0DCD0'))
  for s in (-1, 1):
    col.fin((0.08, 0, s * 0.05), (0.12, 0.012, s * 0.35), (-0.07, 0.045, s * 0.56), 0.26, c, '486478')
    # White dorsal spots seated FLUSH on wing upper surface
    for j in range(10):
      tt = 0.28 + 0.52 * (j / 9)
      px = 0.08 * (1 - tt) + (-0.03) * tt + 0.04 * sin(j * 2.4)
      pz = s * (0.13 + 0.34 * (j / 9))
      py = 0.018 + 0.022 * (j / 9)
      col.ball((px, py, pz), (0.014, 0.009, 0.014), 'EEE7D8', 7, 5)
  col.tube([(-0.16, 0, 0), (-0.34, 0, 0), (-0.56, 0.012, 0.018), (-0.82, 0.055, 0.02)], [0.036, 0.016, 0.009, 0.002], c, 8)
  col.eye(0.24, 0.046, 0.078, 0.019)


def _sawfish(col, M):
  # Build shark body using M.large, then anchor saw teeth INSIDE blade!
  col.body([(-0.44, 0, 0.018, 0.015), (-0.32, 0, 0.045, 0.038), (-0.12, 0, 0.078, 0.068), (0.12, 0, 0.088, 0.075), (0.30, 0, 0.072, 0.068), (0.44, 0, 0.036, 0.042)], M.skin('907C54', 'C8C2AE'))
  col.fin((-0.02, 0.075, 0), (-0.05, 0.165, 0), (-0.11, 0.19, 0), 0.065, '907C54')
  col.fin((-0.41, 0, 0), (-0.45, 0.09, 0), (-0.55, 0.21, 0), 0.048, '907C54')
  col.fin((-0.41, 0, 0), (-0.45, -0.07, 0), (-0.52, -0.12, 0), 0.042, '907C54')
  for s in (-1, 1):
    col.fin((0.19, -0.025, s * 0.055), (0.13, -0.065, s * 0.15), (0.02, -0.095, s * 0.20), 0.062, '907C54')
  col.eye(0.32, 0.022, 0.058, 0.013, '785F42')
  # Solid rostrum blade + teeth deeply embedded INSIDE blade
  col.tube([(0.34, 0.012, 0), (0.62, 0.012, 0), (0.94, 0.012, 0)], [0.046, 0.032, 0.016], '907C54', 12)
  for j in range(12):
    x = 0.48 + j * 0.036
    for s in (-1, 1):
      col.tube([(x, 0.012, s * 0.008), (x + 0.005, 0.012, s * 0.058)], [0.007, 0.0012], 'EDE3C8', 5)


# ---------------------------------------------------------------------------
# CRUSTACEANS (All legs, joints, claws & antennae rooted solidly INSIDE carapace!)
# ---------------------------------------------------------------------------
def _crust_fixed(sid, col, M):
  c = {
      'hermit_crab': 'BA6740', 'shore_crab': '545B36', 'krill': 'E29C8B', 'pink_shrimp': 'DA7A6A',
      'blue_lobster': '174D9D', 'mantis_shrimp': '258D6E', 'spiny_lobster': 'A35233',
      'horseshoe_crab': '574632', 'spider_crab': 'C47542', 'king_crab': 'A33A24',
      'coconut_crab': '5D3F58', 'decorated_crab': '6C6839', 'fiddler_crab': '735143',
      'porcelain_crab': 'A25448', 'giant_isopod': 'AA9081',
  }[sid]

  if sid == 'horseshoe_crab':
    col.body([(-0.24, 0, 0.06, 0.16), (-0.06, 0, 0.10, 0.25), (0.14, 0, 0.125, 0.32), (0.28, 0, 0.095, 0.28), (0.38, 0, 0.035, 0.16)], M.skin(c, '9C8970'))
    col.tube([(-0.20, 0.01, 0), (-0.72, 0.015, 0)], [0.026, 0.003], c, 8)
    for s in (-1, 1):
      for j in range(5):
        col.tube([(-0.04 - j * 0.036, 0.01, s * 0.14), (-0.12 - j * 0.036, 0.01, s * (0.26 - j * 0.01))], [0.022, 0.003], c, 6)
    col.eye(0.18, 0.092, 0.145, 0.017)
    return

  if sid in ('krill', 'pink_shrimp', 'blue_lobster', 'mantis_shrimp', 'spiny_lobster', 'giant_isopod'):
    # Continuous overlapping armored carapace + abdomen segments
    col.body([(-0.36, -0.02, 0.045, 0.055), (-0.22, 0.01, 0.088, 0.088), (-0.05, 0.02, 0.105, 0.102), (0.12, 0.02, 0.118, 0.112), (0.26, 0.01, 0.082, 0.085), (0.32, 0, 0.032, 0.042)], M.skin(c, 'E8CBB8'))
    for s in (-1, 1):
      for j in range(5):
        x = 0.14 - j * 0.075
        col.tube([(x, -0.02, s * 0.06), (x + 0.02, -0.08, s * 0.15), (x - 0.06, -0.17, s * 0.14)], [0.018, 0.011, 0.003], c, 6)
      # Long antennae rooted deeply INSIDE head
      col.tube([(0.20, 0.04, s * 0.045), (0.36, 0.11, s * 0.10), (0.58, 0.16, s * 0.22)], [0.011, 0.007, 0.0018], 'AA7846', 6)
      if sid in ('blue_lobster', 'mantis_shrimp'):
        col.tube([(0.14, 0.0, s * 0.06), (0.28, -0.04, s * 0.15), (0.38, 0.0, s * 0.13)], [0.038, 0.046, 0.032], c, 9)
        col.ball((0.40, 0.0, s * 0.13), (0.078, 0.052, 0.048), c if sid == 'blue_lobster' else 'E36931', 12, 8)
        for d in (-1, 1):
          col.tube([(0.42, 0.018 * d, s * 0.13), (0.52, 0.012 * d, s * 0.12)], [0.028, 0.005], c, 7)
      col.fin((-0.31, -0.01, s * 0.02), (-0.40, -0.01, s * 0.07), (-0.47, 0.01, s * 0.11), 0.065, c)
    col.eye(0.24, 0.06, 0.062, 0.026, '7ECBBD' if sid == 'mantis_shrimp' else '302931')
    return

  # Crabs (shore, hermit, spider, king, coconut, decorated, fiddler, porcelain)
  col.body([(-0.24, 0, 0.04, 0.15), (-0.17, 0.01, 0.088, 0.24), (-0.04, 0.01, 0.115, 0.30), (0.09, 0.01, 0.112, 0.31), (0.18, 0.005, 0.078, 0.25), (0.23, 0, 0.032, 0.12)], M.skin(c, 'C6AE88'))
  span = 1.52 if sid == 'spider_crab' else (1.28 if sid == 'king_crab' else 1.0)
  for s in (-1, 1):
    # 4 sturdy walking legs per side deeply rooted INSIDE carapace edge!
    for j in range(4):
      x = 0.08 - j * 0.085
      u = 0.18 - j * 0.115
      p0 = (x, -0.025, s * 0.12)
      p1 = (u, -0.025, s * 0.31 * span)
      p2 = (u + 0.02, 0.025, s * (0.42 - j * 0.018) * span)
      p3 = (u - 0.04, -0.065, s * 0.50 * span)
      p4 = (u - 0.08, -0.175, s * 0.53 * span)
      col.tube([p0, p1, p2, p3, p4], [0.036, 0.032, 0.025, 0.018, 0.004], c, 8)
      col.ball(p2, (0.026, 0.026, 0.026), M.mix(c, 'A8885C', 0.4), 8, 6)
    # Big claw arm + palm + pincer fingers connected cleanly!
    big = 1.45 if (sid in ('fiddler_crab', 'porcelain_crab') and s > 0) else 1.0
    col.tube([(0.12, -0.02, s * 0.12), (0.24, -0.03, s * 0.29), (0.34, 0.015, s * 0.27)], [0.048, 0.056, 0.048], c, 9)
    col.ball((0.36, 0.02, s * 0.24), (0.085 * big, 0.064 * big, 0.092 * big), M.mix(c, '9B8356', 0.35), 12, 8)
    for f in (-1, 1):
      col.tube([(0.39, 0.02 + f * 0.022 * big, s * 0.22), (0.46, 0.02 + f * 0.036 * big, s * 0.15), (0.49, 0.018, s * 0.095)],
               [0.038 * big, 0.021 * big, 0.004], M.mix(c, 'C49C62', 0.45), 8)
    # Eye stalk rooted INSIDE front carapace!
    col.tube([(0.13, 0.035, s * 0.11), (0.20, 0.088, s * 0.145)], [0.022, 0.016], c, 8)
  col.eye(0.20, 0.090, 0.145, 0.024, '352F23')
  if sid == 'hermit_crab':
    M.spiral(-0.21, 0.12, 0, 0.24, 'B8926A')
  if sid == 'decorated_crab':
    col.ball((-0.10, 0.095, 0), (0.14, 0.085, 0.14), '648842', 12, 8)
