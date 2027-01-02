import bpy
import math
import os
import sys

# ECHOES OF AETHER: AI-assisted procedural Blender base model.
# Designed from the Aether Character Bible; all geometry/materials are original.
# Run: blender -b --python generate_aether.py -- --output-dir <folder>

def arg_value(flag, default):
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    return args[args.index(flag) + 1] if flag in args else default

OUT = os.path.abspath(arg_value("--output-dir", "build/aether-model"))
os.makedirs(OUT, exist_ok=True)

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.materials, bpy.data.actions):
    pass

def material(name, color, metallic=0.0, roughness=0.55, emission=None, strength=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1.0)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = strength
    return m

NAVY = material("Aether | Midnight Navy", (0.025, 0.045, 0.105), 0.42, 0.34)
BLUE = material("Aether | Cobalt", (0.035, 0.16, 0.42), 0.48, 0.3)
CYAN = material("Aether | Arcane Cyan", (0.12, 0.72, 0.95), 0.25, 0.22, (0.08, 0.62, 1.0), 2.0)
GOLD = material("Aether | Antique Gold", (0.72, 0.43, 0.12), 0.78, 0.26)
IVORY = material("Aether | Ivory", (0.82, 0.86, 0.94), 0.12, 0.42)
SKIN = material("Aether | Skin", (0.72, 0.48, 0.38), 0.0, 0.62)
HAIR = material("Aether | Ink Black Hair", (0.012, 0.018, 0.035), 0.18, 0.28)
HAIR_BLUE = material("Aether | Blue Hair Highlights", (0.025, 0.20, 0.43), 0.3, 0.25)
EYE = material("Aether | Luminous Eyes", (0.06, 0.72, 1.0), 0.15, 0.18, (0.03, 0.45, 1.0), 1.2)
DARK = material("Aether | Boot and Glove Leather", (0.018, 0.025, 0.045), 0.1, 0.68)
CAPE = material("Aether | Coat Tail Blue", (0.045, 0.095, 0.22), 0.18, 0.58)

root = bpy.data.objects.new("Aether_Root", None)
bpy.context.collection.objects.link(root)

def finish(obj, name, mat, bevel=0.0):
    obj.name = name
    if mat:
        obj.data.materials.append(mat)
    if bevel and obj.type == "MESH":
        mod = obj.modifiers.new("Soft anime-game edges", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        obj.modifiers.new("Weighted corner normals", "WEIGHTED_NORMAL")
    obj.parent = root
    obj.matrix_parent_inverse = root.matrix_world.inverted()
    return obj

def uv(name, loc, scale, mat, segments=20, rings=12):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, location=loc)
    o = bpy.context.object
    o.scale = scale
    return finish(o, name, mat)

def cube(name, loc, scale, mat, bevel=0.06, rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    o = bpy.context.object
    o.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(o, name, mat, bevel)

def cyl(name, loc, radius, depth, mat, rot=(0,0,0), vertices=16):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc, rotation=rot)
    return finish(bpy.context.object, name, mat, 0.025)

def cone(name, loc, r1, depth, mat, rot=(0,0,0), vertices=12):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=r1, radius2=0.025, depth=depth, location=loc, rotation=rot)
    return finish(bpy.context.object, name, mat, 0.018)

def octa(name, loc, scale, mat):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=1, location=loc)
    o=bpy.context.object
    o.scale=scale
    return finish(o,name,mat)

# Boots, legs and layered trousers.
for side in (-1, 1):
    x = side * 0.205
    cube("Boot | armored toe", (x, -0.105, 0.19), (0.29, 0.48, 0.28), DARK, 0.075)
    cube("Boot | cobalt shin", (x, 0.0, 0.48), (0.25, 0.29, 0.48), NAVY, 0.055)
    cube("Boot | gold clasp", (x, -0.158, 0.48), (0.19, 0.035, 0.07), GOLD, 0.018)
    cube("Leg | fitted trousers", (x, 0.0, 0.91), (0.29, 0.32, 0.68), BLUE, 0.075)
    cube("Knee | armor plate", (x, -0.175, 0.82), (0.25, 0.07, 0.19), NAVY, 0.04)

# Torso and high-collar combat coat.
cube("Torso | fitted coat", (0, 0.015, 1.73), (0.78, 0.43, 0.88), NAVY, 0.12)
cube("Coat | central cobalt panel", (0, -0.222, 1.78), (0.27, 0.035, 0.75), BLUE, 0.025)
cube("Coat | high collar", (0, -0.015, 2.19), (0.53, 0.40, 0.20), NAVY, 0.045)
cube("Coat | gold piping", (0, -0.247, 1.53), (0.66, 0.025, 0.035), GOLD, 0.01)
cube("Belt | leather", (0, -0.01, 1.37), (0.82, 0.48, 0.12), DARK, 0.035)
cube("Belt | gold buckle", (0, -0.258, 1.38), (0.17, 0.045, 0.14), GOLD, 0.025)

# Split coat tails and cape, with asymmetric silhouette.
for side in (-1, 1):
    cube("Coat tail | ivory lining", (side*0.22, 0.105, 0.91), (0.31, 0.12, 0.78), IVORY, 0.045, (0, side*0.10, side*0.05))
    cube("Coat tail | navy outer", (side*0.22, 0.035, 0.94), (0.28, 0.13, 0.76), CAPE, 0.04, (0, side*0.10, side*0.05))
cube("Cape | rear mantle", (0, 0.245, 1.58), (0.82, 0.12, 0.82), CAPE, 0.07)

# Arms, gloves and shoulder armor.
for side in (-1, 1):
    x = side * 0.57
    cube("Arm | upper sleeve", (x, 0.0, 1.91), (0.25, 0.32, 0.48), NAVY, 0.085, (0, 0, side*0.12))
    cube("Arm | forearm guard", (side*0.68, -0.035, 1.55), (0.23, 0.29, 0.42), BLUE, 0.065, (0, 0, -side*0.10))
    uv("Glove | hand", (side*0.70, -0.045, 1.30), (0.15, 0.13, 0.17), DARK)
    if side == -1:
        uv("Shoulder | asymmetric pauldron", (x, 0.0, 2.15), (0.27, 0.31, 0.20), BLUE)
        cube("Shoulder | gold trim", (x, -0.255, 2.15), (0.28, 0.035, 0.055), GOLD, 0.02)

# Neck, face and anime eyes.
cyl("Neck", (0, 0, 2.36), 0.17, 0.24, SKIN)
uv("Face | anime head", (0, -0.015, 2.73), (0.39, 0.34, 0.47), SKIN, 32, 20)
for side in (-1, 1):
    uv("Eye | cyan iris", (side*0.145, -0.329, 2.77), (0.073, 0.025, 0.09), EYE, 20, 12)
    uv("Eye | dark pupil", (side*0.145, -0.352, 2.77), (0.026, 0.012, 0.052), HAIR, 16, 10)
    cube("Brow | sharp anime line", (side*0.145, -0.342, 2.89), (0.14, 0.025, 0.035), HAIR, 0.015, (0, 0, side*0.10))

# Layered black hair cap, swept fringe and blue-highlighted locks.
uv("Hair | crown mass", (0, 0.025, 3.035), (0.43, 0.37, 0.27), HAIR, 24, 16)
for i, x in enumerate((-0.31,-0.20,-0.08,0.06,0.20,0.31)):
    cone("Hair | swept fringe %02d" % i, (x, -0.245, 2.91 + (0.05 if i%2 else 0)), 0.13, 0.40, HAIR, (math.pi, 0, x*0.65), 12)
for i, x in enumerate((-0.28,-0.10,0.12,0.28)):
    cone("Hair | cobalt highlight %02d" % i, (x, -0.286, 2.99), 0.045, 0.22, HAIR_BLUE, (math.pi, 0, x*0.5), 10)
for side in (-1, 1):
    cone("Hair | side lock", (side*0.36, -0.02, 2.72), 0.12, 0.50, HAIR, (0.12, side*0.22, side*0.10), 12)

# Sternum crystal and coat insignia.
octa("Aether | sternum crystal", (0, -0.275, 2.03), (0.105, 0.065, 0.16), CYAN)
cube("Aether | crystal setting", (0, -0.25, 2.03), (0.23, 0.035, 0.28), GOLD, 0.025)
octa("Aether | crystal core", (0, -0.31, 2.03), (0.075, 0.05, 0.12), CYAN)

# Single-edged energy sword, held at the hero's right side.
cube("Sword | grip", (0.76, -0.12, 1.25), (0.10, 0.12, 0.38), DARK, 0.025, (0, 0, -0.18))
cube("Sword | gold guard", (0.76, -0.12, 1.43), (0.36, 0.10, 0.075), GOLD, 0.025, (0, 0, -0.18))
blade = cube("Sword | luminous blade", (0.83, -0.12, 1.88), (0.13, 0.075, 0.88), CYAN, 0.035, (0, 0, -0.12))
cone("Sword | pointed tip", (0.88, -0.12, 2.35), 0.075, 0.20, CYAN, (0, 0, 0), 8)

# Decorative gold seams and small details.
for side in (-1, 1):
    cube("Coat | lapel accent", (side*0.17, -0.255, 2.05), (0.055, 0.025, 0.30), GOLD, 0.012, (0, 0, side*0.22))
    cube("Glove | wrist band", (side*0.69, -0.04, 1.43), (0.25, 0.30, 0.055), GOLD, 0.015)

# Idle animation: subtle vertical breathing/bob on the exported scene root.
root.location = (0, 0, 0)
root.rotation_mode = "XYZ"
for frame, z in ((1, 0.0), (12, 0.035), (24, 0.0)):
    root.location.z = z
    root.keyframe_insert(data_path="location", frame=frame, group="Idle | breathing")
if root.animation_data and root.animation_data.action:
    root.animation_data.action.name = "idle"
    # Blender 5.x uses layered Actions and no longer exposes Action.fcurves.
    # Keyframe insertion already creates Bezier keys by default; avoid the
    # removed legacy API so this script remains compatible with Blender 4.x/5.x.

scene = bpy.context.scene
scene.frame_start = 1
scene.frame_end = 24
scene.render.fps = 24
engine_ids = bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items.keys()
if "BLENDER_EEVEE_NEXT" in engine_ids:
    scene.render.engine = "BLENDER_EEVEE_NEXT"
elif "BLENDER_EEVEE" in engine_ids:
    scene.render.engine = "BLENDER_EEVEE"
else:
    scene.render.engine = "BLENDER_WORKBENCH" if "BLENDER_WORKBENCH" in engine_ids else next(iter(engine_ids))
scene.world.color = (0.025, 0.035, 0.065)

# Save editable source.
blend_path = os.path.join(OUT, "Aether.blend")
bpy.ops.wm.save_as_mainfile(filepath=blend_path)

# Export a self-contained GLB for Godot. Select the full hierarchy including animated root.
bpy.ops.object.select_all(action="DESELECT")
root.select_set(True)
for child in root.children_recursive:
    child.select_set(True)
bpy.context.view_layer.objects.active = root
glb_path = os.path.join(OUT, "Aether.glb")
bpy.ops.export_scene.gltf(
    filepath=glb_path,
    export_format="GLB",
    use_selection=True,
    export_apply=True,
    export_animations=True,
    export_animation_mode="ACTIONS",
    export_nla_strips=False,
    export_skins=False,
    export_morph=False
)
print("AETHER_GENERATION_OK: " + glb_path)
print("AETHER_SOURCE_BLEND: " + blend_path)
