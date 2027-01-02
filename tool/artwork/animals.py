"""Procedural cartoon animal pages.

One shared body plan, twenty species recipes. Every animal is a set of smooth
closed paths with stable kebab-case ids: `<species>-head`, `<species>-ear-left`
and so on, so saved colour choices survive regeneration of the library.
"""
import math
from vsvg import smooth_path, ellipse, mirror, to_svg, INK

W = H = 400
INKC = INK

class Scene:
    def __init__(self, species, sky='#DFF3FF', hill_back='#CBE9A9', hill_front='#9BD770',
                 ground='#8ACB63'):
        self.species = species
        self.parts = []
        self.sky = sky
        self.hill_back = hill_back
        self.hill_front = hill_front
        self.ground = ground

    def add(self, rid, d, fill='#FFFFFF', locked=False, stroke=5):
        self.parts.append(dict(id=rid, d=d, fill=fill, locked=locked, stroke=stroke))

    # ---------------- background ----------------
    def background(self, seed=0, extra=None):
        s = self.species
        self.add('%s-sky' % s, 'M 0 0 L 400 0 L 400 400 L 0 400 Z', self.sky, stroke=0)
        sun_x = 66 if seed % 2 == 0 else 336
        sun_y = 60 if seed % 3 else 74
        rays = []
        for i in range(8):
            a = math.radians(i * 45)
            rays.append('M %.1f %.1f L %.1f %.1f' % (
                sun_x + 34 * math.cos(a), sun_y + 34 * math.sin(a),
                sun_x + 44 * math.cos(a), sun_y + 44 * math.sin(a)))
        self.add('%s-sun-rays' % s, ' '.join(rays), 'none', locked=True, stroke=6)
        self.add('%s-sun' % s, ellipse(sun_x, sun_y, 30, 30), '#FFE082')
        cloud_x = 250 if seed % 2 == 0 else 96
        self.add('%s-cloud' % s, smooth_path([(cloud_x, 84), (cloud_x + 14, 68), (cloud_x + 38, 66),
                                              (cloud_x + 54, 76), (cloud_x + 66, 86),
                                              (cloud_x + 48, 100), (cloud_x + 18, 102),
                                              (cloud_x + 2, 94)]), '#FFFFFF')
        if seed % 3 == 0:
            self.add('%s-cloud-small' % s, smooth_path([(310, 44), (320, 34), (338, 34),
                                                        (348, 44), (340, 54), (318, 56)]),
                     '#FFFFFF')
        self.add('%s-hill-back' % s, 'M 0 400 L 0 268 C 40 246 90 242 140 250 '
                 'C 200 258 240 232 300 242 C 350 250 380 246 400 238 L 400 400 Z', self.hill_back)
        self.add('%s-hill-front' % s, 'M 0 400 L 0 330 C 44 310 96 308 148 318 '
                 'C 206 328 246 302 300 308 C 350 314 380 318 400 308 L 400 400 Z', self.hill_front)
        self.add('%s-shadow' % s, ellipse(200, 366, 92, 11), self.ground, stroke=0)
        if extra == 'flower':
            self.add('%s-plant-stem' % s, capsule(52, 372, 56, 338, 13), '#5DBB63')
            self.add('%s-plant-leaf' % s, smooth_path([(54, 356), (34, 346), (24, 358),
                                                       (36, 370), (52, 366)]), '#7BD389')
            self.add('%s-plant-petals' % s, ' '.join(
                ellipse(56 + 15 * math.cos(math.radians(i * 60 - 90)),
                        326 + 15 * math.sin(math.radians(i * 60 - 90)), 11, 11)
                for i in range(6)), '#FFB3C7')
            self.add('%s-plant-centre' % s, ellipse(56, 326, 8, 8), '#FFD166')
        elif extra == 'bush':
            self.add('%s-bush' % s, scallop(56, 372, 34, 24, 5), '#6FBF4E')
            self.add('%s-bush-berry-1' % s, ellipse(44, 366, 8, 8), '#FF6F91')
            self.add('%s-bush-berry-2' % s, ellipse(62, 356, 8, 8), '#FF6F91')
        elif extra == 'bubbles':
            for i, (bx, by, r) in enumerate([(300, 120, 12), (330, 88, 8), (286, 76, 6)]):
                self.add('%s-bubble-%d' % (s, i + 1), ellipse(bx, by, r, r), '#FFFFFF',
                         locked=True, stroke=4)
            self.add('%s-seaweed' % s, taper([(44, 396), (36, 364), (48, 340), (42, 320)],
                                              [16, 13, 11, 8]), '#4CAF50')
            self.add('%s-pebble' % s, ellipse(320, 372, 22, 11), '#D9CDB4')
        elif extra == 'butterfly':
            self.add('%s-butterfly-wing-left' % s, smooth_path([
                (330, 292), (306, 274), (292, 292), (306, 306), (330, 304)]), '#FFB3C7')
            self.add('%s-butterfly-wing-right' % s, smooth_path([
                (340, 292), (364, 274), (378, 292), (364, 306), (340, 304)]), '#FFB3C7')
            self.add('%s-butterfly-body' % s, ellipse(335, 300, 5.5, 18), '#3A2A2A',
                     locked=True, stroke=0)
            self.add('%s-butterfly-antennae' % s,
                     'M 334 284 Q 328 272 320 268 M 336 284 Q 342 272 350 268',
                     'none', locked=True, stroke=3)
            self.add('%s-butterfly-spot-left' % s, ellipse(310, 290, 6, 6), '#FFF6E0',
                     locked=True, stroke=0)
            self.add('%s-butterfly-spot-right' % s, ellipse(360, 290, 6, 6), '#FFF6E0',
                     locked=True, stroke=0)

    def ears_pair(self, prefix, kind, cx, cy, head_rx, head_ry, size, inner='#F3B7CD',
                  ear_fill=None, inner_fill=None):
        ear_fill = ear_fill or self.species_fill
        inner_fill = inner_fill or inner
        if kind == 'none':
            return
        if kind == 'round':
            rx, ry = size, size * 1.02
            off_x, off_y = head_rx * 0.78, -head_ry * 0.52
            for side, sx in (('left', -1), ('right', 1)):
                cx_e = cx + sx * off_x
                cy_e = cy + off_y
                self.add('%s-ear-%s' % (prefix, side), ellipse(cx_e, cy_e, rx, ry), ear_fill)
                self.add('%s-ear-inner-%s' % (prefix, side),
                         ellipse(cx_e, cy_e - ry * 0.22, rx * 0.62, ry * 0.60), inner_fill)
        elif kind == 'pointy':
            for side, sx in (('left', -1), ('right', 1)):
                pts = [(cx + sx * head_rx * 0.30, cy - head_ry * 0.92),
                       (cx + sx * head_rx * 0.95, cy - head_ry * 1.55),
                       (cx + sx * head_rx * 1.02, cy - head_ry * 0.55),
                       (cx + sx * head_rx * 0.62, cy - head_ry * 0.42)]
                d = smooth_path(pts if sx < 0 else list(reversed(pts)), tension=0.7)
                self.add('%s-ear-%s' % (prefix, side), d, ear_fill)
                inner_pts = [(cx + sx * head_rx * 0.44, cy - head_ry * 0.86),
                             (cx + sx * head_rx * 0.86, cy - head_ry * 1.30),
                             (cx + sx * head_rx * 0.88, cy - head_ry * 0.66),
                             (cx + sx * head_rx * 0.60, cy - head_ry * 0.58)]
                self.add('%s-ear-inner-%s' % (prefix, side),
                         smooth_path(inner_pts if sx < 0 else list(reversed(inner_pts)), tension=0.7),
                         inner_fill)
        elif kind == 'long':
            for side, sx in (('left', -1), ('right', 1)):
                cx_e = cx + sx * head_rx * 0.34
                self.add('%s-ear-%s' % (prefix, side),
                         ellipse(cx_e, cy - head_ry * 0.92, size * 0.62, size * 1.15, rot=sx * 12),
                         ear_fill)
                self.add('%s-ear-inner-%s' % (prefix, side),
                         ellipse(cx_e, cy - head_ry * 0.90, size * 0.32, size * 0.86, rot=sx * 12),
                         inner_fill)
        elif kind == 'floppy':
            for side, sx in (('left', -1), ('right', 1)):
                pts = [(cx + sx * head_rx * 0.55, cy - head_ry * 0.55),
                       (cx + sx * head_rx * 1.25, cy - head_ry * 0.10),
                       (cx + sx * head_rx * 1.20, cy + head_ry * 0.72),
                       (cx + sx * head_rx * 0.80, cy + head_ry * 0.55),
                       (cx + sx * head_rx * 0.66, cy + head_ry * 0.02)]
                pts = pts if sx < 0 else list(reversed(pts))
                self.add('%s-ear-%s' % (prefix, side), smooth_path(pts), ear_fill)
        elif kind == 'tiny':
            for side, sx in (('left', -1), ('right', 1)):
                self.add('%s-ear-%s' % (prefix, side),
                         ellipse(cx + sx * head_rx * 0.75, cy - head_ry * 0.62, size * 0.55, size * 0.5),
                         ear_fill)

    def eyes(self, prefix, cx, cy, spaced=24, rx=13, ry=15, pupil_ink=INK):
        for side, sx in (('left', -1), ('right', 1)):
            ex = cx + sx * spaced
            self.add('%s-eye-%s' % (prefix, side), ellipse(ex, cy, rx, ry), '#FFFFFF')
        for side, sx in (('left', -1), ('right', 1)):
            ex = cx + sx * spaced
            self.add('%s-pupil-%s' % (prefix, side),
                     ellipse(ex - sx * 1.2, cy + 2, rx * 0.62, ry * 0.62), pupil_ink,
                     locked=True, stroke=0)
            self.add('%s-eye-shine-%s' % (prefix, side),
                     ellipse(ex - sx * 1.2 + 3, cy - 3, 3.0, 3.0), '#FFFFFF',
                     locked=True, stroke=0)

    def cheeks(self, prefix, cx, cy, spaced, rx=15, ry=10, fill='#F7A8C0'):
        for side, sx in (('left', -1), ('right', 1)):
            self.add('%s-cheek-%s' % (prefix, side),
                     ellipse(cx + sx * spaced, cy, rx, ry), fill)


def mammal(scene, *, prefix, body, head, body_cx=200, body_cy=292, body_rx=78, body_ry=58,
           head_cx=200, head_cy=176, head_rx=64, head_ry=60, ear='round', ear_size=22,
           ear_inner='#F3B7CD', muzzle=None, nose=None, nose_fill='#3A2A2A',
           tail=None, tail_fill=None, mane=None, horns=None, antlers=None,
           belly=None, spots=None, body_spots=None, stripes=None, neck=None,
           ear_fill=None, body_shape='ellipse', feet='round', head_spaced=None,
           mouth_width=None, muzzle_fill=None,
           leg_fill=None, extra_legs=True):
    sc = scene
    sc.species_fill = body
    leg_fill = leg_fill or body
    # --- back legs first: they sit behind everything ---
    if feet == 'round' and extra_legs:
        for side, sx in (('left', -1), ('right', 1)):
            x = body_cx + sx * (body_rx * 0.72)
            sc.add('%s-back-leg-%s' % (prefix, side),
                   rounded_leg(x, body_cy + 10, 340, 30), leg_fill)
    # Head and body must overlap, otherwise the two outlines read as a
    # floating head. Long-necked species (giraffe, horse) pass their own neck.
    if neck is None and feet == 'round':
        overlap_top = body_cy - body_ry + 22
        head_cy = max(head_cy, overlap_top - head_ry)
    # --- neck (behind the body, so no seam shows across the chest) ---
    if neck:
        sc.add('%s-neck' % prefix, taper([(body_cx, body_cy - body_ry * 0.1),
                                          (body_cx, body_cy - body_ry * 0.75),
                                          (head_cx, head_cy + head_ry * 0.55)],
                                         [neck, neck * 0.92, neck * 0.80]), body)
    # --- tail ---
    if tail == 'thin':
        tf = tail_fill or body
        sc.add('%s-tail' % prefix, taper([(body_cx + body_rx * 0.55, body_cy + 6),
                                          (body_cx + body_rx * 1.05, body_cy - 18),
                                          (body_cx + body_rx * 1.30, body_cy - 56),
                                          (body_cx + body_rx * 1.24, body_cy - 84)],
                                         [26, 18, 12, 9]), tf)
        sc.add('%s-tail-tip' % prefix, ellipse(body_cx + body_rx * 1.24, body_cy - 90, 11, 13), tf)
    elif tail == 'bushy':
        tf = tail_fill or body
        sc.add('%s-tail' % prefix, smooth_path([(body_cx + body_rx * 0.80, body_cy - 20),
                                                (body_cx + body_rx * 1.28, body_cy - 70),
                                                (body_cx + body_rx * 1.62, body_cy - 36),
                                                (body_cx + body_rx * 1.30, body_cy + 14),
                                                (body_cx + body_rx * 0.96, body_cy + 26)]), tf)
    elif tail == 'curly':
        tf = tail_fill or body
        sc.add('%s-tail' % prefix, taper([(body_cx + body_rx * 0.60, body_cy + 4),
                                          (body_cx + body_rx * 1.14, body_cy - 22),
                                          (body_cx + body_rx * 1.42, body_cy - 54)],
                                         [24, 16, 12]), tf)
        sc.add('%s-tail-curl' % prefix, ring(body_cx + body_rx * 1.50, body_cy - 70, 17, 11), tf)
    elif tail == 'puff':
        tf = tail_fill or body
        sc.add('%s-tail' % prefix, ellipse(body_cx + body_rx * 1.02, body_cy + 10, 20, 20), tf)
    # --- body, belly, front legs ---
    if feet == 'round':
        if body_shape == 'wool':
            sc.add('%s-body' % prefix, scallop(body_cx, body_cy, body_rx, body_ry, 7), body)
        else:
            sc.add('%s-body' % prefix, ellipse(body_cx, body_cy, body_rx, body_ry), body)
        if belly:
            sc.add('%s-belly' % prefix,
                   ellipse(body_cx, body_cy + body_ry * 0.30, body_rx * 0.56, body_ry * 0.52), belly)
        if body_spots:
            for i, (sx_off, sy_off, r) in enumerate(body_spots):
                sc.add('%s-body-spot-%d' % (prefix, i + 1),
                       ellipse(body_cx + sx_off * body_rx, body_cy + sy_off * body_ry, r, r * 0.92),
                       spots_fill(scene))
        for side, sx in (('left', -1), ('right', 1)):
            x = body_cx + sx * (body_rx * 0.42)
            sc.add('%s-leg-%s' % (prefix, side), rounded_leg(x, body_cy + 26, 366, 34), leg_fill)
        sc.add('%s-toes' % prefix,
               'M %.1f 352 C %.1f 346 %.1f 346 %.1f 352 M %.1f 352 C %.1f 346 %.1f 346 %.1f 352' % (
                   body_cx - body_rx * 0.42 - 9, body_cx - body_rx * 0.42 - 5,
                   body_cx - body_rx * 0.42 + 1, body_cx - body_rx * 0.42 + 5,
                   body_cx + body_rx * 0.42 - 9, body_cx + body_rx * 0.42 - 5,
                   body_cx + body_rx * 0.42 + 1, body_cx + body_rx * 0.42 + 5),
               'none', locked=True, stroke=4)
    # --- head ---
    if mane == 'crest':
        sc.add('%s-mane' % prefix,
               smooth_path([(head_cx - head_rx * 0.62, head_cy - head_ry * 0.70),
                            (head_cx - head_rx * 0.34, head_cy - head_ry * 1.24),
                            (head_cx + head_rx * 0.16, head_cy - head_ry * 1.34),
                            (head_cx + head_rx * 0.72, head_cy - head_ry * 1.02),
                            (head_cx + head_rx * 0.62, head_cy - head_ry * 0.42),
                            (head_cx + head_rx * 0.10, head_cy - head_ry * 0.62)]), mane)
    elif mane == 'smooth':
        sc.add('%s-mane' % prefix,
               ellipse(head_cx, head_cy - head_ry * 0.10, head_rx + 12, head_ry + 10), mane)
    elif mane and mane not in ('crest', 'smooth', 'tuft', 'flow'):
        sc.add('%s-mane' % prefix, scallop(head_cx, head_cy, head_rx + 26, head_ry + 26, 12), mane)
    for kind in ('horns', 'antlers'):
        pass
    if horns == 'cow':
        for side, sx in (('left', -1), ('right', 1)):
            sc.add('%s-horn-%s' % (prefix, side),
                   capsule(head_cx + sx * head_rx * 0.55, head_cy - head_ry * 0.80,
                           head_cx + sx * head_rx * 0.92, head_cy - head_ry * 1.32, 13), '#FFF6E0')
    if horns == 'giraffe':
        for side, sx in (('left', -1), ('right', 1)):
            sc.add('%s-horn-%s' % (prefix, side),
                   capsule(head_cx + sx * head_rx * 0.42, head_cy - head_ry * 0.90,
                           head_cx + sx * head_rx * 0.52, head_cy - head_ry * 1.42, 11), body)
            sc.add('%s-horn-tip-%s' % (prefix, side),
                   ellipse(head_cx + sx * head_rx * 0.52, head_cy - head_ry * 1.48, 9, 9), '#3A2A2A')
    if antlers == 'deer':
        for side, sx in (('left', -1), ('right', 1)):
            base_x = head_cx + sx * head_rx * 0.45
            base_y = head_cy - head_ry * 0.82
            sc.add('%s-antler-%s' % (prefix, side),
                   capsule(base_x, base_y, base_x + sx * 30, base_y - 62, 11), '#B98A4E')
            sc.add('%s-antler-branch-%s' % (prefix, side),
                   capsule(base_x + sx * 14, base_y - 30, base_x + sx * 44, base_y - 44, 9), '#B98A4E')
    # head first, ears behind it
    sc.ears_pair(prefix, ear, head_cx, head_cy, head_rx, head_ry, ear_size, inner=ear_inner,
                 ear_fill=ear_fill)
    sc.add('%s-head' % prefix, smooth_path(head_points(head_cx, head_cy, head_rx, head_ry)), body)
    if mane == 'tuft':
        sc.add('%s-mane' % prefix,
               smooth_path([(head_cx - head_rx * 0.30, head_cy - head_ry * 0.90),
                            (head_cx - head_rx * 0.02, head_cy - head_ry * 1.04),
                            (head_cx + head_rx * 0.30, head_cy - head_ry * 0.94),
                            (head_cx + head_rx * 0.10, head_cy - head_ry * 0.80),
                            (head_cx - head_rx * 0.12, head_cy - head_ry * 0.82)]), mane)
    if spots:
        for i, (sx_off, sy_off, r) in enumerate(spots):
            sc.add('%s-spot-%d' % (prefix, i + 1),
                   ellipse(head_cx + sx_off * head_rx, head_cy + sy_off * head_ry, r, r * 0.92),
                   spots_fill(scene))
    if muzzle:
        w, h = muzzle
        sc.add('%s-muzzle' % prefix, ellipse(head_cx, head_cy + head_ry * 0.46, w, h),
               muzzle_fill or ('#F7A8C0' if nose == 'pig' else '#FFF6E0'))
    if nose == 'round':
        sc.add('%s-nose' % prefix, ellipse(head_cx, head_cy + head_ry * 0.28, 9, 7), nose_fill,
               locked=True, stroke=0)
    elif nose == 'heart':
        sc.add('%s-nose' % prefix, heart(head_cx, head_cy + head_ry * 0.30, 11), nose_fill,
               locked=True, stroke=0)
    elif nose == 'pig':
        sc.add('%s-snout' % prefix, ellipse(head_cx, head_cy + head_ry * 0.46, 26, 19), '#F0879C')
        sc.add('%s-nostrils' % prefix,
               ellipse(head_cx - 9, head_cy + head_ry * 0.46, 4, 5) + ' ' +
               ellipse(head_cx + 9, head_cy + head_ry * 0.46, 4, 5), nose_fill,
               locked=True, stroke=0)
    sc.eyes(prefix, head_cx, head_cy - head_ry * 0.10,
            spaced=head_spaced if head_spaced else head_rx * 0.42)
    sc.cheeks(prefix, head_cx, head_cy + head_ry * 0.34, spaced=head_rx * 0.74)
    if stripes:
        for i, (sx_off, sy_off, w, h, rot) in enumerate(stripes):
            sc.add('%s-stripe-%d' % (prefix, i + 1),
                   ellipse(head_cx + sx_off * head_rx, head_cy + sy_off * head_ry, w, h, rot=rot),
                   stripes_fill(scene))
    # mouth line as a printed detail (wide on frogs, small elsewhere)
    mouth_w = mouth_width if mouth_width else 12
    sc.add('%s-mouth' % prefix, 'M %.1f %.1f Q %.1f %.1f %.1f %.1f' % (
        head_cx - mouth_w, head_cy + head_ry * 0.66, head_cx, head_cy + head_ry * 0.84,
        head_cx + mouth_w, head_cy + head_ry * 0.66), 'none', locked=True, stroke=4)
    if mouth_width:
        for side, sx in (('left', -1), ('right', 1)):
            sc.add('%s-nostril-%s' % (prefix, side),
                   ellipse(head_cx + sx * 13, head_cy + head_ry * 0.30, 3.4, 3.0), INKC,
                   locked=True, stroke=0)


def spots_fill(scene):
    return getattr(scene, 'spot_fill', '#A9713F')


def stripes_fill(scene):
    return getattr(scene, 'stripe_fill', '#3A2A2A')


def head_points(cx, cy, rx, ry):
    return [(cx, cy - ry),
            (cx - rx * 0.62, cy - ry * 0.78),
            (cx - rx * 0.98, cy - ry * 0.18),
            (cx - rx * 0.90, cy + ry * 0.52),
            (cx - rx * 0.46, cy + ry * 0.92),
            (cx, cy + ry * 1.02),
            (cx + rx * 0.46, cy + ry * 0.92),
            (cx + rx * 0.90, cy + ry * 0.52),
            (cx + rx * 0.98, cy - ry * 0.18),
            (cx + rx * 0.62, cy - ry * 0.78)]


def rounded_leg(x, top, bottom, width):
    w = width / 2
    return smooth_path([(x - w * 0.86, top), (x - w, bottom - 16), (x - w * 0.62, bottom),
                        (x + w * 0.62, bottom), (x + w, bottom - 16), (x + w * 0.86, top)], tension=0.9)


def capsule(x1, y1, x2, y2, width):
    dx, dy = x2 - x1, y2 - y1
    L = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / L * width / 2, dx / L * width / 2
    return smooth_path([(x1 + nx, y1 + ny), (x2 + nx, y2 + ny),
                        (x2 - nx, y2 - ny), (x1 - nx, y1 - ny)], tension=0.55)


def scallop(cx, cy, rx, ry, bumps):
    pts = []
    for i in range(bumps * 2):
        a = math.pi * 2 * i / (bumps * 2)
        r = 1.0 if i % 2 == 0 else 0.88
        pts.append((cx + rx * r * math.cos(a), cy + ry * r * math.sin(a)))
    return smooth_path(pts, tension=0.85)


def spiral(cx, cy, r_out, width):
    pts = []
    for t in range(0, 14):
        a = t * 0.62
        r = r_out * (1 - t / 16.0)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    pts2 = [(x + width * 0.35, y + 1) for (x, y) in reversed(pts)]
    return smooth_path(pts + pts2, tension=0.9)


def heart(cx, cy, r):
    return smooth_path([(cx, cy + r), (cx - r, cy - r * 0.2), (cx - r * 0.55, cy - r),
                        (cx, cy - r * 0.45), (cx + r * 0.55, cy - r), (cx + r, cy - r * 0.2)])


def taper(centreline, widths):
    """Closed outline of a smooth stroke whose width changes along its length."""
    dense = _catmull(centreline, 12)
    n = len(dense)
    left, right = [], []
    for i, (x, y) in enumerate(dense):
        t = i / float(n - 1)
        pos = t * (len(widths) - 1)
        i0 = min(int(pos), len(widths) - 2)
        f = pos - i0
        w = widths[i0] * (1 - f) + widths[i0 + 1] * f
        j = min(i + 1, n - 1)
        dx, dy = dense[j][0] - x, dense[j][1] - y
        L = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / L, dx / L
        left.append((x + nx * w / 2, y + ny * w / 2))
        right.append((x - nx * w / 2, y - ny * w / 2))
    return smooth_path(left + list(reversed(right)), tension=0.9)


def _catmull(pts, samples=12):
    p = [pts[0]] + list(pts) + [pts[-1]]
    out = []
    for i in range(len(p) - 3):
        p0, p1, p2, p3 = p[i], p[i + 1], p[i + 2], p[i + 3]
        for s_ in range(samples):
            t = s_ / float(samples)
            t2, t3 = t * t, t * t * t
            x = 0.5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t +
                       (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 +
                       (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3)
            y = 0.5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t +
                       (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 +
                       (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)
            out.append((x, y))
    out.append(pts[-1])
    return out


def ring(cx, cy, r_out, width):
    outer = [(cx + r_out * math.cos(t * 0.5), cy + r_out * math.sin(t * 0.5))
             for t in range(0, 13)]
    inner = [(cx + (r_out - width) * math.cos(t * 0.5),
              cy + (r_out - width) * math.sin(t * 0.5)) for t in range(0, 13)]
    return smooth_path(outer + list(reversed(inner)), tension=0.95)


def bird(scene, *, prefix, body, belly, wing_fill=None, body_cx=200, body_cy=288,
         body_rx=58, body_ry=64, head_cx=200, head_cy=196, head_r=46, beak='short',
         beak_fill='#FFB24B', feet='webbed', tuft=None, tail_fill=None,
         eye_spaced=None, eye_scale=1.0, face_patch=None):
    sc = scene
    sc.species_fill = body
    wing_fill = wing_fill or body
    tail_fill = tail_fill or body
    # tail feathers behind the body
    sc.add('%s-tail' % prefix, smooth_path([
        (body_cx - body_rx * 0.30, body_cy + body_ry * 0.60),
        (body_cx, body_cy + body_ry * 1.30),
        (body_cx + body_rx * 0.30, body_cy + body_ry * 0.60),
        (body_cx, body_cy + body_ry * 0.74)]), tail_fill)
    # body, belly
    sc.add('%s-body' % prefix, ellipse(body_cx, body_cy, body_rx, body_ry), body)
    sc.add('%s-belly' % prefix,
           ellipse(body_cx, body_cy + body_ry * 0.26, body_rx * 0.50, body_ry * 0.46), belly)
    # wings
    for side, sx in (('left', -1), ('right', 1)):
        sc.add('%s-wing-%s' % (prefix, side), smooth_path([
            (body_cx + sx * body_rx * 0.50, body_cy - body_ry * 0.56),
            (body_cx + sx * body_rx * 1.10, body_cy - body_ry * 0.28),
            (body_cx + sx * body_rx * 0.94, body_cy + body_ry * 0.24),
            (body_cx + sx * body_rx * 0.44, body_cy + body_ry * 0.06)]), wing_fill)
        sc.add('%s-wing-tip-%s' % (prefix, side), ellipse(
            body_cx + sx * body_rx * 1.02, body_cy + body_ry * 0.34, 7, 11), wing_fill,
            locked=True, stroke=4)
    # head + tufts
    if tuft == 'owl':
        for side, sx in (('left', -1), ('right', 1)):
            sc.add('%s-ear-%s' % (prefix, side), smooth_path([
                (head_cx + sx * head_r * 0.24, head_cy - head_r * 0.86),
                (head_cx + sx * head_r * 0.58, head_cy - head_r * 1.46),
                (head_cx + sx * head_r * 0.92, head_cy - head_r * 0.62)]), body)
    sc.add('%s-head' % prefix, ellipse(head_cx, head_cy, head_r, head_r * 0.96), body)
    if face_patch:
        sc.add('%s-face-patch' % prefix,
               ellipse(head_cx, head_cy + head_r * 0.06, head_r * 0.86, head_r * 0.74), face_patch)
    # eyes
    spaced = eye_spaced if eye_spaced is not None else head_r * 0.42
    rx = 13 * eye_scale
    ry = 15 * eye_scale
    for side, sx in (('left', -1), ('right', 1)):
        sc.add('%s-eye-%s' % (prefix, side),
               ellipse(head_cx + sx * spaced, head_cy - head_r * 0.12, rx, ry), '#FFFFFF')
    for side, sx in (('left', -1), ('right', 1)):
        ex = head_cx + sx * spaced
        sc.add('%s-pupil-%s' % (prefix, side),
               ellipse(ex - sx * 1.2, head_cy - head_r * 0.10, rx * 0.62, ry * 0.62),
               INKC, locked=True, stroke=0)
        sc.add('%s-eye-shine-%s' % (prefix, side),
               ellipse(ex - sx * 1.2 + 3, head_cy - head_r * 0.26, 3.0, 3.0),
               '#FFFFFF', locked=True, stroke=0)
    # beak
    by = head_cy + head_r * 0.52
    if beak == 'duck':
        sc.add('%s-beak' % prefix, smooth_path([
            (head_cx - 31, by - 8), (head_cx + 31, by - 8),
            (head_cx + 24, by + 13), (head_cx - 24, by + 13)]), beak_fill)
        sc.add('%s-nostril' % prefix, ellipse(head_cx - 8, by + 1, 3, 2.4), INKC,
               locked=True, stroke=0)
    elif beak == 'owl':
        sc.add('%s-beak' % prefix, smooth_path([
            (head_cx - 11, by - 12), (head_cx + 11, by - 12), (head_cx, by + 14)]),
               beak_fill, stroke=4)
    else:  # short / penguin
        sc.add('%s-beak' % prefix, smooth_path([
            (head_cx - 13, by - 10), (head_cx + 13, by - 10), (head_cx, by + 12)]),
               beak_fill, stroke=4)
    # feet
    if feet != 'none':
        for side, sx in (('left', -1), ('right', 1)):
            fx = body_cx + sx * body_rx * 0.40
            if feet == 'webbed':
                sc.add('%s-foot-%s' % (prefix, side), smooth_path([
                    (fx - 16, 366), (fx + 16, 366), (fx + 14, 376), (fx - 14, 376)]), beak_fill)
            else:
                sc.add('%s-foot-%s' % (prefix, side), ellipse(fx, 368, 14, 8), beak_fill)
    sc.add('%s-cheek-left' % prefix, ellipse(head_cx - head_r * 0.66, head_cy + head_r * 0.30, 11, 7),
           '#F7A8C0')
    sc.add('%s-cheek-right' % prefix, ellipse(head_cx + head_r * 0.66, head_cy + head_r * 0.30, 11, 7),
           '#F7A8C0')


def fish(scene, *, prefix, body, fin_fill=None, body_cx=196, body_cy=222,
         body_rx=78, body_ry=54):
    sc = scene
    sc.species_fill = body
    fin_fill = fin_fill or body
    # tail fin, dorsal fin, pectoral fin
    sc.add('%s-tail-fin' % prefix, smooth_path([
        (body_cx + body_rx * 0.80, body_cy),
        (body_cx + body_rx * 1.42, body_cy - 46),
        (body_cx + body_rx * 1.36, body_cy),
        (body_cx + body_rx * 1.42, body_cy + 46)]), fin_fill)
    sc.add('%s-dorsal-fin' % prefix, smooth_path([
        (body_cx - body_rx * 0.36, body_cy - body_ry * 0.86),
        (body_cx, body_cy - body_ry * 1.62),
        (body_cx + body_rx * 0.42, body_cy - body_ry * 0.72)]), fin_fill)
    sc.add('%s-body' % prefix, ellipse(body_cx, body_cy, body_rx, body_ry), body)
    sc.add('%s-belly' % prefix,
           ellipse(body_cx - 4, body_cy + body_ry * 0.34, body_rx * 0.66, body_ry * 0.42), '#FFF6E0')
    sc.add('%s-side-fin' % prefix, smooth_path([
        (body_cx + body_rx * 0.06, body_cy + body_ry * 0.10),
        (body_cx + body_rx * 0.42, body_cy + body_ry * 0.66),
        (body_cx - body_rx * 0.10, body_cy + body_ry * 0.58)]), fin_fill)
    sc.add('%s-mouth' % prefix, 'M %.1f %.1f Q %.1f %.1f %.1f %.1f' % (
        body_cx - body_rx * 0.94, body_cy + 4, body_cx - body_rx * 1.04, body_cy + 12,
        body_cx - body_rx * 0.90, body_cy + 18), 'none', locked=True, stroke=4)
    sc.add('%s-eye' % prefix, ellipse(body_cx - body_rx * 0.52, body_cy - body_ry * 0.24, 15, 16),
           '#FFFFFF')
    sc.add('%s-pupil' % prefix, ellipse(body_cx - body_rx * 0.54, body_cy - body_ry * 0.22, 9, 10),
           INKC, locked=True, stroke=0)
    sc.add('%s-eye-shine' % prefix, ellipse(body_cx - body_rx * 0.50, body_cy - body_ry * 0.36, 3.2, 3.2),
           '#FFFFFF', locked=True, stroke=0)
    sc.add('%s-gills' % prefix, 'M %.1f %.1f Q %.1f %.1f %.1f %.1f' % (
        body_cx - body_rx * 0.28, body_cy - 18, body_cx - body_rx * 0.18, body_cy + 6,
        body_cx - body_rx * 0.24, body_cy + 26), 'none', locked=True, stroke=4)
    for i in range(3):
        sc.add('%s-scale-%d' % (prefix, i + 1), ellipse(
            body_cx + 6 + i * 26, body_cy - 6 + (i % 2) * 22, 12, 8), fin_fill,
            locked=True, stroke=4)


def turtle(scene, *, prefix, shell, skin, body_cx=200, body_cy=272,
           shell_rx=96, shell_ry=66):
    sc = scene
    sc.species_fill = shell
    for side, sx in (('left', -1), ('right', 1)):
        for pair, sy_off in (('front', -18), ('back', 26)):
            sc.add('%s-flipper-%s-%s' % (prefix, pair, side), smooth_path([
                (body_cx + sx * shell_rx * 0.55, body_cy + sy_off),
                (body_cx + sx * shell_rx * 1.22, body_cy + sy_off - 16),
                (body_cx + sx * shell_rx * 1.26, body_cy + sy_off + 22),
                (body_cx + sx * shell_rx * 0.60, body_cy + sy_off + 26)]), skin)
    sc.add('%s-tail' % prefix, smooth_path([
        (body_cx + shell_rx * 0.86, body_cy + 26),
        (body_cx + shell_rx * 1.12, body_cy + 40),
        (body_cx + shell_rx * 0.84, body_cy + 46)]), skin)
    sc.add('%s-shell' % prefix, ellipse(body_cx, body_cy, shell_rx, shell_ry), shell)
    sc.add('%s-shell-ring' % prefix, ellipse(body_cx, body_cy + 2, shell_rx * 0.72, shell_ry * 0.70),
           '#FFF0C2')
    for i, (dx, dy, r) in enumerate([(-42, -14, 15), (6, -26, 16), (48, -6, 14),
                                     (-24, 22, 14), (28, 24, 15)]):
        sc.add('%s-shell-plate-%d' % (prefix, i + 1),
               smooth_path([(body_cx + dx, body_cy + dy - r), (body_cx + dx + r, body_cy + dy),
                            (body_cx + dx, body_cy + dy + r), (body_cx + dx - r, body_cy + dy)]),
               shell)
    # head
    sc.add('%s-neck' % prefix, taper([(body_cx, body_cy - shell_ry * 0.5),
                                      (body_cx, body_cy - shell_ry * 1.1),
                                      (body_cx + 4, body_cy - shell_ry * 1.5)],
                                     [46, 40, 34]), skin)
    sc.add('%s-head' % prefix, ellipse(body_cx + 4, body_cy - shell_ry * 1.72, 40, 34), skin)
    for side, sx in (('left', -1), ('right', 1)):
        sc.add('%s-eye-%s' % (prefix, side),
               ellipse(body_cx + 4 + sx * 17, body_cy - shell_ry * 1.78, 11, 12), '#FFFFFF')
    for side, sx in (('left', -1), ('right', 1)):
        ex = body_cx + 4 + sx * 17
        sc.add('%s-pupil-%s' % (prefix, side),
               ellipse(ex - sx * 1, body_cy - shell_ry * 1.76, 7, 7.5), INKC, locked=True, stroke=0)
        sc.add('%s-eye-shine-%s' % (prefix, side),
               ellipse(ex - sx * 1 + 2.4, body_cy - shell_ry * 1.86, 2.6, 2.6), '#FFFFFF',
               locked=True, stroke=0)
    sc.add('%s-mouth' % prefix, 'M %.1f %.1f Q %.1f %.1f %.1f %.1f' % (
        body_cx - 8, body_cy - shell_ry * 1.62, body_cx + 4, body_cy - shell_ry * 1.56,
        body_cx + 16, body_cy - shell_ry * 1.62), 'none', locked=True, stroke=4)
    sc.add('%s-cheek-left' % prefix, ellipse(body_cx - 20, body_cy - shell_ry * 1.66, 9, 6), '#F7A8C0')
    sc.add('%s-cheek-right' % prefix, ellipse(body_cx + 28, body_cy - shell_ry * 1.66, 9, 6), '#F7A8C0')
