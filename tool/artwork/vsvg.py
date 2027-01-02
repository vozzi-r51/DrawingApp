"""Tiny SVG geometry helpers used to author the vector colouring pages."""
import math

INK = '#2B2B33'


def smooth_path(pts, closed=True, tension=1.0):
    n = len(pts)
    def f(v):
        return ('%.2f' % v).rstrip('0').rstrip('.')
    if n < 3:
        return ''
    p = list(pts)
    ext = ([p[-1]] + p + [p[0], p[1]]) if closed else ([p[0]] + p + [p[-1]])
    d = ['M %s %s' % (f(p[0][0]), f(p[0][1]))]
    count = n if closed else n - 1
    for i in range(count):
        p0, p1, p2, p3 = ext[i], ext[i + 1], ext[i + 2], ext[i + 3]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6.0 * tension, p1[1] + (p2[1] - p0[1]) / 6.0 * tension)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6.0 * tension, p2[1] - (p3[1] - p1[1]) / 6.0 * tension)
        d.append('C %s %s %s %s %s %s' % (f(c1[0]), f(c1[1]), f(c2[0]), f(c2[1]), f(p2[0]), f(p2[1])))
    if closed:
        d.append('Z')
    return ' '.join(d)


def ellipse(cx, cy, rx, ry, rot=0.0, k=0.5523):
    a = math.radians(rot)
    ca, sa = math.cos(a), math.sin(a)
    def pt(x, y):
        return (cx + x * ca - y * sa, cy + x * sa + y * ca)
    def f(v):
        return ('%.2f' % v).rstrip('0').rstrip('.')
    kx, ky = rx * k, ry * k
    r, b, l, t = pt(rx, 0), pt(0, ry), pt(-rx, 0), pt(0, -ry)
    segs = [(pt(rx, ky), pt(kx, ry), b), (pt(-kx, ry), pt(-rx, ky), l),
            (pt(-rx, -ky), pt(-kx, -ry), t), (pt(kx, -ry), pt(rx, -ky), r)]
    d = ['M %s %s' % (f(r[0]), f(r[1]))]
    for c1, c2, p in segs:
        d.append('C %s %s %s %s %s %s' % (f(c1[0]), f(c1[1]), f(c2[0]), f(c2[1]), f(p[0]), f(p[1])))
    d.append('Z')
    return ' '.join(d)


def mirror(pts):
    return [(400 - x, y) for (x, y) in pts]


def to_svg(regions, w=400, h=400):
    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 400" width="%d" height="%d">' % (w, h)]
    for r in regions:
        attrs = 'id="%s" d="%s" fill="%s"' % (r['id'], r['d'], r['fill'])
        if r['stroke']:
            attrs += ' stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round"' % (INK, r['stroke'])
        out.append('<path %s/>' % attrs)
    out.append('</svg>')
    return '\n'.join(out) + '\n'


def _catmull_points(pts, samples_per_seg=12):
    """Dense polyline through pts (Catmull-Rom, same family as smooth_path)."""
    p = [pts[0]] + list(pts) + [pts[-1]]
    out = []
    for i in range(len(p) - 3):
        p0, p1, p2, p3 = p[i], p[i + 1], p[i + 2], p[i + 3]
        for s in range(samples_per_seg):
            t = s / float(samples_per_seg)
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


def taper(centreline, widths, round_cap=True):
    """Closed outline of a stroke whose width changes along its centreline.

    Used for trunks, tails and tusks: both edges are smooth, the tip is a
    soft round cap, so the shape reads as one clean brush-drawn form.
    """
    dense = _catmull_points(centreline, 14)
    n = len(dense)
    left, right = [], []
    for i, (x, y) in enumerate(dense):
        t = i / float(n - 1)
        # width profile sampled across the width list
        pos = t * (len(widths) - 1)
        i0 = min(int(pos), len(widths) - 2)
        f = pos - i0
        w = widths[i0] * (1 - f) + widths[i0 + 1] * f
        j = min(i + 1, n - 1)
        dx, dy = dense[j][0] - x, dense[j][1] - y
        if dx == 0 and dy == 0:
            dx, dy = 1, 0
        L = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / L, dx / L
        left.append((x + nx * w / 2, y + ny * w / 2))
        right.append((x - nx * w / 2, y - ny * w / 2))
    if round_cap:
        # a few extra points across the tip keep it rounded, not sliced
        ex, ey = dense[-1]
        L = (left[-1][0] - right[-1][0], left[-1][1] - right[-1][1])
        cap = [(ex + L[0] * 0.25, ey + L[1] * 0.25),
               (ex + L[0] * 0.40, ey + L[1] * 0.40),
               (ex + L[0] * 0.25, ey + L[1] * 0.25)]
        left = left + cap
    outline = left + list(reversed(right))
    return smooth_path(outline, closed=True)
