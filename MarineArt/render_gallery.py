import io, json, math, os, struct
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
import numpy as np
from PIL import Image

os.chdir(os.path.dirname(os.path.abspath(__file__)))


def load_glb(path):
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

  img = None
  if D.get('images'):
    bv = D['bufferViews'][D['images'][0]['bufferView']]
    img = np.array(Image.open(io.BytesIO(b[bo + bv['byteOffset']:bo + bv['byteOffset'] + bv['byteLength']])).convert('RGB'), dtype=float) / 255.0

  meshes = {}
  for m in D['meshes']:
    p = m['primitives'][0]
    v = acc(p['attributes']['POSITION']).astype(float)
    f = acc(p['indices']).reshape(-1, 3)
    uv = acc(p['attributes']['TEXCOORD_0']).astype(float) if 'TEXCOORD_0' in p['attributes'] else None
    meshes[m['name']] = (v, f, uv, img)
  return meshes


def draw_mesh(ax, v, f, uv=None, img=None, elev=14, azim=-90, tint=None, alpha=1.0, light_dir=np.array([0.35, 0.72, 0.6])):
  tris = v[f]
  n = np.cross(tris[:, 1] - tris[:, 0], tris[:, 2] - tris[:, 0])
  n /= np.maximum(1e-9, np.linalg.norm(n, axis=1, keepdims=True))
  ld = light_dir / np.linalg.norm(light_dir)
  shade = 0.42 + 0.58 * np.clip(n @ ld, -0.15, 1.0)
  shade = np.clip(shade, 0.25, 1.08)

  if tint is not None:
    cols = np.column_stack([tint[0] * shade, tint[1] * shade, tint[2] * shade, np.full_like(shade, alpha)])
  elif uv is not None and img is not None:
    h, w, _ = img.shape
    cuv = uv[f].mean(axis=1)
    px = np.clip((cuv[:, 0] * (w - 1)).astype(int), 0, w - 1)
    py = np.clip((cuv[:, 1] * (h - 1)).astype(int), 0, h - 1)
    rgb = img[py, px]
    cols = np.column_stack([np.clip(rgb * shade[:, None], 0, 1), np.full(len(f), alpha)])
  else:
    cols = np.column_stack([0.6 * shade, 0.8 * shade, 0.95 * shade, np.full_like(shade, alpha)])

  # Subsample very dense triangles only if > 9000 for snappy Matplotlib rendering
  poly = Poly3DCollection(tris, facecolors=cols, edgecolors='none', antialiased=False)
  ax.add_collection3d(poly)


def set_bounds(ax, v, scale=0.62):
  c = (v.min(0) + v.max(0)) * 0.5
  r = max(np.ptp(v, axis=0)) * scale
  # Note: in our meshes X=length, Y=up, Z=width; matplotlib Z is vertical so swap Y<->Z!
  ax.set_xlim(c[0] - r, c[0] + r)
  ax.set_ylim(c[2] - r, c[2] + r)
  ax.set_zlim(c[1] - r, c[1] + r)
  ax.set_box_aspect((1, 1, 1))
  ax.axis('off')


def swap_yz(v):
  return v[:, [0, 2, 1]]


def main():
  # Load required GLBs
  all_pbr = {}
  for fn in sorted(os.listdir('pbr_batches')):
    if fn.endswith('.glb'):
      all_pbr.update(load_glb(os.path.join('pbr_batches', fn)))
  blue = load_glb('PelagicBlue.glb')['blue_shark']
  aura = load_glb('AuraMeshes.glb')

  # 1. Hero PBR Grid (12 flagship upgraded models)
  heroes = [
      'great_white_shark', 'orca', 'blue_whale', 'megalodon',
      'mosasaurus', 'leviathan', 'kraken_giant_octopus', 'giant_sea_serpent',
      'abyssal_sea_dragon', 'whale_shark', 'hammerhead_shark', 'tiger_shark',
  ]
  fig = plt.figure(figsize=(18, 13.5), facecolor='#071b2d')
  for i, sid in enumerate(heroes):
    v, f, uv, img = all_pbr[sid]
    ax = fig.add_subplot(3, 4, i + 1, projection='3d', facecolor='#071b2d')
    vs = swap_yz(v)
    draw_mesh(ax, vs, f, uv, img)
    set_bounds(ax, vs, 0.56)
    ax.view_init(elev=14, azim=-72 if 'octopus' not in sid else -50)
    ax.set_title(f"{sid}  ({len(f):,} tris • PBR)", color='#e6f8ff', fontsize=11, pad=-6)
  plt.subplots_adjust(left=0.01, right=0.99, top=0.95, bottom=0.02, wspace=0.02, hspace=0.06)
  fig.suptitle("12 loài Hero PBR mới (512×512 mỗi loài • BaseColor + Normal + Roughness/Metallic)", color='#aef2ff', fontsize=15, y=0.985)
  fig.savefig('PBR_Heroes.jpg', dpi=115, facecolor='#071b2d', pil_kwargs={'quality': 90})
  plt.close(fig)

  # 2. Diverse Families Grid (16 varied species across reef/silver/rays/jellies/crabs/shells/eels)
  variety = [
      'clownfish', 'blue_tang', 'yellow_tang', 'lionfish',
      'swordfish', 'sailfish', 'pufferfish', 'bluefin_tuna',
      'manta_ray', 'spotted_eagle_ray', 'moon_jellyfish', 'blue_ringed_octopus',
      'shore_crab', 'blue_lobster', 'nautilus', 'common_starfish',
  ]
  fig = plt.figure(figsize=(18, 15.5), facecolor='#071b2d')
  for i, sid in enumerate(variety):
    v, f, uv, img = all_pbr[sid]
    ax = fig.add_subplot(4, 4, i + 1, projection='3d', facecolor='#071b2d')
    vs = swap_yz(v)
    draw_mesh(ax, vs, f, uv, img)
    set_bounds(ax, vs, 0.58)
    elev = 28 if sid in ('manta_ray', 'spotted_eagle_ray', 'shore_crab', 'blue_lobster', 'common_starfish') else 14
    ax.view_init(elev=elev, azim=-65)
    ax.set_title(f"{sid}  ({len(f):,} tris)", color='#e6f8ff', fontsize=10.5, pad=-6)
  plt.subplots_adjust(left=0.01, right=0.99, top=0.95, bottom=0.02, wspace=0.02, hspace=0.06)
  fig.suptitle("Mẫu các họ sinh vật PBR mới (rạn san hô, cá nổi, cá đuối, sứa, bạch tuộc, giáp xác, vỏ sò, sao biển)", color='#aef2ff', fontsize=15, y=0.985)
  fig.savefig('PBR_Variety.jpg', dpi=115, facecolor='#071b2d', pil_kwargs={'quality': 90})
  plt.close(fig)

  # 3. 3D Volumetric Aura Showcase (composed around upgraded PBR fish!)
  def rot_xyz(v, rx, ry, rz):
    cx, sx = math.cos(rx), math.sin(rx)
    cy, sy = math.cos(ry), math.sin(ry)
    cz, sz = math.cos(rz), math.sin(rz)
    Rx = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Rz = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return v @ (Rz @ Ry @ Rx).T

  presets = [
      ('Legendary · Crown + Torus + Shards', all_pbr['great_white_shark'], [
          ('AuraCrownRing', (1.18, 0.24, 1.18), (0.28, 0.35, 0.2), (1.0, 0.80, 0.22), 0.72),
          ('AuraTorus', (1.35, 0.08, 1.35), (0.55, -0.4, 0.15), (1.0, 0.94, 0.58), 0.65),
          ('AuraShell', (1.12, 0.52, 0.62), (0, 0, 0), (1.0, 0.85, 0.32), 0.16),
      ], (1.0, 0.84, 0.28), 5),
      ('Mythic / Magma · Helix + Wave + Bolt', all_pbr['megalodon'], [
          ('AuraHelix', (1.25, 0.72, 0.72), (0.6, 0, 0), (1.0, 0.28, 0.08), 0.68),
          ('AuraWaveRing', (1.22, 0.22, 1.22), (0.24, 0.5, -0.18), (1.0, 0.75, 0.15), 0.66),
          ('AuraBoltArc', (1.20, 0.58, 1.20), (0.3, 0.9, 0.25), (1.0, 0.92, 0.42), 0.82),
          ('AuraShell', (1.14, 0.54, 0.64), (0, 0, 0), (1.0, 0.32, 0.12), 0.15),
      ], (1.0, 0.62, 0.14), 6),
      ('Sea God / Tsunami · Dual Wave + Helix', blue, [
          ('AuraWaveRing', (1.20, 0.22, 1.20), (0.18, 0.2, 0.1), (0.05, 0.72, 1.0), 0.64),
          ('AuraWaveRing', (1.34, 0.18, 1.34), (-0.25, -0.6, 0.18), (0.45, 0.98, 1.0), 0.55),
          ('AuraHelix', (1.22, 0.66, 0.66), (0.4, 0, 0), (0.18, 0.92, 1.0), 0.62),
          ('AuraBoltArc', (1.22, 0.55, 1.22), (0.2, 0.4, -0.2), (0.72, 1.0, 1.0), 0.78),
      ], (0.28, 0.95, 1.0), 6),
      ('OG / Cosmic · Rune + Crown + Helix + Saturn', all_pbr['leviathan'], [
          ('AuraRuneBand', (1.32, 0.20, 1.32), (-0.42, 0.4, 0.25), (0.58, 0.25, 1.0), 0.72),
          ('AuraCrownRing', (1.16, 0.26, 1.16), (0.32, -0.5, -0.18), (0.22, 0.92, 1.0), 0.66),
          ('AuraHelix', (1.28, 0.72, 0.72), (0.9, 0, 0), (0.92, 0.42, 1.0), 0.58),
          ('AuraBoltArc', (1.28, 0.56, 1.28), (-0.25, 1.1, 0.3), (0.28, 0.96, 1.0), 0.80),
          ('AuraShell', (1.16, 0.56, 0.66), (0, 0, 0), (0.48, 0.28, 1.0), 0.16),
      ], (0.72, 0.45, 1.0), 8),
  ]

  fig = plt.figure(figsize=(16, 11.5), facecolor='#051322')
  for i, (title, fish, layers, sc_col, nsh) in enumerate(presets):
    ax = fig.add_subplot(2, 2, i + 1, projection='3d', facecolor='#051322')
    fv, ff, fuv, fimg = fish
    draw_mesh(ax, swap_yz(fv), ff, fuv, fimg, alpha=1.0)
    for mname, scl, rot, col, alp in layers:
      av, af, _, _ = aura[mname]
      av2 = rot_xyz(av * np.array(scl), *rot)
      draw_mesh(ax, swap_yz(av2), af, tint=col, alpha=alp)
    sv, sf, _, _ = aura['AuraShard']
    for j in range(nsh):
      ang = 2 * math.pi * j / nsh + 0.3
      pos = np.array([0.74 * math.cos(ang), 0.22 * math.sin(ang * 2), 0.74 * math.sin(ang)])
      sv2 = rot_xyz(sv * np.array([0.09, 0.21, 0.09]), 0.4 * j, ang, 0.25) + pos
      draw_mesh(ax, swap_yz(sv2), sf, tint=sc_col, alpha=0.88)
    ax.set_xlim(-0.85, 0.85); ax.set_ylim(-0.85, 0.85); ax.set_zlim(-0.85, 0.85)
    ax.set_box_aspect((1, 1, 1)); ax.view_init(elev=18, azim=-62); ax.axis('off')
    ax.set_title(title, color='#eefaff', fontsize=12, pad=-4)
  plt.subplots_adjust(left=0.01, right=0.99, top=0.93, bottom=0.02, wspace=0.02, hspace=0.06)
  fig.suptitle("Hệ thống Aura 3D Volumetric mới (8 mesh 3D thật thay thế Beam/Trail 2D)", color='#88f2ff', fontsize=15, y=0.975)
  fig.savefig('Aura3D_Showcase.jpg', dpi=120, facecolor='#051322', pil_kwargs={'quality': 90})
  plt.close(fig)

  # 4. Write AllFish3D.html
  html = """<!doctype html><meta charset="utf-8"><title>150 Cá PBR &amp; Aura 3D • Steal A Fish</title>
<style>
body{background:#061829;color:#edfaff;font:16px/1.5 system-ui;margin:auto;max-width:1180px;padding:20px}
h1{font-size:24px;margin:0 0 6px}
h2{font-size:19px;margin:26px 0 10px;color:#8ef0ff}
p{color:#b9e4f5;margin:4px 0 12px}
img{width:100%;border-radius:12px;border:1px solid #1a4b70}
.badge{display:inline-block;background:#0f3a5c;color:#9ff7ff;padding:3px 10px;border-radius:99px;font-size:13px;margin-right:6px}
</style>
<h1>Steal A Fish — Hoàn tất 150/150 cá PBR &amp; Aura 3D</h1>
<p><span class="badge">149 loài PBR mới</span><span class="badge">1 loài blue_shark giữ nguyên</span><span class="badge">8 mesh Aura 3D</span><span class="badge">Group 412217398</span></p>
<h2>1. Aura 3D Volumetric mới (thay Beam/Trail 2D)</h2>
<p>Cấu thành từ 8 mesh 3D thật tại <code>ReplicatedStorage.Assets.AuraMeshes</code> (Asset <code>98368091127266</code>): <code>AuraTorus</code>, <code>AuraCrownRing</code>, <code>AuraHelix</code>, <code>AuraShard</code>, <code>AuraBoltArc</code>, <code>AuraWaveRing</code>, <code>AuraRuneBand</code>, <code>AuraShell</code>. Hoạt động cho cả 9 bậc độ hiếm và 11 đột biến, đồng bộ mượt mỗi frame qua <code>AuraController.Sync</code>.</p>
<img src="Aura3D_Showcase.jpg">
<h2>2. 12 loài Hero PBR (512×512 PBR mỗi loài)</h2>
<p>Nội suy Catmull-Rom mượt hơn, vây airfoil, mắt đa lớp bóng, texture BaseColor + Normal + Roughness/Metallic thực sự trên <code>SurfaceAppearance</code>.</p>
<img src="PBR_Heroes.jpg">
<h2>3. Đa dạng các họ sinh vật PBR (341×341 PBR mỗi loài)</h2>
<img src="PBR_Variety.jpg">
<h2>4. Mẫu texture atlas PBR Hero1 (2×2 = 4 loài · 1024×1024)</h2>
<img src="PBR_Hero1_Color.png">
<h2>5. Xem lại cá mập xanh PelagicBlue</h2>
<img src="BlueSharkCompare.jpg">
"""
  open('AllFish3D.html', 'w', encoding='utf-8').write(html)
  print("DONE: Generated PBR_Heroes.jpg, PBR_Variety.jpg, Aura3D_Showcase.jpg, AllFish3D.html")


if __name__ == '__main__':
  main()
