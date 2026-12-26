"""
Reference-accurate anatomical hero rebuilds for the 5 showcase species (+ close siblings):
- megamouth_shark, basking_shark (real wide gaping mouth + white lip band + bulbous snout + proud eyes)
- bluefin_tuna, yellowfin_tuna (real torpedo body, proud golden-ringed eye, curved mouth/gill, 8 yellow finlets, lunate tail, black keel)
- blue_button_jelly (real Porpita porpita: golden-bronze concentric radial float + sapphire halo of delicate curved beaded tentacles)
- sea_pen (real Pennatulacea: curved bulbous peduncle + lush overlapping curved feather plumes with cream polyp buds)
- mantis_shrimp (real Odontodactylus scyllarus: emerald segmented armor + high stalked compound eyes + folded smasher clubs + crimson-orange legs + blue-rimmed tail fan)
- reef_mandarin_dragonet (real Synchiropus splendidus: plump scaleless body + tall male dorsal pennant spine + broad forward pelvic fans + psychedelic swirls baked at full tile res)
- hammerhead_shark (real Sphyrna mokarran: wide flattened T-shaped cephalofoil with subtle center notch + lateral eye tips + towering falcate first dorsal fin)
"""
import math, random
import numpy as np
from math import cos, pi, sin, sqrt

A = np.array


def build_hero_anatomy(sid, col, M):
  if sid == 'megamouth_shark':
    _megamouth(col, M)
    return True
  if sid == 'basking_shark':
    _basking_shark(col, M)
    return True
  if sid in ('bluefin_tuna', 'yellowfin_tuna'):
    _tuna(sid, col, M)
    return True
  if sid == 'blue_button_jelly':
    _porpita(col, M)
    return True
  if sid == 'sea_pen':
    _sea_pen_real(col, M)
    return True
  if sid == 'mantis_shrimp':
    _peacock_mantis(col, M)
    return True
  if sid == 'reef_mandarin_dragonet':
    _mandarin_dragonet(col, M)
    return True
  if sid == 'hammerhead_shark':
    _hammerhead(col, M)
    return True
  return False


def _smooth_loft_rows(rows, steps):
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


def _basking_shark(col, M):
  # Real Cetorhinus maximus (Basking Shark):
  # Smooth conical-blunt overhanging shark snout (NO cannon hole!), clean underside U-shaped
  # mouth line recessed cleanly under the snout (NO floating white chin saucer!),
  # 5 HUGE sweeping wrap-around gill slits encircling the throat, tall triangular dorsal fin,
  # lunate crescent tail, uniform slate-brown-grey countershading (NO bullseye rings!).
  top = '4A4E4B'
  mid = '6E726E'
  bot = 'C8CBC4'

  def paint(x, ca, sa):
    f = min(1.0, max(0.0, (0.32 - ca) * 1.48))
    return M.mix(top, mid, f / 0.48) if f < 0.48 else M.mix(mid, bot, min(1.0, (f - 0.48) / 0.52))

  rows = [
      (-0.46,  0.000, 0.012, 0.010),
      (-0.36,  0.000, 0.028, 0.022),
      (-0.22,  0.000, 0.056, 0.044),
      (-0.04,  0.000, 0.088, 0.072),
      ( 0.14,  0.002, 0.106, 0.088),
      ( 0.29,  0.006, 0.098, 0.086),
      ( 0.39,  0.010, 0.072, 0.068),
      ( 0.46,  0.014, 0.040, 0.040),
      ( 0.505, 0.016, 0.014, 0.015),  # Smooth natural overhanging conical snout tip!
  ]
  col.body(rows, paint, 32)

  # Clean underside U-shaped jaw groove (NO hollow hole, NO protruding white pancake!)
  for s in (-1, 1):
    mouth_p = [(0.26, -0.048, s * 0.072), (0.34, -0.042, s * 0.064), (0.41, -0.028, s * 0.044), (0.455, -0.016, 0.0)]
    col.tube(mouth_p, [0.003, 0.008, 0.007, 0.004], '201A1E', 6)
    # Iconic 5 HUGE wrap-around basking shark gill slits!
    for g in range(5):
      gx = 0.14 + g * 0.026
      gz = s * (0.088 - g * 0.001)
      g_path = [(gx + 0.008, 0.076, gz * 0.72), (gx - 0.004, 0.022, gz), (gx - 0.002, -0.038, gz * 0.96), (gx + 0.008, -0.076, gz * 0.68)]
      col.tube(g_path, [0.0025, 0.0065, 0.0065, 0.0025], '181A1E', 6)
    # Broad swept pectoral & pelvic fins
    col.fin((0.16, -0.052, s * 0.072), (0.09, -0.098, s * 0.175), (-0.03, -0.118, s * 0.255), 0.068, top, '2E3330')
    col.fin((-0.16, -0.050, s * 0.044), (-0.20, -0.082, s * 0.092), (-0.26, -0.094, s * 0.116), 0.040, mid)

  # Tall upright triangular first dorsal, small second dorsal, anal & crescent lunate tail!
  col.fin((0.08, 0.094, 0), (0.02, 0.205, 0), (-0.07, 0.255, 0), 0.076, top, mid)
  col.fin((-0.24, 0.046, 0), (-0.27, 0.095, 0), (-0.33, 0.108, 0), 0.036, top)
  col.fin((-0.24, -0.044, 0), (-0.27, -0.082, 0), (-0.33, -0.096, 0), 0.032, mid)
  col.fin((-0.44, 0.0, 0), (-0.49, 0.118, 0), (-0.58, 0.235, 0), 0.058, top, '292D2B')
  col.fin((-0.44, 0.0, 0), (-0.49, -0.092, 0), (-0.56, -0.178, 0), 0.050, top, '292D2B')

  # Proud clearly visible lateral eyes forward of the giant gill arches!
  col.eye(0.365, 0.026, 0.072, 0.020, '887E62')


def _megamouth(col, M):
  # Real Megachasma pelagios: wide bulbous rounded tadpole head with smooth integrated
  # smiling jaw arch + subtle silvery-white upper-lip reflective band (NO floating white chin pad!).
  top = '2E3540'
  mid = '525864'
  bot = 'CCC5B8'

  def paint(x, ca, sa):
    f = min(1.0, max(0.0, (0.30 - ca) * 1.45))
    return M.mix(top, mid, f / 0.48) if f < 0.48 else M.mix(mid, bot, min(1.0, (f - 0.48) / 0.52))

  rows = [
      (-0.48,  0.000, 0.008, 0.007),
      (-0.40,  0.000, 0.024, 0.019),
      (-0.27,  0.000, 0.044, 0.036),
      (-0.10,  0.000, 0.072, 0.060),
      ( 0.08,  0.000, 0.095, 0.082),
      ( 0.24,  0.004, 0.104, 0.096),
      ( 0.36,  0.008, 0.096, 0.098),
      ( 0.44,  0.012, 0.074, 0.086),
      ( 0.492, 0.015, 0.042, 0.056),  # Smooth wide rounded bulbous head front!
  ]
  col.body(rows, paint, 32)

  # Integrated wide arched mouth groove right along the blunt front contour + iconic silvery upper-lip band!
  lip_pts = [(0.34 + 0.145 * sin(t), -0.010 + 0.016 * sin(t), 0.084 * cos(t)) for t in np.linspace(-pi * 0.48, pi * 0.48, 20)]
  col.tube(lip_pts, [0.0075] * 20, 'E8F0F8', 7)
  groove_pts = [(0.34 + 0.142 * sin(t), -0.020 + 0.012 * sin(t), 0.082 * cos(t)) for t in np.linspace(-pi * 0.46, pi * 0.46, 20)]
  col.tube(groove_pts, [0.006] * 20, '1D1318', 6)

  for s in (-1, 1):
    for g in range(5):
      gx = 0.16 + g * 0.024
      gz = s * (0.088 + g * 0.0025)
      col.tube([(gx + 0.004, 0.044, gz * 0.90), (gx - 0.004, 0.0, gz), (gx + 0.002, -0.044, gz * 0.88)],
               [0.002, 0.0048, 0.002], '191B20', 6)
    col.fin((0.18, -0.038, s * 0.072), (0.11, -0.088, s * 0.185), (-0.04, -0.112, s * 0.265), 0.074, top, '252B36')
    col.fin((-0.18, -0.042, s * 0.044), (-0.22, -0.072, s * 0.085), (-0.27, -0.084, s * 0.105), 0.038, mid)

  col.fin((0.02, 0.088, 0), (-0.01, 0.185, 0), (-0.09, 0.215, 0), 0.072, top, mid)
  col.fin((-0.26, 0.038, 0), (-0.28, 0.075, 0), (-0.33, 0.085, 0), 0.032, top)
  col.fin((-0.44, 0.0, 0), (-0.49, 0.115, 0), (-0.61, 0.225, 0), 0.056, top, '20252E')
  col.fin((-0.44, 0.0, 0), (-0.48, -0.068, 0), (-0.54, -0.108, 0), 0.042, mid)
  col.eye(0.355, 0.036, 0.098, 0.022, '948462')


def _tuna(sid, col, M):
  # Real Thunnus thynnus / yellowfin: powerful metallic torpedo body, proud golden-silver eye,
  # curved tuna mouth & operculum, 8 bright yellow black-edged finlets, black caudal keel, lunate tail!
  is_yellow = (sid == 'yellowfin_tuna')
  top = '163C6B' if is_yellow else '102E59'
  mid = '346FA3' if is_yellow else '2D6496'
  bot = 'DCE8F0'
  finlet_c = 'FFD62E'
  fin_c = 'F0BE28' if is_yellow else '355A82'
  fin2_c = 'E8B526' if is_yellow else '946042'

  def paint(x, ca, sa):
    f = min(1.0, max(0.0, (0.34 - ca) * 1.35))
    if f < 0.45:
      c = M.mix(top, mid, f / 0.45)
    else:
      c = M.mix(mid, bot, min(1.0, (f - 0.45) / 0.55))
    # Subtle iridescent flank shimmer bars
    if -0.22 < x < 0.16 and -0.2 < ca < 0.35:
      bar = 0.5 + 0.5 * sin(x * 75)
      c = c * (0.95 + 0.08 * bar)
    return c

  rows = [
      (-0.38, 0.00, 0.015, 0.013),
      (-0.30, 0.00, 0.036, 0.028),
      (-0.20, 0.00, 0.082, 0.064),
      (-0.08, 0.00, 0.132, 0.098),
      ( 0.08, 0.00, 0.156, 0.114),
      ( 0.22, 0.00, 0.144, 0.106),
      ( 0.33, 0.00, 0.106, 0.082),
      ( 0.41, 0.00, 0.062, 0.052),
      ( 0.46, 0.00, 0.020, 0.019),
  ]
  col.body(rows, paint, 32)

  # Smooth curved operculum gill cover & crisp recessed tuna mouth
  for s in (-1, 1):
    col.tube([(0.24, 0.072, s * 0.090), (0.205, 0.005, s * 0.108), (0.245, -0.078, s * 0.086)],
             [0.0025, 0.0055, 0.0025], '1E3348', 6)
    col.tube([(0.34, -0.028, s * 0.068), (0.405, -0.022, s * 0.044), (0.456, -0.008, 0.0)],
             [0.002, 0.0048, 0.002], '1A2029', 6)
    # Short swept pectoral fins (<80% head length, tucked close to flank!)
    col.fin((0.18, -0.028, s * 0.092), (0.09, -0.052, s * 0.155), (-0.01, -0.064, s * 0.185), 0.048, mid, '1C3958')
    # Prominent BLACK horizontal caudal keel ridges!
    col.tube([(-0.37, 0.0, s * 0.020), (-0.28, 0.0, s * 0.044)], [0.004, 0.008], '141920', 6)

  # Depressible first dorsal + tall swept second dorsal + anal fin
  col.fin((0.12, 0.140, 0), (0.07, 0.235, 0), (-0.02, 0.175, 0), 0.105, fin_c, top)
  col.fin((-0.05, 0.125, 0), (-0.09, 0.245 if is_yellow else 0.215, 0), (-0.18, 0.265 if is_yellow else 0.230, 0), 0.058, fin2_c, '3B2D24')
  col.fin((-0.06, -0.120, 0), (-0.10, -0.225 if is_yellow else -0.200, 0), (-0.18, -0.245 if is_yellow else -0.215, 0), 0.052, fin2_c, '2C2824')

  # 7 iconic bright yellow black-edged finlets on top AND bottom of tail trunk!
  for sgn in (1, -1):
    for j in range(7):
      fx = -0.16 - j * 0.026
      fy = sgn * (0.098 - j * 0.0115)
      col.fin((fx, fy, 0), (fx - 0.008, fy + sgn * 0.024, 0), (fx - 0.022, fy + sgn * 0.022, 0), 0.013, finlet_c, '1A1E24')

  # Deeply forked crescent (lunate) tail fin!
  for sgn in (1, -1):
    col.fin((-0.36, sgn * 0.010, 0), (-0.41, sgn * 0.105, 0), (-0.50, sgn * 0.225, 0), 0.058, top, fin_c if is_yellow else '1E3F66')

  # Proud, crisp, clearly visible lateral eye with golden-silver iris ring!
  col.eye(0.325, 0.036, 0.088, 0.028, 'D8C374')


def _porpita(col, M):
  # Real Porpita porpita (Blue Button Jelly):
  # Golden-bronze concentric-ringed chitin float disc + vivid sapphire fleshy outer mantle rim
  # + radial horizontal-then-drooping halo skirt of delicate beaded sapphire & turquoise tentacles!
  nr, ns = 40, 20
  start = len(col.pts)
  for i in range(ns + 1):
    t = i / ns  # 0=bottom center, 0.30=outer rim, 1=top dome apex
    if t < 0.30:
      u = t / 0.30
      r = 0.275 * u
      y = 0.055 - 0.020 * sin(u * pi * 0.5)
      c = M.mix('164CA8', '1FA2E8', u)
    else:
      u = (t - 0.30) / 0.70
      r = 0.275 * cos(u * pi * 0.5) ** 0.78
      # Concentric beaded float ridges on top dome!
      rings = 0.006 * sin(u * 38.0) * (1 - u * 0.4)
      y = 0.055 + 0.095 * sin(u * pi * 0.5) + rings
      if u < 0.22:
        # Vivid electric-sapphire outer fleshy margin collar!
        c = M.mix('1152B8', '32BAFF', u / 0.22)
      elif u < 0.42:
        # Transition rim into amber-bronze chitin float!
        f = (u - 0.22) / 0.20
        c = M.mix('38AEE6', 'C89A52', f)
      else:
        # Iconic golden-amber / warm bronze concentric float disc with paler central pore!
        c = M.mix('B88438', 'EDD292', 0.35 + 0.35 * sin(u * 38.0) + 0.3 * (u - 0.42))
    for j in range(nr):
      a = 2 * pi * j / nr
      col.add((r * cos(a), y, r * sin(a)), c, (j / nr, t), 0)
      if i:
        u0 = start + i * nr + j
        v0 = start + i * nr + (j + 1) % nr
        col.faces.extend([(u0 - nr, v0 - nr, u0), (v0 - nr, v0, u0)])
  col.main_body_done = True

  # Delicate golden-blue radial halo skirt: tentacles sweep HORIZONTALLY OUTWARD FIRST from rim,
  # then gracefully curve downward like floating silk threads with tiny turquoise bead tips!
  rng = random.Random('porpita_v3')
  for ring_i, (n_t, r_start, out_reach, drop, thick) in enumerate([
      (30, 0.245, 0.22, 0.34, 0.0095),
      (20, 0.195, 0.14, 0.40, 0.0080),
      (12, 0.115, 0.06, 0.28, 0.0070),
  ]):
    for j in range(n_t):
      a = 2 * pi * j / n_t + ring_i * 0.19
      reach = out_reach * rng.uniform(0.84, 1.18)
      dr = drop * rng.uniform(0.78, 1.22)
      c0 = M.rgb('134FB8')
      c1 = M.rgb('24A8FF')
      c2 = M.rgb('7CF6FF') if j % 2 else M.rgb('A688FF')
      path, radii, cols = [], [], []
      steps = 9
      for k in range(steps):
        t = k / (steps - 1)
        rad = r_start + reach * (t ** 0.62)
        y = 0.062 - dr * (t ** 1.85) + 0.012 * sin(t * 5.0 + j)
        sw = 0.045 * t * sin(j * 2.1)
        path.append((rad * cos(a + sw), y, rad * sin(a + sw)))
        radii.append(max(0.0022, thick * (1.0 - 0.72 * t) * (1.35 if k == steps - 1 else 1.0)))
        cols.append(c0 * (1 - t) + c1 * t if t < 0.6 else c1 * (1 - (t - 0.6) / 0.4) + c2 * ((t - 0.6) / 0.4))
      col.tube(path, radii, cols, 6)
      # Tiny luminous turquoise nematocyst bead at tentacle tip!
      col.ball(path[-1], (0.0085, 0.0085, 0.0085), c2, 5, 3)


def _sea_pen_real(col, M):
  # Real Pennatulacea: curved swollen fleshy peduncle base + tapered rachis + lush overlapping
  # upward-sweeping curved feather plumes (pinnae) lined with delicate pale cream polyp buds!
  stalk_pts, stalk_r, stalk_c = [], [], []
  for k in range(22):
    t = k / 21
    x = 0.032 * sin(t * pi * 0.9)
    y = -0.38 + 0.78 * t
    # Swollen bulbous peduncle root at bottom (t < 0.25), sleek tapered rachis above!
    if t < 0.14:
      r = 0.014 + 0.038 * sin(t / 0.14 * pi * 0.5)
    elif t < 0.28:
      r = 0.052 - 0.022 * ((t - 0.14) / 0.14)
    else:
      r = 0.030 * (1.0 - 0.78 * ((t - 0.28) / 0.72))
    stalk_pts.append((x, y, 0.0))
    stalk_r.append(max(0.005, r))
    stalk_c.append(M.mix('C95C42', 'E88B5A', t) if t > 0.25 else M.mix('B84B3C', 'D46A52', t / 0.25))
  col.tube(stalk_pts, stalk_r, stalk_c, 12)
  col.main_body_done = True

  # 15 pairs of lush, gracefully curved overlapping feather-leaf plumes!
  for s in (-1, 1):
    for j in range(15):
      t = j / 14
      y0 = -0.14 + 0.50 * t
      x0 = 0.032 * sin((0.30 + 0.65 * t) * pi * 0.9)
      span = 0.19 * (sin(pi * (0.12 + 0.82 * t)) ** 0.72)
      lift = 0.085 + 0.065 * (1 - t)
      col.fin(
          (x0, y0, 0.0),
          (x0 + s * span * 0.62, y0 + lift * 0.55, s * 0.012),
          (x0 + s * span, y0 + lift * 1.15, s * 0.004),
          0.028 * (0.55 + 0.55 * sin(pi * (0.15 + 0.78 * t))),
          'DC5C3C', 'FFBE82'
      )
      for p_i in (0.42, 0.82):
        px = x0 + s * span * p_i
        py = y0 + lift * (p_i ** 1.15) + 0.008
        col.ball((px, py, s * 0.008), (0.009, 0.009, 0.009), 'FFF0D8', 5, 3)


def _peacock_mantis(col, M):
  # Real Odontodactylus scyllarus (Peacock Mantis Shrimp):
  # Emerald-turquoise overlapping armored dorsal plates + leopard-spotted front carapace +
  # high stalked compound eyes + folded orange smasher clubs + crimson-orange legs + blue-rimmed tail fan!
  # Main curved armored torso running tail (-0.38) -> head (+0.32)
  rows = [
      (-0.36, -0.02, 0.030, 0.068),
      (-0.26,  0.00, 0.062, 0.088),
      (-0.14,  0.01, 0.078, 0.098),
      (-0.02,  0.02, 0.082, 0.096),
      ( 0.10,  0.02, 0.078, 0.086),
      ( 0.22,  0.015, 0.064, 0.074),
      ( 0.31,  0.005, 0.038, 0.052),
  ]
  def paint(x, ca, sa):
    # Vivid emerald-jade back with dark inter-segment borders & warm cream-rose underside
    seg = abs(sin((x + 0.35) * 34))
    if ca < -0.25:
      return M.rgb('D99568')
    base = M.mix('0A6E63', '19C49E', 0.35 + 0.65 * max(0.0, ca))
    if seg < 0.16:
      base = M.mix('082E30', 'E04F26', 0.25)
    # Leopard dark spots on front carapace
    if x > 0.08 and ca > 0.05 and sin(x * 110 + sa * 24) > 0.72:
      return M.rgb('14282A')
    return base
  col.body(rows, paint, 28)

  # Raised overlapping dorsal armor plate rims (distinct segmented silhouette!)
  for j in range(6):
    rx = -0.28 + j * 0.082
    col.tube([(rx, 0.035, -0.078), (rx + 0.012, 0.084, 0.0), (rx, 0.035, 0.078)],
             [0.012, 0.015, 0.012], '0C4F4A' if j % 2 else '18A68C', 7)

  # High prominent STALKED COMPOUND EYES (signature mantis shrimp silhouette!)
  for s in (-1, 1):
    col.tube([(0.26, 0.04, s * 0.028), (0.31, 0.095, s * 0.048)], [0.015, 0.014], '2CC8A2', 8)
    col.ball((0.32, 0.105, s * 0.052), (0.028, 0.024, 0.026), 'E6A8B8', 12, 8)
    # Dark horizontal pseudopupil mid-band across compound eye!
    col.tube([(0.344, 0.105, s * 0.036), (0.347, 0.105, s * 0.068)], [0.006, 0.006], '181622', 6)

  # Vivid scarlet-orange feathered raptorial SMASHER clubs folded cleanly UNDER chest!
  for s in (-1, 1):
    # Upper arm tucked down -> elbow -> bulbous folded white/orange hammer club!
    col.tube([(0.16, -0.01, s * 0.062), (0.24, -0.085, s * 0.092), (0.31, -0.055, s * 0.072), (0.24, -0.025, s * 0.052)],
             [0.026, 0.028, 0.034, 0.022], ['18B894', 'F25B2A', 'FFD8C2', 'F25B2A'], 9)
    # Peacock meral eyespot on inner folded joint!
    col.ball((0.23, -0.078, s * 0.108), (0.016, 0.016, 0.009), '1A88FF', 8, 5)

    # 6 bright crimson-orange swimming/walking legs per side (NOT thin green toothpicks!)
    for j in range(6):
      lx = 0.09 - j * 0.068
      col.tube([(lx, -0.035, s * 0.072), (lx + 0.015, -0.092, s * 0.145), (lx - 0.035, -0.145, s * 0.165)],
               [0.017, 0.013, 0.005], ['149C7E', 'F25024', 'FF8C3B'], 7)

    # Sweeping crimson-orange fanned antennae + forked anterior antennules
    col.tube([(0.29, 0.018, s * 0.036), (0.42, 0.045, s * 0.115), (0.56, 0.062, s * 0.225)],
             [0.011, 0.007, 0.002], 'F26A30', 6)
    col.fin((0.28, 0.008, s * 0.042), (0.36, 0.005, s * 0.095), (0.42, 0.002, s * 0.115), 0.024, 'E84A24', '1F85FF')

    # Dramatic PEACOCK TAIL FAN (red uropods edged in electric cobalt blue!)
    col.fin((-0.31, -0.01, s * 0.048), (-0.42, -0.01, s * 0.135), (-0.50, 0.0, s * 0.165), 0.064, 'E84324', '1D72FF')
    col.fin((-0.33, -0.005, s * 0.028), (-0.45, -0.005, s * 0.088), (-0.52, 0.0, s * 0.105), 0.048, 'F26B2E', '2295FF')
  # Central green-orange telson shield
  col.fin((-0.34, 0.0, 0.0), (-0.44, 0.01, 0.0), (-0.51, 0.0, 0.0), 0.068, '0B7A68', 'F05A28')


def _mandarin_dragonet(col, M):
  # Real Synchiropus splendidus (Mandarin Dragonet):
  # Plump scaleless cylindrical body tapering smoothly toward tail, rounded snub head with
  # cute upturned fleshy lips, high-set large proud dragonet eyes, iconic tall swept male
  # first dorsal pennant spine, broad forward fan-shaped pelvic fins, rounded pectorals & tail!
  rows = [
      (-0.37,  0.000, 0.022, 0.014),
      (-0.28,  0.000, 0.048, 0.028),
      (-0.16,  0.002, 0.084, 0.056),
      (-0.02,  0.005, 0.112, 0.082),
      ( 0.13,  0.008, 0.120, 0.094),
      ( 0.27,  0.006, 0.106, 0.092),
      ( 0.37,  0.002, 0.078, 0.076),
      ( 0.43,  0.000, 0.046, 0.050),
      ( 0.465, 0.000, 0.018, 0.022),
  ]
  # Smooth base color fallback (actual psychedelic swirl ribbons painted at full 341px tile res in upgrade_all_pbr.py!)
  col.body(rows, lambda x, ca, sa: M.mix('168EF0', '1AC8FF', max(0.0, ca)), 32)

  # Cute protruding fleshy upturned dragonet lips + subtle mouth line
  col.tube([(0.438, -0.016, -0.024), (0.468, -0.004, 0.0), (0.438, -0.016, 0.024)],
           [0.007, 0.009, 0.007], 'FF8D2E', 7)
  col.tube([(0.440, -0.010, -0.020), (0.462, -0.002, 0.0), (0.440, -0.010, 0.020)],
           [0.003, 0.004, 0.003], '161822', 6)
  # Subtle curved gill cover slit
  for s in (-1, 1):
    col.tube([(0.24, 0.050, s * 0.078), (0.215, 0.002, s * 0.094), (0.24, -0.048, s * 0.080)],
             [0.0025, 0.005, 0.0025], '0E2038', 6)

  # Iconic TALL swept male first dorsal pennant spine + sweeping rounded second dorsal!
  col.fin((0.18, 0.110, 0), (0.14, 0.255, 0), (0.04, 0.345, 0), 0.048, '1A8CFF', 'FF7E1F')
  col.fin((0.02, 0.108, 0), (-0.08, 0.205, 0), (-0.23, 0.165, 0), 0.115, '1696F2', 'FF8626')
  # Sweeping rounded anal fin
  col.fin((-0.02, -0.102, 0), (-0.11, -0.175, 0), (-0.24, -0.130, 0), 0.098, '1688E6', 'FF8626')
  # Broad rounded caudal tail fan (vibrant striped orange & cyan!)
  col.fin((-0.34, 0.0, 0), (-0.43, 0.072, 0), (-0.51, 0.118, 0), 0.058, '1B9CFF', 'FF781E')
  col.fin((-0.34, 0.0, 0), (-0.43, -0.072, 0), (-0.51, -0.118, 0), 0.058, '1B9CFF', 'FF781E')
  col.fin((-0.34, 0.0, 0), (-0.45, 0.0, 0), (-0.53, 0.0, 0), 0.068, 'FF8224', '1AC6FF')

  # Signature BROAD FORWARD-SET pelvic fan fins ("walking" dragonet fins) + rounded fan pectorals!
  for s in (-1, 1):
    col.fin((0.22, -0.082, s * 0.042), (0.20, -0.148, s * 0.115), (0.12, -0.168, s * 0.155), 0.058, '168EF0', 'FF8222')
    col.fin((0.18, -0.008, s * 0.084), (0.11, -0.025, s * 0.158), (0.02, -0.032, s * 0.185), 0.058, '1CAEFF', 'FF9432')

  # High-set large proud dragonet eyes with bright glowing red-orange iris!
  col.eye(0.325, 0.058, 0.082, 0.030, 'F24A1E')


def _hammerhead(col, M):
  # Real Sphyrna mokarran (Great Hammerhead Shark):
  # Wide flattened T-shaped cephalofoil with subtle center-front indentation (notch),
  # lateral eyes seated flush at the extreme outer tips, exceptionally TALL upright sickle-shaped
  # (falcate) first dorsal fin, deeply notched second dorsal, sweeping upper tail lobe, 5 crisp gill slits!
  top = '586A72'
  mid = '8E9EA4'
  bot = 'F0EFE8'

  def paint(x, ca, sa):
    f = min(1.0, max(0.0, (0.34 - ca) * 1.48))
    if f < 0.45:
      return M.mix(top, mid, f / 0.45)
    return M.mix(mid, bot, min(1.0, (f - 0.45) / 0.55))

  rows = [
      (-0.46, 0.000, 0.012, 0.010),
      (-0.36, 0.000, 0.028, 0.022),
      (-0.22, 0.000, 0.052, 0.042),
      (-0.06, 0.000, 0.078, 0.066),
      ( 0.10, 0.002, 0.094, 0.078),
      ( 0.24, 0.004, 0.092, 0.080),
      ( 0.34, 0.006, 0.074, 0.074),
      ( 0.41, 0.008, 0.048, 0.058),
      ( 0.44, 0.008, 0.028, 0.042),
  ]
  col.body(rows, paint, 32)

  # Sculpted wide flattened T-shaped CEPHALOFoil (hammer wing) with subtle center-front notch!
  # Built as a smooth lateral loft from left tip (-Z) -> center notch -> right tip (+Z)!
  c_pts = []
  n_lat = 28
  n_prof = 18
  start = len(col.pts)
  for i in range(n_lat + 1):
    s = -1.0 + 2.0 * (i / n_lat)  # -1 = left tip, 0 = center, +1 = right tip
    a_s = abs(s)
    z = s * 0.255
    # Broad nearly-straight leading edge with signature Sphyrna mokarran subtle center-front notch
    notch = 0.022 * math.exp(-((a_s / 0.14) ** 2))
    sweep_back = 0.055 * (a_s ** 2.1)
    x_lead = 0.468 - notch - sweep_back
    chord = 0.118 * (1.0 - 0.32 * (a_s ** 2.4))
    # Flattened hydrofoil vertical thickness, tapering smoothly to rounded outer eye pods
    thick = 0.030 * (1.0 - 0.28 * (a_s ** 1.6)) * (0.72 if a_s > 0.85 else 1.0)
    x_mid = x_lead - chord * 0.5
    u = 0.85 + 0.12 * (1.0 - a_s)
    for j in range(n_prof):
      ang = 2 * pi * j / n_prof
      ca, sa = cos(ang), sin(ang)
      px = x_mid + ca * chord * 0.5
      # Slightly flatter belly underside than arched top foil
      py = 0.008 + sa * thick * (1.05 if sa >= 0 else 0.72)
      col_c = M.mix(top, mid, 0.25 + 0.35 * max(0.0, -sa)) if sa >= -0.1 else M.mix(mid, bot, min(1.0, (-sa - 0.1) * 1.4))
      col.add((px, py, z), col_c, (0.86 + 0.10 * (1.0 - a_s), 0.5 - 0.45 * sa), 0)
      if i:
        u0 = start + i * n_prof + j
        v0 = start + i * n_prof + (j + 1) % n_prof
        col.faces.extend([(u0 - n_prof, v0 - n_prof, u0), (v0 - n_prof, v0, u0)])
  # Cap both outer lateral tips cleanly
  for i in range(1, n_prof - 1):
    last = start + n_lat * n_prof
    col.faces.extend([(start, start + i + 1, start + i), (last, last + i, last + i + 1)])

  # Eyes seated cleanly RIGHT AT THE EXTREME OUTER LATERAL TIPS of the cephalofoil!
  col.eye_counter += 1
  for sgn in (-1, 1):
    ex, ey, ez = 0.376, 0.008, sgn * 0.254
    r_e = 0.017
    e_start = len(col.pts)
    ec_p = A([ex, ey, ez], float)
    lat, lon = 8, 14
    for i in range(lat + 1):
      a = pi * i / lat
      for j in range(lon):
        q = 2 * pi * j / lon
        uu = -cos(a)
        vv = sin(a) * cos(q)
        hh = sin(a) * sin(q)
        px = ex + uu * r_e
        py = ey + vv * r_e
        pz = sgn * (abs(ez) + hh * r_e * 0.48)
        col.add((px, py, pz), 'B69E60', (0.5 + uu * 0.45, 0.5 - vv * 0.45), 2)
    for i in range(lat):
      for j in range(lon):
        nj = (j + 1) % lon
        a0 = e_start + i * lon + j
        b0 = e_start + (i + 1) * lon + j
        c0 = e_start + (i + 1) * lon + nj
        d0 = e_start + i * lon + nj
        for t0, t1, t2 in ((a0, b0, c0), (a0, c0, d0)):
          p0, p1, p2 = A(col.pts[t0]), A(col.pts[t1]), A(col.pts[t2])
          fn = np.cross(p1 - p0, p2 - p0)
          cen = (p0 + p1 + p2) / 3.0
          if float(np.dot(fn, cen - ec_p)) < 0.0:
            col.faces.append((t0, t2, t1))
          else:
            col.faces.append((t0, t1, t2))
  col.eye_counter -= 1

  # Underside crescent shark mouth + 5 crisp curved gill slits per side
  for s in (-1, 1):
    col.tube([(0.34, -0.026, s * 0.056), (0.39, -0.022, s * 0.036), (0.415, -0.016, 0.0)],
             [0.0022, 0.0055, 0.003], '241E22', 6)
    for g in range(5):
      gx = 0.165 + g * 0.019
      gz = s * (0.078 + g * 0.001)
      col.tube([(gx + 0.004, 0.036, gz * 0.90), (gx - 0.004, 0.002, gz), (gx + 0.003, -0.034, gz * 0.88)],
               [0.0014, 0.0038, 0.0014], '1C2026', 6)
    # Broad swept pectoral fins & crisp pelvic fins
    col.fin((0.18, -0.044, s * 0.062), (0.10, -0.095, s * 0.165), (-0.01, -0.118, s * 0.245), 0.062, top, '3D4B52')
    col.fin((-0.14, -0.048, s * 0.040), (-0.18, -0.082, s * 0.084), (-0.23, -0.096, s * 0.108), 0.034, mid)

  # Iconic EXCEPTIONALLY TALL upright sickle-shaped (falcate) first dorsal fin!
  col.fin((0.12, 0.086, 0), (0.06, 0.225, 0), (-0.03, 0.305, 0), 0.068, top, '3C4B52')
  # Tall deeply notched second dorsal & anal fins
  col.fin((-0.24, 0.042, 0), (-0.27, 0.105, 0), (-0.34, 0.125, 0), 0.038, top, mid)
  col.fin((-0.23, -0.038, 0), (-0.26, -0.085, 0), (-0.33, -0.102, 0), 0.032, mid)
  # Long sweeping upper tail lobe + crisp shorter lower tail lobe
  col.fin((-0.44, 0.0, 0), (-0.50, 0.135, 0), (-0.62, 0.268, 0), 0.052, top, '35434A')
  col.fin((-0.44, 0.0, 0), (-0.49, -0.072, 0), (-0.56, -0.125, 0), 0.040, mid, top)
