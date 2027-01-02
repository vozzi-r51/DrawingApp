/// Procedural cartoon animals: one shared body plan, many species.
///
/// A page is composed the same way the elephant was drawn by hand — back to
/// front, one closed path per region, one consistent ink outline — except that
/// the shapes are generated from a recipe. That keeps 500+ pages affordable:
/// a new animal is about twenty lines of numbers, not a drawing.
///
/// The composition rules that matter for children:
///   * every part is **one** closed path with a stable kebab-case id
///     (`<species>-head`, `<species>-ear-inner-left`, …), so colour choices
///     survive a rebuild of the library;
///   * printed details (pupils, shines, mouths, toes) are locked, so a tap on
///     them slides off onto the shape behind;
///   * the head always overlaps the body and the neck is drawn *behind* both,
///     so no stray seam line ever cuts across an animal;
///   * backgrounds vary a little per page (sun side, cloud side, a flower, a
///     bush, a butterfly or a few bubbles) so a 20-page grid never looks
///     stamped out.
library;

import 'dart:math' as math;
import 'dart:ui';

import '../vector_parts.dart' show hexOf;
import 'animal_shapes.dart';

const Color kAnimalInk = Color(0xFF2B2B33);
const Color kSkyBlue = Color(0xFFDFF3FF);
const Color kHillLight = Color(0xFFCBE9A9);
const Color kHillMid = Color(0xFF9BD770);
const Color kGrassGreen = Color(0xFF8ACB63);
const Color kCream = Color(0xFFFFF6E0);
const Color kCheekPink = Color(0xFFF7A8C0);
const Color kEarPink = Color(0xFFF3B7CD);
const Color kEyeWhite = Color(0xFFFFFFFF);

/// One finished region of a page, before it becomes SVG + a parsed path.
class AnimalPart {
  AnimalPart({
    required this.id,
    required this.d,
    this.fill,
    this.locked = false,
    this.stroke = 5,
  });

  final String id;
  final String d;

  /// Null means "outline only": a printed detail that is never recoloured.
  final Color? fill;
  final bool locked;
  final double stroke;

  bool get colourable => fill != null && !locked;
}

/// A page under construction: the drawing board every composer draws on.
class AnimalScene {
  AnimalScene(
    this.species, {
    this.sky = kSkyBlue,
    this.hillBack = kHillLight,
    this.hillFront = kHillMid,
    this.ground = kGrassGreen,
  });

  /// The page id, also the prefix of every region id on the page.
  final String species;

  final Color sky;
  final Color hillBack;
  final Color hillFront;
  final Color ground;

  final List<AnimalPart> parts = <AnimalPart>[];

  /// The species' main colour, used by ear helpers that do not override it.
  Color speciesFill = kCream;

  /// Spot and stripe inks, set by a species recipe before composing.
  Color spotFill = const Color(0xFFA9713F);
  Color stripeFill = const Color(0xFF3A2A2A);

  void add(String id, String d, Color? fill, {bool locked = false, double stroke = 5}) {
    parts.add(AnimalPart(id: id, d: d, fill: fill, locked: locked, stroke: stroke));
  }

  /// A printed line that is never filled or recoloured.
  void detail(String id, String d, {double stroke = 4}) {
    parts.add(AnimalPart(id: id, d: d, locked: true, stroke: stroke));
  }

  // ---------------------------------------------------------------------
  // Background
  // ---------------------------------------------------------------------

  /// Sky, sun, one or two clouds, two hills, the ground shadow, then an
  /// optional prop. [seed] changes the layout so pages never repeat exactly.
  void background({int seed = 0, String? extra}) {
    final s = species;
    add('$s-sky', 'M 0 0 L 400 0 L 400 400 L 0 400 Z', sky, stroke: 0);

    final sunX = seed % 2 == 0 ? 66.0 : 336.0;
    final sunY = seed % 3 == 0 ? 74.0 : 60.0;
    final rays = StringBuffer();
    for (var i = 0; i < 8; i++) {
      final a = i * 45 * math.pi / 180;
      rays.write('M ${num2(sunX + 34 * math.cos(a))} ${num2(sunY + 34 * math.sin(a))} '
          'L ${num2(sunX + 44 * math.cos(a))} ${num2(sunY + 44 * math.sin(a))} ');
    }
    detail('$s-sun-rays', rays.toString().trim(), stroke: 6);
    add('$s-sun', ellipsePath(Offset(sunX, sunY), 30, 30), const Color(0xFFFFE082));

    final cloudX = seed % 2 == 0 ? 250.0 : 96.0;
    add(
      '$s-cloud',
      smoothCloud(Offset(cloudX, 84)),
      kEyeWhite,
    );
    if (seed % 3 == 0) {
      add(
        '$s-cloud-small',
        smoothClosedPathOf(const [
          Offset(310, 44),
          Offset(320, 34),
          Offset(338, 34),
          Offset(348, 44),
          Offset(340, 54),
          Offset(318, 56),
        ]),
        kEyeWhite,
      );
    }

    add(
      '$s-hill-back',
      'M 0 400 L 0 268 C 40 246 90 242 140 250 C 200 258 240 232 300 242 '
      'C 350 250 380 246 400 238 L 400 400 Z',
      hillBack,
    );
    add(
      '$s-hill-front',
      'M 0 400 L 0 330 C 44 310 96 308 148 318 C 206 328 246 302 300 308 '
      'C 350 314 380 318 400 308 L 400 400 Z',
      hillFront,
    );
    add('$s-shadow', ellipsePath(const Offset(200, 366), 92, 11), ground, stroke: 0);

    switch (extra) {
      case 'flower':
        add('$s-plant-stem', jointPath(const Offset(52, 372), const Offset(56, 338), 13),
            const Color(0xFF5DBB63));
        add(
          '$s-plant-leaf',
          smoothClosedPathOf([
            const Offset(54, 356),
            const Offset(34, 346),
            const Offset(24, 358),
            const Offset(36, 370),
            const Offset(52, 366),
          ]),
          const Color(0xFF7BD389),
        );
        final petals = <(Offset, double, double)>[];
        for (var i = 0; i < 6; i++) {
          final a = (i * 60 - 90) * math.pi / 180;
          petals.add((
            Offset(56 + 15 * math.cos(a), 326 + 15 * math.sin(a)),
            11.0,
            11.0,
          ));
        }
        add('$s-plant-petals', ellipsesPath(petals), const Color(0xFFFFB3C7));
        add('$s-plant-centre', ellipsePath(const Offset(56, 326), 8, 8),
            const Color(0xFFFFD166));
      case 'bush':
        add('$s-bush', scallopPath(const Offset(56, 372), 34, 24, 5),
            const Color(0xFF6FBF4E));
        add('$s-bush-berry-1', ellipsePath(const Offset(44, 366), 8, 8),
            const Color(0xFFFF6F91));
        add('$s-bush-berry-2', ellipsePath(const Offset(62, 356), 8, 8),
            const Color(0xFFFF6F91));
      case 'bubbles':
        final bubbles = <(Offset, double, double)>[
          (const Offset(300, 120), 12, 12),
          (const Offset(330, 88), 8, 8),
          (const Offset(286, 76), 6, 6),
        ];
        for (var i = 0; i < bubbles.length; i++) {
          final b = bubbles[i];
          add('$s-bubble-${i + 1}', ellipsePath(b.$1, b.$2, b.$3), kEyeWhite,
              locked: true, stroke: 4);
        }
        add(
          '$s-seaweed',
          taperPath([
            const Offset(44, 396),
            const Offset(36, 364),
            const Offset(48, 340),
            const Offset(42, 320),
          ], const [16, 13, 11, 8]),
          const Color(0xFF4CAF50),
        );
        add('$s-pebble', ellipsePath(const Offset(320, 372), 22, 11),
            const Color(0xFFD9CDB4));
      case 'butterfly':
        add(
          '$s-butterfly-wing-left',
          smoothClosedPathOf([
            const Offset(330, 292),
            const Offset(306, 274),
            const Offset(292, 292),
            const Offset(306, 306),
            const Offset(330, 304),
          ]),
          const Color(0xFFFFB3C7),
        );
        add(
          '$s-butterfly-wing-right',
          smoothClosedPathOf([
            const Offset(340, 292),
            const Offset(364, 274),
            const Offset(378, 292),
            const Offset(364, 306),
            const Offset(340, 304),
          ]),
          const Color(0xFFFFB3C7),
        );
        add('$s-butterfly-body', ellipsePath(const Offset(335, 300), 5.5, 18),
            kAnimalInk, locked: true, stroke: 0);
        detail('$s-butterfly-antennae',
            'M 334 284 Q 328 272 320 268 M 336 284 Q 342 272 350 268', stroke: 3);
        add('$s-butterfly-spot-left', ellipsePath(const Offset(310, 290), 6, 6), kCream,
            locked: true, stroke: 0);
        add('$s-butterfly-spot-right', ellipsePath(const Offset(360, 290), 6, 6), kCream,
            locked: true, stroke: 0);
    }
  }

  /// A puffy cloud: eight soft lobes round a flat base.
  String smoothCloud(Offset at, {double scale = 1.0}) {
    final x = at.dx, y = at.dy;
    Offset p(double dx, double dy) => Offset(x + dx * scale, y + dy * scale);
    return smoothClosedPathOf([
      p(0, 0),
      p(14, -16),
      p(38, -18),
      p(54, -8),
      p(66, 2),
      p(48, 16),
      p(18, 18),
      p(2, 10),
    ]);
  }

  // ---------------------------------------------------------------------
  // Shared face parts
  // ---------------------------------------------------------------------

  /// Ears, drawn behind the head. [kind] is one of round, pointy, long,
  /// floppy, tiny or none.
  void earsPair(
    String prefix,
    String kind,
    Offset head,
    double headRx,
    double headRy,
    double size, {
    Color inner = kEarPink,
    Color? earFill,
    Color? innerFill,
  }) {
    if (kind == 'none') return;
    final fill = earFill ?? speciesFill;
    final innerColour = innerFill ?? inner;
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      switch (kind) {
        case 'round':
          final rx = size, ry = size * 1.02;
          final c = Offset(head.dx + sx * headRx * 0.78, head.dy - headRy * 0.52);
          add('$prefix-ear-$side', ellipsePath(c, rx, ry), fill);
          add('$prefix-ear-inner-$side',
              ellipsePath(Offset(c.dx, c.dy - ry * 0.22), rx * 0.62, ry * 0.60), innerColour);
        case 'pointy':
          final pts = <Offset>[
            Offset(head.dx + sx * headRx * 0.30, head.dy - headRy * 0.92),
            Offset(head.dx + sx * headRx * 0.95, head.dy - headRy * 1.55),
            Offset(head.dx + sx * headRx * 1.02, head.dy - headRy * 0.55),
            Offset(head.dx + sx * headRx * 0.62, head.dy - headRy * 0.42),
          ];
          add('$prefix-ear-$side',
              smoothClosedPathOf(sx < 0 ? pts : pts.reversed.toList(), tension: 0.7), fill);
          final innerPts = <Offset>[
            Offset(head.dx + sx * headRx * 0.44, head.dy - headRy * 0.86),
            Offset(head.dx + sx * headRx * 0.86, head.dy - headRy * 1.30),
            Offset(head.dx + sx * headRx * 0.88, head.dy - headRy * 0.66),
            Offset(head.dx + sx * headRx * 0.60, head.dy - headRy * 0.58),
          ];
          add('$prefix-ear-inner-$side',
              smoothClosedPathOf(sx < 0 ? innerPts : innerPts.reversed.toList(),
                  tension: 0.7),
              innerColour);
        case 'long':
          final cx = head.dx + sx * headRx * 0.34;
          add(
            '$prefix-ear-$side',
            ellipsePath(Offset(cx, head.dy - headRy * 0.92), size * 0.62, size * 1.15,
                rotationDeg: sx * 12),
            fill,
          );
          add(
            '$prefix-ear-inner-$side',
            ellipsePath(Offset(cx, head.dy - headRy * 0.90), size * 0.32, size * 0.86,
                rotationDeg: sx * 12),
            innerColour,
          );
        case 'floppy':
          var pts = <Offset>[
            Offset(head.dx + sx * headRx * 0.55, head.dy - headRy * 0.55),
            Offset(head.dx + sx * headRx * 1.25, head.dy - headRy * 0.10),
            Offset(head.dx + sx * headRx * 1.20, head.dy + headRy * 0.72),
            Offset(head.dx + sx * headRx * 0.80, head.dy + headRy * 0.55),
            Offset(head.dx + sx * headRx * 0.66, head.dy + headRy * 0.02),
          ];
          if (sx > 0) pts = pts.reversed.toList();
          add('$prefix-ear-$side', smoothClosedPathOf(pts), fill);
        case 'tiny':
          add(
            '$prefix-ear-$side',
            ellipsePath(
                Offset(head.dx + sx * headRx * 0.75, head.dy - headRy * 0.62),
                size * 0.55,
                size * 0.50),
            fill,
          );
      }
    }
  }

  /// Eyes with locked pupils and shines, so a tap slides off them.
  void eyes(
    String prefix,
    Offset at, {
    double spaced = 24,
    double rx = 13,
    double ry = 15,
  }) {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      final ex = at.dx + sx * spaced;
      add('$prefix-eye-$side', ellipsePath(Offset(ex, at.dy), rx, ry), kEyeWhite);
      add('$prefix-pupil-$side',
          ellipsePath(Offset(ex - sx * 1.2, at.dy + 2), rx * 0.62, ry * 0.62), kAnimalInk,
          locked: true, stroke: 0);
      add('$prefix-eye-shine-$side',
          ellipsePath(Offset(ex - sx * 1.2 + 3, at.dy - 3), 3, 3), kEyeWhite,
          locked: true, stroke: 0);
    }
  }

  void cheeks(String prefix, Offset at, {double spaced = 46, double rx = 15, double ry = 10, Color fill = kCheekPink}) {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      add('$prefix-cheek-$side',
          ellipsePath(Offset(at.dx + sx * spaced, at.dy), rx, ry), fill);
    }
  }

  /// Writes the page as SVG, the engine's portable authoring format.
  String buildSvg({double width = 400, double height = 400}) {
    final out = StringBuffer(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 400" '
        'width="${num2(width)}" height="${num2(height)}">\n');
    for (final part in parts) {
      out.write('<path id="${part.id}" d="${part.d}" ');
      out.write('fill="${part.fill == null ? 'none' : hexOf(part.fill!)}"');
      if (part.stroke > 0) {
        out.write(' stroke="#2B2B33" stroke-width="${num2(part.stroke)}" '
            'stroke-linejoin="round" stroke-linecap="round"');
      }
      if (part.locked) out.write(' data-locked="true"');
      out.write('/>\n');
    }
    out.write('</svg>\n');
    return out.toString();
  }
}

// -------------------------------------------------------------------------
// Body plans
// -------------------------------------------------------------------------

/// The shared four-legged plan: back legs, neck, tail, body, belly, spots,
/// front legs, then ears, head and face. Every land animal is this recipe with
/// different numbers.
///
/// Paint order is the whole trick: back legs → neck → tail → body → belly and
/// markings → front legs → mane/horns → ears → head → face. Anything drawn
/// after the body but before the head would otherwise show a seam across the
/// chest, which is what makes procedural cartoons look cheap.
void mammal(
  AnimalScene sc, {
  required String prefix,
  required Color body,
  Color? headFill,
  double bodyCx = 200,
  double bodyCy = 292,
  double bodyRx = 78,
  double bodyRy = 58,
  double headCx = 200,
  double headCy = 176,
  double headRx = 64,
  double headRy = 60,
  String ear = 'round',
  double earSize = 22,
  Color earInner = kCheekPink,
  Color? earFill,
  (double, double)? muzzle,
  Color? muzzleFill,
  String nose = 'none', // none | round | heart | pig
  Color noseFill = const Color(0xFF3A2A2A),
  String tail = 'none', // none | thin | bushy | curly | puff
  Color? tailFill,
  String mane = 'none', // none | ring | crest | smooth | tuft
  Color? maneFill,
  String horns = 'none', // none | cow | giraffe
  String antlers = 'none', // none | deer
  Color? belly,
  List<(double, double, double)>? spots,
  List<(double, double, double)>? bodySpots,
  List<(double, double, double, double, double)>? stripes,
  double? neck,
  String bodyShape = 'ellipse', // ellipse | wool
  String feet = 'round', // round | none
  double? headSpaced,
  double? mouthWidth,
  Color? legFill,
}) {
  sc.speciesFill = body;
  final legs = legFill ?? body;
  final centre = Offset(bodyCx, bodyCy);

  // Back legs first: they sit behind everything.
  if (feet == 'round') {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      final x = bodyCx + sx * bodyRx * 0.72;
      sc.add('$prefix-back-leg-$side', roundedLegPath(x, bodyCy + 10, 340, 30), legs);
    }
  }

  // Head and body must overlap, otherwise the two outlines read as a floating
  // head. Long-necked species pass their own neck and keep the head high.
  if (neck == null && feet == 'round') {
    final overlapTop = bodyCy - bodyRy + 22;
    headCy = math.max(headCy, overlapTop - headRy);
  }
  final head = Offset(headCx, headCy);

  // Neck behind the body, so no seam crosses the chest.
  if (neck != null && neck > 0) {
    sc.add(
      '$prefix-neck',
      taperPath([
        Offset(bodyCx, bodyCy - bodyRy * 0.1),
        Offset(bodyCx, bodyCy - bodyRy * 0.75),
        Offset(headCx, headCy + headRy * 0.55),
      ], [neck, neck * 0.92, neck * 0.80]),
      body,
    );
  }

  final tf = tailFill ?? body;
  switch (tail) {
    case 'thin':
      sc.add(
        '$prefix-tail',
        taperPath([
          Offset(bodyCx + bodyRx * 0.55, bodyCy + 6),
          Offset(bodyCx + bodyRx * 1.05, bodyCy - 18),
          Offset(bodyCx + bodyRx * 1.30, bodyCy - 56),
          Offset(bodyCx + bodyRx * 1.24, bodyCy - 84),
        ], const [26, 18, 12, 9]),
        tf,
      );
      sc.add('$prefix-tail-tip',
          ellipsePath(Offset(bodyCx + bodyRx * 1.24, bodyCy - 90), 11, 13), tf);
    case 'bushy':
      sc.add(
        '$prefix-tail',
        smoothClosedPathOf([
          Offset(bodyCx + bodyRx * 0.80, bodyCy - 20),
          Offset(bodyCx + bodyRx * 1.28, bodyCy - 70),
          Offset(bodyCx + bodyRx * 1.62, bodyCy - 36),
          Offset(bodyCx + bodyRx * 1.30, bodyCy + 14),
          Offset(bodyCx + bodyRx * 0.96, bodyCy + 26),
        ]),
        tf,
      );
    case 'curly':
      sc.add(
        '$prefix-tail',
        taperPath([
          Offset(bodyCx + bodyRx * 0.60, bodyCy + 4),
          Offset(bodyCx + bodyRx * 1.14, bodyCy - 22),
          Offset(bodyCx + bodyRx * 1.42, bodyCy - 54),
        ], const [24, 16, 12]),
        tf,
      );
      sc.add('$prefix-tail-curl',
          ringPath(Offset(bodyCx + bodyRx * 1.50, bodyCy - 70), 17, 11), tf);
    case 'puff':
      sc.add('$prefix-tail',
          ellipsePath(Offset(bodyCx + bodyRx * 1.02, bodyCy + 10), 20, 20), tf);
  }

  // Body, belly, markings, front legs.
  if (feet == 'round') {
    if (bodyShape == 'wool') {
      sc.add('$prefix-body', scallopPath(centre, bodyRx, bodyRy, 7), body);
    } else {
      sc.add('$prefix-body', ellipsePath(centre, bodyRx, bodyRy), body);
    }
    if (belly != null) {
      sc.add(
        '$prefix-belly',
        ellipsePath(Offset(bodyCx, bodyCy + bodyRy * 0.30), bodyRx * 0.56, bodyRy * 0.52),
        belly,
      );
    }
    if (bodySpots != null) {
      for (var i = 0; i < bodySpots.length; i++) {
        final s = bodySpots[i];
        sc.add(
          '$prefix-body-spot-${i + 1}',
          ellipsePath(Offset(bodyCx + s.$1 * bodyRx, bodyCy + s.$2 * bodyRy), s.$3, s.$3 * 0.92),
          sc.spotFill,
        );
      }
    }
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      final x = bodyCx + sx * bodyRx * 0.42;
      sc.add('$prefix-leg-$side', roundedLegPath(x, bodyCy + 26, 366, 34), legs);
    }
    final lx = bodyCx - bodyRx * 0.42;
    final rx2 = bodyCx + bodyRx * 0.42;
    sc.detail(
      '$prefix-toes',
      'M ${num2(lx - 9)} 352 C ${num2(lx - 5)} 346 ${num2(lx + 1)} 346 ${num2(lx + 5)} 352 '
      'M ${num2(rx2 - 9)} 352 C ${num2(rx2 - 5)} 346 ${num2(rx2 + 1)} 346 ${num2(rx2 + 5)} 352',
      stroke: 4,
    );
  }

  // Mane / crest, behind the head.
  final mf = maneFill ?? const Color(0xFFD9822B);
  switch (mane) {
    case 'ring':
      sc.add('$prefix-mane',
          scallopPath(head, headRx + 26, headRy + 26, 12), mf);
    case 'smooth':
      sc.add('$prefix-mane',
          ellipsePath(Offset(headCx, headCy - headRy * 0.10), headRx + 12, headRy + 10), mf);
    case 'crest':
      sc.add(
        '$prefix-mane',
        smoothClosedPathOf([
          Offset(headCx - headRx * 0.62, headCy - headRy * 0.70),
          Offset(headCx - headRx * 0.34, headCy - headRy * 1.24),
          Offset(headCx + headRx * 0.16, headCy - headRy * 1.34),
          Offset(headCx + headRx * 0.72, headCy - headRy * 1.02),
          Offset(headCx + headRx * 0.62, headCy - headRy * 0.42),
          Offset(headCx + headRx * 0.10, headCy - headRy * 0.62),
        ]),
        mf,
      );
  }

  // Horns and antlers.
  if (horns == 'cow') {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      sc.add(
        '$prefix-horn-$side',
        jointPath(
          Offset(headCx + sx * headRx * 0.55, headCy - headRy * 0.80),
          Offset(headCx + sx * headRx * 0.92, headCy - headRy * 1.32),
          13,
        ),
        kCream,
      );
    }
  }
  if (horns == 'giraffe') {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      sc.add(
        '$prefix-horn-$side',
        jointPath(
          Offset(headCx + sx * headRx * 0.42, headCy - headRy * 0.90),
          Offset(headCx + sx * headRx * 0.52, headCy - headRy * 1.42),
          11,
        ),
        body,
      );
      sc.add(
        '$prefix-horn-tip-$side',
        ellipsePath(Offset(headCx + sx * headRx * 0.52, headCy - headRy * 1.48), 9, 9),
        const Color(0xFF3A2A2A),
      );
    }
  }
  if (antlers == 'deer') {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      final bx = headCx + sx * headRx * 0.45;
      final by = headCy - headRy * 0.82;
      sc.add('$prefix-antler-$side',
          jointPath(Offset(bx, by), Offset(bx + sx * 30, by - 62), 11),
          const Color(0xFFB98A4E));
      sc.add('$prefix-antler-branch-$side',
          jointPath(Offset(bx + sx * 14, by - 30), Offset(bx + sx * 44, by - 44), 9),
          const Color(0xFFB98A4E));
    }
  }

  // Ears behind the head, then the head itself.
  sc.earsPair(prefix, ear, head, headRx, headRy, earSize,
      inner: earInner, earFill: earFill);

  sc.add('$prefix-head', headPath(head, headRx, headRy), headFill ?? body);

  // The horse's forelock sits on the near side of the head.
  if (mane == 'tuft') {
    sc.add(
      '$prefix-mane',
      smoothClosedPathOf([
        Offset(headCx - headRx * 0.30, headCy - headRy * 0.90),
        Offset(headCx - headRx * 0.02, headCy - headRy * 1.04),
        Offset(headCx + headRx * 0.30, headCy - headRy * 0.94),
        Offset(headCx + headRx * 0.10, headCy - headRy * 0.80),
        Offset(headCx - headRx * 0.12, headCy - headRy * 0.82),
      ]),
      mf,
    );
  }

  if (spots != null) {
    for (var i = 0; i < spots.length; i++) {
      final s = spots[i];
      sc.add(
        '$prefix-spot-${i + 1}',
        ellipsePath(Offset(headCx + s.$1 * headRx, headCy + s.$2 * headRy), s.$3, s.$3 * 0.92),
        sc.spotFill,
      );
    }
  }

  if (muzzle != null) {
    final fill = muzzleFill ??
        (nose == 'pig' ? const Color(0xFFF7A8C0) : kCream);
    sc.add(
      '$prefix-muzzle',
      ellipsePath(Offset(headCx, headCy + headRy * 0.46), muzzle.$1, muzzle.$2),
      fill,
    );
  }

  switch (nose) {
    case 'round':
      sc.add('$prefix-nose',
          ellipsePath(Offset(headCx, headCy + headRy * 0.28), 9, 7), noseFill,
          locked: true, stroke: 0);
    case 'heart':
      sc.add('$prefix-nose',
          heartPath(Offset(headCx, headCy + headRy * 0.30), 11), noseFill,
          locked: true, stroke: 0);
    case 'pig':
      sc.add('$prefix-snout',
          ellipsePath(Offset(headCx, headCy + headRy * 0.46), 26, 19),
          const Color(0xFFF0879C));
      sc.add(
        '$prefix-nostrils',
        '${ellipsePath(Offset(headCx - 9, headCy + headRy * 0.46), 4, 5)} '
        '${ellipsePath(Offset(headCx + 9, headCy + headRy * 0.46), 4, 5)}',
        noseFill,
        locked: true,
        stroke: 0,
      );
  }

  sc.eyes(prefix, Offset(headCx, headCy - headRy * 0.10),
      spaced: headSpaced ?? headRx * 0.42);
  sc.cheeks(prefix, Offset(headCx, headCy + headRy * 0.34), spaced: headRx * 0.74);

  if (stripes != null) {
    for (var i = 0; i < stripes.length; i++) {
      final s = stripes[i];
      sc.add(
        '$prefix-stripe-${i + 1}',
        ellipsePath(
          Offset(headCx + s.$1 * headRx, headCy + s.$2 * headRy),
          s.$3,
          s.$4,
          rotationDeg: s.$5,
        ),
        sc.stripeFill,
      );
    }
  }

  final mw = mouthWidth ?? 12;
  sc.detail(
    '$prefix-mouth',
    'M ${num2(headCx - mw)} ${num2(headCy + headRy * 0.66)} '
    'Q ${num2(headCx)} ${num2(headCy + headRy * 0.84)} '
    '${num2(headCx + mw)} ${num2(headCy + headRy * 0.66)}',
    stroke: 4,
  );
  if (mouthWidth != null) {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      sc.add('$prefix-nostril-$side',
          ellipsePath(Offset(headCx + sx * 13, headCy + headRy * 0.30), 3.4, 3.0),
          kAnimalInk,
          locked: true, stroke: 0);
    }
  }
}

/// Two-legged plan: duck, penguin, owl.
void bird(
  AnimalScene sc, {
  required String prefix,
  required Color body,
  required Color belly,
  Color? wingFill,
  double bodyCx = 200,
  double bodyCy = 288,
  double bodyRx = 58,
  double bodyRy = 64,
  double headCx = 200,
  double headCy = 196,
  double headR = 46,
  String beak = 'short', // short | duck | owl
  Color beakFill = const Color(0xFFFFB24B),
  String feet = 'webbed', // webbed | round | none
  String tuft = 'none', // none | owl
  double? eyeSpaced,
  double eyeScale = 1.0,
  Color? facePatch,
}) {
  sc.speciesFill = body;
  final wing = wingFill ?? body;
  final centre = Offset(bodyCx, bodyCy);

  // Tail feathers behind the body.
  sc.add(
    '$prefix-tail',
    smoothClosedPathOf([
      Offset(bodyCx - bodyRx * 0.30, bodyCy + bodyRy * 0.60),
      Offset(bodyCx, bodyCy + bodyRy * 1.30),
      Offset(bodyCx + bodyRx * 0.30, bodyCy + bodyRy * 0.60),
      Offset(bodyCx, bodyCy + bodyRy * 0.74),
    ]),
    body,
  );
  sc.add('$prefix-body', ellipsePath(centre, bodyRx, bodyRy), body);
  sc.add(
    '$prefix-belly',
    ellipsePath(Offset(bodyCx, bodyCy + bodyRy * 0.26), bodyRx * 0.50, bodyRy * 0.46),
    belly,
  );

  for (final side in const ['left', 'right']) {
    final sx = side == 'left' ? -1.0 : 1.0;
    sc.add(
      '$prefix-wing-$side',
      smoothClosedPathOf([
        Offset(bodyCx + sx * bodyRx * 0.50, bodyCy - bodyRy * 0.56),
        Offset(bodyCx + sx * bodyRx * 1.10, bodyCy - bodyRy * 0.28),
        Offset(bodyCx + sx * bodyRx * 0.94, bodyCy + bodyRy * 0.24),
        Offset(bodyCx + sx * bodyRx * 0.44, bodyCy + bodyRy * 0.06),
      ]),
      wing,
    );
    sc.add('$prefix-wing-tip-$side',
        ellipsePath(Offset(bodyCx + sx * bodyRx * 1.02, bodyCy + bodyRy * 0.34), 7, 11), wing,
        locked: true, stroke: 4);
  }

  if (tuft == 'owl') {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      sc.add(
        '$prefix-ear-$side',
        smoothClosedPathOf([
          Offset(headCx + sx * headR * 0.24, headCy - headR * 0.86),
          Offset(headCx + sx * headR * 0.58, headCy - headR * 1.46),
          Offset(headCx + sx * headR * 0.92, headCy - headR * 0.62),
        ]),
        body,
      );
    }
  }

  sc.add('$prefix-head', ellipsePath(Offset(headCx, headCy), headR, headR * 0.96), body);
  if (facePatch != null) {
    sc.add(
      '$prefix-face-patch',
      ellipsePath(Offset(headCx, headCy + headR * 0.06), headR * 0.86, headR * 0.74),
      facePatch,
    );
  }

  final spaced = eyeSpaced ?? headR * 0.42;
  final rx = 13 * eyeScale, ry = 15 * eyeScale;
  for (final side in const ['left', 'right']) {
    final sx = side == 'left' ? -1.0 : 1.0;
    final ex = headCx + sx * spaced;
    sc.add('$prefix-eye-$side',
        ellipsePath(Offset(ex, headCy - headR * 0.12), rx, ry), kEyeWhite);
    sc.add('$prefix-pupil-$side',
        ellipsePath(Offset(ex - sx * 1.2, headCy - headR * 0.10), rx * 0.62, ry * 0.62),
        kAnimalInk, locked: true, stroke: 0);
    sc.add('$prefix-eye-shine-$side',
        ellipsePath(Offset(ex - sx * 1.2 + 3, headCy - headR * 0.26), 3, 3), kEyeWhite,
        locked: true, stroke: 0);
  }

  final by = headCy + headR * 0.52;
  switch (beak) {
    case 'duck':
      sc.add(
        '$prefix-beak',
        smoothClosedPathOf([
          Offset(headCx - 31, by - 8),
          Offset(headCx + 31, by - 8),
          Offset(headCx + 24, by + 13),
          Offset(headCx - 24, by + 13),
        ]),
        beakFill,
      );
      sc.add('$prefix-nostril', ellipsePath(Offset(headCx - 8, by + 1), 3, 2.4), kAnimalInk,
          locked: true, stroke: 0);
    case 'owl':
      sc.add(
        '$prefix-beak',
        smoothClosedPathOf([
          Offset(headCx - 11, by - 12),
          Offset(headCx + 11, by - 12),
          Offset(headCx, by + 14),
        ]),
        beakFill,
        stroke: 4,
      );
    default:
      sc.add(
        '$prefix-beak',
        smoothClosedPathOf([
          Offset(headCx - 13, by - 10),
          Offset(headCx + 13, by - 10),
          Offset(headCx, by + 12),
        ]),
        beakFill,
        stroke: 4,
      );
  }

  if (feet != 'none') {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      final fx = bodyCx + sx * bodyRx * 0.40;
      if (feet == 'webbed') {
        sc.add(
          '$prefix-foot-$side',
          smoothClosedPathOf([
            Offset(fx - 16, 366),
            Offset(fx + 16, 366),
            Offset(fx + 14, 376),
            Offset(fx - 14, 376),
          ]),
          beakFill,
        );
      } else {
        sc.add('$prefix-foot-$side', ellipsePath(Offset(fx, 368), 14, 8), beakFill);
      }
    }
  }

  sc.cheeks(prefix, Offset(headCx, headCy + headR * 0.30), spaced: headR * 0.66,
      rx: 11, ry: 7);
}

/// A fish seen side-on: tail fin, dorsal fin, body, side fin, face.
void fish(
  AnimalScene sc, {
  required String prefix,
  required Color body,
  Color? finFill,
  double bodyCx = 196,
  double bodyCy = 222,
  double bodyRx = 78,
  double bodyRy = 54,
}) {
  sc.speciesFill = body;
  final fin = finFill ?? body;
  sc.add(
    '$prefix-tail-fin',
    smoothClosedPathOf([
      Offset(bodyCx + bodyRx * 0.80, bodyCy),
      Offset(bodyCx + bodyRx * 1.42, bodyCy - 46),
      Offset(bodyCx + bodyRx * 1.36, bodyCy),
      Offset(bodyCx + bodyRx * 1.42, bodyCy + 46),
    ]),
    fin,
  );
  sc.add(
    '$prefix-dorsal-fin',
    smoothClosedPathOf([
      Offset(bodyCx - bodyRx * 0.36, bodyCy - bodyRy * 0.86),
      Offset(bodyCx, bodyCy - bodyRy * 1.62),
      Offset(bodyCx + bodyRx * 0.42, bodyCy - bodyRy * 0.72),
    ]),
    fin,
  );
  sc.add('$prefix-body',
      ellipsePath(Offset(bodyCx, bodyCy), bodyRx, bodyRy), body);
  sc.add(
    '$prefix-belly',
    ellipsePath(Offset(bodyCx - 4, bodyCy + bodyRy * 0.34), bodyRx * 0.66, bodyRy * 0.42),
    kCream,
  );
  sc.add(
    '$prefix-side-fin',
    smoothClosedPathOf([
      Offset(bodyCx + bodyRx * 0.06, bodyCy + bodyRy * 0.10),
      Offset(bodyCx + bodyRx * 0.42, bodyCy + bodyRy * 0.66),
      Offset(bodyCx - bodyRx * 0.10, bodyCy + bodyRy * 0.58),
    ]),
    fin,
  );
  sc.detail(
    '$prefix-mouth',
    'M ${num2(bodyCx - bodyRx * 0.94)} ${num2(bodyCy + 4)} '
    'Q ${num2(bodyCx - bodyRx * 1.04)} ${num2(bodyCy + 12)} '
    '${num2(bodyCx - bodyRx * 0.90)} ${num2(bodyCy + 18)}',
    stroke: 4,
  );
  sc.add('$prefix-eye',
      ellipsePath(Offset(bodyCx - bodyRx * 0.52, bodyCy - bodyRy * 0.24), 15, 16), kEyeWhite);
  sc.add('$prefix-pupil',
      ellipsePath(Offset(bodyCx - bodyRx * 0.54, bodyCy - bodyRy * 0.22), 9, 10), kAnimalInk,
      locked: true, stroke: 0);
  sc.add('$prefix-eye-shine',
      ellipsePath(Offset(bodyCx - bodyRx * 0.50, bodyCy - bodyRy * 0.36), 3.2, 3.2),
      kEyeWhite, locked: true, stroke: 0);
  sc.detail(
    '$prefix-gills',
    'M ${num2(bodyCx - bodyRx * 0.28)} ${num2(bodyCy - 18)} '
    'Q ${num2(bodyCx - bodyRx * 0.18)} ${num2(bodyCy + 6)} '
    '${num2(bodyCx - bodyRx * 0.24)} ${num2(bodyCy + 26)}',
    stroke: 4,
  );
  for (var i = 0; i < 3; i++) {
    sc.add(
      '$prefix-scale-${i + 1}',
      ellipsePath(
          Offset(bodyCx + 6 + i * 26, bodyCy - 6 + (i % 2) * 22), 12, 8),
      fin,
      locked: true,
      stroke: 4,
    );
  }
}

/// A turtle from the side: flippers, shell with plates, then a long neck.
void turtle(
  AnimalScene sc, {
  required String prefix,
  required Color shell,
  required Color skin,
  double bodyCx = 200,
  double bodyCy = 272,
  double shellRx = 96,
  double shellRy = 66,
}) {
  sc.speciesFill = shell;
  for (final pair in const [('front', -18.0), ('back', 26.0)]) {
    for (final side in const ['left', 'right']) {
      final sx = side == 'left' ? -1.0 : 1.0;
      final sy = pair.$2;
      sc.add(
        '$prefix-flipper-${pair.$1}-$side',
        smoothClosedPathOf([
          Offset(bodyCx + sx * shellRx * 0.55, bodyCy + sy),
          Offset(bodyCx + sx * shellRx * 1.22, bodyCy + sy - 16),
          Offset(bodyCx + sx * shellRx * 1.26, bodyCy + sy + 22),
          Offset(bodyCx + sx * shellRx * 0.60, bodyCy + sy + 26),
        ]),
        skin,
      );
    }
  }
  sc.add(
    '$prefix-tail',
    smoothClosedPathOf([
      Offset(bodyCx + shellRx * 0.86, bodyCy + 26),
      Offset(bodyCx + shellRx * 1.12, bodyCy + 40),
      Offset(bodyCx + shellRx * 0.84, bodyCy + 46),
    ]),
    skin,
  );
  sc.add('$prefix-shell',
      ellipsePath(Offset(bodyCx, bodyCy), shellRx, shellRy), shell);
  sc.add('$prefix-shell-ring',
      ellipsePath(Offset(bodyCx, bodyCy + 2), shellRx * 0.72, shellRy * 0.70),
      const Color(0xFFFFF0C2));
  const plates = <(double, double, double)>[
    (-42, -14, 15),
    (6, -26, 16),
    (48, -6, 14),
    (-24, 22, 14),
    (28, 24, 15),
  ];
  for (var i = 0; i < plates.length; i++) {
    final p = plates[i];
    sc.add(
      '$prefix-shell-plate-${i + 1}',
      smoothClosedPathOf([
        Offset(bodyCx + p.$1, bodyCy + p.$2 - p.$3),
        Offset(bodyCx + p.$1 + p.$3, bodyCy + p.$2),
        Offset(bodyCx + p.$1, bodyCy + p.$2 + p.$3),
        Offset(bodyCx + p.$1 - p.$3, bodyCy + p.$2),
      ]),
      shell,
    );
  }
  sc.add(
    '$prefix-neck',
    taperPath([
      Offset(bodyCx, bodyCy - shellRy * 0.5),
      Offset(bodyCx, bodyCy - shellRy * 1.1),
      Offset(bodyCx + 4, bodyCy - shellRy * 1.5),
    ], const [46, 40, 34]),
    skin,
  );
  sc.add('$prefix-head',
      ellipsePath(Offset(bodyCx + 4, bodyCy - shellRy * 1.72), 40, 34), skin);
  for (final side in const ['left', 'right']) {
    final sx = side == 'left' ? -1.0 : 1.0;
    final ex = bodyCx + 4 + sx * 17;
    sc.add('$prefix-eye-$side',
        ellipsePath(Offset(ex, bodyCy - shellRy * 1.78), 11, 12), kEyeWhite);
    sc.add('$prefix-pupil-$side',
        ellipsePath(Offset(ex - sx * 1, bodyCy - shellRy * 1.76), 7, 7.5), kAnimalInk,
        locked: true, stroke: 0);
    sc.add('$prefix-eye-shine-$side',
        ellipsePath(Offset(ex - sx * 1 + 2.4, bodyCy - shellRy * 1.86), 2.6, 2.6), kEyeWhite,
        locked: true, stroke: 0);
  }
  sc.detail(
    '$prefix-mouth',
    'M ${num2(bodyCx - 8)} ${num2(bodyCy - shellRy * 1.62)} '
    'Q ${num2(bodyCx + 4)} ${num2(bodyCy - shellRy * 1.56)} '
    '${num2(bodyCx + 16)} ${num2(bodyCy - shellRy * 1.62)}',
    stroke: 4,
  );
  sc.add('$prefix-cheek-left',
      ellipsePath(Offset(bodyCx - 20, bodyCy - shellRy * 1.66), 9, 6), kCheekPink);
  sc.add('$prefix-cheek-right',
      ellipsePath(Offset(bodyCx + 28, bodyCy - shellRy * 1.66), 9, 6), kCheekPink);
}
