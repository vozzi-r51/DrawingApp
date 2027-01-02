import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/theme3d.dart';
import 'package:kids_drawing/vector/vector_art.dart';
import 'package:kids_drawing/vector/vector_art_state.dart';
import 'package:kids_drawing/vector/vector_colour_screen.dart';
import 'package:kids_drawing/vector/vector_gallery.dart';
import 'package:kids_drawing/vector/vector_painter.dart';
import 'package:kids_drawing/vector/vector_store.dart';

void main() {
  final art = babyElephantArt;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('colouring state', () {
    test('a tap fills exactly one region with the chosen colour', () {
      final state = VectorArtState(art: art);
      final red = const Color(0xFFFF0000);
      state.setColour(red);

      final filled = state.fillAt(const Offset(196, 150));
      expect(filled?.id, 'head');
      expect(state.fills['head']?.toARGB32(), red.toARGB32());
      expect(state.colourOf(art.regions.firstWhere((r) => r.id == 'head')), red);
      expect(state.colouredCount, 1);

      // A second, independent region keeps its own colour.
      state.fillAt(const Offset(338, 110));
      expect(state.fills['balloon']?.toARGB32(), red.toARGB32());
      expect(state.colouredCount, 2);
    });

    test('printed details never take a colour', () {
      final state = VectorArtState(art: art);
      state.setColour(const Color(0xFF00FF00));
      final filled = state.fillAt(const Offset(169, 180)); // on the pupil
      expect(filled?.id, 'eye-left');
      expect(state.fills.containsKey('pupil-left'), isFalse);
      expect(state.fills.containsKey('eye-shine-left'), isFalse);
    });

    test('undo and redo walk the history', () {
      final state = VectorArtState(art: art);
      expect(state.canUndo, isFalse);
      state.fillAt(const Offset(196, 150));
      state.setColour(const Color(0xFF00FF00));
      state.fillAt(const Offset(338, 110));
      expect(state.fills.length, 2);

      state.undo();
      expect(state.fills.containsKey('balloon'), isFalse);
      expect(state.canRedo, isTrue);

      state.undo();
      expect(state.fills, isEmpty);
      expect(state.canUndo, isFalse);

      state.redo();
      expect(state.fills.containsKey('head'), isTrue);
      state.redo();
      expect(state.fills.containsKey('balloon'), isTrue);
    });

    test('brush and eraser strokes are undoable', () {
      final state = VectorArtState(art: art);
      state.setTool(VectorTool.brush);
      state.beginStroke(const Offset(60, 60));
      state.extendStroke(const Offset(80, 80));
      final stroke = state.endStroke();
      expect(stroke, isNotNull);
      expect(state.strokes.length, 1);
      expect(stroke!.erase, isFalse);

      state.setTool(VectorTool.eraser);
      state.beginStroke(const Offset(70, 70));
      state.extendStroke(const Offset(75, 75));
      final eraser = state.endStroke();
      expect(eraser!.erase, isTrue);

      state.undo();
      expect(state.strokes.length, 1);
      expect(state.strokes.single.erase, isFalse);
      state.undo();
      expect(state.strokes, isEmpty);
    });

    test('clearing the page is undoable, so nothing is lost', () {
      final state = VectorArtState(art: art);
      state.fillAt(const Offset(196, 150));
      state.setTool(VectorTool.brush);
      state.beginStroke(const Offset(50, 50));
      state.endStroke();

      state.clearAll();
      expect(state.fills, isEmpty);
      expect(state.strokes, isEmpty);
      expect(state.hasArtwork, isFalse);

      state.undo();
      expect(state.fills.length, 1);
      expect(state.strokes.length, 1);
    });

    test('save and restore round-trip through the device store', () async {
      final state = VectorArtState(art: art);
      state.setColour(const Color(0xFF3A86FF));
      state.fillAt(const Offset(196, 150));
      state.setTool(VectorTool.brush);
      state.beginStroke(const Offset(40, 40));
      state.extendStroke(const Offset(60, 70));
      state.endStroke();
      expect(await state.save(), isTrue);

      final reopened = VectorArtState(art: art);
      expect(await reopened.load(), isTrue);
      expect(reopened.fills['head']?.toARGB32(), 0xFF3A86FF);
      expect(reopened.strokes.length, 1);
      expect(reopened.strokes.single.points.length, 2);
      expect(reopened.colouredCount, 1);
    });

    test('a different illustration never sees these colours', () async {
      final state = VectorArtState(art: art);
      state.fillAt(const Offset(196, 150));
      await state.save();

      final saved = await VectorArtStore.instance.load('another-page');
      expect(saved, isNull);
      // …and the same page does.
      final same = await VectorArtStore.instance.load(art.id);
      expect(same?.fills.containsKey('head'), isTrue);
    });

    test('the store survives damaged data', () async {
      SharedPreferences.setMockInitialValues(
        {VectorArtStore.keyFor(art.id): '{not json'},
      );
      final state = VectorArtState(art: art);
      expect(await state.load(), isFalse);
      expect(state.fills, isEmpty);
    });
  });

  group('colouring screen', () {
    testWidgets('a real tap on the paper fills that region', (tester) async {
      await tester.binding.setSurfaceSize(const Size(500, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final state = VectorArtState(art: art);
      state.setColour(const Color(0xFFF15BB5));

      await tester.pumpWidget(
        MaterialApp(
          theme: K3D.theme(),
          home: VectorColourScreen(art: art, state: state),
        ),
      );
      await tester.pump();

      final paper = find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is VectorArtPainter,
      );
      expect(paper, findsOneWidget);
      final rect = tester.getRect(paper);

      // The head sits at (196, 150) in the 400 x 400 viewBox.
      await tester.tapAt(
        rect.topLeft +
            Offset(rect.width * 196 / 400, rect.height * 150 / 400),
      );
      await tester.pump();

      expect(state.fills['head']?.toARGB32(), 0xFFF15BB5);
      expect(find.textContaining('Colours used'), findsOneWidget);
    });

    testWidgets('the tools, palette and counters are all on screen',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(500, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: K3D.theme(),
          home: VectorColourScreen(art: art),
        ),
      );
      await tester.pump();

      expect(find.text('Fill'), findsOneWidget);
      expect(find.text('Brush'), findsOneWidget);
      expect(find.text('Rub out'), findsOneWidget);
      expect(find.text('Move'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.byIcon(Icons.undo_rounded), findsOneWidget);
      expect(find.byIcon(Icons.save_rounded), findsOneWidget);
      // 30 regions, none coloured yet.
      expect(find.textContaining('0 / 30'), findsOneWidget);
    });
  });
}
