import bpy, bmesh, math, os

OUT_DIR = r"c:\Users\duong\Hoc\GAMEROBLOX\assets\boss_fish_3d"
os.makedirs(OUT_DIR, exist_ok=True)

def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def make_mat(name, color, metallic=0.1, roughness=0.35, emission=None, emission_strength=0.0):
    mat = bpy.data.materials.new(name)
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
        if emission is not None and "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
            bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat

def set_smooth(obj):
    for poly in obj.data.polygons:
        poly.use_smooth = True

def add_subsurf(obj, levels=2):
    mod = obj.modifiers.new("Subsurf", "SUBSURF")
    mod.levels = levels
    mod.render_levels = levels
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    set_smooth(obj)

def create_loft_body(name, sections, mat, subsurf=2):
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    rings = []
    n_pts = 16
    for y, rx, rz, z_off in sections:
        ring = []
        for i in range(n_pts):
            a = 2 * math.pi * i / n_pts
            x = rx * math.cos(a)
            z = z_off + rz * math.sin(a)
            ring.append(bm.verts.new((x, y, z)))
        rings.append(ring)
    for r_i in range(len(rings) - 1):
        r1, r2 = rings[r_i], rings[r_i + 1]
        for i in range(n_pts):
            ni = (i + 1) % n_pts
            bm.faces.new((r1[i], r1[ni], r2[ni], r2[i]))
    bm.faces.new(reversed(rings[0]))
    bm.faces.new(rings[-1])
    bm.to_mesh(mesh)
    bm.free()
    obj.data.materials.append(mat)
    add_subsurf(obj, subsurf)
    return obj

def create_fin(name, verts_2d, thickness, loc, rot, mat, subsurf=1):
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    front = [bm.verts.new((thickness * 0.5, y, z)) for y, z in verts_2d]
    back = [bm.verts.new((-thickness * 0.5, y, z)) for y, z in verts_2d]
    bm.faces.new(front)
    bm.faces.new(list(reversed(back)))
    n = len(verts_2d)
    for i in range(n):
        ni = (i + 1) % n
        bm.faces.new((front[i], back[i], back[ni], front[ni]))
    bm.to_mesh(mesh)
    bm.free()
    obj.location = loc
    obj.rotation_euler = rot
    obj.data.materials.append(mat)
    add_subsurf(obj, subsurf)
    return obj

def export_glb(filename):
    path = os.path.join(OUT_DIR, filename)
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_apply=True)
    print("Exported:", path, os.path.getsize(path), "bytes")

# 1. GREAT WHITE SHARK (OG) - Fierce apex predator, thick jaws, dorsal fin, gill slits, glowing eyes
def build_great_white():
    clear_scene()
    m_top = make_mat("GWS_Top", (0.28, 0.34, 0.42), metallic=0.18, roughness=0.28)
    m_belly = make_mat("GWS_Belly", (0.90, 0.93, 0.96), metallic=0.05, roughness=0.32)
    m_eye = make_mat("GWS_Eye", (0.04, 0.04, 0.06), metallic=0.3, roughness=0.1, emission=(0.95, 0.25, 0.15), emission_strength=3.0)
    m_teeth = make_mat("GWS_Teeth", (0.96, 0.96, 0.92), roughness=0.2)
    m_scar = make_mat("GWS_Scar", (0.55, 0.12, 0.16), roughness=0.4, emission=(0.7, 0.1, 0.15), emission_strength=1.5)

    sections = [
        (4.6, 0.12, 0.10, 0.12),
        (4.1, 0.48, 0.38, 0.06),
        (3.3, 0.88, 0.72, 0.04),
        (2.2, 1.18, 1.02, 0.02),
        (0.8, 1.28, 1.12, 0.0),
        (-0.8, 1.08, 0.94, 0.0),
        (-2.4, 0.74, 0.66, 0.02),
        (-3.8, 0.40, 0.38, 0.04),
        (-4.9, 0.16, 0.18, 0.05),
    ]
    create_loft_body("Body", sections, m_top, subsurf=2)

    belly_sec = [
        (3.5, 0.62, 0.30, -0.32),
        (2.0, 1.02, 0.46, -0.52),
        (0.4, 1.10, 0.50, -0.58),
        (-1.4, 0.82, 0.38, -0.44),
        (-3.2, 0.42, 0.22, -0.22),
    ]
    create_loft_body("Belly", belly_sec, m_belly, subsurf=2)

    # Tall iconic dorsal fin
    create_fin("Dorsal", [(0.8, 0.8), (-0.8, 2.55), (-1.45, 2.2), (-0.9, 0.8)], 0.22, (0, 0.4, 0.15), (0, 0, 0), m_top, 2)
    # Huge crescent tail
    create_fin("Tail", [(0.2, 0.0), (-1.55, 2.1), (-1.95, 1.85), (-0.95, 0.0), (-1.7, -1.55), (-1.3, -1.65)], 0.20, (0, -4.85, 0.05), (0, 0, 0), m_top, 2)
    # Pectoral fins
    for s in (-1, 1):
        create_fin(f"Pec_{s}", [(0.8, 0.0), (-0.6, -1.85), (-1.2, -1.45), (-0.5, 0.1)], 0.18, (s * 1.15, 1.4, -0.35), (0, s * 1.25, s * 0.22), m_top, 2)
    # Eyes
    for s in (-1, 1):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.18, location=(s * 0.72, 3.35, 0.28))
        e = bpy.context.active_object
        e.data.materials.append(m_eye)
        set_smooth(e)
    # Fierce teeth rows
    for i in range(10):
        ang = -0.8 + i * 0.18
        tx = 0.58 * math.sin(ang)
        ty = 3.6 + 0.45 * math.cos(ang)
        bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=0.075, depth=0.26, location=(tx, ty, -0.18), rotation=(math.pi, 0, 0))
        t = bpy.context.active_object
        t.data.materials.append(m_teeth)
    # Glowing battle scars on sides
    for s in (-1, 1):
        for k in range(3):
            bpy.ops.mesh.primitive_cube_add(size=0.1, location=(s * 1.18, 1.5 - k * 0.35, 0.22), rotation=(0.3, 0, s * 0.12))
            sc = bpy.context.active_object
            sc.scale = (0.4, 2.4, 0.45)
            sc.data.materials.append(m_scar)

    export_glb("great_white_shark.glb")

# 2. ORCA (OG) - Sleek jet-black & white killer whale with towering dorsal fin & glowing arctic cyan markings
def build_orca():
    clear_scene()
    m_black = make_mat("Orca_Black", (0.04, 0.05, 0.08), metallic=0.15, roughness=0.20)
    m_white = make_mat("Orca_White", (0.95, 0.97, 1.0), metallic=0.05, roughness=0.25)
    m_glow = make_mat("Orca_Glow", (0.15, 0.85, 1.0), roughness=0.15, emission=(0.2, 0.9, 1.0), emission_strength=3.5)

    sections = [
        (4.8, 0.20, 0.18, -0.05),
        (4.2, 0.65, 0.58, 0.04),
        (3.1, 1.05, 0.95, 0.08),
        (1.6, 1.28, 1.18, 0.08),
        (0.0, 1.24, 1.14, 0.05),
        (-1.6, 0.96, 0.88, 0.04),
        (-3.1, 0.58, 0.52, 0.04),
        (-4.5, 0.24, 0.22, 0.04),
    ]
    create_loft_body("Body", sections, m_black, subsurf=2)

    belly_sec = [
        (4.0, 0.48, 0.28, -0.35),
        (2.4, 0.96, 0.48, -0.62),
        (0.5, 1.06, 0.52, -0.66),
        (-1.4, 0.78, 0.36, -0.48),
        (-3.0, 0.38, 0.20, -0.24),
    ]
    create_loft_body("Belly", belly_sec, m_white, subsurf=2)

    # Iconic towering Orca dorsal fin
    create_fin("Dorsal", [(0.65, 0.8), (-0.45, 3.15), (-1.1, 2.9), (-0.85, 0.8)], 0.24, (0, 0.2, 0.25), (0, 0, 0), m_black, 2)
    # Wide horizontal tail flukes
    for s in (-1, 1):
        create_fin(f"Fluke_{s}", [(0.3, 0.0), (-0.9, 1.85), (-1.35, 1.65), (-0.65, 0.0)], 0.18, (s * 0.2, -4.55, 0.05), (0, s * 1.52, 0), m_black, 2)
    # Broad paddle flippers
    for s in (-1, 1):
        create_fin(f"Flipper_{s}", [(0.8, 0.0), (0.0, -1.75), (-0.95, -1.4), (-0.6, 0.1)], 0.22, (s * 1.15, 1.85, -0.38), (0, s * 1.18, s * 0.18), m_black, 2)
    # Iconic white eye patches + glowing arctic eyes
    for s in (-1, 1):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.35, location=(s * 0.92, 2.9, 0.35))
        p = bpy.context.active_object
        p.scale = (0.35, 1.6, 0.75)
        p.data.materials.append(m_white)
        set_smooth(p)

        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.14, location=(s * 0.86, 3.45, 0.22))
        e = bpy.context.active_object
        e.data.materials.append(m_glow)
        set_smooth(e)

    export_glb("orca.glb")

# 3. MOSASAURUS (SECRET) - Ancient colossal sea lizard with armored crocodile jaws, back ridge & 4 huge paddles
def build_mosasaurus():
    clear_scene()
    m_scale = make_mat("Mosa_Scale", (0.08, 0.26, 0.22), metallic=0.22, roughness=0.32)
    m_belly = make_mat("Mosa_Belly", (0.64, 0.72, 0.58), roughness=0.4)
    m_ridge = make_mat("Mosa_Ridge", (0.12, 0.92, 0.65), metallic=0.3, roughness=0.2, emission=(0.1, 0.95, 0.6), emission_strength=2.8)
    m_teeth = make_mat("Mosa_Teeth", (0.95, 0.94, 0.85), roughness=0.2)

    sections = [
        (5.8, 0.18, 0.14, 0.08),
        (5.0, 0.52, 0.38, 0.06),
        (3.8, 0.82, 0.62, 0.04),
        (2.4, 1.18, 0.95, 0.02),
        (0.6, 1.32, 1.08, 0.0),
        (-1.2, 1.12, 0.92, 0.0),
        (-3.0, 0.78, 0.68, 0.0),
        (-4.6, 0.45, 0.42, 0.02),
        (-6.2, 0.16, 0.22, 0.04),
    ]
    create_loft_body("Body", sections, m_scale, subsurf=2)

    # Lower jaw
    jaw_sec = [
        (5.6, 0.14, 0.08, -0.18),
        (4.5, 0.48, 0.20, -0.30),
        (3.2, 0.72, 0.26, -0.34),
    ]
    create_loft_body("Jaw", jaw_sec, m_belly, subsurf=2)

    # Four massive paddles (front & rear)
    for s in (-1, 1):
        create_fin(f"FrontPaddle_{s}", [(0.7, 0.0), (-0.5, -2.1), (-1.2, -1.7), (-0.5, 0.1)], 0.20, (s * 1.18, 1.6, -0.35), (0, s * 1.25, s * 0.2), m_scale, 2)
        create_fin(f"RearPaddle_{s}", [(0.55, 0.0), (-0.4, -1.55), (-0.95, -1.25), (-0.4, 0.1)], 0.18, (s * 0.95, -1.6, -0.32), (0, s * 1.25, s * 0.18), m_scale, 2)

    # Deep vertical sea-lizard tail fin
    create_fin("Tail", [(0.4, 0.0), (-1.8, 1.85), (-2.3, 1.5), (-1.2, 0.0), (-2.0, -1.6), (-1.4, -1.65)], 0.20, (0, -6.0, 0.04), (0, 0, 0), m_scale, 2)

    # Glowing emerald dorsal armor spikes along back
    for i in range(11):
        y = 2.6 - i * 0.75
        z = 0.96 - abs(y - 0.5) * 0.09
        bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=0.18, depth=0.68, location=(0, y, z + 0.25), rotation=(-0.38, 0, 0))
        sp = bpy.context.active_object
        sp.data.materials.append(m_ridge)
    # Eyes
    for s in (-1, 1):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.18, location=(s * 0.62, 4.1, 0.34))
        e = bpy.context.active_object
        e.data.materials.append(m_ridge)
        set_smooth(e)
    # Teeth along snout
    for s in (-1, 1):
        for i in range(7):
            ty = 5.4 - i * 0.34
            tx = s * (0.20 + i * 0.06)
            bpy.ops.mesh.primitive_cone_add(vertices=5, radius1=0.06, depth=0.22, location=(tx, ty, -0.05), rotation=(math.pi, 0, 0))
            t = bpy.context.active_object
            t.data.materials.append(m_teeth)

    export_glb("mosasaurus.glb")

if __name__ == "__main__":
    build_great_white()
    build_orca()
    build_mosasaurus()
    print("ALL 3 EXTRA OG/SECRET BOSS MODELS BUILT!")
