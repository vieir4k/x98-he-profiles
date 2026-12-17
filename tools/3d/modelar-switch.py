"""Render a conceptual HE switch in the Star Black palette for the travel editor."""

from pathlib import Path
import sys
import bpy
from mathutils import Vector

output = Path(sys.argv[sys.argv.index("--") + 1])
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = "METRIC"
scene.unit_settings.scale_length = .001
scene.render.engine = "CYCLES"
scene.cycles.samples = 40
scene.cycles.use_denoising = True
scene.render.threads_mode, scene.render.threads = "FIXED", 6
scene.render.resolution_x, scene.render.resolution_y = 540, 540
scene.render.film_transparent = True
scene.render.image_settings.color_mode = "RGBA"
scene.view_settings.view_transform = "AgX"
scene.world = bpy.data.worlds.new("Luz ambiente")
scene.world.color = (.25, .25, .25)
bpy.context.preferences.filepaths.save_version = 0


def material(name, tint, roughness, metal=0):
    surface = bpy.data.materials.new(name)
    surface.use_nodes = True
    shader = surface.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*tint, 1)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metal
    surface.diffuse_color = (*tint, 1)
    return surface


def collection(name):
    group = bpy.data.collections.new(name)
    scene.collection.children.link(group)
    return group


def part(name, position, size, surface, radius, group):
    bpy.ops.mesh.primitive_cube_add(size=1, location=position)
    obj = bpy.context.object
    obj.name, obj.scale = name, size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    edge = obj.modifiers.new("Arestas moldadas", "BEVEL")
    edge.width, edge.segments = radius, 4
    obj.modifiers.new("Normais das faces", "WEIGHTED_NORMAL")
    obj.data.materials.append(surface)
    for old in tuple(obj.users_collection):
        old.objects.unlink(obj)
    group.objects.link(obj)
    return obj


def aim(obj, at=(0, 0, 7)):
    obj.rotation_euler = (Vector(at) - obj.location).to_track_quat("-Z", "Y").to_euler()


def softbox(name, position, power, width, color):
    lamp = bpy.data.lights.new(name, type="AREA")
    lamp.energy, lamp.size, lamp.color = power, width, color
    obj = bpy.data.objects.new(name, lamp)
    scene.collection.objects.link(obj)
    obj.location = position
    aim(obj)


housing = collection("Carcaça e travas")
stem = collection("Haste móvel")
graphite = material("Polímero grafite", (.026, .034, .052), .37)
dark = material("Canal da haste", (.012, .014, .02), .52)
yellow = material("Polímero âmbar", (.94, .49, .018), .33)
amber = material("Guias de encaixe", (.47, .18, .006), .42)
ivory = material("Haste de POM", (.83, .86, .82), .35)
magnet = material("Ímã ilustrativo", (.24, .27, .32), .28, .8)

part("Base", (0, 0, 2.55), (15.6, 15.6, 5.1), graphite, .6, housing)
part("Emenda", (0, 0, 5.05), (16, 16, .55), dark, .14, housing)
part("Corpo superior", (0, 0, 7), (15.3, 15.3, 3.65), yellow, .68, housing)
part("Rebaixo superior", (0, 0, 8.9), (8.6, 8.6, .44), amber, .4, housing)
part("Canal", (0, 0, 9.13), (6.95, 6.95, .24), graphite, .27, housing)
for side in (-1, 1):
    part("Trava lateral", (side * 7.71, 0, 5.7), (1.33, 5.2, 2.5), amber, .27, housing)
    for x in (-4.05, 4.05):
        part("Ressalto moldado", (x, side * 7.62, 6.1), (1.3, .65, 3.35), yellow, .16, housing)
        part("Rebaixo da base", (x, side * 7.77, 2.7), (2.4, .18, 1.25), dark, .07, housing)
    part("Guia superior", (0, side * 5.75, 9.04), (6.7, 1.35, .68), yellow, .18, housing)
part("Face do difusor", (0, -7.43, 8.74), (5.4, 1.25, .55), amber, .18, housing)
part("Peça móvel", (0, 0, 9.96), (5.6, 5.6, 2.4), ivory, .22, stem)
part("Cruz longitudinal", (0, 0, 12.03), (5.45, 1.56, 2.85), ivory, .15, stem)
part("Cruz transversal", (0, 0, 11.98), (1.56, 5.45, 2.85), ivory, .15, stem)
part("Ímã da haste", (0, 0, 8.57), (3, 3, .65), magnet, .20, stem)

softbox("Principal", (-17, -28, 38), 2600, 22, (1, .92, .79))
softbox("Preenchimento frio", (20, -7, 23), 1600, 22, (.77, .85, 1))
softbox("Contorno", (7, 24, 28), 1900, 16, (1, .91, .74))
camera = bpy.data.objects.new("Estúdio", bpy.data.cameras.new("Estúdio"))
scene.collection.objects.link(camera)
camera.location = (25, -37, 32)
camera.data.type, camera.data.ortho_scale = "ORTHO", 31
aim(camera, (0, 0, 6.8))
scene.camera = camera

bpy.ops.wm.save_as_mainfile(filepath=str(output / "Switch-HE.blend"))
bpy.ops.object.select_all(action="DESELECT")
root = bpy.data.objects.new("Switch HE · metros", None)
scene.collection.objects.link(root)
root.scale = (.001,) * 3
root.select_set(True)
for obj in (*housing.objects, *stem.objects):
    obj.parent = root
    obj.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(output / "Switch-HE.glb"), export_format="GLB",
                          use_selection=True, export_apply=True, export_cameras=False, export_lights=False)
for obj in (*housing.objects, *stem.objects):
    obj.parent = None
bpy.data.objects.remove(root, do_unlink=True)
for name, show_housing, show_stem in (
    ("Switch-HE", True, True), ("Switch-HE-corpo", True, False), ("Switch-HE-haste", False, True),
):
    housing.hide_render, stem.hide_render = not show_housing, not show_stem
    scene.render.filepath = str(output / (name + ".png"))
    bpy.ops.render.render(write_still=True)
