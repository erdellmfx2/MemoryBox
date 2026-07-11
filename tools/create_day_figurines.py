import bpy
import math
import os
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "assets", "figurines")
os.makedirs(OUT, exist_ok=True)

def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for collection in (bpy.data.meshes, bpy.data.curves, bpy.data.cameras, bpy.data.lights):
        for item in collection:
            collection.remove(item)

def material(name, color, metallic=0.0, roughness=0.35):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    return mat

gold = material("Warm gold", (0.95, 0.46, 0.10), metallic=0.7, roughness=0.22)
pearl = material("Pearl shell", (0.95, 0.45, 0.51), metallic=0.25, roughness=0.22)
turquoise = material("Turquoise glass", (0.05, 0.53, 0.55), metallic=0.32, roughness=0.15)
base_gold = material("Base gold", (0.76, 0.28, 0.07), metallic=0.75, roughness=0.18)

def bevel(obj, amount=0.12):
    mod = obj.modifiers.new("Soft edges", "BEVEL")
    mod.width = amount
    mod.segments = 4
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.ops.object.shade_smooth()

def star():
    verts = []
    for i in range(10):
        angle = math.pi / 2 + i * math.pi / 5
        radius = 1.25 if i % 2 == 0 else 0.58
        verts.append((radius * math.cos(angle), radius * math.sin(angle), 0))
    curve = bpy.data.curves.new("Five point star", "CURVE")
    curve.dimensions = "2D"
    spline = curve.splines.new("POLY")
    spline.points.add(10)
    for point, vert in zip(spline.points, verts + [verts[0]]):
        point.co = (*vert, 1)
    spline.use_cyclic_u = True
    curve.extrude = 0.22
    curve.bevel_depth = 0.07
    curve.bevel_resolution = 4
    obj = bpy.data.objects.new("Golden Star", curve)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(gold)
    obj.rotation_euler = (math.radians(70), 0, math.radians(-15))
    return obj

def shell():
    # Elegant scallop: five rounded ribs on a low pedestal.
    for i, x in enumerate((-0.72, -0.36, 0, 0.36, 0.72)):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=24, location=(x, 0, 0.28 + 0.06 * (2 - abs(i - 2))))
        rib = bpy.context.object
        rib.name = "Shell rib"
        rib.scale = (0.38, 0.25, 0.86)
        rib.data.materials.append(pearl)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        bevel(rib, 0.025)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.82, minor_radius=0.09, major_segments=48, minor_segments=14, location=(0, 0, -0.10), rotation=(math.radians(90), 0, 0))
    rim = bpy.context.object
    rim.name = "Shell rim"
    rim.scale = (1.0, 0.55, 1.0)
    rim.data.materials.append(base_gold)
    return rim

def orb():
    bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32, location=(0, 0, 0.48))
    sphere = bpy.context.object
    sphere.name = "Turquoise Orb"
    sphere.scale = (0.78, 0.78, 0.78)
    sphere.data.materials.append(turquoise)
    bpy.ops.object.shade_smooth()
    bpy.ops.mesh.primitive_torus_add(major_radius=0.74, minor_radius=0.11, major_segments=48, minor_segments=16, location=(0, 0, -0.22))
    stand = bpy.context.object
    stand.name = "Orb Stand"
    stand.data.materials.append(base_gold)
    return sphere

def setup_camera():
    bpy.ops.object.camera_add(location=(0, -6.6, 1.6))
    cam = bpy.context.object
    bpy.context.scene.camera = cam
    direction = Vector((0, 0, 0.35)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 58
    bpy.ops.object.light_add(type="AREA", location=(-3.5, -4.0, 5.5))
    bpy.context.object.data.energy = 700
    bpy.context.object.data.shape = "DISK"
    bpy.context.object.data.size = 5
    bpy.ops.object.light_add(type="AREA", location=(3.8, -1.6, 3.0))
    bpy.context.object.data.energy = 420
    bpy.context.object.data.size = 3

def render(kind, build):
    clear_scene()
    build()
    setup_camera()
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = 600
    scene.render.resolution_y = 600
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.filepath = os.path.join(OUT, f"figurine-{kind}.png")
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, f"Figurine{kind.title()}.blend"))
    bpy.ops.render.render(write_still=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects:
        if obj.type in {"MESH", "CURVE"}:
            obj.select_set(True)
    bpy.ops.wm.usd_export(filepath=os.path.join(OUT, f"Figurine{kind.title()}.usdz"), selected_objects_only=True, export_materials=True)

render("star", star)
render("shell", shell)
render("orb", orb)
