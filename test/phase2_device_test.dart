import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/art_files.dart';
import 'package:kids_drawing/audio_service.dart';
import 'package:kids_drawing/canvas_fill.dart';
import 'package:kids_drawing/drawing_canvas.dart';
import 'package:kids_drawing/vector/vector_art_state.dart';
import 'package:kids_drawing/vector/vector_colour_screen.dart';
import 'package:kids_drawing/vector/vector_gallery.dart';
import 'package:kids_drawing/vector/vector_store.dart';

/// Phase 2 — device and data work.
///
/// Two of these groups reproduce real defects in today's code:
/// * a bucket fill cannot be undone (undo only pops the last brush stroke),
/// * vector colouring is lost the moment the page is left, because it is only
///   written when the child taps Save.
///
/// The rest of Phase 2 (files instead of SharedPreferences, pausing audio in
/// the background) is missing capability rather than a regression, so those
/// tests arrive with the code that satisfies them.
Future<SharedPreferences> _prefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The audio plugin is not present in a test: answer its channels so the
  // canvas can ask for a sound without the framework reporting a plugin error.
  setUp(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in const <String>[
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events',
      'xyz.luan/audioplayers/events/music',
      'xyz.luan/audioplayers/events/voice',
      'xyz.luan/audioplayers/events/global',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(name), (call) async => null);
    }
  });

  group('10. a bucket fill can be undone', () {
    testWidgets('undo brings back what the fill swallowed', (tester) async {
      await _prefs();
      await tester.binding.setSurfaceSize(const Size(600, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: DrawingCanvas())));
      await tester.pump();

      final canvasFinder = find.byType(DrawingCanvas);
      final canvas = tester.state<DrawingCanvasState>(canvasFinder);
      final paper = find.byType(CustomPaint).first;

      // One brush stroke on the paper.
      await tester.drag(
        paper,
        const Offset(40, 30),
        warnIfMissed: false,
      );
      await tester.pump();
      final strokesBeforeFill = canvas.strokes.length;
      expect(strokesBeforeFill, greaterThan(0),
          reason: 'the drag must leave a stroke to lose');

      // Switch to the bucket and tap the paper.
      await tester.tap(find.byIcon(Icons.format_color_fill_rounded));
      await tester.pump();
      final centre = tester.getCenter(paper);
      // Rasterising a picture is real async work: it has to happen inside
      // runAsync, or the fake clock never lets it finish.
      await tester.runAsync(() async {
        await tester.tapAt(centre);
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      await tester.pump(const Duration(seconds: 2));

      expect(canvas.strokes, isEmpty,
          reason: 'a fill folds the strokes into its own layer');

      // The child taps undo (the toolbar button is the same call). A fill is
      // an edit like any other.
      expect(find.byIcon(Icons.undo), findsOneWidget);
      canvas.undo();
      await tester.pump();

      expect(canvas.strokes.length, strokesBeforeFill,
          reason: 'undoing a fill must put the brush strokes back');
    });
  });

  group('8. vector colouring saves itself', () {
    testWidgets('a fill reaches the device without tapping Save',
        (tester) async {
      final prefs = await _prefs();
      final art = kVectorArtLibrary.first;

      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final state = VectorArtState(art: art);
      await tester.pumpWidget(MaterialApp(
        home: VectorColourScreen(art: art, state: state),
      ));
      await tester.pump();

      final region = art.colourableRegions.first;
      state.fillRegion(region, const Color(0xFFE85F3C));
      await tester.pump();
      // Autosave is deliberately debounced so a fast child does not write on
      // every tap.
      await tester.pump(const Duration(seconds: 2));

      expect(prefs.getString(VectorArtStore.keyFor(art.id)), isNotNull,
          reason: 'leaving the page must not lose the colouring');

      state.dispose();
    });

    testWidgets('the page asks before it is thrown away', (tester) async {
      await _prefs();
      final art = kVectorArtLibrary.first;
      final state = VectorArtState(art: art);

      await tester.pumpWidget(MaterialApp(
        home: VectorColourScreen(art: art, state: state),
      ));
      await tester.pump();

      // A page with nothing on it needs no question.
      expect(
        find.byWidgetPredicate((w) => w is PopScope),
        findsOneWidget,
        reason: 'the screen must be able to guard an unsaved page',
      );
      state.dispose();
    });
  });

  group('7. gallery pictures are files, not preferences', () {
    late Directory folder;

    setUp(() async {
      await _prefs();
      folder = await Directory.systemTemp.createTemp('kid_artworks');
      final store = ProgressStore.instance;
      store.artworks.clear();
      store.gallery.clear();
      store.useArtworkFilesForTest(await ArtworkFiles.openIn(folder));
      await store.load();
    });

    tearDown(() async {
      ProgressStore.instance.useArtworkFilesForTest(null);
      if (await folder.exists()) await folder.delete(recursive: true);
    });

    test('a save writes a PNG file and keeps no preference copy', () async {
      final saved = await ProgressStore.instance
          .saveArtwork(Uint8List.fromList(<int>[137, 80, 78, 71]));
      expect(saved, isNotNull);

      final file = File('${folder.path}/${saved!.id}.png');
      expect(await file.exists(), isTrue,
          reason: 'the picture belongs on the disk');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('kid.art.${saved.id}'), isNull,
          reason: 'no base64 copy inside preferences');
      expect(prefs.getString('kid.art.index'), contains(saved.id),
          reason: 'the index still lists it');
    });

    test('a picture saved by an older build is moved into a file', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'kid.art.index', jsonEncode(<Map<String, Object>>[
        <String, Object>{'id': 'old1', 't': 42}
      ]));
      await prefs.setString('kid.art.old1', base64Encode(<int>[9, 8, 7]));

      final store = ProgressStore.instance;
      store.artworks.clear();
      store.gallery.clear();
      await store.load();

      expect(store.artworks.single.id, 'old1',
          reason: 'the child keeps the picture they already made');
      expect(store.artworks.single.png, <int>[9, 8, 7]);

      final file = File('${folder.path}/old1.png');
      expect(await file.exists(), isTrue);
      expect(await file.readAsBytes(), <int>[9, 8, 7]);
      expect(prefs.getString('kid.art.old1'), isNull,
          reason: 'moved, not copied');
    });

    test('deleting a picture removes its file', () async {
      final saved = await ProgressStore.instance
          .saveArtwork(Uint8List.fromList(<int>[1, 2, 3]));
      final file = File('${folder.path}/${saved!.id}.png');
      expect(await file.exists(), isTrue);

      await ProgressStore.instance.deleteArtwork(0);
      expect(await file.exists(), isFalse);
      expect(ProgressStore.instance.artworks, isEmpty);
    });
  });

  group('9. audio stops when the app is in the background', () {
    test('pausing the app pauses the players; coming back resumes music',
        () async {
      final audio = AudioService.instance;
      expect(audio.pausedForBackground, isFalse);

      await audio.handleLifecycle(AppLifecycleState.paused);
      expect(audio.pausedForBackground, isTrue,
          reason: 'a backgrounded app must not keep talking');

      await audio.handleLifecycle(AppLifecycleState.resumed);
      expect(audio.pausedForBackground, isFalse);
    });

    testWidgets('the app lifecycle reaches the audio service', (tester) async {
      // main() calls init(), which attaches the observer; here the observer is
      // attached without touching the audio plugin.
      AudioService.instance.attachLifecycle();
      AudioService.instance.pausedForBackground = false;

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 1));
      expect(AudioService.instance.pausedForBackground, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 1));
      expect(AudioService.instance.pausedForBackground, isFalse);
    });
  });

  group('10. the bucket fill engine', () {
    /// A white 8×8 tile with a 1px dark border, in RGBA.
    Uint8List bordered({int size = 8}) {
      final px = Uint8List(size * size * 4);
      for (var y = 0; y < size; y++) {
        for (var x = 0; x < size; x++) {
          final i = (y * size + x) * 4;
          final edge = x == 0 || y == 0 || x == size - 1 || y == size - 1;
          final value = edge ? 0 : 255;
          px[i] = value;
          px[i + 1] = value;
          px[i + 2] = value;
          px[i + 3] = 255;
        }
      }
      return px;
    }

    test('fills the inside and stops at the line', () {
      final px = bordered();
      final filled = floodFillRgba(
        px,
        width: 8,
        height: 8,
        seedX: 4,
        seedY: 4,
        r: 232,
        g: 95,
        b: 60,
      );

      expect(filled, 36, reason: 'the 6×6 inside, nothing else');
      expect(px[(1 * 8 + 1) * 4], 232, reason: 'inside took the colour');
      expect(px[(0 * 8 + 0) * 4], 0, reason: 'the outline is untouched');
      expect(px[((7 * 8 + 7) * 4)], 0);
    });

    test('a tap on the line itself changes nothing', () {
      final px = bordered();
      final before = Uint8List.fromList(px);
      final filled = floodFillRgba(px,
          width: 8, height: 8, seedX: 0, seedY: 0, r: 10, g: 20, b: 30);
      expect(filled, greaterThan(0),
          reason: 'the outline is its own colour region');
      expect(px[(4 * 8 + 4) * 4], before[(4 * 8 + 4) * 4],
          reason: 'the inside must not change');
    });

    test('filling off the UI thread gives the same bytes', () async {
      final onMain = bordered();
      final offMain = bordered();
      floodFillRgba(onMain,
          width: 8, height: 8, seedX: 3, seedY: 3, r: 1, g: 2, b: 3);
      final result = await floodFillOffThread(offMain,
          width: 8, height: 8, seedX: 3, seedY: 3, r: 1, g: 2, b: 3);
      expect(result, onMain);
    });

    test('the raster follows the screen density, capped at 2×', () {
      expect(fillRasterScale(1), 1);
      expect(fillRasterScale(1.5), 1.5);
      expect(fillRasterScale(2), 2);
      expect(fillRasterScale(3), 2, reason: 'a 3× phone must not blow memory');
      expect(fillRasterScale(0), 1);
    });
  });
}
