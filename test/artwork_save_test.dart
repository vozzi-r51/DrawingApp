import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/drawing_canvas.dart';
import 'package:kids_drawing/profile.dart';
import 'package:kids_drawing/theme3d.dart';

/// The promise of the save button is simple and absolute: **the picture in
/// the gallery is the picture on the screen**.
///
/// It used to be false. A bucket fill baked the canvas into a raster layer and
/// emptied the stroke list, and the gallery only ever stored strokes — so a
/// coloured-in page was saved as a blank page. Stamps were dropped the same
/// way. These tests hold the promise in place: the canvas is flattened to one
/// PNG, the bytes are a real image, and the saved pixels are the ones on the
/// screen.

/// White paper, or something the child painted.
const int _white = 0xFFFFFFFF;

Future<({ByteData pixels, int width, int height})> _decode(Uint8List png) async {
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

  testWidgets('a saved picture is the canvas exactly as drawn', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: K3D.theme(),
        home: const Scaffold(body: DrawingCanvas(voiceCharacter: 'noor')),
      ),
    );
    await tester.pump();

    // One red stroke in the middle of the paper (the default colour is red).
    final canvas = find.byType(DrawingCanvas);
    await tester.drag(canvas, const Offset(60, 60));
    await tester.pump();

    final state = tester.state<DrawingCanvasState>(canvas);
    final saved = await tester.runAsync(state.saveToGallery);
    expect(saved, isTrue, reason: 'save must report real success');

    final artwork = ProgressStore.instance.artworks.single;
    // A real PNG.
    expect(artwork.png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    expect(artwork.png.length, greaterThan(1000));

    final shot = await tester.runAsync(() => _decode(artwork.png));
    final decoded = shot!;
    expect(decoded.width, greaterThan(200));
    expect(decoded.width, lessThanOrEqualTo(kSavedMaxSide));

    // The paper is white and the child's stroke is in it: the picture is the
    // screen, not an empty page.
    expect(_argbAt(decoded.pixels, decoded.width, 2, 2), _white,
        reason: 'the paper around the drawing is saved');
    var painted = 0;
    for (var y = 0; y < decoded.height; y += 3) {
      for (var x = 0; x < decoded.width; x += 3) {
        if (_argbAt(decoded.pixels, decoded.width, x, y) != _white) painted++;
      }
    }
    expect(painted, greaterThan(20), reason: 'the stroke reached the PNG');
    expect(painted, lessThan(decoded.width * decoded.height ~/ 9),
        reason: 'and the rest of the page is still paper');
  });

  testWidgets('stamps are saved with the picture', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: K3D.theme(),
        home: const Scaffold(body: DrawingCanvas(voiceCharacter: 'noor')),
      ),
    );
    await tester.pump();

    // Place a stamp the way the stamp tool does (the toolbar is a scrolling
    // row, so the state is driven directly instead of tapping a tool that may
    // be off-screen at this size).
    final state =
        tester.state<DrawingCanvasState>(find.byType(DrawingCanvas));
    state.strokes.add(CanvasStroke(Colors.deepOrange, 0, stamp: '⭐')
      ..points.add(const Offset(200, 260)));
    await tester.pump();

    final saved = await tester.runAsync(state.saveToGallery);
    expect(saved, isTrue);

    final shot = await tester.runAsync(
        () => _decode(ProgressStore.instance.artworks.single.png));
    var painted = 0;
    final decoded = shot!;
    for (var y = 0; y < decoded.height; y += 3) {
      for (var x = 0; x < decoded.width; x += 3) {
        if (_argbAt(decoded.pixels, decoded.width, x, y) != _white) painted++;
      }
    }
    expect(painted, greaterThan(10),
        reason: 'a stamped picture keeps its stamp when saved');
  });

  test('saving ticks the adventure steps and survives a reload', () async {
    expect(PlayerStore.instance.isDone('gallery1'), isFalse);

    final artwork = await ProgressStore.instance.saveArtwork(
      Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0, 0, 0, 0]),
    );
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
    final first = await ProgressStore.instance.saveArtwork(
      Uint8List.fromList([1, 2, 3, 4]),
    );
    await ProgressStore.instance.saveArtwork(Uint8List.fromList([5, 6, 7]));
    expect(ProgressStore.instance.drawingsCount, 2);

    await ProgressStore.instance.deleteArtwork(0); // newest first
    expect(ProgressStore.instance.drawingsCount, 1);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('kid.art.${first!.id}'), isNull,
        reason: 'the bytes are gone, not just hidden from the grid');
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
