import 'dart:ui';

/// Thrown for SVG that the engine cannot turn into safe, colourable artwork.
/// Every message says what is wrong and which element it came from, so a
/// mis-authored illustration fails a test instead of shipping broken.
class SvgParseException implements Exception {
  SvgParseException(this.message);
  final String message;
  @override
  String toString() => 'SvgParseException: $message';
}

/// One `<path>` of an illustration, exactly as authored.
class ParsedSvgRegion {
  const ParsedSvgRegion({
    required this.id,
    required this.d,
    required this.fill,
    required this.strokeWidth,
    this.locked = false,
  });

  final String id;
  final String d;

  /// Null for `fill="none"` (printed details such as rays and strings).
  final Color? fill;

  final double strokeWidth;

  /// `data-locked="true"` — a printed detail (pupil, shine, ray, toe) that a
  /// tap must slide off, whatever its fill.
  final bool locked;
}

/// The parsed illustration: an authored coordinate space plus its paths in
/// paint order.
class ParsedSvg {
  const ParsedSvg({
    required this.width,
    required this.height,
    required this.regions,
  });

  final double width;
  final double height;
  final List<ParsedSvgRegion> regions;
}

final RegExp _svgTag = RegExp(r'<svg\b([^>]*)>', caseSensitive: false);
final RegExp _pathTag = RegExp(r'<path\b([^>]*)/?>', caseSensitive: false);
final RegExp _attribute = RegExp(r'([a-zA-Z_:][-a-zA-Z0-9_:.]*)="([^"]*)"');

Map<String, String> _attributesOf(String tagBody) {
  final out = <String, String>{};
  for (final m in _attribute.allMatches(tagBody)) {
    out[m.group(1)!.toLowerCase()] = m.group(2)!;
  }
  return out;
}

/// Parses hex colours (`#RGB`, `#RRGGBB`, `#AARRGGBB`) plus `none`, `white`
/// and `black`. Anything else is a hard error: a typo in an illustration must
/// never silently produce an unpaintable region.
Color? parseSvgColour(String raw, {required String where}) {
  final value = raw.trim().toLowerCase();
  if (value.isEmpty || value == 'none' || value == 'transparent') return null;
  if (value == 'white') return const Color(0xFFFFFFFF);
  if (value == 'black') return const Color(0xFF000000);
  if (!value.startsWith('#')) {
    throw SvgParseException('$where: unsupported colour "$raw"');
  }
  var hex = value.substring(1);
  if (hex.length == 3) {
    hex = hex.split('').map((c) => '$c$c').join();
  }
  if (hex.length == 6) hex = 'ff$hex';
  if (hex.length != 8) {
    throw SvgParseException('$where: cannot read colour "$raw"');
  }
  final parsed = int.tryParse(hex, radix: 16);
  if (parsed == null) {
    throw SvgParseException('$where: cannot read colour "$raw"');
  }
  // #RRGGBBAA is what SVG authors write; Flutter wants 0xAARRGGBB.
  if (value.length == 9) {
    final rgb = (parsed >> 8) & 0xFFFFFF;
    final alpha = parsed & 0xFF;
    return Color((alpha << 24) | rgb);
  }
  return Color(parsed);
}

/// Parses the SVG subset the Vector Art Engine authors: an `<svg>` with a
/// `viewBox` (or width/height) and a flat list of `<path>` elements that each
/// carry a stable `id`. Groups, gradients, filters, text and external
/// references are intentionally not supported — the engine's whole point is
/// artwork that is fully understood, fully testable and fully offline.
ParsedSvg parseSvg(String source) {
  final svgTag = _svgTag.firstMatch(source);
  if (svgTag == null) {
    throw SvgParseException('no <svg> element found');
  }
  if (source.contains('<image') ||
      source.contains('xlink:href') ||
      source.contains('href=')) {
    throw SvgParseException(
      'external references and embedded images are not allowed: vector art '
      'must stay self-contained and offline',
    );
  }

  final svgAttributes = _attributesOf(svgTag.group(1)!);
  var width = 0.0;
  var height = 0.0;
  final viewBox = svgAttributes['viewbox'];
  if (viewBox != null) {
    final parts = viewBox
        .trim()
        .split(RegExp(r'[\s,]+'))
        .map(double.tryParse)
        .toList();
    if (parts.length != 4 || parts.any((p) => p == null)) {
      throw SvgParseException('cannot read viewBox="$viewBox"');
    }
    width = parts[2]!;
    height = parts[3]!;
  } else {
    width = double.tryParse(svgAttributes['width'] ?? '') ?? 0;
    height = double.tryParse(svgAttributes['height'] ?? '') ?? 0;
  }
  if (width <= 0 || height <= 0) {
    throw SvgParseException('illustration needs a viewBox or width/height');
  }

  final regions = <ParsedSvgRegion>[];
  final seen = <String>{};
  for (final match in _pathTag.allMatches(source)) {
    final attributes = _attributesOf(match.group(1)!);
    final id = attributes['id']?.trim() ?? '';
    if (id.isEmpty) {
      throw SvgParseException('every <path> needs a stable id');
    }
    if (!seen.add(id)) {
      throw SvgParseException('duplicate region id "$id"');
    }
    final d = attributes['d'];
    if (d == null || d.trim().isEmpty) {
      throw SvgParseException('region "$id" has no path data');
    }
    final strokeWidth =
        double.tryParse(attributes['stroke-width'] ?? '') ?? 0.0;
    if (strokeWidth < 0 || strokeWidth > 24) {
      throw SvgParseException('region "$id" has an unusable stroke width');
    }
    regions.add(
      ParsedSvgRegion(
        id: id,
        d: d,
        fill: parseSvgColour(attributes['fill'] ?? 'none',
            where: 'region "$id"'),
        strokeWidth: strokeWidth,
        locked: (attributes['data-locked'] ?? '').toLowerCase() == 'true',
      ),
    );
  }
  if (regions.isEmpty) {
    throw SvgParseException('illustration has no <path> regions');
  }

  return ParsedSvg(width: width, height: height, regions: regions);
}
