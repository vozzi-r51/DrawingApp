#!/usr/bin/env python3
"""Draws the one mascot of the app: a friendly pencil, two poses, pixel art.

Why a script and not a drawing: there is no illustrator on this project, so the
character has to be *reproducible*. Every pixel below is either a coordinate in
this file or a colour in PALETTE — nothing is painted by hand, so the two poses
can never drift apart, and a change to the smile is one line, not a new file.

Design rules (docs/audit-v2.md §E.5):
  * 32×32 pixel grid, scaled by exactly 8× with NEAREST -> 256×256 px.
  * Same silhouette in both poses: only the arms, eyes and mouth change.
  * One palette, six colours plus ink; no gradients, no anti-aliasing.

Run:  python3 tool/mascot/make_pencil.py
Writes ci-assets/mascot/pencil-wave.png.b64 and pencil-happy.png.b64
(the CI decode step turns those into assets/mascot/*.png), plus the launcher
raster mipmaps and the splash mascot.
"""

import base64
import os

from PIL import Image

SIZE = 32               # logical pixel grid
SCALE = 8               # 32 x 8 = 256
OUT = 256

PALETTE = {
    ".": (0, 0, 0, 0),            # transparent
    "K": (0x3A, 0x2B, 0x20, 255),  # ink (outline, eyes, mouth)
    "Y": (0xFF, 0xC9, 0x3C, 255),  # pencil body
    "D": (0xF0, 0xA8, 0x1E, 255),  # body shade (right edge)
    "W": (0xFF, 0xF7, 0xE0, 255),  # highlight (left edge)
    "P": (0xF7, 0x9A, 0xB8, 255),  # eraser
    "M": (0xB8, 0xB8, 0xC8, 255),  # metal band
    "T": (0xE8, 0xC7, 0x9A, 255),  # sharpened wood
    "G": (0x4A, 0x4A, 0x55, 255),  # graphite tip
    "R": (0xE8, 0x5F, 0x3C, 255),  # cheek / tongue accent
}


class Grid:
    def __init__(self):
        self.px = [["." for _ in range(SIZE)] for _ in range(SIZE)]

    def set(self, x, y, c):
        if 0 <= x < SIZE and 0 <= y < SIZE:
            self.px[y][x] = c

    def rect(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.set(x, y, c)

    def hline(self, x0, x1, y, c):
        self.rect(x0, y, x1, y, c)

    def vline(self, x, y0, y1, c):
        self.rect(x, y0, x, y1, c)

    def image(self):
        img = Image.new("RGBA", (SIZE, SIZE), PALETTE["."])
        for y in range(SIZE):
            for x in range(SIZE):
                img.putpixel((x, y), PALETTE[self.px[y][x]])
        return img.resize((OUT, OUT), Image.NEAREST)


def body(g):
    """The pencil itself: identical in both poses, so the silhouette never moves.

    The barrel is x 11..20 with ink edges at 11 and 20 and colour at 12..19, so
    the character has a real outline at launcher size instead of a flat block.
    """
    # Eraser, metal band, barrel.
    g.rect(12, 2, 19, 5, "P")
    g.hline(11, 20, 1, "K")
    g.rect(12, 6, 19, 7, "M")
    g.rect(12, 8, 19, 20, "Y")
    g.vline(11, 2, 20, "K")
    g.vline(20, 2, 20, "K")
    g.vline(12, 9, 19, "W")      # highlight down the left of the barrel
    g.vline(19, 9, 19, "D")      # shade down the right
    # Sharpened wood: five rows, two pixels narrower each side, ink edge kept.
    for i in range(4):
        y = 21 + i
        x0, x1 = 11 + i, 20 - i
        g.rect(x0, y, x1, y, "T")
        g.set(x0, y, "K")
        g.set(x1, y, "K")
    # Graphite point.
    g.rect(15, 25, 16, 28, "G")
    g.set(15, 25, "K")
    g.set(16, 25, "K")
    g.rect(15, 29, 16, 29, "K")
    # Cheeks, so the face reads friendly even at 48 dp on a launcher.
    g.set(13, 17, "R")
    g.set(18, 17, "R")


def _arm_up_left(g):
    g.rect(8, 13, 11, 14, "Y")     # shoulder, touching the barrel at x=11
    g.hline(8, 11, 14, "K")
    g.rect(7, 10, 9, 14, "Y")      # forearm
    g.vline(6, 10, 14, "K")
    g.rect(6, 6, 9, 9, "T")        # wooden hand
    g.hline(6, 9, 5, "K")
    g.vline(5, 6, 9, "K")
    g.vline(10, 6, 9, "K")


def _arm_up_right(g):
    g.rect(20, 13, 23, 14, "Y")
    g.hline(20, 23, 14, "K")
    g.rect(22, 10, 24, 14, "Y")
    g.vline(25, 10, 14, "K")
    g.rect(21, 6, 24, 9, "T")
    g.hline(21, 24, 5, "K")
    g.vline(20, 6, 9, "K")
    g.vline(25, 6, 9, "K")


def wave(g):
    """Wave pose: one hand raised, open eyes, small smile."""
    _arm_up_left(g)
    g.rect(20, 15, 22, 16, "Y")     # other arm resting at the side
    g.hline(20, 22, 17, "K")
    g.rect(22, 16, 24, 18, "T")
    g.vline(25, 16, 18, "K")
    # Open eyes, small smile.
    g.rect(14, 11, 14, 13, "K")
    g.rect(17, 11, 17, 13, "K")
    g.hline(15, 16, 15, "K")
    g.set(14, 14, "K")
    g.set(17, 14, "K")


def happy(g):
    """Happy pose: both hands up, closed smiling eyes, wide mouth."""
    _arm_up_left(g)
    _arm_up_right(g)
    # ^ ^ eyes: a three-pixel caret each, one pixel of gap between them.
    g.set(12, 12, "K")
    g.set(13, 11, "K")
    g.set(14, 12, "K")
    g.set(16, 12, "K")
    g.set(17, 11, "K")
    g.set(18, 12, "K")
    # Wide open mouth with a tongue.
    g.rect(14, 14, 17, 16, "K")
    g.rect(15, 15, 16, 16, "R")
    g.set(13, 17, "R")
    g.set(18, 17, "R")


def mascot_docstring_check():  # pragma: no cover - documentation only
    return wave, happy


def build(pose):
    g = Grid()
    body(g)
    pose(g)
    return g.image()


def write_b64(img, name):
    path = os.path.join("ci-assets", "mascot", f"{name}.png.b64")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as fh:
        fh.write(base64.b64encode(_png_bytes(img)))
    print("wrote", path)


def _png_bytes(img):
    import io

    buf = io.BytesIO()
    img.save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def icon(img, size, path, background=(0xFF, 0xF3, 0xE0, 255)):
    """A launcher mipmap: the mascot on the app's cream, full-bleed square.

    Legacy launchers (API < 26) cannot read the adaptive vector, so they get a
    real PNG at each density — without these the icon can render blank on an
    older phone.
    """
    canvas = Image.new("RGBA", (size, size), background)
    art = img.resize((int(size * 0.78), int(size * 0.78)), Image.NEAREST)
    off = (size - art.width) // 2
    canvas.alpha_composite(art, (off, off))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    canvas.save(path, format="PNG", optimize=True)
    return path


def main():
    wave_img = build(wave)
    happy_img = build(happy)
    write_b64(wave_img, "pencil-wave")
    write_b64(happy_img, "pencil-happy")

    # Splash: one 192 dp mascot, drawn as a bitmap so the launch window needs
    # no async work at all.
    icon(wave_img, 192, "android/app/src/main/res/drawable/splash_pencil.png",
         background=(0, 0, 0, 0))

    densities = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in densities.items():
        path = f"android/app/src/main/res/{folder}/ic_launcher.png"
        icon(wave_img, size, path)
        round_path = f"android/app/src/main/res/{folder}/ic_launcher_round.png"
        icon(wave_img, size, round_path)
        print("wrote", path, "and round")


if __name__ == "__main__":
    main()
