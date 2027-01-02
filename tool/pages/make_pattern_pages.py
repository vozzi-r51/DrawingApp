#!/usr/bin/env python3
"""Generate the four Pattern colouring pages for Shape & Pattern Island.

`docs/islands.md` calls Shape Island's empty page list an honest content gap:
it has 13 skills and 3 games but no colouring page at all. This tool makes the
four pages the bible asks for.

Why a generator: every other page in the app is hand-drawn line art, and this
one is *geometry* — straight edges, repeated angles, mathematically placed
rings. Those are the one kind of illustration a script draws better than a
human hand, and the pages stay editable: change a number, re-run, and the art
follows. Nothing here is random; the mosaic jitter is a fixed seed.

Output, matching the existing pages exactly:
  * 1024 x 1024, pure black lines on white, 1-bit (same as the other 32),
  * drawn at 4x and downsampled so the lines are smooth, then thresholded,
  * lines 11-13 px wide at 1024 so a three-year-old's finger can hit a region
    without crossing it, and no two separate shapes closer than ~24 px (a gap
    thinner than the brush lets a bucket fill leak through).

Writes `ci-assets/art/pages/<id>.png.b64` (single line, as the build expects).

Usage:  python3 tool/pages/make_pattern_pages.py [--preview DIR]
"""

from __future__ import annotations

import base64
import io
import math
import os
import sys

from PIL import Image, ImageDraw

SIZE = 1024
SCALE = 4  # drawn big, then downsampled
CANVAS = SIZE * SCALE
INK = 0
PAPER = 255
LINE = 12 * SCALE // 1  # 12 px at final size
GAP = 26 * SCALE // 1  # the smallest space between two separate drawings


# ---------------------------------------------------------------- helpers


def blank() -> tuple[Image.Image, ImageDraw.ImageDraw]:
    image = Image.new("L", (CANVAS, CANVAS), PAPER)
    return image, ImageDraw.Draw(image)


def polygon(draw: ImageDraw.ImageDraw, points, width=LINE):
    """A closed outline, stroked at [width]. `polygon()` alone strokes 1 px,
    which downsamples into a grey hairline — the one thing these pages must
    not have."""
    draw.line(
        [(x * SCALE, y * SCALE) for x, y in points] + [(points[0][0] * SCALE, points[0][1] * SCALE)],
        fill=INK,
        width=width,
        joint="curve",
    )


def line(draw: ImageDraw.ImageDraw, a, b, width=LINE):
    draw.line([(a[0] * SCALE, a[1] * SCALE), (b[0] * SCALE, b[1] * SCALE)],
              fill=INK, width=width)


def circle(draw: ImageDraw.ImageDraw, centre, radius, width=LINE):
    box = [
        (centre[0] - radius) * SCALE,
        (centre[1] - radius) * SCALE,
        (centre[0] + radius) * SCALE,
        (centre[1] + radius) * SCALE,
    ]
    draw.ellipse(box, outline=INK, width=width)


MIN_REGION = 160  # px: anything smaller is an accident of two lines crossing


def despeckle(bits: Image.Image) -> Image.Image:
    """Close the pin-holes where two strokes cross.

    Thresholding a downsampled drawing leaves one- or two-pixel white specks at
    a few crossings. A child cannot fill them and they read as dirt on the page,
    so every enclosed white area smaller than [MIN_REGION] becomes ink.
    """
    image = bits.convert("L")
    width, height = image.size
    pixels = image.load()
    seen = bytearray(width * height)
    for y in range(height):
        for x in range(width):
            if pixels[x, y] < 128 or seen[y * width + x]:
                continue
            stack = [(x, y)]
            seen[y * width + x] = 1
            region = [(x, y)]
            touches_border = x in (0, width - 1) or y in (0, height - 1)
            while stack:
                cx, cy = stack.pop()
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = cx + dx, cy + dy
                    if 0 <= nx < width and 0 <= ny < height:
                        if pixels[nx, ny] > 128 and not seen[ny * width + nx]:
                            seen[ny * width + nx] = 1
                            stack.append((nx, ny))
                            region.append((nx, ny))
                            if nx in (0, width - 1) or ny in (0, height - 1):
                                touches_border = True
            if not touches_border and len(region) < MIN_REGION:
                for px_, py_ in region:
                    pixels[px_, py_] = INK
    return image.point(lambda v: INK if v < 150 else PAPER, mode="L").convert("1")


def save(image: Image.Image, path: str) -> None:
    small = image.resize((SIZE, SIZE), Image.LANCZOS)
    # Threshold back to pure line art: no grey, exactly like the other pages.
    bits = despeckle(
        small.point(lambda v: INK if v < 150 else PAPER, mode="L").convert("1"))
    raw = io.BytesIO()
    bits.save(raw, format="PNG", optimize=True)
    data = raw.getvalue()
    with open(path, "w", encoding="ascii") as handle:
        handle.write(base64.b64encode(data).decode("ascii"))
    print(f"{os.path.basename(path)}: {len(data)} bytes -> {len(data) * 4 // 3} base64")


# ---------------------------------------------------------------- page 1


def patchwork_quilt() -> Image.Image:
    """A quilt of nine blocks, each split into four triangles.

    Every block is cut the same way (both diagonals) or across the middle, and
    the two styles alternate — so the page has a rhythm without a single line
    crossing another. Each triangle is a closed region a small hand can fill and
    stop.
    """
    image, draw = blank()
    left = top = 176
    blocks = 3
    block = 224
    for row in range(blocks):
        for col in range(blocks):
            x = left + col * block
            y = top + row * block
            square = [(x, y), (x + block, y), (x + block, y + block), (x, y + block)]
            polygon(draw, square)
            if (row + col) % 2 == 0:
                # Both diagonals: four triangles meeting in the middle.
                line(draw, (x, y), (x + block, y + block))
                line(draw, (x + block, y), (x, y + block))
            else:
                # A cross: four triangles round the centre.
                line(draw, (x + block / 2, y), (x + block / 2, y + block))
                line(draw, (x, y + block / 2), (x + block, y + block / 2))
    # Double frame with a colour-able band between the two lines.
    polygon(draw, [(96, 96), (928, 96), (928, 928), (96, 928)])
    polygon(draw, [(144, 144), (880, 144), (880, 880), (144, 880)])
    # A rivet at each corner of the inner frame, sitting on the band.
    for cx, cy in [(144, 144), (880, 144), (880, 880), (144, 880)]:
        circle(draw, (cx, cy), 40)
        circle(draw, (cx, cy), 15)
    return image


# ---------------------------------------------------------------- page 2


def cog_garden() -> Image.Image:
    """Three meshing cogs, a big ring, and four bolts: circles and teeth."""
    image, draw = blank()

    def cog(centre, radius, teeth, hole):
        circle(draw, centre, radius)
        circle(draw, centre, hole)
        tooth_h = radius * 0.26
        for i in range(teeth):
            angle = 2 * math.pi * i / teeth
            half = math.pi / teeth * 0.52
            inner = radius - 1
            outer = radius + tooth_h
            a, b = angle - half, angle + half
            polygon(draw, [
                (centre[0] + inner * math.cos(a), centre[1] + inner * math.sin(a)),
                (centre[0] + outer * math.cos(a), centre[1] + outer * math.sin(a)),
                (centre[0] + outer * math.cos(b), centre[1] + outer * math.sin(b)),
                (centre[0] + inner * math.cos(b), centre[1] + inner * math.sin(b)),
            ])

    # Centres and radii chosen so no two cogs — teeth included — come within
    # GAP of each other. Meshing looks like clutter in line art.
    cog((320, 330), 138, 9, 40)
    cog((686, 556), 104, 8, 30)
    cog((330, 730), 92, 7, 26)
    circle(draw, (808, 296), 88)
    circle(draw, (808, 296), 36)
    # Four bolts in the corners, clear of every cog and of each other.
    for cx, cy in [(150, 150), (874, 150), (150, 874), (874, 874)]:
        circle(draw, (cx, cy), 34)
        circle(draw, (cx, cy), 11)
    return image


# ---------------------------------------------------------------- page 3


def flower_mandala() -> Image.Image:
    """Concentric rings of petals and diamonds: symmetry you can count."""
    image, draw = blank()
    cx, cy = 512, 512
    circle(draw, (cx, cy), 452)
    circle(draw, (cx, cy), 420)

    def petals(count, inner, outer, phase=0.0):
        for i in range(count):
            angle = 2 * math.pi * i / count + phase
            step = 2 * math.pi / count
            left = angle - step * 0.30
            right = angle + step * 0.30
            polygon(draw, [
                (cx + inner * math.cos(left), cy + inner * math.sin(left)),
                (cx + outer * math.cos(angle), cy + outer * math.sin(angle)),
                (cx + inner * math.cos(right), cy + inner * math.sin(right)),
            ])

    petals(12, 330, 404)
    circle(draw, (cx, cy), 330)
    petals(12, 210, 300, phase=math.pi / 12)
    circle(draw, (cx, cy), 210)
    petals(8, 96, 186, phase=math.pi / 8)
    circle(draw, (cx, cy), 96)

    # Diamonds between the petal rings: four small closed shapes, easy wins.
    for i in range(8):
        angle = 2 * math.pi * i / 8 + math.pi / 8
        r = 372
        half = 16
        centre = (cx + r * math.cos(angle), cy + r * math.sin(angle))
        polygon(draw, [
            (centre[0], centre[1] - half),
            (centre[0] + half, centre[1]),
            (centre[0], centre[1] + half),
            (centre[0] - half, centre[1]),
        ])

    circle(draw, (cx, cy), 26)
    return image


# ---------------------------------------------------------------- page 4


def mosaic_window() -> Image.Image:
    """A stained-glass window: an arched top of keystones over a grid of tiles.

    The grid is a fixed table, not a rule, so no two diagonals can accidentally
    line up into one long slash (the first draft did exactly that).
    """
    image, draw = blank()
    left, right = 172, 852
    band_top = 364          # where the arch meets the rectangular part
    bottom = 940
    mid_x = (left + right) / 2
    radius = (right - left) / 2

    # The arched frame: a semicircle that fits, plus straight sides.
    arch = []
    for i in range(49):
        angle = math.pi + math.pi * i / 48
        arch.append((mid_x + radius * math.cos(angle), band_top + radius * math.sin(angle)))
    polygon(draw, arch)
    polygon(draw, [(left, band_top), (left, bottom), (right, bottom), (right, band_top)])

    # Keystones: three wedges fanning from the arch centre.
    for angle in (-math.pi / 2 - 0.62, -math.pi / 2, -math.pi / 2 + 0.62):
        line(draw, (mid_x, band_top),
             (mid_x + radius * math.cos(angle), band_top + radius * math.sin(angle)))
    # An inner arc, so the keystones have a band of their own below them.
    inner = radius * 0.42
    polygon(draw, [
        (mid_x + inner * math.cos(math.pi + math.pi * i / 24),
         band_top + inner * math.sin(math.pi + math.pi * i / 24))
        for i in range(25)
    ])

    columns = [left, 342, 512, 682, right]
    rows = [band_top, 480, 596, 712, 828, bottom]
    for x in columns[1:-1]:
        line(draw, (x, band_top), (x, bottom))
    for y in rows[1:]:
        line(draw, (left, y), (right, y))

    # One diagonal per tile, from a fixed table: 0 none, 1 ↘, 2 ↙.
    table = [
        [1, 0, 2, 1],
        [0, 2, 1, 0],
        [2, 1, 0, 2],
        [1, 0, 2, 0],
        [0, 2, 1, 1],
    ]
    for r in range(len(rows) - 1):
        for c in range(len(columns) - 1):
            kind = table[r][c]
            if kind == 1:
                line(draw, (columns[c], rows[r]), (columns[c + 1], rows[r + 1]))
            elif kind == 2:
                line(draw, (columns[c + 1], rows[r]), (columns[c], rows[r + 1]))
    return image


PAGES = {
    "pattern-quilt": patchwork_quilt,
    "pattern-cogs": cog_garden,
    "pattern-mandala": flower_mandala,
    "pattern-tiles": mosaic_window,
}


def main() -> int:
    here = os.path.dirname(os.path.abspath(__file__))
    root = os.path.dirname(os.path.dirname(here))
    out_dir = os.path.join(root, "ci-assets", "art", "pages")
    preview = None
    if "--preview" in sys.argv:
        preview = sys.argv[sys.argv.index("--preview") + 1]
        os.makedirs(preview, exist_ok=True)

    for page_id, build in PAGES.items():
        image = build()
        save(image, os.path.join(out_dir, f"{page_id}.png.b64"))
        if preview:
            small = image.resize((SIZE, SIZE), Image.LANCZOS)
            bits = despeckle(small.point(lambda v: INK if v < 150 else PAPER,
                                         mode="L").convert("1"))
            bits.save(os.path.join(preview, f"{page_id}.png"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
