import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'vector_art.dart';
import 'vector_stroke.dart';

/// Paints a whole illustration: authored fills, the child's fills, one
/// consistent ink outline, then any brush strokes on their own layer so the
/// eraser can only ever rub out brush paint.
///
/// Everything is drawn from real vector paths — no bitmaps, no assets — so a
/// page stays crisp at any zoom and costs almost nothing in the APK.
class VectorArtPainter extends CustomPainter {
  VectorArtPainter({
    required this.art,
    required this.fills,
    required this.strokes,
    required this.revision,
    this.showOutlines = true,
  });

  final VectorArt art;
  final Map<String, Color> fills;
  final List<VectorBrushStroke> strokes;

  /// Bumped by the controller on every change; cheap and reliable repainting.
  final int revision;

  final bool showOutlines;

  /// The scale that fits [art.viewBox] into [size], and the offset that
  /// centres it. Shared with the gesture layer so a tap and its region agree
  /// exactly.
  static ({double scale, Offset offset}) fit(VectorArt art, Size size) {
    final scale = math.min(
      size.width / art.viewBox.width,
      size.height / art.viewBox.height,
    );
    final offset = Offset(
      (size.width - art.viewBox.width * scale) / 2,
      (size.height - art.viewBox.height * scale) / 2,
    );
    return (scale: scale, offset: offset);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final transform = fit(art, size);
    canvas.save();
    canvas.translate(transform.offset.dx, transform.offset.dy);
    canvas.scale(transform.scale);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final region in art.regions) {
      final colour = fills[region.id] ?? region.defaultFill;
      if (colour.a == 0) continue;
      fillPaint.color = colour;
      canvas.drawPath(region.path, fillPaint);
    }

    if (showOutlines) {
      final inkPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = kVectorInk;
      for (final region in art.regions) {
        if (region.strokeWidth <= 0) continue;
        inkPaint.strokeWidth = region.strokeWidth;
        canvas.drawPath(region.path, inkPaint);
      }
    }

    if (strokes.isNotEmpty) {
      // A separate layer means BlendMode.clear (the eraser) can only rub out
      // brush paint, never the illustration underneath.
      canvas.saveLayer(
        Offset.zero & art.viewBox,
        Paint(),
      );
      for (final stroke in strokes) {
        if (stroke.points.isEmpty) continue;
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..strokeWidth = stroke.width;
        if (stroke.erase) {
          paint.blendMode = BlendMode.clear;
        } else {
          paint.color = stroke.colour;
        }
        if (stroke.points.length == 1) {
          canvas.drawCircle(
            stroke.points.first,
            stroke.width / 2,
            paint..style = PaintingStyle.fill,
          );
          continue;
        }
        final path = Path()
          ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
        for (final point in stroke.points.skip(1)) {
          path.lineTo(point.dx, point.dy);
        }
        canvas.drawPath(path, paint);
      }
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant VectorArtPainter oldDelegate) =>
      oldDelegate.revision != revision ||
      oldDelegate.art != art ||
      oldDelegate.showOutlines != showOutlines;
}

/// Rasterises the illustration exactly as painted (used by "Export" and by
/// the rendering-quality tests).
Future<List<int>> renderVectorArtPng(
  VectorArt art, {
  Map<String, Color> fills = const {},
  List<VectorBrushStroke> strokes = const [],
  double pixelSize = 900,
}) async {
  final size = Size(pixelSize, pixelSize * art.viewBox.height / art.viewBox.width);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Offset.zero & size);
  canvas.drawRect(
    Offset.zero & size,
    Paint()..color = const Color(0xFFFFFFFF),
  );
  final painter = VectorArtPainter(
    art: art,
    fills: Map<String, Color>.from(fills),
    strokes: strokes,
    revision: 0,
  );
  painter.paint(canvas, size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.round(), size.height.round());
  picture.dispose();
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data?.buffer.asUint8List() ?? <int>[];
}
