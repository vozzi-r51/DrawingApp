import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui' show Color, Offset;

import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/vector/vector_art.dart';
import 'package:kids_drawing/vector/vector_gallery.dart';
import 'package:kids_drawing/vector/vector_painter.dart';
import 'package:kids_drawing/vector/vector_stroke.dart';

/// Reads one pixel from a raw-RGBA byte buffer as 0xAARRGGBB.
int _argbAt(ByteData data, int width, int x, int y) {
  final offset = (y * width + x) * 4;
  final r = data.getUint8(offset);
  final g = data.getUint8(offset + 1);
  final b = data.getUint8(offset + 2);
  final a = data.getUint8(offset + 3);
  return (a << 24) | (r << 16) | (g << 8) | b;
}

Future<({ByteData pixels, int width, int height})> _render({
  Map<String, Color> fills = const {},
  List<VectorBrushStroke> strokes = const [],
}) async {
  final png = await renderVectorArtPng(
    babyElephantArt,
    fills: fills,
    strokes: strokes,
    pixelSize: 400,
  );
  expect(png, isNotEmpty);
  // A real PNG: signature 89 50 4E 47.
  expect(png[0], 0x89);
  expect(png[1], 0x50);
  expect(png[2], 0x4E);
  expect(png[3], 0x47);

  final codec = await ui.instantiateImageCodec(Uint8List.fromList(png));
  final frame = await codec.getNextFrame();
  final image = frame.image;
  expect(image.width, 400);
  expect(image.height, 400);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  return (pixels: data!, width: 400, height: 400);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the page renders its authored colours', () async {
    final art = babyElephantArt;
    final shot = await _render();
    final head = art.regions.firstWhere((r) => r.id == 'head');
    final sky = art.regions.firstWhere((r) => r.id == 'sky');

    expect(_argbAt(shot.pixels, 400, 196, 150), head.defaultFill.toARGB32());
    expect(_argbAt(shot.pixels, 400, 30, 30), sky.defaultFill.toARGB32());
  });

  test('filling one region changes only that region', () async {
    final plain = await _render();
    final painted = await _render(fills: {'head': const Color(0xFFFF0000)});

    expect(_argbAt(painted.pixels, 400, 196, 150), 0xFFFF0000);
    // The balloon right next door is untouched…
    expect(
      _argbAt(painted.pixels, 400, 338, 110),
      _argbAt(plain.pixels, 400, 338, 110),
    );
    // …and so is the printed pupil on the head we just coloured.
    expect(_argbAt(painted.pixels, 400, 169, 180), kVectorInk.toARGB32());
  });

  test('outlines stay dark and readable at region edges', () async {
    final shot = await _render();
    var foundInk = false;
    for (var y = 100; y < 150; y++) {
      if (_argbAt(shot.pixels, 400, 196, y) == kVectorInk.toARGB32()) {
        foundInk = true;
        break;
      }
    }
    expect(foundInk, isTrue, reason: 'no outline above the head');
  });

  test('the head is one big child-sized area, not a mosaic', () async {
    final shot = await _render();
    final headColour = babyElephantArt.regions
        .firstWhere((r) => r.id == 'head')
        .defaultFill
        .toARGB32();
    var count = 0;
    for (var y = 0; y < 400; y++) {
      for (var x = 0; x < 400; x++) {
        if (_argbAt(shot.pixels, 400, x, y) == headColour) count++;
      }
    }
    expect(count, greaterThan(8000));
  });

  test('brush strokes paint on top of the artwork', () async {
    final stroke = VectorBrushStroke(colour: const Color(0xFF0000FF), width: 12)
      ..points.addAll(const [Offset(40, 40), Offset(120, 40)]);
    final shot = await _render(strokes: [stroke]);
    expect(_argbAt(shot.pixels, 400, 80, 40), 0xFF0000FF);
  });

  test('an eraser stroke lifts brush paint but never the artwork', () async {
    // Both the stroke and the eraser live in the empty sky band at the top of
    // the page, well clear of the sun, clouds and outlines.
    final stroke = VectorBrushStroke(colour: const Color(0xFF0000FF), width: 12)
      ..points.addAll(const [Offset(150, 20), Offset(300, 20)]);
    final eraser = VectorBrushStroke(
      colour: const Color(0x00000000),
      width: 22,
      erase: true,
    )..points.addAll(const [Offset(200, 10), Offset(200, 30)]);
    final shot = await _render(strokes: [stroke, eraser]);

    // Under the eraser the sky is back…
    final sky = babyElephantArt.regions
        .firstWhere((r) => r.id == 'sky')
        .defaultFill
        .toARGB32();
    expect(_argbAt(shot.pixels, 400, 200, 20), sky);
    // …while the brush stroke further along is still blue.
    expect(_argbAt(shot.pixels, 400, 260, 20), 0xFF0000FF);
  });
}
