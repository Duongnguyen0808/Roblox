"""
Blender 3D Boss Fish Generator for Steal a Fish (Mythic / Sea God / Secret / OG)
Generates thick, sculpted, organic, fierce 3D creatures with PBR materials,
glowing bioluminescent spines/veins, sharp teeth, sweeping fins & tails,
exported as GLB ready for Roblox Open Cloud upload.
Run: blender --background --python build_epic_boss_fish_blender.py
"""
import bpy
import bmesh
import math
import os
from mathutils import Vector, Euler

OUT_DIR = r"c:\Users\duong\Hoc\GAMEROBLOX\assets\boss_fish_3d"
os.makedirs(OUT_DIR, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_mat(name, base_rgb, roughness=0.35, metallic=0.1, emission_rgb=None, emission_strength=0.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*base_rgb, 1.0)
        bsdf.inputs["Roughness"].default_value = roughness
        bsdf.inputs["Metallic"].default_value = metallic
        if emission_rgb and emission_strength > 0:
            if "Emission Color" in bsdf.inputs:
                bsdf.inputs["Emission Color"].default_value = (*emission_rgb, 1.0)
                bsdf.inputs["Emission Strength"].default_value = emission_strength
            elif "Emission" in bsdf.inputs:
                bsdf.inputs["Emission"].default_value = (*emission_rgb, 1.0)
    return mat


def add_subsurf_smooth(obj, levels=2):
    mod = obj.modifiers.new("Subsurf", "SUBSURF")
    mod.levels = levels
    mod.render_levels = levels
    for poly in obj.data.polygons:
        poly.use_smooth = True


def create_loft_body(name, sections, mat):
    """
    sections: list of (z_pos, rx, ry, y_offset) along Z axis (head at -Z, tail at +Z)
    Creates a smooth sculpted organic 3D body tube with closed nose and tail tip.
    """
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)

    bm = bmesh.new()
    segs = 20
    rings = []

    for z, rx, ry, y_off in sections:
        ring = []
        for i in range(segs):
            ang = (i / segs) * math.pi * 2.0
            x = math.cos(ang) * rx
            y = math.sin(ang) * ry + y_off
            ring.append(bm.verts.new((x, z, y)))  # Blender Y-forward/back, Z-up -> exported glTF Y-up!
        rings.append(ring)

    # Cap nose & tail
    z0, _, _, y0 = sections[0]
    nose_v = bm.verts.new((0, z0 - 0.12, y0))
    zN, _, _, yN = sections[-1]
    tail_v = bm.verts.new((0, zN + 0.12, yN))

    for i in range(segs):
        ni = (i + 1) % segs
        bm.faces.new((nose_v, rings[0][ni], rings[0][i]))
        bm.faces.new((tail_v, rings[-1][i], rings[-1][ni]))

    for r in range(len(rings) - 1):
        for i in range(segs):
            ni = (i + 1) % segs
            bm.faces.new((rings[r][i], rings[r][ni], rings[r + 1][ni], rings[r + 1][i]))

    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()

    obj.data.materials.append(mat)
    add_subsurf_smooth(obj, 2)
    return obj


def add_fin_blade(name, points_yz, thickness, x_pos, tilt_rot, mat):
    """Creates a thick sculpted 3D fin from a 2D (forward_y, up_z) silhouette."""
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()

    front = [bm.verts.new((x_pos + thickness * 0.5, p[0], p[1])) for p in points_yz]
    back = [bm.verts.new((x_pos - thickness * 0.5, p[0], p[1])) for p in points_yz]
    bm.faces.new(front)
    bm.faces.new(list(reversed(back)))
    n = len(points_yz)
    for i in range(n):
        ni = (i + 1) % n
        bm.faces.new((front[i], front[ni], back[ni], back[i]))

    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()

    obj.rotation_euler = Euler(tilt_rot, 'XYZ')
    obj.data.materials.append(mat)
    add_subsurf_smooth(obj, 1)
    return obj


def add_spike(name, loc, rot, radius, height, mat):
    bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=radius, radius2=0.02, depth=height, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.use_smooth = True
    return obj


def add_eye(name, x, y, z, radius, eye_mat, pupil_mat=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, radius=radius, location=(x, y, z))
    e = bpy.context.active_object
    e.name = name
    e.data.materials.append(eye_mat)
    for p in e.data.polygons:
        p.use_smooth = True
    if pupil_mat:
        bpy.ops.mesh.primitive_uv_sphere_add(segments=10, ring_count=8, radius=radius * 0.52, location=(x * 1.08, y - radius * 0.35, z))
        pu = bpy.context.active_object
        pu.name = name + "_Pupil"
        pu.data.materials.append(pupil_mat)


def export_glb(filename):
    bpy.ops.object.select_all(action='SELECT')
    out_path = os.path.join(OUT_DIR, filename)
    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format='GLB',
        export_apply=True,
        use_selection=True,
    )
    print("Exported:", out_path, os.path.getsize(out_path), "bytes")


def build_leviathan():
    clear_scene()
    body_mat = make_mat("LevBody", (0.04, 0.14, 0.34), roughness=0.28, metallic=0.35)
    belly_mat = make_mat("LevBelly", (0.08, 0.28, 0.52), roughness=0.32, metallic=0.2)
    glow_cyan = make_mat("LevGlowCyan", (0.12, 0.92, 1.0), roughness=0.15, emission_rgb=(0.12, 0.92, 1.0), emission_strength=2.6)
    glow_violet = make_mat("LevGlowViolet", (0.58, 0.22, 1.0), roughness=0.18, emission_rgb=(0.58, 0.22, 1.0), emission_strength=2.2)
    eye_mat = make_mat("LevEye", (1.0, 0.9, 0.18), roughness=0.1, emission_rgb=(1.0, 0.9, 0.18), emission_strength=3.0)
    tooth_mat = make_mat("Tooth", (0.95, 0.97, 1.0), roughness=0.2)

    # Massive serpentine armored body
    sections = [
        (-5.6, 0.55, 0.42, 0.10),
        (-4.6, 1.15, 0.88, 0.15),
        (-3.2, 1.45, 1.18, 0.12),
        (-1.4, 1.55, 1.25, 0.05),
        (0.6,  1.35, 1.08, 0.00),
        (2.4,  1.02, 0.84, -0.05),
        (4.0,  0.68, 0.58, -0.04),
        (5.5,  0.38, 0.34, 0.00),
        (6.8,  0.16, 0.18, 0.02),
    ]
    create_loft_body("Body", sections, body_mat)

    # Lower armored jaw + razor teeth
    jaw_sec = [
        (-5.5, 0.45, 0.22, -0.45),
        (-4.5, 0.92, 0.34, -0.52),
        (-3.2, 1.05, 0.36, -0.48),
    ]
    create_loft_body("Jaw", jaw_sec, belly_mat)
    for side in (-1, 1):
        for i in range(5):
            y_pos = -5.2 + i * 0.42
            add_spike(f"ToothU_{side}_{i}", (side * (0.42 + i * 0.11), y_pos, -0.18), (math.radians(175), 0, 0), 0.08, 0.34, tooth_mat)
            add_spike(f"ToothL_{side}_{i}", (side * (0.36 + i * 0.10), y_pos + 0.12, -0.34), (math.radians(5), 0, 0), 0.07, 0.28, tooth_mat)

    # Fierce glowing eyes + swept-back dragon horns
    for side in (-1, 1):
        add_eye(f"Eye_{side}", side * 1.02, -4.35, 0.42, 0.24, eye_mat)
        add_spike(f"HornMain_{side}", (side * 1.15, -3.5, 1.25), (math.radians(-52), math.radians(side * 22), 0), 0.24, 2.2, glow_violet)
        add_spike(f"HornSub_{side}", (side * 1.38, -3.0, 0.65), (math.radians(-62), math.radians(side * 34), 0), 0.16, 1.5, glow_cyan)

    # Glowing dorsal crystal ridge along entire spine
    for i in range(9):
        y_pos = -2.6 + i * 1.05
        h = 1.65 - abs(i - 3) * 0.16
        mat = glow_cyan if i % 2 == 0 else glow_violet
        add_spike(f"DorsalSpine_{i}", (0, y_pos, 1.05 + h * 0.35 - i * 0.08), (math.radians(-28), 0, 0), 0.22, h, mat)

    # Sweeping dragon pectoral wing-fins
    for side in (-1, 1):
        add_fin_blade(
            f"WingFin_{side}",
            [(-2.4, -0.2), (-0.4, -0.4), (1.8, -0.8), (0.8, 0.1)],
            0.22, side * 1.3,
            (0, math.radians(side * 58), math.radians(side * -18)),
            glow_cyan,
        )

    # Massive crescent glowing tail fin
    add_fin_blade("TailFin", [(6.2, 0.0), (8.6, 2.2), (7.6, 0.0), (8.5, -1.9)], 0.22, 0.0, (0, 0, 0), glow_cyan)
    export_glb("leviathan.glb")


def build_megalodon():
    clear_scene()
    top_mat = make_mat("MegTop", (0.22, 0.26, 0.31), roughness=0.38, metallic=0.18)
    belly_mat = make_mat("MegBelly", (0.86, 0.90, 0.94), roughness=0.42, metallic=0.05)
    fin_mat = make_mat("MegFin", (0.16, 0.20, 0.25), roughness=0.34, metallic=0.22)
    glow_scar = make_mat("MegGlow", (1.0, 0.38, 0.12), roughness=0.2, emission_rgb=(1.0, 0.38, 0.12), emission_strength=2.2)
    tooth_mat = make_mat("Tooth", (0.98, 0.98, 1.0), roughness=0.18)

    sections = [
        (-5.2, 0.45, 0.35, 0.18),
        (-4.0, 1.25, 1.02, 0.12),
        (-2.2, 1.85, 1.58, 0.05),
        (-0.2, 1.95, 1.65, 0.00),
        (1.8,  1.52, 1.28, -0.02),
        (3.5,  0.96, 0.85, 0.00),
        (5.0,  0.48, 0.44, 0.02),
        (6.0,  0.22, 0.24, 0.02),
    ]
    create_loft_body("Body", sections, top_mat)

    # Wide muscular lower jaw + ferocious double rows of teeth
    jaw_sec = [
        (-4.9, 0.52, 0.28, -0.62),
        (-3.6, 1.18, 0.48, -0.78),
        (-2.0, 1.48, 0.55, -0.72),
    ]
    create_loft_body("Jaw", jaw_sec, belly_mat)
    for side in (-1, 1):
        for i in range(6):
            y_pos = -4.6 + i * 0.38
            add_spike(f"ToothU_{side}_{i}", (side * (0.45 + i * 0.12), y_pos, -0.28), (math.radians(175), 0, 0), 0.10, 0.42, tooth_mat)
            add_spike(f"ToothL_{side}_{i}", (side * (0.40 + i * 0.11), y_pos + 0.10, -0.52), (math.radians(5), 0, 0), 0.09, 0.36, tooth_mat)

    # Fierce glowing eyes + glowing gill slits
    for side in (-1, 1):
        add_eye(f"Eye_{side}", side * 1.18, -3.85, 0.35, 0.22, glow_scar)
        for g in range(4):
            add_spike(f"Gill_{side}_{g}", (side * 1.78, -2.0 + g * 0.38, -0.05), (0, math.radians(side * 90), 0), 0.06, 0.55, glow_scar)

    # Towering razor Dorsal Fin
    add_fin_blade("Dorsal", [(-1.4, 1.35), (0.8, 3.85), (1.8, 1.25)], 0.28, 0.0, (0, 0, 0), fin_mat)
    # Huge sweeping Pectoral Fins
    for side in (-1, 1):
        add_fin_blade(
            f"Pectoral_{side}",
            [(-1.8, -0.5), (0.8, -1.0), (2.4, -1.6), (0.6, -0.2)],
            0.24, side * 1.6,
            (0, math.radians(side * 66), math.radians(side * -14)),
            fin_mat,
        )
    # Giant asymmetric crescent shark tail
    add_fin_blade("Tail", [(5.4, 0.0), (8.2, 2.9), (6.9, 0.0), (7.8, -2.1)], 0.24, 0.0, (0, 0, 0), fin_mat)
    export_glb("megalodon.glb")


def build_kraken():
    clear_scene()
    skin_mat = make_mat("KrakSkin", (0.52, 0.08, 0.22), roughness=0.32, metallic=0.14)
    dark_mat = make_mat("KrakDark", (0.24, 0.04, 0.18), roughness=0.35, metallic=0.2)
    sucker_glow = make_mat("KrakGlow", (0.08, 0.95, 0.85), roughness=0.18, emission_rgb=(0.08, 0.95, 0.85), emission_strength=2.5)
    eye_glow = make_mat("KrakEye", (1.0, 0.85, 0.12), roughness=0.1, emission_rgb=(1.0, 0.85, 0.12), emission_strength=3.0)

    # Towering crowned mantle head
    sections = [
        (-2.8, 0.65, 0.72, 0.35),
        (-1.4, 1.85, 1.95, 0.75),
        (0.4,  2.25, 2.30, 1.05),
        (2.4,  1.85, 1.85, 1.25),
        (4.0,  1.05, 1.02, 1.35),
        (5.0,  0.32, 0.32, 1.40),
    ]
    create_loft_body("Mantle", sections, skin_mat)

    # Crown horns & fierce eyes
    for side in (-1, 1):
        add_eye(f"Eye_{side}", side * 1.48, -1.45, 0.65, 0.36, eye_glow)
        add_spike(f"CrownHorn_{side}", (side * 1.65, 1.2, 2.55), (math.radians(-30), math.radians(side * 25), 0), 0.32, 1.8, dark_mat)

    # 8 Dramatic curled tentacles with glowing suckers
    for t in range(8):
        ang = (t / 8.0) * math.pi * 2.0
        ca, sa = math.cos(ang), math.sin(ang)
        t_secs = []
        for s in range(7):
            frac = s / 6.0
            rad_out = 1.1 + frac * 3.8
            curl = math.sin(frac * math.pi * 1.4) * 0.65
            r_thick = 0.44 * (1.0 - frac * 0.78)
            z_off = -0.35 - frac * 2.2 + curl
            # Create tentacle segments as spheres/cones along curve
            loc = (ca * rad_out, -2.2 - frac * 2.4 + sa * 0.4, z_off)
            bpy.ops.mesh.primitive_uv_sphere_add(segments=10, ring_count=8, radius=r_thick, location=loc)
            seg = bpy.context.active_object
            seg.name = f"Tentacle_{t}_{s}"
            seg.data.materials.append(skin_mat if s % 2 == 0 else dark_mat)
            if s in (2, 4, 5):
                bpy.ops.mesh.primitive_uv_sphere_add(segments=8, ring_count=6, radius=r_thick * 0.48, location=(loc[0], loc[1], loc[2] - r_thick * 0.65))
                sk = bpy.context.active_object
                sk.name = f"Sucker_{t}_{s}"
                sk.data.materials.append(sucker_glow)

    export_glb("kraken_giant_octopus.glb")


def build_blue_whale():
    clear_scene()
    top_mat = make_mat("WhaleTop", (0.10, 0.32, 0.58), roughness=0.30, metallic=0.12)
    belly_mat = make_mat("WhaleBelly", (0.72, 0.86, 0.96), roughness=0.38, metallic=0.05)
    glow_cyan = make_mat("WhaleGlow", (0.20, 0.92, 1.0), roughness=0.15, emission_rgb=(0.20, 0.92, 1.0), emission_strength=2.2)
    eye_mat = make_mat("WhaleEye", (0.05, 0.08, 0.12), roughness=0.1)

    sections = [
        (-6.2, 0.72, 0.48, -0.05),
        (-4.8, 1.72, 1.18, 0.00),
        (-2.6, 2.25, 1.72, 0.05),
        (0.0,  2.15, 1.68, 0.05),
        (2.4,  1.62, 1.28, 0.00),
        (4.6,  0.98, 0.82, 0.00),
        (6.4,  0.46, 0.42, 0.02),
        (7.4,  0.22, 0.22, 0.04),
    ]
    create_loft_body("Body", sections, top_mat)
    # Ventral pleated throat
    belly_sec = [
        (-5.8, 0.62, 0.32, -0.45),
        (-3.6, 1.65, 0.68, -0.78),
        (-0.8, 1.82, 0.72, -0.75),
        (2.0,  1.25, 0.48, -0.52),
    ]
    create_loft_body("Belly", belly_sec, belly_mat)

    for side in (-1, 1):
        add_eye(f"Eye_{side}", side * 1.78, -3.9, 0.05, 0.18, eye_mat)
        # Massive graceful whale flippers
        add_fin_blade(
            f"Flipper_{side}",
            [(-2.2, -0.4), (0.6, -0.7), (2.4, -1.0), (0.8, -0.1)],
            0.22, side * 1.9,
            (0, math.radians(side * 72), math.radians(side * -12)),
            top_mat,
        )
        # Bioluminescent energy stripes along flanks
        for s in range(5):
            bpy.ops.mesh.primitive_uv_sphere_add(segments=8, ring_count=6, radius=0.18, location=(side * 1.85, -2.5 + s * 1.4, 0.65))
            st = bpy.context.active_object
            st.name = f"BioStripe_{side}_{s}"
            st.scale = (0.4, 2.2, 0.5)
            st.data.materials.append(glow_cyan)

    # Wide horizontal whale tail flukes!
    add_fin_blade("Fluke_L", [(6.8, 0.0), (8.8, 0.2), (8.2, 0.0), (7.2, 0.0)], 0.22, -1.8, (0, math.radians(-85), 0), top_mat)
    add_fin_blade("Fluke_R", [(6.8, 0.0), (8.8, 0.2), (8.2, 0.0), (7.2, 0.0)], 0.22, 1.8, (0, math.radians(85), 0), top_mat)
    add_fin_blade("Dorsal", [(3.6, 0.85), (4.5, 1.75), (4.9, 0.78)], 0.20, 0.0, (0, 0, 0), top_mat)
    export_glb("blue_whale.glb")


if __name__ == "__main__":
    build_leviathan()
    build_megalodon()
    build_kraken()
    build_blue_whale()
    print("ALL 4 BOSS FISH 3D MODELS BUILT SUCCESSFULLY!")
