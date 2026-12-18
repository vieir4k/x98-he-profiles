"""Render the X98 HE switch illustration and physically occluded travel poses."""

from pathlib import Path
import math
import sys
import bpy
from mathutils import Vector

output = Path(sys.argv[sys.argv.index("--") + 1])
output.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = "METRIC"
scene.unit_settings.scale_length = .001
scene.render.engine = "CYCLES"
scene.cycles.samples = 48
scene.cycles.use_denoising = True
scene.render.threads_mode, scene.render.threads = "FIXED", 6
scene.render.resolution_x, scene.render.resolution_y = 540, 540
scene.render.film_transparent = True
scene.render.image_settings.color_mode = "RGBA"
scene.view_settings.view_transform = "AgX"
scene.world = bpy.data.worlds.new("Luz ambiente")
scene.world.color = (.25, .25, .25)
bpy.context.preferences.filepaths.save_version = 0


def material(name, tint, roughness, metal=0, transmission=0):
    surface = bpy.data.materials.new(name)
    surface.use_nodes = True
    shader = surface.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*tint, 1)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metal
    shader.inputs["Transmission Weight"].default_value = transmission
    shader.inputs["IOR"].default_value = 1.57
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


def cylinder(name, position, radius, height, surface, group):
    bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=radius, depth=height, location=position)
    obj = bpy.context.object
    obj.name = name
    edge = obj.modifiers.new("Aresta do molde", "BEVEL")
    edge.width, edge.segments = .08, 3
    obj.modifiers.new("Normais das faces", "WEIGHTED_NORMAL")
    obj.data.materials.append(surface)
    for old in tuple(obj.users_collection):
        old.objects.unlink(obj)
    group.objects.link(obj)
    return obj


def top_shell(surface, group):
    # Four square rings form the tapered outer walls and the real stem aperture.
    rings = [(7.25, 4.9), (5.75, 9.05), (3.65, 9.05), (5.8, 4.9)]
    vertices = [(x*half, y*half, z) for half,z in rings for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    faces = []
    for band in range(4):
        lower, upper = band*4, ((band + 1) % 4)*4
        for side in range(4):
            next_side = (side + 1) % 4
            faces.append((lower+side, lower+next_side, upper+next_side, upper+side))
    mesh = bpy.data.meshes.new("Guia moldada e encaixe central")
    mesh.from_pydata(vertices, [], faces)
    obj = bpy.data.objects.new("Tampa de policarbonato", mesh)
    group.objects.link(obj)
    bevel = obj.modifiers.new("Chanfros ópticos", "BEVEL")
    bevel.width, bevel.segments = .25, 4
    obj.modifiers.new("Normais das faces", "WEIGHTED_NORMAL")
    mesh.materials.append(surface)


def spring(surface, group):
    curve = bpy.data.curves.new("Mola linear", "CURVE")
    curve.dimensions, curve.bevel_depth, curve.bevel_resolution = "3D", .14, 3
    line = curve.splines.new("POLY")
    line.points.add(159)
    for index, point in enumerate(line.points):
        phase = index / 159
        angle = phase*math.tau*5.5
        point.co = (2.18*math.cos(angle), 2.18*math.sin(angle), 2.4+phase*4.6, 1)
    obj = bpy.data.objects.new("Mola de aço", curve)
    group.objects.link(obj)
    curve.materials.append(surface)
    return obj


def cross(surface, group):
    outline = [(-.63,-2.27),(.63,-2.27),(.63,-.63),(2.24,-.63),(2.24,.63),(.63,.63),
               (.63,2.27),(-.63,2.27),(-.63,.63),(-2.24,.63),(-2.24,-.63),(-.63,-.63)]
    count = len(outline)
    vertices = [(x,y,z) for z in (10.23,11.91) for x,y in outline]
    faces = [tuple(reversed(range(count))),tuple(range(count,2*count))]
    for i in range(count):
        j = (i+1) % count
        faces.append((i,j,count+j,count+i))
    mesh = bpy.data.meshes.new("Cruz de encaixe")
    mesh.from_pydata(vertices, [], faces)
    obj = bpy.data.objects.new("Cruz da haste", mesh)
    group.objects.link(obj)
    edge = obj.modifiers.new("Arestas da cruz", "BEVEL")
    edge.width, edge.segments = .10, 4
    obj.modifiers.new("Normais das faces", "WEIGHTED_NORMAL")
    mesh.materials.append(surface)


def aim(obj, at=(0, 0, 7)):
    obj.rotation_euler = (Vector(at) - obj.location).to_track_quat("-Z", "Y").to_euler()


def softbox(name, position, power, width, color):
    lamp = bpy.data.lights.new(name, type="AREA")
    lamp.energy, lamp.size, lamp.color = power, width, color
    obj = bpy.data.objects.new(name, lamp)
    scene.collection.objects.link(obj)
    obj.location = position
    aim(obj)


housing = collection("Carcaça, difusor e travas")
stem = collection("Haste móvel")
yellow = material("Policarbonato amarelo", (.96, .62, .025), .31)
clear = material("Policarbonato transparente", (.91, .97, .99), .19, transmission=.88)
diffuser = material("Guia de luz translúcido", (.92, .82, .55), .29, transmission=.76)
ivory = material("Haste branca em POM", (.86, .88, .86), .30)
steel = material("Aço da mola e do ímã", (.32, .35, .39), .28, .76)
interior = material("Interior da base", (.49, .28, .012), .40)

part("Fundo do suporte", (0, 0, 1.5), (13.35, 13.2, 2), yellow, .35, housing)
for side in (-1, 1):
    part("Parede lateral da base", (side*6.05, 0, 3.35), (1.4, 13.2, 3.1), yellow, .22, housing)
    part("Parede dianteira e traseira", (0, side*6.08, 3.35), (11.85, 1.4, 3.1), yellow, .22, housing)
    part("Aba lateral de apoio", (side*7.03, 0, 4.8), (2.1, 15.35, .78), yellow, .27, housing)
    part("Aba dianteira e traseira", (0, side*7.02, 4.8), (13.6, 1.33, .78), yellow, .22, housing)
    part("Trava elástica", (side*7.22, 0, 3.95), (1.08, 3.35, 3.2), yellow, .17, housing)
    part("Presilha transparente", (side*6.99, 0, 5.8), (.91, 4.55, 1.42), clear, .16, housing)
    part("Nervura da guia superior", (side*4.66, 0, 9.09), (1.12, 5.64, .44), clear, .13, housing)
    cylinder("Pino plástico de posicionamento", (side*4.1, 1.5, .31), .74, 1.35, yellow, housing)
    for x in (-4.93, 4.93):
        part("Nervura da base", (x, side*6.72, 2.73), (1.29, .63, 2.9), yellow, .16, housing)

top_shell(clear, housing)
part("Entrada larga do difusor", (0, -6.53, 6.03), (6.15, 1.38, 2.12), diffuser, .45, housing)
part("Janela do LED", (0, -7.17, 5.4), (5.7, 1.2, .57), diffuser, .16, housing)
cylinder("Assento interno da mola", (0, 0, 2.26), 2.83, .63, interior, housing)
coil = spring(steel, housing)

part("Patim central", (0, 0, 8.04), (5.25, 5.04, 1.67), ivory, .18, stem)
for side in (-1, 1):
    part("Parede contra poeira", (side*2.67, 0, 10.46), (.83, 6.08, 3.25), ivory, .16, stem)
    for y in (-2.46, 2.46):
        part("Ombro da haste", (side*1.86, y, 9.94), (1.67, .88, 2.18), ivory, .15, stem)
cross(ivory, stem)
cylinder("Núcleo com ímã", (0, 0, 6.85), 1.48, 1.05, steel, stem)

softbox("Principal", (-17, -28, 38), 3200, 23, (1, .95, .88))
softbox("Preenchimento frio", (22, -6, 22), 1850, 20, (.82, .93, 1))
softbox("Contorno", (5, 24, 30), 2400, 16, (.91, .97, 1))
camera = bpy.data.objects.new("Estúdio", bpy.data.cameras.new("Estúdio"))
scene.collection.objects.link(camera)
camera.location = (24, -37, 32)
camera.data.type, camera.data.ortho_scale = "ORTHO", 25
aim(camera, (0, 0, 6.1))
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
scene.render.filepath = str(output / "Switch-HE.png")
bpy.ops.render.render(write_still=True)
scene.render.resolution_x = scene.render.resolution_y = 252
scene.cycles.samples = 25
rest = {obj:obj.location.z for obj in stem.objects}
for frame in range(15):
    depth = frame / 4
    for obj,z in rest.items():
        obj.location.z = z-depth
    coil.scale.z = (4.6-depth)/4.6
    coil.location.z = 2.4*(1-coil.scale.z)
    scene.render.filepath = str(output / f"Switch-HE-curso-{frame:02}.png")
    bpy.ops.render.render(write_still=True)
