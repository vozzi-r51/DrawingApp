import 'dart:math' as math;
import 'dart:ui';

/// Reusable vector components and a tiny page builder.
///
/// These are the engine's "brushes": every illustration — elephant, and the
/// animals, birds, fruit, vehicles, flowers and nature pages that follow — is
/// assembled from the same handful of smooth primitives, then written out as
/// plain SVG. Because the output is only text, an authored page is a few
/// kilobytes and needs no asset pipeline, no network and no image files.
///
/// The rule the components enforce: **one id, one closed path, one region**.
/// A blob is a blob, not fifty triangles, so the artwork stays readable and a
/// child's finger always lands on something worth colouring.
class VectorPageBuilder {
  VectorPageBuilder({this.width = 400, this.height = 400});

  final double width;
  final double height;
  final List<String> _paths = [];

  /// Adds one region. [id] must be stable and kebab-case; [fill] null means a
  /// printed detail that is never recoloured.
  void add(
    String id,
    String d, {
    Color? fill,
    double strokeWidth = 5,
    bool locked = false,
  }) {
    final buffer = StringBuffer('<path id="$id" d="$d" ')
      ..write('fill="${fill == null ? 'none' : hexOf(fill)}"');
    if (strokeWidth > 0) {
      buffer.write(' stroke="#2B2B33" stroke-width="$strokeWidth" '
          'stroke-linejoin="round" stroke-linecap="round"');
    }
    if (locked) buffer.write(' data-locked="true"');
    buffer.write('/>');
    _paths.add(buffer.toString());
  }

  String build() => '<svg xmlns="http://www.w3.org/2000/svg" '
      'viewBox="0 0 $width $height" width="$width" height="$height">\n'
      '${_paths.join('\n')}\n</svg>\n';
}

/// `0xAARRGGBB` → `#RRGGBB` for SVG output.
String hexOf(Color colour) {
  final argb = colour.toARGB32();
  final rgb = argb & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

String _f(double v) {
  final text = v.toStringAsFixed(2);
  return text.endsWith('.00') ? text.substring(0, text.length - 3) : text;
}

/// A smooth closed curve through [points] (Catmull-Rom, converted to cubic
/// beziers). This is the workhorse behind every organic shape: ears, petals,
/// hills, fruit bodies.
String smoothClosedPath(List<Offset> points, {double tension = 1}) {
  if (points.length < 3) return '';
  final p = <Offset>[points.last, ...points, points[0], points[1]];
  final d = StringBuffer('M ${_f(points[0].dx)} ${_f(points[0].dy)}');
  for (var i = 0; i < points.length; i++) {
    final p0 = p[i];
    final p1 = p[i + 1];
    final p2 = p[i + 2];
    final p3 = p[i + 3];
    final c1 = Offset(
      p1.dx + (p2.dx - p0.dx) / 6 * tension,
      p1.dy + (p2.dy - p0.dy) / 6 * tension,
    );
    final c2 = Offset(
      p2.dx - (p3.dx - p1.dx) / 6 * tension,
      p2.dy - (p3.dy - p1.dy) / 6 * tension,
    );
    d.write(' C ${_f(c1.dx)} ${_f(c1.dy)} ${_f(c2.dx)} ${_f(c2.dy)} '
        '${_f(p2.dx)} ${_f(p2.dy)}');
  }
  d.write(' Z');
  return d.toString();
}

/// A closed ellipse, optionally rotated — eyes, cheeks, balloon, sun.
String ellipsePath(
  Offset centre,
  double rx,
  double ry, {
  double rotationDeg = 0,
}) {
  const k = 0.5523;
  final a = rotationDeg * math.pi / 180;
  final ca = math.cos(a);
  final sa = math.sin(a);
  Offset at(double x, double y) =>
      Offset(centre.dx + x * ca - y * sa, centre.dy + x * sa + y * ca);
  final kx = rx * k;
  final ky = ry * k;
  final right = at(rx, 0);
  final bottom = at(0, ry);
  final left = at(-rx, 0);
  final top = at(0, -ry);
  final c1 = at(rx, ky), c2 = at(kx, ry);
  final c3 = at(-kx, ry), c4 = at(-rx, ky);
  final c5 = at(-rx, -ky), c6 = at(-kx, -ry);
  final c7 = at(kx, -ry), c8 = at(rx, -ky);
  String seg(Offset a1, Offset b1, Offset end) =>
      ' C ${_f(a1.dx)} ${_f(a1.dy)} ${_f(b1.dx)} ${_f(b1.dy)} '
      '${_f(end.dx)} ${_f(end.dy)}';
  return 'M ${_f(right.dx)} ${_f(right.dy)}'
      '${seg(c1, c2, bottom)}${seg(c3, c4, left)}${seg(c5, c6, top)}'
      '${seg(c7, c8, right)} Z';
}

/// One petal of a flower: a soft teardrop pointing along [angleDeg].
String petalPath(
  Offset centre,
  double length,
  double width,
  double angleDeg,
) {
  final tip = Offset(
    centre.dx + length * math.cos(angleDeg * math.pi / 180),
    centre.dy + length * math.sin(angleDeg * math.pi / 180),
  );
  final side = Offset(
    -math.sin(angleDeg * math.pi / 180) * width,
    math.cos(angleDeg * math.pi / 180) * width,
  );
  final mid = Offset(
    centre.dx + length * 0.55 * math.cos(angleDeg * math.pi / 180),
    centre.dy + length * 0.55 * math.sin(angleDeg * math.pi / 180),
  );
  return smoothClosedPath([
    centre,
    mid + side,
    tip,
    mid - side,
  ]);
}

/// A leaf: two mirrored curves with a soft tip.
String leafPath(Offset stem, double length, double width, double angleDeg) {
  final a = angleDeg * math.pi / 180;
  final tip = Offset(stem.dx + length * math.cos(a), stem.dy + length * math.sin(a));
  final mid = Offset(
    stem.dx + length * 0.5 * math.cos(a),
    stem.dy + length * 0.5 * math.sin(a),
  );
  final side = Offset(-math.sin(a) * width, math.cos(a) * width);
  return smoothClosedPath([stem, mid + side, tip, mid - side]);
}

/// A puffy cloud: five lobes around a flat base.
String cloudPath(Offset centre, double width, double height) {
  final points = <Offset>[];
  const lobes = 5;
  for (var i = 0; i < lobes; i++) {
    final t = i / (lobes - 1);
    final x = centre.dx - width / 2 + width * t;
    final lift = math.sin(t * math.pi) * height * 0.55;
    points.add(Offset(x, centre.dy - lift));
  }
  points.add(Offset(centre.dx + width / 2, centre.dy));
  points.add(Offset(centre.dx - width / 2, centre.dy));
  return smoothClosedPath(points);
}

/// A five-pointed star, for stickers and reward pages.
String starPath(Offset centre, double outer, {double inner = 0.45, int points = 5}) {
  final list = <Offset>[];
  for (var i = 0; i < points * 2; i++) {
    final radius = i.isEven ? outer : outer * inner;
    final angle = -math.pi / 2 + i * math.pi / points;
    list.add(Offset(
      centre.dx + radius * math.cos(angle),
      centre.dy + radius * math.sin(angle),
    ));
  }
  return smoothClosedPath(list, tension: 0.35);
}

/// A rounded capsule from [a] to [b] — legs, trunks, stems, balloon strings.
String capsulePath(Offset a, Offset b, double width) {
  final dx = b.dx - a.dx;
  final dy = b.dy - a.dy;
  final length = math.sqrt(dx * dx + dy * dy);
  if (length == 0) return ellipsePath(a, width / 2, width / 2);
  final nx = -dy / length * width / 2;
  final ny = dx / length * width / 2;
  return smoothClosedPath(
    [
      Offset(a.dx + nx, a.dy + ny),
      Offset(b.dx + nx, b.dy + ny),
      Offset(b.dx - nx, b.dy - ny),
      Offset(a.dx - nx, a.dy - ny),
    ],
    tension: 0.55,
  );
}
