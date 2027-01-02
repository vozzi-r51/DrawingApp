#!/usr/bin/env python3
"""Generate the four Space colouring pages for Space Art Galaxy.

`docs/islands.md` §6 calls the galaxy the last page-light island: 3 pages, 6
skills, 1 game — "it needs 3-4 new space pages to feel like a world". This tool
draws them, with the shared house rules in `line_art.py` (1024x1024, 1-bit,
12 px lines, 26 px gaps, despeckled).

Space is the other subject that suits a generator: rings, orbits, solar cells
and stars are geometry. The pages are still authored — every coordinate here
was chosen and looked at — they are simply stored as code so they can be fixed.

Three lessons from the drafts are encoded here:

  * **Occlusion.** A ring drawn as two full ellipses across a planet reads as a
    laser beam through it. The far half of a ring passes *behind* the planet, so
    it is painted on a layer and masked out by the planet's disc.
  * **Closed shapes.** A dish drawn as an arc plus a floating bar looks like a
    mistake. Dishes here are closed cups.
  * **Small stars fill in.** A 5-point star smaller than about 46 px has a waist
    narrower than the stroke, so it blackens into a blob. Decorative stars are
    never smaller than that, and none has been seen filled since.

Pages:
  * space-planet     — a ringed planet with bands, craters and three moons
  * space-satellite  — solar wings of cells, a closed dish and a thruster
  * space-lander     — a moon lander on the lunar ground, with a flag
  * space-moon-stars — a true crescent moon, five stars and a comet

Usage:  python3 tool/pages/make_space_pages.py [--preview DIR] [--report]
"""

from __future__ import annotations

import math
import sys

from PIL import Image, ImageChops, ImageDraw

from line_art import (
    INK,
    PAPER,
    SCALE,
    arc,
    blank,
    circle,
    ellipse,
    line,
    page_dir,
    polygon,
    rectangle,
    region_report,
    rounded,
    star,
    thick_line,
    write_page,
)

MIN_STAR = 56  # below this a star's waist is narrower than the stroke


def _ellipse_points(centre, rx, ry, rotation, start, end, steps=96):
    points = []
    for i in range(steps + 1):
        t = start + (end - start) * i / steps
        x = rx * math.cos(t)
        y = ry * math.sin(t)
        points.append((
            centre[0] + x * math.cos(rotation) - y * math.sin(rotation),
            centre[1] + x * math.sin(rotation) + y * math.cos(rotation),
        ))
    return points


def ring_band(centre, rx_out, ry_out, rx_in, ry_in, rotation, start, end):
    """A closed ring segment: half an annulus, fillable on its own."""
    return (
        _ellipse_points(centre, rx_out, ry_out, rotation, start, end)
        + _ellipse_points(centre, rx_in, ry_in, rotation, end, start)
    )


def cup(draw, centre, radius, start, end, steps=20):
    """A dish: an arc closed by its rim chord, not an arc with a bar near it."""
    polygon(draw, [
        (centre[0] + radius * math.cos(start + (end - start) * i / steps),
         centre[1] + radius * math.sin(start + (end - start) * i / steps))
        for i in range(steps + 1)
    ])


def crescent_points(centre, radius, bite_centre, bite_radius):
    """The closed outline of a crescent: two circles, one biting the other.

    Drawing both circles whole gives a Venn diagram. The crescent is the part of
    the first circle that lies *outside* the second, so its outline is the arc
    of circle 1 outside circle 2 joined to the arc of circle 2 inside circle 1.
    """
    (x1, y1), (x2, y2) = centre, bite_centre
    d = math.hypot(x2 - x1, y2 - y1)
    a = (radius * radius - bite_radius * bite_radius + d * d) / (2 * d)
    h = math.sqrt(max(radius * radius - a * a, 1.0))
    base = (x1 + a * (x2 - x1) / d, y1 + a * (y2 - y1) / d)
    perp = (-(y2 - y1) / d, (x2 - x1) / d)
    first = (base[0] + h * perp[0], base[1] + h * perp[1])
    second = (base[0] - h * perp[0], base[1] - h * perp[1])

    t1 = math.atan2(first[1] - y1, first[0] - x1)
    t2 = math.atan2(second[1] - y1, second[0] - x1)
    u1 = math.atan2(first[1] - y2, first[0] - x2)
    u2 = math.atan2(second[1] - y2, second[0] - x2)

    # Outer edge: whichever arc of circle 1 runs outside circle 2.
    outside = _arc_points(centre, radius, t1, t2, increase=True)
    if _distance(_midpoint(outside), bite_centre) <= bite_radius:
        outside = _arc_points(centre, radius, t1, t2, increase=False)
    # Inner edge: whichever arc of circle 2 runs inside circle 1, walked back
    # from the far intersection, so the path closes.
    inside = _arc_points(bite_centre, bite_radius, u2, u1, increase=True)
    if _distance(_midpoint(inside), centre) >= radius:
        inside = _arc_points(bite_centre, bite_radius, u2, u1, increase=False)
    return outside + inside


def _arc_points(centre, radius, start, end, increase=True, steps=96):
    """Samples along one arc, walking either way round the circle.

    The direction matters: the outer edge of a crescent is usually the *long*
    way round, and forcing every arc to the short way turned it into a lens.
    """
    if increase:
        while end < start:
            end += 2 * math.pi
    else:
        while end > start:
            end -= 2 * math.pi
    span = end - start
    return [
        (centre[0] + radius * math.cos(start + span * i / steps),
         centre[1] + radius * math.sin(start + span * i / steps))
        for i in range(steps + 1)
    ]


def _midpoint(points):
    return points[len(points) // 2]


def _distance(a, b):
    return math.hypot(a[0] - b[0], a[1] - b[1])


# ---------------------------------------------------------------- page 1


def ringed_planet() -> Image.Image:
    """A Saturn-like planet: three bands, craters, and a ring that goes behind."""
    image, draw = blank()
    centre = (496, 512)
    radius = 232
    tilt = -0.30

    circle(draw, centre, radius)
    for dy in (-74, 62):
        half = math.sqrt(max(radius * radius - dy * dy, 1))
        line(draw, (centre[0] - half, centre[1] + dy),
             (centre[0] + half, centre[1] + dy))
    circle(draw, (410, 512), 34)
    circle(draw, (612, 516), 22)

    # The far half of the ring, on its own layer, then masked out by the disc
    # so it disappears behind the planet instead of crossing it.
    layer = Image.new("L", image.size, PAPER)
    layer_draw = ImageDraw.Draw(layer)
    polygon(layer_draw, ring_band(centre, 392, 96, 296, 66, tilt,
                                  math.pi, 2 * math.pi), width=12 * SCALE)
    # Erase the far half wherever it falls inside the planet's disc, so the
    # ring really goes behind the planet.
    layer_draw.ellipse(
        [
            (centre[0] - radius + 8) * SCALE,
            (centre[1] - radius + 8) * SCALE,
            (centre[0] + radius - 8) * SCALE,
            (centre[1] + radius - 8) * SCALE,
        ],
        fill=PAPER,
    )
    # Multiply, not paste: paste paints the layer's white over the planet's
    # outline. Multiply keeps ink from both and white wherever either is white.
    image = ImageChops.multiply(image, layer)
    draw = ImageDraw.Draw(image)
    # The near half is genuinely in front of the planet.
    polygon(draw, ring_band(centre, 392, 96, 296, 66, tilt, 0.0, math.pi))

    circle(draw, (930, 214), 46)
    circle(draw, (112, 262), 34)
    circle(draw, (120, 880), 42)
    for cx, cy, size in [(168, 112, MIN_STAR), (876, 884, MIN_STAR + 8),
                         (880, 96, 52), (208, 952, 52)]:
        star(draw, (cx, cy), size)
    return image


# ---------------------------------------------------------------- page 2


def satellite() -> Image.Image:
    """A satellite: two solar wings of cells, a closed dish and a thruster."""
    image, draw = blank()
    rounded(draw, 430, 440, 594, 600, 26)
    circle(draw, (512, 520), 44)

    # Wings butt straight onto the body: a short strut reads as a black nub.
    for left in (170, 594):
        right = left + 260
        rectangle(draw, left, 462, right, 578)
        line(draw, (left + 130, 462), (left + 130, 578))
        line(draw, (left, 520), (right, 520))

    # Dish on a mast: a closed cup, then the mast down into the body.
    line(draw, (512, 440), (512, 300))
    cup(draw, (512, 316), 84, math.radians(196), math.radians(344))

    line(draw, (512, 600), (512, 648))
    polygon(draw, [(470, 648), (554, 648), (534, 706), (490, 706)])

    for cx, cy in [(150, 150), (874, 150), (150, 874), (874, 874)]:
        star(draw, (cx, cy), MIN_STAR)
    return image


# ---------------------------------------------------------------- page 3


def moon_lander() -> Image.Image:
    """A lander standing on the lunar ground, with a ladder, dish and flag."""
    image, draw = blank()

    polygon(draw, [
        (60, 812), (200, 780), (330, 806), (470, 776),
        (620, 806), (760, 778), (964, 806),
        (964, 964), (60, 964),
    ])
    circle(draw, (250, 890), 34)
    circle(draw, (700, 900), 44)
    circle(draw, (880, 862), 24)

    rounded(draw, 400, 430, 624, 640, 40)
    circle(draw, (512, 530), 52)
    circle(draw, (446, 466), 20)
    circle(draw, (578, 466), 20)

    # Three legs from the body's own edge, feet far enough apart to read.
    for top_x, foot_x in [(452, 380), (512, 512), (572, 644)]:
        thick_line(draw, (top_x, 636), (foot_x, 792), 30)
        ellipse(draw, (foot_x, 810), 50, 20)

    # No ladder: at this size a ladder's two rails plus its gangway read as a
    # black blob against the body. The legs, dish, portholes and flag are the
    # page; white space is part of a colouring page.

    line(draw, (512, 430), (512, 372))
    cup(draw, (512, 322), 68, math.radians(196), math.radians(344))

    # Flag: pole planted in the ground, cloth a closed triangle.
    line(draw, (744, 806), (744, 496))
    polygon(draw, [(744, 496), (872, 534), (744, 572)])

    for cx, cy, size in [(160, 180, MIN_STAR), (884, 236, MIN_STAR),
                         (150, 430, 52), (930, 680, MIN_STAR)]:
        star(draw, (cx, cy), size)
    return image


# ---------------------------------------------------------------- page 4


def moon_and_stars() -> Image.Image:
    """A crescent moon with craters, five stars and a comet in the corner."""
    image, draw = blank()

    polygon(draw, crescent_points((452, 540), 236, (566, 456), 206))
    circle(draw, (330, 610), 30)
    circle(draw, (392, 700), 26)
    circle(draw, (288, 476), 26)

    # Comet in the top-right corner, well clear of the moon's edge.
    circle(draw, (806, 168), 44)
    for offset in (-40, 0, 40):
        polygon(draw, [
            (766, 168 + offset * 0.5),
            (766 - 300, 168 + offset * 1.4),
            (766 - 300, 168 + offset * 1.4 + 34),
            (766, 168 + offset * 0.5 + 26),
        ])

    for cx, cy, size in [(180, 150, MIN_STAR + 14), (944, 320, MIN_STAR),
                         (150, 860, MIN_STAR), (860, 860, 52)]:
        star(draw, (cx, cy), size)
    return image


PAGES = {
    "space-planet": ringed_planet,
    "space-satellite": satellite,
    "space-lander": moon_lander,
    "space-moon-stars": moon_and_stars,
}


def main() -> int:
    out_dir, preview = page_dir(
        sys.argv[sys.argv.index("--preview") + 1] if "--preview" in sys.argv else None)
    for page_id, build in PAGES.items():
        image = build()
        write_page(page_id, image, out_dir, preview)
        if "--report" in sys.argv:
            count, smallest = region_report(image)
            print(f"  {page_id}: {count} fillable regions, smallest {smallest} px")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
