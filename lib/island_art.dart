import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'islands.dart';

/// Sea, sky and clouds behind the islands. Flat bands, no noise, so it stays
/// calm behind seven labels.
class SeaPainter extends CustomPainter {
  const SeaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFEAF7FF), Color(0xFFD6EEFF), Color(0xFFC3E4FB)],
        stops: [0.0, 0.62, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.66);
    for (final c in const [
      Offset(0.18, 0.06),
      Offset(0.66, 0.22),
      Offset(0.34, 0.54),
      Offset(0.82, 0.78),
      Offset(0.12, 0.90),
    ]) {
      final centre = Offset(c.dx * size.width, c.dy * size.height);
      canvas.drawOval(
          Rect.fromCenter(
              center: centre, width: size.width * 0.34, height: 30),
          cloud);
      canvas.drawOval(
          Rect.fromCenter(
              center: centre.translate(size.width * 0.09, -10),
              width: size.width * 0.22,
              height: 26),
          cloud);
    }

    final wave = Paint()
      ..color = const Color(0xFFA9D8F5).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final y in const [0.28, 0.50, 0.72, 0.93]) {
      final path = Path()..moveTo(0, y * size.height);
      for (var x = 0.0; x < size.width; x += 48) {
        path.relativeQuadraticBezierTo(24, 12, 48, 0);
      }
      canvas.drawPath(path, wave);
    }
  }

  @override
  bool shouldRepaint(SeaPainter oldDelegate) => false;
}

/// Draws one island's landmark silhouette in a 100×100 box, scaled to fit.
///
/// Every island has a different arrangement of primitives, so two islands are
/// never confusable at map size (bible §0). Muted islands paint in grey — the
/// shape still reads, the colour does not claim to be open.
class IslandLandmarkPainter extends CustomPainter {
  const IslandLandmarkPainter({
    required this.landmark,
    required this.accent,
    this.muted = false,
  });

  final IslandLandmark landmark;
  final Color accent;
  final bool muted;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    final fill = Paint()..color = muted ? const Color(0xFFB9B2A6) : accent;
    final deep = Paint()
      ..color = muted
          ? const Color(0xFF9A9387)
          : Color.lerp(accent, const Color(0xFF3A2B20), 0.35)!;
    final light = Paint()
      ..color = muted ? const Color(0xFFF0EDE7) : const Color(0xFFFFF6E9);
    final line = Paint()
      ..color = deep.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    switch (landmark) {
      case IslandLandmark.castle:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(20, 42, 18, 40), const Radius.circular(5)),
            fill);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(41, 30, 18, 52), const Radius.circular(5)),
            fill);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(62, 42, 18, 40), const Radius.circular(5)),
            fill);
        // Three flags, one per tower.
        for (final x in const [29.0, 50.0, 71.0]) {
          canvas.drawLine(Offset(x, 30), Offset(x, 22), line);
          canvas.drawPath(
              Path()
                ..moveTo(x, 22)
                ..lineTo(x + 9, 25)
                ..lineTo(x, 28)
                ..close(),
              light);
        }
        // The palette arch of the bridge.
        canvas.drawArc(
            const Rect.fromLTWH(14, 62, 72, 36), math.pi, math.pi, false, line);

      case IslandLandmark.owlTree:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(45, 48, 10, 34), const Radius.circular(4)),
            deep);
        canvas.drawCircle(const Offset(50, 36), 22, fill);
        canvas.drawCircle(const Offset(32, 44), 13, fill);
        canvas.drawCircle(const Offset(68, 44), 13, fill);
        // The owl-hole: a light circle with two eyes.
        canvas.drawCircle(const Offset(50, 38), 9, light);
        canvas.drawCircle(const Offset(46.5, 37), 1.8, deep);
        canvas.drawCircle(const Offset(53.5, 37), 1.8, deep);

      case IslandLandmark.greenhouse:
        final dome = Path()
          ..addArc(const Rect.fromLTWH(18, 34, 64, 64), math.pi, math.pi);
        canvas.drawPath(dome, fill);
        final glass = Path()
          ..addArc(const Rect.fromLTWH(24, 40, 52, 52), math.pi, math.pi);
        canvas.drawPath(glass, line);
        canvas.drawLine(const Offset(50, 40), const Offset(50, 66), line);
        canvas.drawLine(const Offset(30, 52), const Offset(70, 52), line);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(18, 64, 64, 8), const Radius.circular(3)),
            deep);
        // One sunflower inside the glass.
        canvas.drawCircle(const Offset(50, 58), 6, light);

      case IslandLandmark.cogs:
        _cog(canvas, const Offset(38, 48), 17, fill, deep);
        _cog(canvas, const Offset(67, 66), 12, deep, fill);
        final square = Path()
          ..addPolygon(const [
            Offset(64, 22),
            Offset(78, 28),
            Offset(72, 42),
            Offset(58, 36),
          ], true);
        canvas.drawPath(square, fill);
        canvas.drawCircle(const Offset(38, 48), 5, light);

      case IslandLandmark.bookHill:
        final hill = Path()
          ..moveTo(8, 78)
          ..quadraticBezierTo(50, 44, 92, 78)
          ..close();
        canvas.drawPath(hill, deep);
        // Two pages open on the hilltop.
        final left = Path()
          ..moveTo(50, 52)
          ..quadraticBezierTo(34, 44, 22, 52)
          ..quadraticBezierTo(34, 58, 50, 55)
          ..close();
        final right = Path()
          ..moveTo(50, 52)
          ..quadraticBezierTo(66, 44, 78, 52)
          ..quadraticBezierTo(66, 58, 50, 55)
          ..close();
        canvas.drawPath(left, light);
        canvas.drawPath(right, light);
        canvas.drawLine(const Offset(50, 48), const Offset(50, 56), line);

      case IslandLandmark.rocket:
        // A leaning rocket with a ring around the rock it passes.
        canvas.save();
        canvas.translate(50, 50);
        canvas.rotate(-0.28);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(-9, -26, 18, 40), const Radius.circular(9)),
            fill);
        canvas.drawPath(
            Path()
              ..moveTo(-9, -14)
              ..lineTo(-19, 6)
              ..lineTo(-9, 2)
              ..close(),
            deep);
        canvas.drawPath(
            Path()
              ..moveTo(9, -14)
              ..lineTo(19, 6)
              ..lineTo(9, 2)
              ..close(),
            deep);
        canvas.drawCircle(const Offset(0, -20), 4, light);
        canvas.restore();
        canvas.save();
        canvas.translate(66, 70);
        canvas.rotate(0.3);
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 42, height: 12), line);
        canvas.restore();
        canvas.drawCircle(const Offset(66, 70), 7, light);

      case IslandLandmark.workshop:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(24, 48, 52, 32), const Radius.circular(4)),
            fill);
        canvas.drawPath(
            Path()
              ..moveTo(18, 50)
              ..lineTo(50, 30)
              ..lineTo(82, 50)
              ..close(),
            deep);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(68, 22, 8, 14), const Radius.circular(2)),
            deep);
        // A windmill of pencils.
        for (var i = 0; i < 4; i++) {
          final angle = i * math.pi / 2;
          canvas.drawLine(
            const Offset(50, 50),
            Offset(50 + 16 * math.cos(angle), 50 + 16 * math.sin(angle)),
            line,
          );
        }
        canvas.drawCircle(const Offset(50, 50), 4, light);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(44, 64, 12, 16), const Radius.circular(2)),
            light);
    }

    canvas.restore();
  }

  /// One gear: a wheel plus eight teeth.
  void _cog(Canvas canvas, Offset centre, double radius, Paint body, Paint edge) {
    canvas.drawCircle(centre, radius, body);
    final tooth = Paint()..color = body.color;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final rect = Rect.fromCenter(
        center: Offset(centre.dx + math.cos(angle) * radius,
            centre.dy + math.sin(angle) * radius),
        width: 7,
        height: 7,
      );
      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate(angle);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: 8, height: 7),
              const Radius.circular(1.4)),
          tooth);
      canvas.restore();
    }
    canvas.drawCircle(
        centre,
        radius * 0.55,
        Paint()
          ..color = edge.color.withValues(alpha: 0.35));
  }

  @override
  bool shouldRepaint(IslandLandmarkPainter oldDelegate) =>
      oldDelegate.landmark != landmark ||
      oldDelegate.accent != accent ||
      oldDelegate.muted != muted;
}
