"""Quality gate for vector pages, mirroring lib/vector/vector_validation.dart.

Checks every rule the Dart gate enforces, but fast enough to iterate on 20
pages at once: ids, closed colourable paths, viewBox fit, outline weights,
curve share, plus a pixel probe that proves every colourable region is really
tappable and big enough for a child's finger.
"""
import re
import sys
import pymupdf
import numpy as np

KEBAB = re.compile(r'^[a-z0-9]+(-[a-z0-9]+)*$')

def _nums(d):
    return [float(x) for x in re.findall(r'-?\d+(?:\.\d+)?', d)]

def bounds_of(d):
    """Control-point bounds: slightly generous, which is what we want for the
    'stays inside the page' rule."""
    n = _nums(d)
    xs, ys = n[0::2], n[1::2]
    return min(xs), min(ys), max(xs), max(ys)

def _mask(d, stroke=False, w=400, h=400):
    """Pixels covered by one shape, as a flat bool array."""
    fill = 'none' if stroke else '#000000'
    extra = ' stroke="#000000" stroke-width="5"' if stroke else ''
    svg = ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 400">'
           '<path d="%s" fill="%s"%s/></svg>' % (d, fill, extra))
    doc = pymupdf.open(stream=svg.encode(), filetype='svg')
    pix = doc[0].get_pixmap(matrix=pymupdf.Matrix(1, 1), alpha=False)
    arr = np.frombuffer(pix.samples, dtype=np.uint8).reshape(pix.height, pix.width, pix.n)
    return (arr[:, :, :3] != 255).any(axis=2)

def deep_point(mask):
    """A point well inside [mask]: erode it until it nearly vanishes, then
    take the centroid of the last surviving pixels. Robust for rings and
    other non-convex shapes, where a plain centroid can fall in a hole."""
    m = mask.copy()
    best = None
    for _ in range(60):
        shrunk = m.copy()
        shrunk[1:, :] &= m[:-1, :]
        shrunk[:-1, :] &= m[1:, :]
        shrunk[:, 1:] &= m[:, :-1]
        shrunk[:, :-1] &= m[:, 1:]
        if not shrunk.any():
            break
        m = shrunk
        best = m
    if best is None:
        best = mask
    ys, xs = np.nonzero(best)
    if len(xs) == 0:
        ys, xs = np.nonzero(mask)
    # An actual pixel nearest the centre of the surviving core: a per-axis
    # median can land outside a ring or a crescent.
    cx, cy = xs.mean(), ys.mean()
    k = int(np.argmin((xs - cx) ** 2 + (ys - cy) ** 2))
    return float(xs[k]), float(ys[k])

def probe(parts):
    """Visible area per region: its own pixels minus everything painted later.

    One render per shape (no colour-index tricks, so no renderer rounding), and
    the same back-to-front order the engine paints in.
    """
    masks = {}
    for i, part in enumerate(parts):
        masks[i] = _mask(part['d'], stroke=(part['fill'] == 'none'))
    counts = {}
    taps = {}
    claimed = np.zeros((400, 400), dtype=bool)
    for i in range(len(parts) - 1, -1, -1):
        m = masks[i]
        visible = m & ~claimed
        counts[i] = int(visible.sum())
        if counts[i]:
            taps[i] = deep_point(visible)
        claimed |= m
    return counts, taps, 1.0

def gate(species, parts, min_visible_units=150.0, min_colourable=8, max_regions=80):
    issues = []
    ids = []
    colourable = 0
    curved = 0
    for p in parts:
        rid = p['id']
        if rid in ids:
            issues.append('%s: duplicate id' % rid)
        ids.append(rid)
        if not KEBAB.match(rid):
            issues.append('%s: id must be kebab-case' % rid)
        if not p['d'] or not p['d'].strip():
            issues.append('%s: empty geometry' % rid)
            continue
        x0, y0, x1, y1 = bounds_of(p['d'])
        if x0 < -1.5 or y0 < -1.5 or x1 > 401.5 or y1 > 401.5:
            issues.append('%s: leaves the viewBox (%.1f %.1f %.1f %.1f)' % (rid, x0, y0, x1, y1))
        sw = p['stroke']
        if sw and not (2 <= sw <= 10):
            issues.append('%s: outline %spt outside 2-10' % (rid, sw))
        is_colourable = p['fill'] != 'none' and not p['locked']
        if is_colourable:
            colourable += 1
            if not p['d'].rstrip().endswith('Z'):
                issues.append('%s: colourable region must be closed' % rid)
            if 'C' in p['d']:
                curved += 1
        elif sw == 0 and p['fill'] in ('none', ''):
            issues.append('%s: invisible printed detail' % rid)
    if colourable < min_colourable:
        issues.append('%d colourable regions, need %d' % (colourable, min_colourable))
    if len(parts) > max_regions:
        issues.append('%d regions is above the %d limit' % (len(parts), max_regions))
    if colourable and curved / colourable < 0.6:
        issues.append('only %d%% of regions use curves' % round(100 * curved / colourable))
    counts, taps, px_per_unit = probe(parts)
    for i, p in enumerate(parts):
        if p['fill'] == 'none' or p['locked']:
            continue
        visible = counts.get(i, 0) / px_per_unit
        if visible < min_visible_units:
            issues.append('%s: only %.0f sq units visible (needs %.0f)'
                          % (p['id'], visible, min_visible_units))
    return issues, colourable, taps, counts, px_per_unit

def taps_report(parts, counts, taps, px_per_unit):
    rows = []
    for i, p in enumerate(parts):
        if p['fill'] == 'none' or p['locked']:
            continue
        x, y = taps.get(i, (-1, -1))
        rows.append((p['id'], round(counts.get(i, 0) / px_per_unit), round(x, 1), round(y, 1)))
    return rows

if __name__ == '__main__':
    sys.path.insert(0, '/home/user/artwork')
    import species2
    bad = 0
    for sid, sc, extra in species2.all_species():
        issues, colourable, taps, counts, ppu = gate(sid, sc.parts)
        status = 'OK ' if not issues else 'FAIL'
        print('%s %-9s %2d parts %2d colourable' % (status, sid, len(sc.parts), colourable))
        for msg in issues:
            print('     - ' + msg)
            bad += 1
    print('\n%d issue(s) across 20 pages' % bad)
