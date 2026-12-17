"""Package the local Blender renders in the stylesheet without adding installer targets."""

from base64 import b64encode
from pathlib import Path
from io import BytesIO
import re
import sys
from PIL import Image


def webp(file, size, quality):
    image = Image.open(file).convert("RGBA")
    image.thumbnail(size, Image.Resampling.LANCZOS)
    packed = BytesIO()
    image.save(packed, "WEBP", quality=quality, method=6)
    result = packed.getvalue()
    file.with_suffix(".webp").write_bytes(result)
    return b64encode(result).decode("ascii")


def switch_strip(renders):
    tile, frames = 176, 15
    strip = Image.new("RGBA", (tile, tile * frames))
    for frame in range(frames):
        with Image.open(renders / f"Switch-HE-curso-{frame:02}.png") as image:
            strip.paste(image.convert("RGBA").resize((tile, tile), Image.Resampling.LANCZOS), (0, tile * frame))
    packed = BytesIO()
    strip.save(packed, "WEBP", quality=89, method=6)
    (renders / "Switch-HE-curso.webp").write_bytes(packed.getvalue())
    return b64encode(packed.getvalue()).decode("ascii")


if __name__ == "__main__":
    renders, css = map(Path, sys.argv[1:3])
    switch = Path(sys.argv[3]) if len(sys.argv)>3 else renders
    assets = [
        ("--x98-star-black-image", "X98-HE-Star-Black-app", (1540, 520), 90),
    ]
    original = css.read_text(encoding="utf-8")
    original = re.sub(r'(?m)^#app \.x98-faces \{ --x98-star-black-image:.*\}\n?', "", original)
    original = re.sub(r"(?s)\n/\* Renders do Blender \*/\n:root \{[^}]+\}\n?", "", original)
    definitions = []
    for name, stem, size, quality in assets:
        data = webp(renders / (stem + ".png"), size, quality)
        definitions.append(f'  {name}: "data:image/webp;base64,{data}";')
    definitions.append(f'  --x98-switch-travel: "data:image/webp;base64,{switch_strip(switch)}";')
    css.write_text(original.rstrip() + "\n\n/* Renders do Blender */\n:root {\n"
                   + "\n".join(definitions) + "\n}\n", encoding="utf-8", newline="")
