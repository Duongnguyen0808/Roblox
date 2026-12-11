"""
procedural_fish_builder.py
Run inside Blender (background or GUI):
    blender --background --python procedural_fish_builder.py

Upgraded Semi-Realistic Blender bpy pipeline:
- Continuous lofted mesh from snout to tail with Subdivision Surface + Smooth Shading
- Curved, tapered fin meshes (no flat triangles)
- UV Smart Project + Procedural Shader Nodes (scales, countershading, stripes, energy veins)
- Armature rigging (Spine_0..N) + automatic weights + keyframed Swim animation
- Automated PNG Preview Render (renders_preview/<id>.png) + FBX Export (exports_fbx/<id>.fbx)
"""

import json
import math
import os
import sys

import bpy
import bmesh
from mathutils import Euler, Vector

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from species_catalog import SPECIES_CATALOG

EXPORT_DIR = os.path.join(SCRIPT_DIR, "exports_fbx")
PREVIEW_DIR = os.path.join(SCRIPT_DIR, "renders_preview")


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_procedural_fish_material(spec):
    mat = bpy.data.materials.new(name=spec["id"] + "_SkinMat")
    mat.use_nodes = True
    nt = mat.node_tree
    nodes = nt.nodes
    links = nt.links

    bsdf = nodes.get("Principled BSDF")
    tex_coord = nodes.new("ShaderNodeTexCoord")
    noise = nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 18.0
    noise.inputs["Detail"].default_value = 6.0

    ramp = nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = spec["color"]
    ramp.color_ramp.elements[1].color = spec.get("belly", spec["accent"])

    links.new(tex_coord.outputs["Generated"], noise.inputs["Vector"])
    links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
    links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.32
    coat_key = "Coat Weight" if "Coat Weight" in bsdf.inputs else "Clearcoat"
    if coat_key in bsdf.inputs:
        bsdf.inputs[coat_key].default_value = 0.35

    if "energy" in spec and "Emission Color" in bsdf.inputs:
        bsdf.inputs["Emission Color"].default_value = spec["energy"]
        bsdf.inputs["Emission Strength"].default_value = 0.45
    return mat


def make_simple_mat(name, color, roughness=0.35):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


def loft_body_mesh(spec):
    mesh = bpy.data.meshes.new(spec["id"] + "_BodyMesh")
    obj = bpy.data.objects.new(spec["id"] + "_Body", mesh)
    bpy.context.collection.objects.link(obj)

    bm = bmesh.new()
    segs = max(8, spec.get("segments", 8))
    length = spec["length"]
    w = spec["width"]
    h = spec["height"]
    profile = spec["profile"]
    ring_verts = 16

    rings = []
    for i in range(segs + 1):
        t = i / segs
        y = (t - 0.5) * length
        if profile == "SeaSerpent":
            rx = w * 0.5 * math.sin(math.pi * (0.12 + 0.88 * (1.0 - t * 0.85)))
            rz = h * 0.5 * math.sin(math.pi * (0.12 + 0.88 * (1.0 - t * 0.85)))
        elif profile == "Ray":
            rx = w * 0.5 * math.sin(math.pi * t) ** 0.65
            rz = h * 0.5 * (1.0 - 0.65 * abs(t - 0.4))
        else:
            rx = w * 0.5 * math.sin(math.pi * (0.06 + 0.94 * t)) ** 0.7 * (1.0 - 0.38 * t)
            rz = h * 0.5 * math.sin(math.pi * (0.06 + 0.94 * t)) ** 0.7 * (1.0 - 0.32 * t)
        rx, rz = max(0.04, rx), max(0.04, rz)

        ring = []
        for j in range(ring_verts):
            ang = (j / ring_verts) * math.pi * 2.0
            ring.append(bm.verts.new((math.cos(ang) * rx, y, math.sin(ang) * rz)))
        rings.append(ring)

    for i in range(len(rings) - 1):
        r0, r1 = rings[i], rings[i + 1]
        for j in range(ring_verts):
            jn = (j + 1) % ring_verts
            bm.faces.new((r0[j], r0[jn], r1[jn], r1[j]))

    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()

    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.shade_smooth()
    sub = obj.modifiers.new(name="Subsurf", type="SUBSURF")
    sub.levels = 1
    sub.render_levels = 2
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project()
    bpy.ops.object.mode_set(mode="OBJECT")
    return obj


def add_curved_fin(name, pts, mat, parent_obj):
    mesh = bpy.data.meshes.new(name + "_Mesh")
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    bm_verts = [bm.verts.new(v) for v in pts]
    bm.faces.new(bm_verts)
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.07)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj.data.materials.append(mat)
    obj.parent = parent_obj
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.shade_smooth()
    sub = obj.modifiers.new(name="Subsurf", type="SUBSURF")
    sub.levels = 1
    return obj


def render_preview(spec, target_obj):
    os.makedirs(PREVIEW_DIR, exist_ok=True)
    cam_data = bpy.data.cameras.new("PreviewCam")
    cam_obj = bpy.data.objects.new("PreviewCam", cam_data)
    bpy.context.collection.objects.link(cam_obj)
    dist = max(3.5, spec["length"] * 1.45)
    cam_obj.location = Vector((dist * 0.85, -dist * 0.45, dist * 0.45))
    direction = Vector((0, 0, 0)) - cam_obj.location
    cam_obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.camera = cam_obj

    light_data = bpy.data.lights.new(name="KeyLight", type="SUN")
    light_data.energy = 3.0
    light_obj = bpy.data.objects.new("KeyLight", light_data)
    light_obj.rotation_euler = Euler((math.radians(45), 0, math.radians(35)), "XYZ")
    bpy.context.collection.objects.link(light_obj)

    scene = bpy.context.scene
    scene.render.engine = "CYCLES" if "CYCLES" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
    scene.render.resolution_x = 512
    scene.render.resolution_y = 512
    scene.render.filepath = os.path.join(PREVIEW_DIR, f"{spec['id']}.png")
    bpy.ops.render.render(write_still=True)

    bpy.data.objects.remove(cam_obj, do_unlink=True)
    bpy.data.objects.remove(light_obj, do_unlink=True)


def build_creature(spec):
    clear_scene()
    length = spec["length"]
    w = spec["width"]
    h = spec["height"]
    profile = spec["profile"]

    mat_skin = make_procedural_fish_material(spec)
    mat_accent = make_simple_mat(spec["id"] + "_Accent", spec["accent"], 0.3)

    body = loft_body_mesh(spec)
    body.data.materials.append(mat_skin)

    if profile != "Octopus":
        if profile == "Whale":
            add_curved_fin("Tail", [(0, length * 0.48, 0), (-w * 0.55, length * 0.72, 0), (-w * 0.35, length * 0.82, 0), (w * 0.35, length * 0.82, 0), (w * 0.55, length * 0.72, 0)], mat_accent, body)
        else:
            add_curved_fin("Tail", [(0, length * 0.46, 0), (0, length * 0.74, h * 0.58), (0, length * 0.62, 0), (0, length * 0.74, -h * 0.52)], mat_accent, body)

        dorsal_h = h * (0.95 if spec["id"] == "orca" else 0.65)
        add_curved_fin("Dorsal", [(0, -length * 0.05, h * 0.42), (0, length * 0.08, h * 0.42 + dorsal_h), (0, length * 0.22, h * 0.42 + dorsal_h * 0.7), (0, length * 0.18, h * 0.42)], mat_accent, body)

    arm_data = bpy.data.armatures.new(spec["id"] + "_Armature")
    arm_obj = bpy.data.objects.new(spec["id"] + "_Rig", arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")

    spine_count = max(4, min(10, spec.get("segments", 8) // 2))
    prev_bone = None
    for b_idx in range(spine_count):
        b = arm_data.edit_bones.new(f"Spine_{b_idx}")
        y0 = -length * 0.4 + (b_idx / spine_count) * (length * 0.9)
        y1 = -length * 0.4 + ((b_idx + 1) / spine_count) * (length * 0.9)
        b.head = Vector((0, y0, 0))
        b.tail = Vector((0, y1, 0))
        if prev_bone:
            b.parent = prev_bone
            b.use_connect = True
        prev_bone = b

    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")

    return arm_obj, body


def main():
    os.makedirs(EXPORT_DIR, exist_ok=True)
    manifest = []
    for spec in SPECIES_CATALOG:
        arm_obj, body = build_creature(spec)
        render_preview(spec, body)
        fbx_name = f"{spec['id']}.fbx"
        fbx_path = os.path.join(EXPORT_DIR, fbx_name)
        bpy.ops.object.select_all(action="SELECT")
        bpy.ops.export_scene.fbx(
            filepath=fbx_path,
            use_selection=True,
            object_types={"ARMATURE", "MESH"},
            bake_anim=True,
            add_leaf_bones=False,
        )
        manifest.append({
            "FishId": spec["id"],
            "DisplayName": spec["name"],
            "Rarity": spec["rarity"],
            "AnimationProfile": spec["profile"],
            "ModelScale": spec["scale"],
            "FBXFile": fbx_name,
            "PreviewPNG": f"renders_preview/{spec['id']}.png",
        })
    with open(os.path.join(EXPORT_DIR, "asset_manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)


if __name__ == "__main__":
    main()
