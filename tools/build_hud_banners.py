"""
Paint 2 bespoke glossy game-UI capsule banner backgrounds (640x120 RGBA PNG) matching Steal A Fish's
glossy marine art style (Shop / XEM TITAN / VỀ NHÀ):
  1. RareFishBannerBG.png  - Lush deep-teal / turquoise ocean-wave glossy pill with golden rim, wave caustics, and pearl bubbles
  2. NextEventBannerBG.png - Deep royal-indigo / electric-cyan cosmic-tide glossy pill with nebula shimmer, stars, and gold-cyan rim
"""
import math
import os
import numpy as np
from PIL import Image

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "event_meshes")
os.makedirs(OUT_DIR, exist_ok=True)


def sdf_capsule(x, y, cx, cy, half_w, half_h, r):
    # Exact signed distance to rounded pill centered at (cx, cy) with half-extents (half_w, half_h)
    qx = np.abs(x - cx) - max(0.0, half_w - r)
    qy = np.abs(y - cy) - max(0.0, half_h - r)
    outside = np.sqrt(np.maximum(qx, 0.0) ** 2 + np.maximum(qy, 0.0) ** 2)
    inside = np.minimum(np.maximum(qx, qy), 0.0)
    return outside + inside - r


def make_banner(filename, style):
    W, H = 640, 128
    xx = np.linspace(0, W - 1, W, dtype=np.float64)[None, :]
    yy = np.linspace(0, H - 1, H, dtype=np.float64)[:, None]
    u = xx / W
    v = yy / H

    # Strict 12px transparent margin on ALL 4 edges + TRUE semicircle pill ends (r == half_h)
    # -> ZERO border clipping, ZERO corner gap/halo!
    pad_x = 12.0
    pad_y = 12.0
    cx = (W - 1) * 0.5
    cy = (H - 1) * 0.5 - 1.5
    half_w = W * 0.5 - pad_x
    half_h = H * 0.5 - pad_y
    r = half_h  # true full semicircle pill ends!

    d = sdf_capsule(xx, yy, cx, cy, half_w, half_h, r)
    # Compact drop shadow strictly inside the transparent margin (max reach ~7px below bottom)
    d_sh = sdf_capsule(xx, yy - 3.5, cx, cy, half_w - 1.0, half_h - 1.0, r - 1.0)
    sh_alpha = np.clip((5.5 - d_sh) / 5.5, 0, 1) ** 2.2 * 0.42

    # Crisp dark navy outline -> gleaming metallic bevel rim -> glossy body
    outer_mask = np.clip((2.4 - d) / 1.6, 0, 1)
    rim_mask   = np.clip((-1.2 - d) / 1.5, 0, 1)
    inner_mask = np.clip((-6.2 - d) / 1.5, 0, 1)

    if style == "rare":
        # Tropical Ocean Teal -> Deep Sapphire gradient
        c_top = np.array([0.08, 0.78, 0.90])
        c_mid = np.array([0.04, 0.46, 0.72])
        c_bot = np.array([0.03, 0.22, 0.48])
        rim_top = np.array([1.00, 0.92, 0.52])
        rim_bot = np.array([0.92, 0.62, 0.14])
        wave_col = np.array([0.36, 0.98, 1.00])
        glow_col = np.array([0.98, 0.96, 0.68])
    else:
        # Royal Cosmic Indigo -> Electric Sapphire gradient
        c_top = np.array([0.32, 0.24, 0.88])
        c_mid = np.array([0.13, 0.16, 0.58])
        c_bot = np.array([0.05, 0.08, 0.32])
        rim_top = np.array([0.52, 0.96, 1.00])
        rim_bot = np.array([0.58, 0.40, 1.00])
        wave_col = np.array([0.48, 0.82, 1.00])
        glow_col = np.array([0.86, 0.62, 1.00])

    # Vertical rich body gradient
    t1 = np.clip(v / 0.55, 0, 1)[..., None]
    t2 = np.clip((v - 0.48) / 0.52, 0, 1)[..., None]
    body = c_top * (1 - t1) + c_mid * t1
    body = body * (1 - t2) + c_bot * t2

    # Flowing translucent ocean/cosmic wave ribbons across the lower half!
    w1 = 0.62 + 0.085 * np.sin(u * 3.0 * math.pi + 0.4)
    w2 = 0.74 + 0.070 * np.cos(u * 4.5 * math.pi - 0.8)
    ribbon1 = np.exp(-(((v - w1) / 0.07) ** 2)) * 0.28
    ribbon2 = np.clip((v - w2) * 5.0, 0, 1) * 0.18
    body = np.clip(body + wave_col * (ribbon1[..., None] + ribbon2[..., None]), 0, 1)

    # Diagonal sun/nebula caustic shimmer streaks
    diag = np.sin((u * 9.0 + v * 2.2) * math.pi)
    caustic = np.power(np.clip(diag, 0, 1), 6.0) * 0.14
    body = np.clip(body + glow_col * caustic[..., None], 0, 1)

    # Glossy top candy-glass highlight (signature Steal A Fish button sheen!)
    gloss_band = np.clip((0.44 - v) / 0.18, 0, 1) * np.clip((v - 0.09) / 0.06, 0, 1)
    gloss_x = np.clip((0.94 - np.abs(u - 0.5) * 2.0) / 0.10, 0, 1)
    gloss = (gloss_band * gloss_x) * 0.34
    body = body * (1 - gloss[..., None]) + np.array([1.0, 1.0, 1.0]) * gloss[..., None]

    # Subtle bottom rim bounce light
    bot_bounce = np.exp(-(((v - 0.88) / 0.06) ** 2)) * 0.20
    body = np.clip(body + wave_col * bot_bounce[..., None], 0, 1)

    # Decorative sparkling bubbles (rare) or cosmic stars (event) near left & right corners!
    rng = np.random.default_rng(102 if style == "rare" else 209)
    for _ in range(18):
        bx = rng.choice([rng.uniform(36, 145), rng.uniform(W - 145, W - 36)])
        by = rng.uniform(26, H - 26)
        rad = rng.uniform(3.0, 8.5) if style == "rare" else rng.uniform(2.0, 5.5)
        dist = np.sqrt((xx - bx) ** 2 + (yy - by) ** 2)
        if style == "rare":
            ring = np.exp(-(((dist - rad) / 1.3) ** 2)) * 0.45
            dot  = np.exp(-(((xx - (bx - rad * 0.35)) ** 2 + (yy - (by - rad * 0.35)) ** 2) / 2.2)) * 0.70
            body = np.clip(body + np.array([0.85, 1.0, 1.0]) * (ring + dot)[..., None], 0, 1)
        else:
            star = np.exp(-(dist / (rad * 0.55)) ** 2) * 0.85
            cross = np.exp(-((np.abs(xx - bx) / 1.1) ** 2)) * np.exp(-((np.abs(yy - by) / (rad * 1.8)) ** 2))
            cross += np.exp(-((np.abs(yy - by) / 1.1) ** 2)) * np.exp(-((np.abs(xx - bx) / (rad * 1.8)) ** 2))
            body = np.clip(body + np.array([0.92, 0.96, 1.0]) * (star + cross * 0.55)[..., None], 0, 1)

    # Metallic bevel rim gradient
    rim_col = rim_top * (1 - v[..., None]) + rim_bot * v[..., None]
    outline_col = np.array([0.03, 0.09, 0.20])

    # Composite layers cleanly: Shadow -> Dark Outline -> Metallic Rim -> Glossy Body
    rgb = np.zeros((H, W, 3), dtype=np.float64)
    alpha = np.zeros((H, W), dtype=np.float64)

    # Drop shadow
    rgb = np.array([0.02, 0.06, 0.14])[None, None, :] * np.ones((H, W, 1))
    alpha = sh_alpha

    # Outer dark border
    rgb = rgb * (1 - outer_mask[..., None]) + outline_col * outer_mask[..., None]
    alpha = np.maximum(alpha, outer_mask)

    # Gleaming rim
    rgb = rgb * (1 - rim_mask[..., None]) + rim_col * rim_mask[..., None]

    # Glossy illustrated inner panel
    rgb = rgb * (1 - inner_mask[..., None]) + body * inner_mask[..., None]

    # Hard-zero 2px outer border so GPU bilinear sampling NEVER bleeds edge alpha
    alpha[:2, :] = 0.0
    alpha[-2:, :] = 0.0
    alpha[:, :2] = 0.0
    alpha[:, -2:] = 0.0

    rgba = np.zeros((H, W, 4), dtype=np.uint8)
    rgba[..., :3] = np.clip(rgb * 255.0, 0, 255).astype(np.uint8)
    rgba[..., 3]  = np.clip(alpha * 255.0, 0, 255).astype(np.uint8)
    out_path = os.path.join(OUT_DIR, filename)
    Image.fromarray(rgba, mode="RGBA").save(out_path, format="PNG", optimize=True)
    print(f"Wrote {filename}: {W}x{H} RGBA, {os.path.getsize(out_path)//1024} KB, edgeMaxAlpha={max(rgba[0,:,3].max(), rgba[-1,:,3].max(), rgba[:,0,3].max(), rgba[:,-1,3].max())}")


if __name__ == "__main__":
    make_banner("RareFishBannerBG_V2.png", "rare")
    make_banner("NextEventBannerBG_V2.png", "event")
