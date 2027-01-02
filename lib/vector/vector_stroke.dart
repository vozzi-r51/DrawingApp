import 'dart:ui';

/// A free brush stroke painted on top of the vector illustration.
///
/// Strokes live in the illustration's own viewBox coordinates, so they zoom,
/// pan and export together with the artwork. An eraser stroke only erases
/// other brush strokes — the vector art underneath is never damaged.
class VectorBrushStroke {
  VectorBrushStroke({
    required this.colour,
    required this.width,
    this.erase = false,
    List<Offset>? points,
  }) : points = points ?? <Offset>[];

  final Color colour;
  final double width;
  final bool erase;
  final List<Offset> points;

  VectorBrushStroke copy() => VectorBrushStroke(
        colour: colour,
        width: width,
        erase: erase,
        points: List<Offset>.from(points),
      );

  Map<String, dynamic> toJson() => {
        'c': colour.toARGB32(),
        'w': width,
        'e': erase,
        'p': [
          for (final p in points) ...[p.dx, p.dy]
        ],
      };

  static VectorBrushStroke fromJson(Map<String, dynamic> json) {
    final raw = (json['p'] as List<dynamic>? ?? const []).cast<num>();
    final points = <Offset>[];
    for (var i = 0; i + 1 < raw.length; i += 2) {
      points.add(Offset(raw[i].toDouble(), raw[i + 1].toDouble()));
    }
    return VectorBrushStroke(
      colour: Color((json['c'] as num?)?.toInt() ?? 0xFF000000),
      width: (json['w'] as num?)?.toDouble() ?? 6,
      erase: json['e'] == true,
      points: points,
    );
  }
}
