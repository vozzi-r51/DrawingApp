import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/drawing_canvas.dart';
import 'package:kids_drawing/profile.dart';
import 'package:kids_drawing/theme3d.dart';

/// The promise of the save button is simple and absolute: **the picture in the
/// gallery is the picture on the screen**.
///
/// It used to be false. A bucket fill baked the canvas into a raster layer and
/// then emptied the stroke list, and the gallery only ever stored strokes — so
/// a coloured-in page was saved as a blank page. Stamps were filtered out of
/// the saved payload as well. These tests hold the promise in place: the
/// canvas is flattened to one PNG, the bytes are a real image, a known stroke
/// lands on the known pixel, and stamps are no longer dropped.

const int _white = 0xFFFFFFFF;
const Color _red = Color(0xFFE53935);

Future<({ByteData pixels, int width, int height})> _decode(
    Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final frame = await codec.getNextFrame();
  final image = frame.image;
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final shot = (pixels: data!, width: image.width, height: image.height);
  image.dispose();
  return shot;
}

int _argbAt(ByteData data, int width, int x, int y) {
  final offset = (y * width + x) * 4;
  final r = data.getUint8(offset);
  final g = data.getUint8(offset + 1);
  final b = data.getUint8(offset + 2);
  final a = data.getUint8(offset + 3);
  return (a << 24) | (r << 16) | (g << 8) | b;
}

Future<DrawingCanvasState> _openCanvas(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(500, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: K3D.theme(),
      home: const Scaffold(body: DrawingCanvas(voiceCharacter: 'noor')),
    ),
  );
  await tester.pump();
  return tester.state<DrawingCanvasState>(find.byType(DrawingCanvas));
}

/// The picture as the child drew it: one thick diagonal line across the page.
void _paintKnownStroke(DrawingCanvasState state) {
  final size = state.canvasSize;
  state.strokes.add(CanvasStroke(_red, 40)
    ..points.add(Offset(size.width * 0.2, size.height * 0.2))
    ..points.add(Offset(size.width * 0.8, size.height * 0.8)));
}

void main() {
  setUp(() async {
    // A clean device: fresh mock storage AND fresh store state, so one test
    // can never see another test's pictures.
    SharedPreferences.setMockInitialValues({});
    ProgressStore.instance.artworks.clear();
    ProgressStore.instance.gallery.clear();
    PlayerStore.instance.completed.clear();
    await ProgressStore.instance.load();
    await PlayerStore.instance.load();
  });

  testWidgets('the saved picture is the canvas exactly as drawn',
      (tester) async {
    final state = await _openCanvas(tester);
    _paintKnownStroke(state);
    await tester.pump();

    final size = state.canvasSize;
    expect(size.width, greaterThan(100));
    expect(size.height, greaterThan(100));

    final saved = await tester.runAsync(state.saveToGallery);
    final stored = ProgressStore.instance.artworks;
    expect(saved, isTrue,
        reason: 'save must report real success — strokes=${state.strokes.length} '
            'size=$size stored=${stored.length}');

    final artwork = stored.single;
    // A real PNG.
    expect(artwork.png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    expect(artwork.png.length, greaterThan(500));

    final decoded = (await tester.runAsync(() => _decode(artwork.png)))!;
    expect(decoded.width, greaterThan(100));
    expect(decoded.width, lessThanOrEqualTo(kSavedMaxSide.toInt()));

    // The paper is still paper...
    expect(_argbAt(decoded.pixels, decoded.width, 2, 2), _white,
        reason: 'the page around the drawing is saved as white paper');

    // ...and the stroke is exactly where the child put it.
    final scale = decoded.width / size.width;
    final mid = Offset(size.width * 0.5, size.height * 0.5);
    final pixel = _argbAt(decoded.pixels, decoded.width,
        (mid.dx * scale).round(), (mid.dy * scale).round());
    final r = (pixel >> 16) & 0xFF;
    final g = (pixel >> 8) & 0xFF;
    final b = pixel & 0xFF;
    expect(r, greaterThan(180),
        reason: 'the red stroke must be in the PNG at '
            '${(mid.dx * scale).round()},${(mid.dy * scale).round()} — '
            'got ${pixel.toRadixString(16)} '
            '(image ${decoded.width}x${decoded.height}, scale $scale)');
    expect(g, lessThan(120));
    expect(b, lessThan(120));

  });

  testWidgets('a picture with a stamp saves instead of dropping the stamp',
      (tester) async {
    final state = await _openCanvas(tester);
    // Exactly what the stamp tool produces: a stroke carrying a stamp and no
    // brush width. Older builds filtered these out of the saved art.
    state.strokes.add(CanvasStroke(_red, 0, stamp: '⭐')
      ..points.add(const Offset(200, 260)));
    await tester.pump();

    final saved = await tester.runAsync(state.saveToGallery);
    expect(saved, isTrue,
        reason: 'stamps are part of the picture, not something to filter');
    expect(ProgressStore.instance.drawingsCount, 1);
    expect(ProgressStore.instance.artworks.single.png.sublist(0, 4),
        [0x89, 0x50, 0x4E, 0x47]);
  });

  testWidgets('an empty page still saves the page it shows', (tester) async {
    final state = await _openCanvas(tester);
    final saved = await tester.runAsync(state.saveToGallery);
    expect(saved, isTrue);
    final decoded = (await tester.runAsync(
        () => _decode(ProgressStore.instance.artworks.single.png)))!;
    expect(_argbAt(decoded.pixels, decoded.width, 2, 2), _white);
  });

  test('saving ticks the adventure steps and survives a reload', () async {
    expect(PlayerStore.instance.isDone('gallery1'), isFalse);

    final artwork = await ProgressStore.instance
        .saveArtwork(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0, 0]));
    expect(artwork, isNotNull);
    expect(ProgressStore.instance.drawingsCount, 1);
    expect(PlayerStore.instance.isDone('draw1'), isTrue);
    expect(PlayerStore.instance.isDone('gallery1'), isTrue);

    // A fresh launch reads the index and the picture back.
    ProgressStore.instance.artworks.clear();
    await ProgressStore.instance.load();
    expect(ProgressStore.instance.artworks, hasLength(1));
    expect(ProgressStore.instance.artworks.single.png.sublist(0, 4),
        [0x89, 0x50, 0x4E, 0x47]);
  });

  test('deleting a picture removes its bytes as well as the index entry',
      () async {
    final first = await ProgressStore.instance
        .saveArtwork(Uint8List.fromList([1, 2, 3, 4]));
    final second = await ProgressStore.instance
        .saveArtwork(Uint8List.fromList([5, 6, 7]));
    expect(ProgressStore.instance.drawingsCount, 2);

    // Newest is first.
    expect(ProgressStore.instance.artworks.first.id, second!.id);
    await ProgressStore.instance.deleteArtwork(1); // the older picture

    expect(ProgressStore.instance.drawingsCount, 1);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('kid.art.${first!.id}'), isNull,
        reason: 'the bytes are gone, not just hidden from the grid');
    expect(prefs.getString('kid.art.${second.id}'), isNotNull,
        reason: 'the other picture is untouched');
  });

  test('pictures saved by older builds still count and still show', () async {
    ProgressStore.instance.gallery.add([
      {
        'c': 0xFFE53935,
        'w': 10.0,
        'p': [10.0, 10.0, 200.0, 200.0],
      },
    ]);
    expect(ProgressStore.instance.drawingsCount, 1,
        reason: 'a child never loses art saved before this change');
  });
}
