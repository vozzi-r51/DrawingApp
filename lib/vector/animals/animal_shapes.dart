/// Geometry helpers for the animal library.
///
/// These are the same handful of primitives the elephant was drawn with, in
/// code: a smooth closed curve through a handful of points, an ellipse, a
/// capsule, and a few compound shapes (a tapered tail, a scalloped fleece, a
/// curled tail ring, a heart-shaped nose). Everything returns SVG path data,
/// so an illustration is just text and the engine parses it like any other
/// page.
library;
import 'dart:math' as math;
import 'dart:ui';

import '../vector_parts.dart' as parts;



/// A smooth closed curve through [points] (Catmull-Rom → cubic beziers).
String smoothClosedPathOf(List<Offset> points, {double tension = 1}) =>
    parts.smoothClosedPath(points, tension: tension);

/// A closed ellipse, optionally rotated.
String ellipsePath(Offset centre, double rx, double ry, {double rotationDeg = 0}) =>
    parts.ellipsePath(centre, rx, ry, rotationDeg: rotationDeg);

/// `400.0` → `400`, `12.345` → `12.35`: short, stable numbers in the output.
String num2(double v) {
  if (v == 0) return '0';
  var text = v.toStringAsFixed(2);
  if (text.contains('.')) {
    while (text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  }
  return text == '-0' ? '0' : text;
}

/// A dense Catmull-Rom polyline through [points], used by the tapered shapes.
List<Offset> catmullPolyline(List<Offset> points, {int samples = 12}) {
  final p = <Offset>[points.first, ...points, points.last];
  final out = <Offset>[];
  for (var i = 0; i < p.length - 3; i++) {
    final p0 = p[i], p1 = p[i + 1], p2 = p[i + 2], p3 = p[i + 3];
    for (var s = 0; s < samples; s++) {
      final t = s / samples;
      final t2 = t * t, t3 = t2 * t;
      out.add(Offset(
        0.5 *
            (2 * p1.dx +
                (-p0.dx + p2.dx) * t +
                (2 * p0.dx - 5 * p1.dx + 4 * p2.dx - p3.dx) * t2 +
                (-p0.dx + 3 * p1.dx - 3 * p2.dx + p3.dx) * t3),
        0.5 *
            (2 * p1.dy +
                (-p0.dy + p2.dy) * t +
                (2 * p0.dy - 5 * p1.dy + 4 * p2.dy - p3.dy) * t2 +
                (-p0.dy + 3 * p1.dy - 3 * p2.dy + p3.dy) * t3),
      ));
    }
  }
  out.add(points.last);
  return out;
}

/// A smooth stroke whose width changes along its length — tails, necks,
/// seaweed. One closed region, so it can still be coloured in one tap.
String taperPath(List<Offset> centreline, List<double> widths) {
  final dense = catmullPolyline(centreline);
  final n = dense.length;
  final left = <Offset>[];
  final right = <Offset>[];
  for (var i = 0; i < n; i++) {
    final t = i / (n - 1);
    final pos = t * (widths.length - 1);
    final i0 = math.min(pos.floor(), widths.length - 2);
    final frac = pos - i0;
    final w = widths[i0] * (1 - frac) + widths[i0 + 1] * frac;
    final j = math.min(i + 1, n - 1);
    var dx = dense[j].dx - dense[i].dx;
    var dy = dense[j].dy - dense[i].dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len != 0) {
      dx /= len;
      dy /= len;
    } else {
      dx = 0;
      dy = 1;
    }
    left.add(Offset(dense[i].dx - dy * w / 2, dense[i].dy + dx * w / 2));
    right.add(Offset(dense[i].dx + dy * w / 2, dense[i].dy - dx * w / 2));
  }
  return smoothClosedPathOf([...left, ...right.reversed], tension: 0.9);
}

/// A soft scalloped blob: the lion's mane, a sheep's fleece, a bush.
String scallopPath(Offset centre, double rx, double ry, int bumps) {
  final pts = <Offset>[];
  for (var i = 0; i < bumps * 2; i++) {
    final a = math.pi * 2 * i / (bumps * 2);
    final r = i.isEven ? 1.0 : 0.88;
    pts.add(Offset(
      centre.dx + rx * r * math.cos(a),
      centre.dy + ry * r * math.sin(a),
    ));
  }
  return smoothClosedPathOf(pts, tension: 0.85);
}

/// A curled tail: an open ring that reads as a spiral at small sizes.
String ringPath(Offset centre, double radius, double width) {
  final outer = <Offset>[];
  final inner = <Offset>[];
  for (var t = 0; t < 13; t++) {
    outer.add(Offset(
      centre.dx + radius * math.cos(t * 0.5),
      centre.dy + radius * math.sin(t * 0.5),
    ));
    inner.add(Offset(
      centre.dx + (radius - width) * math.cos(t * 0.5),
      centre.dy + (radius - width) * math.sin(t * 0.5),
    ));
  }
  return smoothClosedPathOf([...outer, ...inner.reversed], tension: 0.95);
}

/// A heart — the nose on cats, rabbits and lions.
String heartPath(Offset centre, double r) {
  return smoothClosedPathOf([
    Offset(centre.dx, centre.dy + r),
    Offset(centre.dx - r, centre.dy - r * 0.2),
    Offset(centre.dx - r * 0.55, centre.dy - r),
    Offset(centre.dx, centre.dy - r * 0.45),
    Offset(centre.dx + r * 0.55, centre.dy - r),
    Offset(centre.dx + r, centre.dy - r * 0.2),
  ]);
}

/// The shared head silhouette: wide cheeks, a soft crown, a rounded chin.
String headPath(Offset centre, double rx, double ry) {
  final cx = centre.dx, cy = centre.dy;
  return smoothClosedPathOf([
    Offset(cx, cy - ry),
    Offset(cx - rx * 0.62, cy - ry * 0.78),
    Offset(cx - rx * 0.98, cy - ry * 0.18),
    Offset(cx - rx * 0.90, cy + ry * 0.52),
    Offset(cx - rx * 0.46, cy + ry * 0.92),
    Offset(cx, cy + ry * 1.02),
    Offset(cx + rx * 0.46, cy + ry * 0.92),
    Offset(cx + rx * 0.90, cy + ry * 0.52),
    Offset(cx + rx * 0.98, cy - ry * 0.18),
    Offset(cx + rx * 0.62, cy - ry * 0.78),
  ]);
}

/// A leg: straight sides, a rounded paw, no fussy toes.
String roundedLegPath(double x, double top, double bottom, double width) {
  final w = width / 2;
  return smoothClosedPathOf([
    Offset(x - w * 0.86, top),
    Offset(x - w, bottom - 16),
    Offset(x - w * 0.62, bottom),
    Offset(x + w * 0.62, bottom),
    Offset(x + w, bottom - 16),
    Offset(x + w * 0.86, top),
  ], tension: 0.9);
}

/// Several ellipses as one region (petals, nostrils): one id, one tap target.
String ellipsesPath(List<(Offset, double, double)> shapes, {double rotationDeg = 0}) {
  return shapes
      .map((s) => ellipsePath(s.$1, s.$2, s.$3, rotationDeg: rotationDeg))
      .join(' ');
}

/// A capsule from [a] to [b], re-exported so composers only import this file.
String jointPath(Offset a, Offset b, double width) =>
    parts.capsulePath(a, b, width);
