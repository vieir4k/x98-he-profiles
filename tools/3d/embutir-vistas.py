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


if __name__ == "__main__":
    renders, css = map(Path, sys.argv[1:])
    assets = [
        ("--x98-star-black-image", "X98-HE-Star-Black-app", (1540, 520), 90),
        ("--x98-switch-housing", "Switch-HE-corpo", (320, 320), 90),
        ("--x98-switch-stem", "Switch-HE-haste", (320, 320), 91),
    ]
    original = css.read_text(encoding="utf-8")
    original = re.sub(r'(?m)^#app \.x98-faces \{ --x98-star-black-image:.*\}\n?', "", original)
    original = re.sub(r"(?s)\n/\* Renders do Blender \*/\n:root \{[^}]+\}\n?", "", original)
    definitions = []
    for name, stem, size, quality in assets:
        data = webp(renders / (stem + ".png"), size, quality)
        definitions.append(f'  {name}: "data:image/webp;base64,{data}";')
    css.write_text(original.rstrip() + "\n\n/* Renders do Blender */\n:root {\n"
                   + "\n".join(definitions) + "\n}\n", encoding="utf-8", newline="")
