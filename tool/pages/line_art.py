#!/usr/bin/env python3
"""Shared line-art helpers for the generated colouring pages.

Both `make_pattern_pages.py` and `make_space_pages.py` draw with these, so the
two sets cannot drift apart in line weight, gap size or output format.

House rules, learned from looking at bad drafts:

  * stroke every closed shape with `line(width=...)` — `ImageDraw.polygon`'s
    own outline is 1 px and downsamples into a grey hairline;
  * draw at 4x and downsample, then threshold to 1-bit: same as the 32
    hand-drawn pages;
  * 12 px lines at 1024 — a child's finger must not be able to cross a
    boundary and paint the neighbour;
  * 26 px between two separate drawings — a bucket fill must not leak through
    a gap thinner than the brush;
  * despeckle: thresholding leaves 1-6 px pin-holes where strokes cross. Nobody
    can fill them and they read as dirt, so they become ink.
"""

from __future__ import annotations

import base64
import io
import math
import os

from PIL import Image, ImageDraw

SIZE = 1024
SCALE = 4
CANVAS = SIZE * SCALE
INK = 0
PAPER = 255
LINE = 12 * SCALE
MIN_REGION = 160  # px: anything smaller is an accident of two lines crossing


def blank() -> tuple[Image.Image, ImageDraw.ImageDraw]:
    image = Image.new("L", (CANVAS, CANVAS), PAPER)
    return image, ImageDraw.Draw(image)


def polygon(draw: ImageDraw.ImageDraw, points, width=LINE, close=True):
    if len(points) < 2:
        return
    path = [(x * SCALE, y * SCALE) for x, y in points]
    if close:
        path.append(path[0])
    draw.line(path, fill=INK, width=width, joint="curve")


def line(draw: ImageDraw.ImageDraw, a, b, width=LINE):
    draw.line([(a[0] * SCALE, a[1] * SCALE), (b[0] * SCALE, b[1] * SCALE)],
              fill=INK, width=width)


def circle(draw: ImageDraw.ImageDraw, centre, radius, width=LINE):
    draw.ellipse(
        [
            (centre[0] - radius) * SCALE,
            (centre[1] - radius) * SCALE,
            (centre[0] + radius) * SCALE,
            (centre[1] + radius) * SCALE,
        ],
        outline=INK,
        width=width,
    )


def ellipse(draw: ImageDraw.ImageDraw, centre, rx, ry, width=LINE, rotation=0.0):
    """An ellipse, optionally rotated — a ring round a planet is not flat."""
    if rotation == 0.0:
        draw.ellipse(
            [
                (centre[0] - rx) * SCALE,
                (centre[1] - ry) * SCALE,
                (centre[0] + rx) * SCALE,
                (centre[1] + ry) * SCALE,
            ],
            outline=INK,
            width=width,
        )
        return
    points = []
    for i in range(73):
        angle = 2 * math.pi * i / 72
        x = rx * math.cos(angle)
        y = ry * math.sin(angle)
        points.append((
            centre[0] + x * math.cos(rotation) - y * math.sin(rotation),
            centre[1] + x * math.sin(rotation) + y * math.cos(rotation),
        ))
    polygon(draw, points, width=width)


def arc(draw: ImageDraw.ImageDraw, centre, radius, from_angle, to_angle,
        width=LINE, steps=24):
    """An open arc, drawn as a polyline so it joins the rest at full weight."""
    points = []
    for i in range(steps + 1):
        angle = from_angle + (to_angle - from_angle) * i / steps
        points.append((centre[0] + radius * math.cos(angle),
                       centre[1] + radius * math.sin(angle)))
    polygon(draw, points, width=width, close=False)


def star(draw: ImageDraw.ImageDraw, centre, radius, points=5, inner=0.44,
         width=LINE, rotation=-math.pi / 2):
    path = []
    for i in range(points * 2):
        r = radius if i % 2 == 0 else radius * inner
        angle = rotation + math.pi * i / points
        path.append((centre[0] + r * math.cos(angle),
                     centre[1] + r * math.sin(angle)))
    polygon(draw, path, width=width)


def rectangle(draw: ImageDraw.ImageDraw, left, top, right, bottom, width=LINE):
    polygon(draw, [(left, top), (right, top), (right, bottom), (left, bottom)],
            width=width)


def rounded(draw: ImageDraw.ImageDraw, left, top, right, bottom, radius,
            width=LINE, steps=10):
    """A rounded rectangle drawn as a closed polyline."""
    points = []
    corners = [
        (right - radius, top + radius, -math.pi / 2, 0.0),
        (right - radius, bottom - radius, 0.0, math.pi / 2),
        (left + radius, bottom - radius, math.pi / 2, math.pi),
        (left + radius, top + radius, math.pi, 3 * math.pi / 2),
    ]
    for cx, cy, start, end in corners:
        for i in range(steps + 1):
            angle = start + (end - start) * i / steps
            points.append((cx + radius * math.cos(angle),
                           cy + radius * math.sin(angle)))
    polygon(draw, points, width=width)


def thick_line(draw: ImageDraw.ImageDraw, a, b, thickness, width=LINE):
    """A bar with two closed edges — a strut, a beam, a ladder rail."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    length = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / length * thickness / 2, dx / length * thickness / 2
    polygon(draw, [
        (a[0] + nx, a[1] + ny),
        (b[0] + nx, b[1] + ny),
        (b[0] - nx, b[1] - ny),
        (a[0] - nx, a[1] - ny),
    ], width=width)


def despeckle(bits: Image.Image) -> Image.Image:
    """Close the pin-holes where two strokes cross."""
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
                for px, py in region:
                    pixels[px, py] = INK
    return image.point(lambda v: INK if v < 150 else PAPER, mode="L").convert("1")


def finish(image: Image.Image) -> Image.Image:
    small = image.resize((SIZE, SIZE), Image.LANCZOS)
    return despeckle(
        small.point(lambda v: INK if v < 150 else PAPER, mode="L").convert("1"))


def write_page(page_id: str, image: Image.Image, out_dir: str,
               preview: str | None = None) -> None:
    bits = finish(image)
    raw = io.BytesIO()
    bits.save(raw, format="PNG", optimize=True)
    data = raw.getvalue()
    with open(os.path.join(out_dir, f"{page_id}.png.b64"), "w",
              encoding="ascii") as handle:
        handle.write(base64.b64encode(data).decode("ascii"))
    if preview:
        os.makedirs(preview, exist_ok=True)
        bits.save(os.path.join(preview, f"{page_id}.png"))
    print(f"{page_id}: {len(data)} bytes -> {len(data) * 4 // 3} base64")


def region_report(image: Image.Image) -> tuple[int, int]:
    """How many closed white regions a page has, and the smallest one."""
    bits = finish(image).convert("L")
    width, height = bits.size
    pixels = bits.load()
    seen = bytearray(width * height)
    sizes = []
    for y in range(height):
        for x in range(width):
            if pixels[x, y] < 128 or seen[y * width + x]:
                continue
            stack = [(x, y)]
            seen[y * width + x] = 1
            size = 0
            border = False
            while stack:
                cx, cy = stack.pop()
                size += 1
                if cx in (0, width - 1) or cy in (0, height - 1):
                    border = True
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = cx + dx, cy + dy
                    if 0 <= nx < width and 0 <= ny < height:
                        if pixels[nx, ny] > 128 and not seen[ny * width + nx]:
                            seen[ny * width + nx] = 1
                            stack.append((nx, ny))
            if not border:
                sizes.append(size)
    return len(sizes), (min(sizes) if sizes else 0)


def page_dir(preview_arg: str | None) -> tuple[str, str | None]:
    here = os.path.dirname(os.path.abspath(__file__))
    root = os.path.dirname(os.path.dirname(here))
    return os.path.join(root, "ci-assets", "art", "pages"), preview_arg
