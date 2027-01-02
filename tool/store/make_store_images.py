"""Store images for Play, drawn from the app's own palette and fonts.

Run from the repository root:

    python3 tool/store/make_store_images.py

It needs Pillow (`pip install pillow`). The fonts come from ci-assets/fonts,
the same files the build decodes into the APK, so the store icon and the
launcher icon cannot drift apart.

Urdu is deliberately absent from the images: Pillow here has no Raqm, so Urdu
would be drawn with unjoined letters. The Urdu tagline lives in the listing
text instead, where the store renders it correctly.
"""

import base64
import io
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "docs", "store")

# The palette, copied from lib/theme3d.dart so the store matches the app.
CREAM = (255, 246, 233)
CREAM_DEEP = (246, 227, 199)
PEACH = (255, 158, 122)
MANGO = (255, 194, 75)
MINT = (127, 216, 162)
SKY = (127, 196, 245)
GRAPE = (183, 156, 240)
INK = (74, 55, 40)
INK_SOFT = (122, 99, 80)

# The launcher art: five paint dots, same relative places as
# android/app/src/main/res/drawable/ic_launcher_foreground.xml (108 dp canvas).
DOTS = [
    ((54, 18), 14, (255, 112, 67)),
    ((40, 32), 14, (255, 112, 67)),
    ((68, 32), 14, (255, 112, 67)),
    ((30, 52), 13, (66, 165, 245)),
    ((78, 52), 13, (66, 165, 245)),
    ((54, 66), 15, (102, 187, 106)),
    ((54, 44), 10, (255, 202, 40)),
]


def font(name, size):
    path = os.path.join(ROOT, "ci-assets", "fonts", name + ".ttf.b64")
    with open(path, "rb") as handle:
        raw = base64.b64decode(handle.read())
    return ImageFont.truetype(io.BytesIO(raw), size)


def vertical_gradient(size, top, bottom):
    image = Image.new("RGB", size)
    draw = ImageDraw.Draw(image)
    for y in range(size[1]):
        ratio = y / max(1, size[1] - 1)
        colour = tuple(int(top[i] + (bottom[i] - top[i]) * ratio) for i in range(3))
        draw.line([(0, y), (size[0], y)], fill=colour)
    return image


def art_bounds():
    """Bounding box of the launcher dots, in the 108 dp canvas."""
    xs = [x - r for (x, _), r, _ in DOTS] + [x + r for (x, _), r, _ in DOTS]
    ys = [y - r for (_, y), r, _ in DOTS] + [y + r for (_, y), r, _ in DOTS]
    return min(xs), min(ys), max(xs), max(ys)


def centre_dots(draw_width, draw_height, fill=0.60):
    """Scale and offset that put the dots in the middle at `fill` of the box."""
    min_x, min_y, max_x, max_y = art_bounds()
    art_w, art_h = max_x - min_x, max_y - min_y
    scale = min(draw_width, draw_height) * fill / max(art_w, art_h)
    offset_x = draw_width / 2 - (min_x + art_w / 2) * scale
    offset_y = draw_height / 2 - (min_y + art_h / 2) * scale
    return scale, offset_x, offset_y


def paint_dots(draw, scale, offset_x, offset_y):
    """Draws the launcher dots, with a tight shadow so they read on cream."""
    shadow = (223, 201, 176)
    for (x, y), radius, _ in DOTS:
        cx = offset_x + x * scale
        cy = offset_y + y * scale
        r = radius * scale
        draw.ellipse([cx - r, cy - r + r * 0.14, cx + r, cy + r + r * 0.14],
                     fill=shadow)
    for (x, y), radius, colour in DOTS:
        cx = offset_x + x * scale
        cy = offset_y + y * scale
        r = radius * scale
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=colour)
        # A small highlight keeps them looking like wet paint.
        draw.ellipse(
            [cx - r * 0.42, cy - r * 0.52, cx - r * 0.10, cy - r * 0.20],
            fill=tuple(min(255, c + 32) for c in colour),
        )


def make_icon(path, size=512):
    # Play masks the icon itself, so this is a full-bleed square.
    base = vertical_gradient((size, size), (255, 251, 242), CREAM_DEEP).convert("RGBA")

    # A light wash from the top-left, the same idea as the app's soft 3D
    # highlight. It is lighter than the paper, never darker: a darker bloom
    # reads as a smudge at icon size.
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(
        [-size * 0.35, -size * 0.45, size * 0.75, size * 0.55],
        fill=(255, 255, 255, 130),
    )
    base = Image.alpha_composite(base, glow.filter(ImageFilter.GaussianBlur(size * 0.09)))

    draw = ImageDraw.Draw(base)
    scale, offset_x, offset_y = centre_dots(size, size, fill=0.62)
    paint_dots(draw, scale=scale, offset_x=offset_x, offset_y=offset_y)
    base.convert("RGB").save(path, "PNG", optimize=True)
    return path


def make_feature(path, size=(1024, 500)):
    base = vertical_gradient(size, (255, 251, 242), (253, 231, 214)).convert("RGBA")

    # Soft colour blooms behind the words, the same "glow" idea as Screen3D.
    for centre, colour, radius in [
        ((150, 60), MANGO, 220),
        ((940, 470), GRAPE, 260),
        ((60, 470), SKY, 200),
    ]:
        layer = Image.new("RGBA", size, (0, 0, 0, 0))
        ImageDraw.Draw(layer).ellipse(
            [centre[0] - radius, centre[1] - radius,
             centre[0] + radius, centre[1] + radius],
            fill=tuple(list(colour) + [70]),
        )
        base = Image.alpha_composite(base, layer.filter(ImageFilter.GaussianBlur(60)))

    draw = ImageDraw.Draw(base)
    draw.text((72, 118), "Kids Drawing", font=font("Fredoka-Bold", 96), fill=INK)
    draw.text((76, 232), "Draw  ·  Colour  ·  Learn", font=font("Fredoka-SemiBold", 42),
              fill=(242, 115, 79))
    draw.text((76, 300), "English + Urdu  ·  ages 3–7  ·  offline, no ads",
              font=font("Fredoka-Regular", 30), fill=INK_SOFT)

    cluster_w, cluster_h = 300, 300
    scale, offset_x, offset_y = centre_dots(cluster_w, cluster_h, fill=0.92)
    paint_dots(draw, scale=scale,
               offset_x=offset_x + size[0] - cluster_w - 60,
               offset_y=offset_y + (size[1] - cluster_h) / 2)
    base.convert("RGB").save(path, "PNG", optimize=True)
    return path


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    icon = make_icon(os.path.join(OUT, "play-icon-512.png"))
    feature = make_feature(os.path.join(OUT, "feature-graphic-1024x500.png"))
    for path in (icon, feature):
        print(os.path.relpath(path, ROOT), os.path.getsize(path), "bytes")
