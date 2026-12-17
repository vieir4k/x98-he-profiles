"""Generate the X98 HE Star Black asset from the installed X98 HE key positions."""

import bpy
import colorsys
import json
import math
import os
import re
import sys
from pathlib import Path
from mathutils import Vector


OUTPUT, SOURCE = map(Path, sys.argv[sys.argv.index("--") + 1:])
APP_FRAME = (-16, -16, 964, 322)
UNITS_PER_MM = 44 / 19
ACCENT_KEYS = {
    "Escape", "Space", "Enter", "ArrowUp", "ArrowLeft",
    "ArrowDown", "ArrowRight", "NumpadEnter",
}
LEGENDS = {
    "Escape": "ESC", "Backquote": "~", "Tab": "Tab", "CapsLock": "Caps Lock",
    "Enter": "Enter", "ShiftLeft": "Shift", "ShiftRight": "Shift",
    "ControlLeft": "Ctrl", "ControlRight": "Ctrl", "AltLeft": "Alt",
    "AltRight": "Alt", "MetaLeft": "Win", "Fn": "Fn", "Space": "—",
    "ArrowUp": "↑", "ArrowLeft": "←", "ArrowDown": "↓", "ArrowRight": "→",
    "Delete": "Delete", "Insert": "Insert", "PrintScreen": "Print",
    "ScrollLock": "Scroll", "Pause": "Pause", "PageUp": "PgUp", "PageDown": "PgDn",
    "NumLock": "Num\nLock", "NumpadAdd": "+", "NumpadEnter": "Enter",
    "NumpadDivide": "/", "NumpadMultiply": "*", "NumpadSubtract": "−",
    "NumpadDecimal": ".", "Backslash": "\\", "Slash": "/", "Minus": "−",
    "Equal": "=", "BracketLeft": "[", "BracketRight": "]", "Semicolon": ";",
    "Quote": "'", "Comma": ",", "Period": ".", "Home": "Home", "Backspace": "Backspace",
}


def geometry():
    source = SOURCE.read_text(encoding="utf-8").split("</svg>")[0]
    faces = re.compile(r'<g id="#([^"]+)">(?:(?!<g id="#).)*?<rect\b([^>]+)>', re.S)
    parsed = {}
    for code, rectangle in faces.findall(source):
        numbers = dict(re.findall(r'(x|y|width|height|rx)="([0-9.]+)"', rectangle))
        if not all(name in numbers for name in ("x", "y", "width", "height")):
            continue
        parsed[code] = [float(numbers[name]) for name in ("x", "y", "width", "height")]
    if len(parsed) != 102 or not ACCENT_KEYS.issubset(parsed):
        raise ValueError("Expected the OEM X98 HE map and all 102 positions.")
    return parsed


def rgba(hex_color):
    raw = [int(hex_color[index:index + 2], 16) / 255 for index in (0, 2, 4)]
    return tuple(c / 12.92 if c < .04045 else ((c + .055) / 1.055) ** 2.4 for c in raw) + (1,)


def material(name, color, roughness=.42, metal=0, emission=0):
    result = bpy.data.materials.new(name)
    result.use_nodes = True
    bsdf = next(node for node in result.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    tint = rgba(color) if isinstance(color, str) else color
    bsdf.inputs["Base Color"].default_value = tint
    bsdf.inputs["Emission Color"].default_value = tint
    bsdf.inputs["Emission Strength"].default_value = emission
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Roughness"].default_value = roughness
    result.diffuse_color = tint
    return result


def round_loop(x, y, width, height, r, z):
    r = min(r, width / 2, height / 2)
    corners = [
        (x + width / 2 - r, y + height / 2 - r, 0),
        (x - width / 2 + r, y + height / 2 - r, 90),
        (x - width / 2 + r, y - height / 2 + r, 180),
        (x + width / 2 - r, y - height / 2 + r, 270),
    ]
    return [
        (cx + r * math.cos(math.radians(angle + i * 30)),
         cy + r * math.sin(math.radians(angle + i * 30)), z)
        for cx, cy, angle in corners for i in range(4)
    ]


def loft(name, x, y, levels, materials, face_materials=None, collection=None):
    vertices = [coordinate for width, height, radius, z in levels
                for coordinate in round_loop(x, y, width, height, radius, z)]
    count = len(vertices) // len(levels)
    faces = [tuple(reversed(range(count)))]
    for floor in range(len(levels) - 1):
        lower, upper = floor * count, (floor + 1) * count
        for index in range(count):
            following = (index + 1) % count
            faces.append((lower + index, lower + following, upper + following, upper + index))
    faces.append(tuple(range(len(vertices) - count, len(vertices))))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    result = bpy.data.objects.new(name, mesh)
    (collection or scene.collection).objects.link(result)
    for surface in materials:
        mesh.materials.append(surface)
    if face_materials:
        for polygon in mesh.polygons:
            polygon.material_index = (face_materials[-1] if polygon.index == len(faces) - 1 else
                                      face_materials[max(0, (polygon.index - 1) // count)])
    return result


def text_object(name, legend, x, y, z, size, surface, owner=None):
    curve = bpy.data.curves.new(name, "FONT")
    curve.body, curve.size = legend, size
    curve.align_x, curve.align_y = "CENTER", "CENTER"
    curve.space_line = .8
    curve.font = FONT
    curve.materials.append(surface)
    result = bpy.data.objects.new(name, curve)
    labels.objects.link(result)
    result.location = (x, y, z)
    if owner:
        result.parent = owner
        result.matrix_parent_inverse = owner.matrix_world.inverted()
    return result


def to_plane(x, y):
    # A Blender unit is one nominal millimetre. Exact dimensions are not inferred from the picture.
    return ((x - 466) / UNITS_PER_MM, (144.5 - y) / UNITS_PER_MM)


def area(name, position, energy, size, color, point=(0, 0, 0)):
    light = bpy.data.lights.new(name, "AREA")
    light.energy, light.shape, light.size, light.color = energy, "DISK", size, color
    result = bpy.data.objects.new(name, light)
    studio.objects.link(result)
    result.location = position
    result.rotation_euler = (Vector(point) - result.location).to_track_quat("-Z", "Y").to_euler()


def group(name):
    result = bpy.data.collections.new(name)
    scene.collection.children.link(result)
    return result


def camera(name, position, point, scale):
    data = bpy.data.cameras.new(name)
    data.type, data.ortho_scale, data.clip_end = "ORTHO", scale, 10000
    result = bpy.data.objects.new(name, data)
    studio.objects.link(result)
    result.location = position
    result.rotation_euler = (Vector(point) - result.location).to_track_quat("-Z", "Y").to_euler()
    return result


bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = "METRIC"
scene.unit_settings.scale_length = .001
scene.world = bpy.data.worlds.new("Studio")
scene.world.use_nodes = True
scene.world.node_tree.nodes.get("Background").inputs[0].default_value = rgba("a5bbd1")
scene.world.node_tree.nodes.get("Background").inputs[1].default_value = .35
scene.render.engine = "CYCLES"
scene.cycles.samples = 32
scene.cycles.use_denoising = True
scene.cycles.max_bounces = 5
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.render.resolution_percentage = 100
scene.render.film_transparent = True
scene.view_settings.view_transform = "AgX"
scene.view_settings.exposure = -1.35
scene.render.threads_mode = "FIXED"
scene.render.threads = 8
bpy.context.preferences.filepaths.save_version = 0
FONT = bpy.data.fonts.load(str(Path(os.environ.get("WINDIR", r"C:\Windows")) / "Fonts" / "segoeuib.ttf"))

body = group("Gabinete · Star Black")
keys = group("102 keycaps")
lighting = group("Iluminação de demonstração")
labels = group("Legendas")
studio = group("Estúdio")
ABS = material("ABS preto acetinado", "202328")
SEAM = material("Emenda do gabinete", "080a0e")
BEZEL = material("Moldura grafite", "292d35", .34, .15)
PLATE = material("Placa escura", "101319", .52, .15)
CAP = material("PBT carvão", "212631", .51)
CAP_EDGE = material("PBT carvão · base", "161921", .43)
YELLOW = material("PBT Star amarelo", "ffbf12", .46)
YELLOW_EDGE = material("PBT Star amarelo · base", "bd7904", .42)
LEGEND = material("Legenda quente", "ffde91", .58, emission=.20)
LEGEND_DARK = material("Legenda grafite", "262015", .63)
RGB = []
for index in range(18):
    rgb = colorsys.hsv_to_rgb((.88 - index * .73 / 17) % 1, .80, .8)
    RGB.append(material("RGB %02d" % index, (*rgb, 1), .35, emission=.7))

loft("Corpo inferior", 0, 0, [(405, 128, 7.8, 0), (416, 140, 10, 3),
     (416, 140, 10, 7.8), (413.5, 137.8, 9.2, 9)], [ABS], collection=body)
loft("Emenda perimetral", 0, 0, [(414.4, 138.3, 9.5, 7.8), (416.5, 140.5, 10, 8.4),
     (416.5, 140.5, 10, 9.1)], [SEAM], collection=body)
loft("Aro superior", 0, 0, [(416.6, 140.5, 10, 9.05), (416.6, 140.5, 10, 13.2),
     (413, 137.8, 9.2, 15.1), (410.8, 135.3, 8.5, 15.4)], [ABS, BEZEL],
     [0, 0, 1, 1], collection=body)
loft("Placa interna", 0, 0, [(402.5, 128, 5.5, 15.41), (404.0, 129.2, 5.8, 15.75)],
     [PLATE], collection=body)
loft("Friso interno", 0, 0, [(403.3, 128.6, 5.6, 15.752), (403, 128.3, 5.5, 15.82)],
     [SEAM], collection=body)

key_rectangles = geometry()
for code, (x, y, w, h) in key_rectangles.items():
    lx, ly = to_plane(x + w / 2, y + h / 2)
    width, height = w / UNITS_PER_MM, h / UNITS_PER_MM
    yellow = code in ACCENT_KEYS
    top_z = 22.3 + .24 * (y // 45)
    glow = RGB[min(17, int((x + w / 2) / 932 * 18))]
    loft("Luz " + code, lx, ly,
         [(width + 1.3, height + 1.2, 2, 15.76), (width + .55, height + .55, 1.9, 16.0)],
         [glow], collection=lighting)
    keycap = loft(code, lx, ly,
                  [(width + .05, height + .05, 2.0, 16.7),
                   (width + .1, height + .1, 2.0, 17.7),
                   (width - 2.0, height - 2.0, 1.75, top_z - .63),
                   (width - 2.7, height - 2.7, 1.55, top_z - .19),
                   (width - 3.2, height - 3.2, 1.43, top_z)],
                  [YELLOW_EDGE, YELLOW] if yellow else [CAP_EDGE, CAP],
                  [0, 0, 1, 1, 1], collection=keys)
    keycap["keyCode"] = code
    legend = LEGENDS.get(code, re.sub(r"^(Key|Digit|Numpad)(?=[0-9A-Z]$)", "", code))
    size = min(4.4, (width - 3) / (max(map(len, legend.splitlines())) * .58))
    if code == "Space":
        size = 7
    text_object("Legenda " + code, legend, lx, ly, top_z + .018, size,
                LEGEND_DARK if yellow else LEGEND, keycap)

for index, (symbol, tint) in enumerate(zip(("N", "C", "W", "OS"), ("67bbef", "67bbef", "67bbef", "f8a053"))):
    x, y = to_plane(52, 8 + index * 10)
    indicator = material("LED " + symbol, tint, .32, emission=.62)
    loft("Indicador " + symbol, x, y, [(3.0, 1.1, .35, 15.77), (3.0, 1.1, .35, 15.95)],
         [indicator], collection=body)
    text_object("Identificação " + symbol, symbol, x + 4.5, y, 15.96, 2.25, LEGEND)
loft("Porta USB-C · traseira", -143, 69.2, [(10.8, 2.8, 1, 6.3), (10.8, 2.8, 1, 10.6)],
     [SEAM], collection=body)
loft("Conector USB-C", -143, 72.45, [(9.8, 6.5, 1.15, 6.5), (9.8, 6.5, 1.15, 10.45)],
     [ABS], collection=body)
loft("Cabo · trecho ilustrativo", -143, 88, [(2.7, 29.8, 1.15, 7.2), (2.7, 29.8, 1.15, 9.2)],
     [SEAM], collection=body)

# Model illumination and two fixed camera angles. The app map uses the straight-on projection.
area("Key softbox", (-145, -150, 260), 1800000, 240, (1.0, .93, .83))
area("Top bounce", (30, 100, 230), 1600000, 190, (.77, .86, 1))
area("Rim", (195, 60, 120), 1200000, 145, (.67, .80, 1))
hero = camera("Produto", (130, -230, 355), (0, 2, 8), 475)
top = camera("Aplicação", (0, -.2159, 360), (0, -.2159, 0), APP_FRAME[2] / UNITS_PER_MM)

for item in list(labels.objects):
    bpy.ops.object.select_all(action="DESELECT")
    item.select_set(True)
    bpy.context.view_layer.objects.active = item
    bpy.ops.object.convert(target="MESH")

scene.camera = hero
scene.render.resolution_x, scene.render.resolution_y = 1440, 820
scene.render.filepath = str(OUTPUT / "X98-HE-Star-Black.png")
bpy.ops.wm.save_as_mainfile(filepath=str(OUTPUT / "X98-HE-Star-Black.blend"))
bpy.ops.object.select_all(action="DESELECT")
meter_root = bpy.data.objects.new("X98 HE · escala em metros", None)
scene.collection.objects.link(meter_root)
meter_root.scale = (.001,) * 3
meter_root.select_set(True)
export_roots = []
for collection in (body, keys, lighting, labels):
    for item in collection.objects:
        if item.parent is None:
            item.parent = meter_root
            export_roots.append(item)
        item.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(OUTPUT / "X98-HE-Star-Black.glb"), export_format="GLB",
                          use_selection=True, export_extras=True, export_cameras=False,
                          export_lights=False)
for item in export_roots:
    item.parent = None
bpy.data.objects.remove(meter_root, do_unlink=True)
bpy.ops.render.render(write_still=True)

scene.camera = top
scene.render.resolution_x, scene.render.resolution_y = 1446, 483
labels.hide_render = True
lighting.hide_render = True
for code in ("ArrowUp", "ArrowLeft", "ArrowDown", "ArrowRight"):
    keys.objects[code].location.y += 8 / UNITS_PER_MM
for symbol in ("N", "C", "W", "OS"):
    body.objects["Indicador " + symbol].hide_render = True
body.objects["Cabo · trecho ilustrativo"].hide_render = True
body.objects["Conector USB-C"].hide_render = True
scene.render.filepath = str(OUTPUT / "X98-HE-Star-Black-app.png")
bpy.ops.render.render(write_still=True)
(OUTPUT / "mapa-102.json").write_text(json.dumps({"viewBox": APP_FRAME, "keys": key_rectangles}, indent=2), encoding="utf-8")
print("X98_STAR_BLACK_READY", len(key_rectangles))
