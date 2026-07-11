"""Build a warm walnut writing-window frame for MemoryBox's journal panel."""

from pathlib import Path
import bpy


ROOT = Path(__file__).resolve().parents[1]
ASSET_PATH = ROOT / "Packages/RealityKitContent/Sources/RealityKitContent/RealityKitContent.rkassets/JournalWindowFrame.usdz"
BLEND_PATH = ROOT / "assets/JournalWindowFrame.blend"
PREVIEW_PATH = ROOT / "assets/JournalWindowFrame-preview.png"


def wood(name, color, roughness):
    material = bpy.data.materials.new(name)
    material.diffuse_color = (*color, 1.0)
    material.use_nodes = True
    shader = material.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1.0)
    shader.inputs["Roughness"].default_value = roughness
    return material


def box(name, location, dimensions, material, bevel=0.018):
    bpy.ops.mesh.primitive_cube_add(location=location)
    piece = bpy.context.object
    piece.name = name
    piece.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    modifier = piece.modifiers.new("Rounded wood edge", "BEVEL")
    modifier.width = bevel
    modifier.segments = 4
    bpy.context.view_layer.objects.active = piece
    bpy.ops.object.modifier_apply(modifier=modifier.name)
    piece.data.materials.append(material)
    return piece


def make_frame():
    walnut = wood("Honey walnut", (0.38, 0.135, 0.040), 0.30)
    edge = wood("Walnut highlight", (0.60, 0.270, 0.075), 0.26)
    recess = wood("Dark walnut recess", (0.145, 0.038, 0.012), 0.38)

    root = bpy.data.objects.new("JournalWindowFrame", None)
    bpy.context.collection.objects.link(root)

    # Portrait-forward proportions echo the user's wood reference while leaving
    # a generous, fully open writing area for the native controls.
    pieces = [
        box("Left stile", (-0.850, -0.035, 0.0), (0.145, 0.115, 2.080), walnut),
        box("Right stile", (0.850, -0.035, 0.0), (0.145, 0.115, 2.080), walnut),
        box("Top rail", (0.0, -0.035, 1.000), (1.850, 0.120, 0.155), walnut),
        box("Bottom rail", (0.0, -0.055, -1.000), (1.850, 0.145, 0.175), walnut),
        box("Top highlight", (0.0, -0.112, 1.085), (1.960, 0.032, 0.050), edge, 0.012),
        box("Bottom highlight", (0.0, -0.122, -0.900), (1.680, 0.035, 0.034), edge, 0.010),
        box("Left inset", (-0.742, -0.100, 0.0), (0.035, 0.030, 1.840), recess, 0.007),
        box("Right inset", (0.742, -0.100, 0.0), (0.035, 0.030, 1.840), recess, 0.007),
        box("Upper inset", (0.0, -0.100, 0.902), (1.500, 0.030, 0.030), recess, 0.007),
    ]
    for piece in pieces:
        piece.parent = root
    return root


def render(root):
    bpy.ops.object.camera_add(location=(0, -4.15, 0), rotation=(1.5708, 0, 0))
    camera = bpy.context.object
    camera.data.lens = 54
    bpy.context.scene.camera = camera

    bpy.ops.object.light_add(type="AREA", location=(-1.8, -1.8, 2.1))
    key = bpy.context.object
    key.data.energy = 950
    key.data.shape = "DISK"
    key.data.size = 2.4
    key.rotation_euler = (0.58, 0.0, -0.35)

    bpy.ops.object.light_add(type="AREA", location=(1.4, -1.3, -1.6))
    fill = bpy.context.object
    fill.data.energy = 370
    fill.data.size = 2.0
    fill.rotation_euler = (2.20, 0.0, 2.45)

    bpy.context.scene.world.color = (0.025, 0.018, 0.012)
    bpy.context.scene.render.engine = "BLENDER_EEVEE"
    bpy.context.scene.render.resolution_x = 900
    bpy.context.scene.render.resolution_y = 1100
    bpy.context.scene.render.resolution_percentage = 100
    bpy.context.scene.render.image_settings.file_format = "PNG"
    bpy.context.scene.render.filepath = str(PREVIEW_PATH)
    bpy.context.scene.render.film_transparent = True
    bpy.ops.render.render(write_still=True)


def main():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    frame = make_frame()
    render(frame)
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
