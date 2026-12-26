import json, math, os, struct
import numpy as np
from math import cos, pi, sin

os.chdir(os.path.dirname(os.path.abspath(__file__)))
A = np.array


def norm_rows(v):
  return v / np.maximum(1e-10, np.linalg.norm(v, axis=1, keepdims=True))


def compute_normals(pts, faces):
  n = np.zeros_like(pts, dtype=float)
  a, b, c = pts[faces].transpose(1, 0, 2)
  fn = np.cross(b - a, c - a)
  for i in range(3):
    np.add.at(n, faces[:, i], fn)
  return norm_rows(n)


def make_torus(major=0.5, minor=0.032, nu=64, nv=14, wave_amp=0.0, wave_freq=0, ridge=0.0, flatten_y=1.0):
  pts, faces = [], []
  for i in range(nu):
    u = 2 * pi * i / nu
    cu, su = cos(u), sin(u)
    w_y = wave_amp * sin(wave_freq * u) if wave_freq else 0.0
    r_mod = 1.0 + (ridge * cos(wave_freq * u) if wave_freq else 0.0)
    for j in range(nv):
      v = 2 * pi * j / nv
      cv, sv = cos(v), sin(v)
      rm = minor * (1.0 + 0.25 * cos(2 * v) if ridge else 1.0)
      rad = major * r_mod + rm * cv
      pts.append((rad * cu, w_y + rm * sv * flatten_y, rad * su))
  for i in range(nu):
    ni = (i + 1) % nu
    for j in range(nv):
      nj = (j + 1) % nv
      a = i * nv + j
      b = ni * nv + j
      c = ni * nv + nj
      d = i * nv + nj
      faces.extend([(a, b, c), (a, c, d)])
  return A(pts, float), A(faces, int)


def make_tube(path, radii, nv=10, closed=False, profile_fn=None):
  path = A(path, float)
  n = len(path)
  pts, faces = [], []
  old = None
  for i in range(n):
    p_prev = path[(i - 1) % n] if closed else path[max(0, i - 1)]
    p_next = path[(i + 1) % n] if closed else path[min(n - 1, i + 1)]
    t = p_next - p_prev
    tl = np.linalg.norm(t)
    t = t / max(1e-9, tl)
    if old is None:
      ref = A([0.0, 1.0, 0.0]) if abs(t[1]) < 0.9 else A([0.0, 0.0, 1.0])
      b = np.cross(t, ref)
      b /= max(1e-9, np.linalg.norm(b))
      a = np.cross(b, t)
    else:
      a = old - np.dot(old, t) * t
      al = np.linalg.norm(a)
      if al < 1e-6:
        ref = A([0.0, 1.0, 0.0]) if abs(t[1]) < 0.9 else A([0.0, 0.0, 1.0])
        b = np.cross(t, ref)
        b /= max(1e-9, np.linalg.norm(b))
        a = np.cross(b, t)
      else:
        a /= al
        b = np.cross(t, a)
    old = a
    r = radii[i]
    for j in range(nv):
      ang = 2 * pi * j / nv
      rx, ry = (profile_fn(ang, i / max(1, n - 1)) if profile_fn else (r, r))
      pts.append(path[i] + a * (rx * cos(ang)) + b * (ry * sin(ang)))
  seg_count = n if closed else n - 1
  for i in range(seg_count):
    ni = (i + 1) % n
    for j in range(nv):
      nj = (j + 1) % nv
      a = i * nv + j
      b = ni * nv + j
      c = ni * nv + nj
      d = i * nv + nj
      faces.extend([(a, b, c), (a, c, d)])
  if not closed:
    c0 = len(pts)
    pts.append(path[0])
    c1 = len(pts)
    pts.append(path[-1])
    for j in range(nv):
      nj = (j + 1) % nv
      faces.append((c0, nj, j))
      base = (n - 1) * nv
      faces.append((c1, base + j, base + nj))
  return A(pts, float), A(faces, int)


def make_helix(radius=0.5, length=0.95, turns=1.6, steps=72, width=0.042, thick=0.012):
  pts_all, faces_all = [], []
  for arm in (0, pi):
    path, radii = [], []
    for i in range(steps):
      t = i / (steps - 1)
      ang = arm + turns * 2 * pi * t
      taper = sin(pi * t) ** 0.65
      r = radius * (0.72 + 0.32 * sin(pi * t))
      path.append(((t - 0.5) * length, r * sin(ang), r * cos(ang)))
      radii.append(max(0.002, taper))
    def prof(ang, t):
      s = max(0.08, sin(pi * t) ** 0.65)
      return (width * s, thick * s)
    p, f = make_tube(path, radii, nv=8, closed=False, profile_fn=prof)
    off = len(pts_all)
    pts_all.extend(p.tolist())
    faces_all.extend((f + off).tolist())
  return A(pts_all, float), A(faces_all, int)


def make_crystal_shard():
  # Faceted elongated bipyramidal crystal (sharp flat normals look gem-like!)
  ring1 = [(0.19 * cos(2 * pi * i / 6), 0.14, 0.19 * sin(2 * pi * i / 6)) for i in range(6)]
  ring2 = [(0.23 * cos(2 * pi * i / 6 + pi / 6), -0.06, 0.23 * sin(2 * pi * i / 6 + pi / 6)) for i in range(6)]
  top = (0.0, 0.5, 0.0)
  bot = (0.0, -0.5, 0.0)
  verts = [top] + ring1 + ring2 + [bot]
  tris = []
  for i in range(6):
    ni = (i + 1) % 6
    tris.append((0, 1 + ni, 1 + i))
    tris.append((1 + i, 1 + ni, 7 + i))
    tris.append((1 + ni, 7 + ni, 7 + i))
    tris.append((13, 7 + i, 7 + ni))
  # Split vertices per face for crisp flat-faceted crystal reflections
  pts, faces = [], []
  for tri in tris:
    base = len(pts)
    for vi in tri:
      pts.append(verts[vi])
    faces.append((base, base + 1, base + 2))
  return A(pts, float), A(faces, int)


def make_bolt_arc():
  rng = np.random.default_rng(77)
  pts_all, faces_all = [], []
  # Two sweeping jagged 3D lightning arcs curving around half-circles
  for sign in (1, -1):
    steps = 18
    path, radii = [], []
    for i in range(steps):
      t = i / (steps - 1)
      ang = (-0.75 + 1.5 * t) * pi * 0.62
      jitter = (0.0 if i in (0, steps - 1) else 1.0)
      r = 0.5 + sign * jitter * rng.uniform(-0.075, 0.075)
      y = sign * 0.14 * sin(pi * t) + jitter * rng.uniform(-0.065, 0.065)
      x = r * sin(ang)
      z = r * cos(ang) * sign
      path.append((x, y, z))
      radii.append(max(0.004, 0.028 * (sin(pi * t) ** 0.55)))
    p, f = make_tube(path, radii, nv=6, closed=False)
    off = len(pts_all)
    pts_all.extend(p.tolist())
    faces_all.extend((f + off).tolist())
  return A(pts_all, float), A(faces_all, int)


def make_wave_ring(nu=72, nv=12):
  pts, faces = [], []
  for i in range(nu):
    u = 2 * pi * i / nu
    cu, su = cos(u), sin(u)
    crest = 0.5 + 0.5 * sin(3 * u)
    h_scale = 0.024 + 0.075 * crest ** 2.2
    w_scale = 0.022 + 0.018 * crest
    lift = 0.055 * crest ** 1.8
    for j in range(nv):
      v = 2 * pi * j / nv
      cv, sv = cos(v), sin(v)
      # Curling wave crest profile leaning inward slightly
      lean = 0.032 * (sv > 0) * (sv ** 2) * crest
      rad = 0.5 - lean + w_scale * cv
      pts.append((rad * cu, lift + h_scale * sv, rad * su))
  for i in range(nu):
    ni = (i + 1) % nu
    for j in range(nv):
      nj = (j + 1) % nv
      a = i * nv + j
      b = ni * nv + j
      c = ni * nv + nj
      d = i * nv + nj
      faces.extend([(a, b, c), (a, c, d)])
  return A(pts, float), A(faces, int)


def make_rune_band():
  pts_all, faces_all = [], []
  p0, f0 = make_torus(major=0.5, minor=0.018, nu=64, nv=10, flatten_y=0.45)
  pts_all.extend(p0.tolist())
  faces_all.extend(f0.tolist())
  # 8 sculpted beveled rune plates / diamond crests along the ring
  for k in range(8):
    ang = 2 * pi * k / 8
    ca, sa = cos(ang), sin(ang)
    sx, sy, sz = (0.048, 0.068, 0.028) if k % 2 == 0 else (0.032, 0.044, 0.022)
    pc, fc = make_crystal_shard()
    pc = pc * A([sx * 3.1, sy * 2.8, sz * 2.9])
    # Rotate to face radially outward
    rot = A([[ca, 0, -sa], [0, 1, 0], [sa, 0, ca]])
    pc = pc @ rot.T + A([0.5 * ca, 0.0, 0.5 * sa])
    off = len(pts_all)
    pts_all.extend(pc.tolist())
    faces_all.extend((fc + off).tolist())
  return A(pts_all, float), A(faces_all, int)


def make_shell(lat=16, lon=28):
  pts, faces = [], []
  for i in range(lat + 1):
    th = pi * i / lat
    sth, cth = sin(th), cos(th)
    for j in range(lon):
      ph = 2 * pi * j / lon
      ripple = 1.0 + 0.025 * sin(6 * ph) * sth
      pts.append((0.5 * ripple * sth * cos(ph), 0.34 * ripple * cth, 0.36 * ripple * sth * sin(ph)))
  for i in range(lat):
    for j in range(lon):
      nj = (j + 1) % lon
      a = i * lon + j
      b = (i + 1) * lon + j
      c = (i + 1) * lon + nj
      d = i * lon + nj
      if i > 0:
        faces.append((a, b, c))
      if i < lat - 1:
        faces.append((a, c, d))
  return A(pts, float), A(faces, int)


def make_crown_halo():
  # Sculpted wavy crown ring with 6 vertical spikes
  pts_all, faces_all = [], []
  p0, f0 = make_torus(major=0.5, minor=0.022, nu=60, nv=10, wave_amp=0.036, wave_freq=6, ridge=0.05)
  pts_all.extend(p0.tolist())
  faces_all.extend(f0.tolist())
  for k in range(6):
    ang = 2 * pi * k / 6 + pi / 12
    ca, sa = cos(ang), sin(ang)
    pc, fc = make_crystal_shard()
    pc = pc * A([0.16, 0.22, 0.16])
    pc[:, 1] += 0.11
    pc += A([0.525 * ca, 0.025, 0.525 * sa])
    off = len(pts_all)
    pts_all.extend(pc.tolist())
    faces_all.extend((fc + off).tolist())
  return A(pts_all, float), A(faces_all, int)


def export_glb(items, filename):
  D = dict(
      asset={'version': '2.0'},
      scene=0,
      scenes=[{'nodes': []}],
      nodes=[],
      meshes=[],
      materials=[dict(
          name='AuraMat',
          doubleSided=True,
          pbrMetallicRoughness=dict(baseColorFactor=[1, 1, 1, 1], metallicFactor=0.0, roughnessFactor=0.25),
      )],
      accessors=[],
      bufferViews=[],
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

  for idx, (name, pts, faces, flat) in enumerate(items):
    pts = pts.astype(float)
    faces = faces.astype(int)
    if flat:
      a, b, c = pts[faces].transpose(1, 0, 2)
      fn = norm_rows(np.cross(b - a, c - a))
      normals = np.repeat(fn, 3, axis=0)
      pts = pts[faces.ravel()]
      indices = np.arange(len(pts), dtype=np.uint16)
    else:
      normals = compute_normals(pts, faces)
      indices = faces.ravel().astype(np.uint16)
    assert np.isfinite(pts).all() and np.isfinite(normals).all()
    assert len(indices) // 3 <= 20000
    attrs = dict(
        POSITION=acc(pts),
        NORMAL=acc(normals),
    )
    D['meshes'].append(dict(
        name=name,
        primitives=[dict(attributes=attrs, indices=acc(indices, 'SCALAR', 5123), material=0)],
    ))
    D['nodes'].append(dict(name=name, mesh=idx, translation=[(idx % 4) * 1.8, 0.0, (idx // 4) * 1.8]))
    D['scenes'][0]['nodes'].append(idx)
    print(f"{name}: {len(indices)//3} tris, size={np.round(np.ptp(pts, axis=0), 3)}")

  while len(buf) % 4:
    buf.append(0)
  D['buffers'] = [dict(byteLength=len(buf))]
  meta = json.dumps(D, separators=(',', ':')).encode()
  meta += b' ' * (-len(meta) % 4)
  out_path = filename + '.glb'
  with open(out_path, 'wb') as f:
    f.write(struct.pack('<4sIIII', b'glTF', 2, 28 + len(meta) + len(buf), len(meta), 0x4E4F534A))
    f.write(meta)
    f.write(struct.pack('<II', len(buf), 0x004E4942))
    f.write(buf)
  print(f"Wrote {out_path} ({os.path.getsize(out_path):,} bytes)")


if __name__ == '__main__':
  items = [
      ('AuraTorus', *make_torus(major=0.5, minor=0.026, nu=56, nv=12), False),
      ('AuraCrownRing', *make_crown_halo(), True),
      ('AuraHelix', *make_helix(radius=0.46, length=0.98, turns=1.4, steps=64, width=0.044, thick=0.013), False),
      ('AuraShard', *make_crystal_shard(), True),
      ('AuraBoltArc', *make_bolt_arc(), False),
      ('AuraWaveRing', *make_wave_ring(nu=64, nv=12), False),
      ('AuraRuneBand', *make_rune_band(), True),
      ('AuraShell', *make_shell(lat=14, lon=24), False),
  ]
  export_glb(items, 'AuraMeshes')
