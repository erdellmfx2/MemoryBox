"""Build a molded, white window-frame asset for the MemoryBox date picker."""

from pathlib import Path

import bpy


ROOT = Path(__file__).resolve().parents[1]
ASSET_PATH = ROOT / "Packages/RealityKitContent/Sources/RealityKitContent/RealityKitContent.rkassets/MemoryWindowFrame.usdz"
BLEND_PATH = ROOT / "assets/MemoryWindowFrame.blend"
PREVIEW_PATH = ROOT / "assets/MemoryWindowFrame-preview.png"


def material(name, color, metallic=0.0, roughness=0.45, alpha=1.0):
    result = bpy.data.materials.new(name)
    result.diffuse_color = (*color, alpha)
    result.use_nodes = True
    principled = result.node_tree.nodes.get("Principled BSDF")
    principled.inputs["Base Color"].default_value = (*color, alpha)
    principled.inputs["Metallic"].default_value = metallic
    principled.inputs["Roughness"].default_value = roughness
    principled.inputs["Alpha"].default_value = alpha
    if alpha < 1.0:
        result.surface_render_method = "DITHERED"
    return result


WHITE = None
GLASS = None


def box(name, location, dimensions, mat= None, bevel=0.012):
    bpy.ops.mesh.primitive_cube_add(location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        modifier = obj.modifiers.new("Soft molding edges", "BEVEL")
        modifier.width = bevel
        modifier.segments = 4
        modifier.limit_method = "ANGLE"
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    if mat:
        obj.data.materials.append(mat)
    return obj


def add_frame():
    global WHITE, GLASS
    WHITE = material("Warm white painted wood", (0.91, 0.90, 0.86), roughness=0.34)
    GLASS = material("Frosted backing", (0.38, 0.52, 0.68), metallic=0.03, roughness=0.20, alpha=0.18)

    # Coordinates use X for width, Y for depth, and Z for height. Leave the center completely open
    # so the native graphical date picker stays fully interactive when layered with the frame.
    root = bpy.data.objects.new("MemoryWindowFrame", None)
    bpy.context.collection.objects.link(root)

    pieces = [
        # Keep the molding at the perimeter. The native calendar is the view
        # through this window, so its month controls and outer dates must stay clear.
        # Taller proportions give the calendar breathing room without a wide,
        # short picture-frame silhouette.
        box("Left casing", (-1.050, -0.040, -0.100), (0.052, 0.110, 1.820), WHITE, 0.012),
        box("Right casing", (1.050, -0.040, -0.100), (0.052, 0.110, 1.820), WHITE, 0.012),
        box("Top inner rail", (0, -0.040, 0.785), (2.080, 0.110, 0.028), WHITE, 0.010),
        box("Bottom inner sill", (0, -0.075, -1.020), (2.260, 0.155, 0.085), WHITE, 0.018),
        box("Crown base", (0, 0.000, 0.830), (2.220, 0.115, 0.036), WHITE, 0.014),
        box("Crown cap", (0, -0.015, 0.865), (2.320, 0.145, 0.040), WHITE, 0.020),
        box("Lower accent", (0, -0.095, -0.965), (2.090, 0.045, 0.018), WHITE, 0.007),
    ]
    for piece in pieces:
        piece.parent = root

    # The recessed interior bevel gives the picker a noticeably layered, architectural edge.
    for x in (-0.990, 0.990):
        inset = box("Inset edge", (x, -0.098, -0.100), (0.018, 0.032, 1.740), WHITE, 0.005)
        inset.parent = root

    return root


def make_preview(root):
    bpy.ops.object.select_all(action="DESELECT")
    for item in root.children_recursive:
        item.select_set(True)
    root.select_set(True)

    bpy.ops.object.camera_add(location=(0, -4.05, -0.08), rotation=(1.5708, 0, 0))
    camera = bpy.context.object
    camera.data.lens = 52
    bpy.context.scene.camera = camera

    bpy.ops.object.light_add(type="AREA", location=(-1.2, -1.7, 1.5))
    key = bpy.context.object
    key.data.energy = 850
    key.data.shape = "DISK"
    key.data.size = 2.2
    key.rotation_euler = (0.62, 0.0, -0.38)

    bpy.ops.object.light_add(type="AREA", location=(1.0, -1.3, -1.0))
    fill = bpy.context.object
    fill.data.energy = 330
    fill.data.size = 1.7
    fill.rotation_euler = (2.15, 0.0, 2.55)

    world = bpy.context.scene.world
    world.color = (0.035, 0.045, 0.070)
    bpy.context.scene.render.engine = "BLENDER_EEVEE"
    bpy.context.scene.render.resolution_x = 920
    bpy.context.scene.render.resolution_y = 950
    bpy.context.scene.render.resolution_percentage = 100
    bpy.context.scene.render.image_settings.file_format = "PNG"
    bpy.context.scene.render.filepath = str(PREVIEW_PATH)
    bpy.context.scene.render.film_transparent = True
    bpy.ops.render.render(write_still=True)


def main():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)

    frame = add_frame()
    make_preview(frame)

    BLEND_PATH.parent.mkdir(parents=True, exist_ok=True)
    ASSET_PATH.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(BLEND_PATH))

    bpy.ops.object.select_all(action="DESELECT")
    frame.select_set(True)
    for child in frame.children_recursive:
        child.select_set(True)
    bpy.context.view_layer.objects.active = frame
    bpy.ops.wm.usd_export(filepath=str(ASSET_PATH), selected_objects_only=True, export_materials=True)


if __name__ == "__main__":
    main()
