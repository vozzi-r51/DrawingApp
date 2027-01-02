import 'dart:ui';

import 'svg_parser.dart';
import 'svg_path.dart';

/// The ink used by the whole engine: one near-black colour with a soft edge,
/// never pure black, so illustrations feel warm on a child's screen.
const Color kVectorInk = Color(0xFF2B2B33);

/// The palette the vector colouring screen offers. Bright, child-safe, and
/// all 12 read clearly against the white paper and against each other.
const List<Color> kVectorPalette = [
  Color(0xFFFF6F91), // rose
  Color(0xFFFF9F1C), // orange
  Color(0xFFFFD166), // mango
  Color(0xFF9BE564), // leaf
  Color(0xFF38B000), // grass
  Color(0xFF4CC9F0), // sky
  Color(0xFF3A86FF), // water
  Color(0xFF9B5DE5), // grape
  Color(0xFFF15BB5), // bubblegum
  Color(0xFFC9C2E4), // elephant grey
  Color(0xFFFFF6E0), // ivory
  Color(0xFF2B2B33), // ink
];

/// One closed, individually colourable area of an illustration.
class VectorRegion {
  const VectorRegion({
    required this.id,
    required this.path,
    required this.defaultFill,
    required this.strokeWidth,
    required this.colourable,
    required this.closed,
    required this.subpaths,
    required this.hasCurves,
    required this.bounds,
    this.locked = false,
  });

  /// Stable, human-readable, kebab-case. Saved artwork is keyed by this, so
  /// it must never change once shipped.
  final String id;

  final Path path;

  /// The authored colour, shown until the child fills the region.
  final Color defaultFill;

  final double strokeWidth;

  /// False for printed details (pupils, shines, rays, toes): they stay as
  /// authored and taps slide off them onto the shape behind.
  final bool colourable;

  final bool closed;
  final int subpaths;
  final bool hasCurves;
  final Rect bounds;

  /// A printed detail authored with `data-locked="true"`.
  final bool locked;

  /// Exact vector hit-testing — no rasterising, no tolerance guesswork.
  bool contains(Offset point) => path.contains(point);

  double get area => bounds.width * bounds.height;
}

/// A finished, ready-to-paint vector illustration.
class VectorArt {
  VectorArt({
    required this.id,
    required this.titleEn,
    required this.titleUr,
    required this.viewBox,
    required this.regions,
    this.palette = kVectorPalette,
  });

  final String id;
  final String titleEn;
  final String titleUr;

  /// Authored coordinate space, e.g. 400 x 400.
  final Size viewBox;

  /// Paint order, back to front.
  final List<VectorRegion> regions;

  final List<Color> palette;

  String title(bool urdu) => urdu ? titleUr : titleEn;

  Iterable<VectorRegion> get colourableRegions =>
      regions.where((r) => r.colourable);

  Set<String> get regionIds => regions.map((r) => r.id).toSet();

  /// The topmost colourable region under [point] (viewBox coordinates), or
  /// null when the tap lands on a printed detail or outside the page.
  VectorRegion? regionAt(Offset point) {
    for (var i = regions.length - 1; i >= 0; i--) {
      final region = regions[i];
      if (!region.colourable) continue;
      if (region.contains(point)) return region;
    }
    return null;
  }

  /// A point where [region] is actually visible: inside it *and* the topmost
  /// region there. Used by the tests and validation to prove nothing is
  /// buried completely under a later shape.
  Offset? visiblePointOf(VectorRegion region, {int steps = 32}) {
    final bounds = region.bounds;
    if (bounds.isEmpty) return null;
    for (var iy = 1; iy < steps; iy++) {
      for (var ix = 1; ix < steps; ix++) {
        final p = Offset(
          bounds.left + bounds.width * ix / steps,
          bounds.top + bounds.height * iy / steps,
        );
        if (region.contains(p) && regionAt(p)?.id == region.id) return p;
      }
    }
    return null;
  }

  /// Builds an illustration from SVG. Throws [SvgParseException] when the
  /// source is not usable (missing ids, missing geometry, bad colours).
  factory VectorArt.fromSvg({
    required String id,
    required String titleEn,
    required String titleUr,
    required String svg,
    List<Color> palette = kVectorPalette,
  }) {
    final parsed = parseSvg(svg);
    final regions = <VectorRegion>[];
    for (final raw in parsed.regions) {
      final data = parseSvgPathData(raw.d);
      final fill = raw.fill;
      regions.add(
        VectorRegion(
          id: raw.id,
          path: data.path,
          defaultFill: fill ?? const Color(0x00000000),
          strokeWidth: raw.strokeWidth,
          // A region is colourable only when it is a closed area with a real
          // fill and is not a printed detail: open stroke-only shapes and
          // locked details stay exactly as authored.
          colourable: fill != null && data.closed && !raw.locked,
          closed: data.closed,
          subpaths: data.subpaths,
          hasCurves: data.hasCurves,
          bounds: data.path.getBounds(),
          locked: raw.locked,
        ),
      );
    }
    return VectorArt(
      id: id,
      titleEn: titleEn,
      titleUr: titleUr,
      viewBox: Size(parsed.width, parsed.height),
      regions: regions,
      palette: palette,
    );
  }
}

/// Finds a point that really is inside [region], by scanning a grid inside its
/// bounds. Used by the validation suite and by tests: it proves every region
/// can actually be reached by a child's finger.
Offset? interiorPointOf(VectorRegion region, {int steps = 24}) {
  final bounds = region.bounds;
  if (bounds.isEmpty) return null;
  for (var iy = 1; iy < steps; iy++) {
    for (var ix = 1; ix < steps; ix++) {
      final p = Offset(
        bounds.left + bounds.width * ix / steps,
        bounds.top + bounds.height * iy / steps,
      );
      if (region.contains(p)) return p;
    }
  }
  return null;
}
