import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/drawing_canvas.dart';
import 'package:kids_drawing/vector/vector_art.dart';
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
      await tester.tapAt(tester.getCenter(paper));
      // The fill rasterises a picture, so let real async work finish.
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 400)));
      await tester.pump();

      expect(canvas.strokes, isEmpty,
          reason: 'a fill folds the strokes into its own layer');

      // The child taps undo. A fill is an edit like any other.
      await tester.tap(find.byIcon(Icons.undo));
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
}
