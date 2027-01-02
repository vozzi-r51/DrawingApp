import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/drawing_canvas.dart';

/// Item 11 — what a finger on the paper actually does.
///
/// A three-year-old taps. The canvas only ever listened for a *drag*
/// (`onPanStart`), so a tap with the brush or the eraser left nothing at all —
/// the one gesture a small child tries first did not draw.
///
/// Two smaller faults came with it: a stamp was placed on touch-down, so a tap
/// that slid a millimetre placed **two** stamps; and in bucket mode the fill
/// fired on touch-down, so a child who meant to swipe got a flood of colour
/// under their finger instead.
Future<void> _prefs() async {
  SharedPreferences.setMockInitialValues({});
  await SharedPreferences.getInstance();
}

Future<DrawingCanvasState> _pumpCanvas(WidgetTester tester) async {
  await _prefs();
  // Wide enough that the whole tool tray is on screen: the eraser sits
  // after the brush sizes and the stamps in a horizontal scroll view.
  await tester.binding.setSurfaceSize(const Size(1500, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DrawingCanvas())));
  await tester.pump();
  return tester.state<DrawingCanvasState>(find.byType(DrawingCanvas));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
      messenger.setMockMethodCallHandler(MethodChannel(name), (_) async => null);
    }
  });

  group('11. a tap draws', () {
    testWidgets('a single tap leaves one dot', (tester) async {
      final canvas = await _pumpCanvas(tester);
      final paper = find.byType(CustomPaint).first;

      await tester.tapAt(tester.getCenter(paper));
      await tester.pump();

      expect(canvas.strokes.length, 1,
          reason: 'a tap with the brush must leave a dot, not nothing');
      expect(canvas.strokes.single.points.length, 1,
          reason: 'a tap is a dot, not a line');
    });

    testWidgets('a tap with the eraser erases one dot', (tester) async {
      final canvas = await _pumpCanvas(tester);
      final paper = find.byType(CustomPaint).first;

      await tester.tapAt(tester.getCenter(paper));
      await tester.pump();
      expect(canvas.strokes.length, 1);

      await tester.tap(find.byIcon(Icons.auto_fix_off));
      await tester.pump();
      await tester.tapAt(tester.getCenter(paper));
      await tester.pump();

      expect(canvas.strokes.length, 2,
          reason: 'the eraser must work on a tap too');
      expect(canvas.strokes.last.colour, Colors.white,
          reason: 'the eraser paints the paper colour');
    });

    testWidgets('a drag is still a line, not a row of dots', (tester) async {
      final canvas = await _pumpCanvas(tester);
      final paper = find.byType(CustomPaint).first;

      await tester.drag(paper, const Offset(80, 40), warnIfMissed: false);
      await tester.pump();

      expect(canvas.strokes.length, 1,
          reason: 'one drag is one stroke');
      expect(canvas.strokes.single.points.length, greaterThan(1),
          reason: 'the stroke follows the finger');
    });
  });

  group('11. one touch, one action', () {
    testWidgets('a stamp that slides a little places exactly one stamp',
        (tester) async {
      final canvas = await _pumpCanvas(tester);
      final paper = find.byType(CustomPaint).first;

      // Pick the first stamp in the tray.
      final stamps = find.byWidgetPredicate(
          (w) => w is Text && (w.data ?? '').isNotEmpty && w.data!.length <= 2);
      expect(stamps, findsWidgets, reason: 'the stamp tray is visible');
      await tester.tap(stamps.first);
      await tester.pump();

      final centre = tester.getCenter(paper);
      final gesture = await tester.startGesture(centre);
      // Past the touch slop: this is a drag, not a tap.
      await gesture.moveBy(const Offset(30, 0));
      await gesture.up();
      await tester.pump();

      expect(canvas.strokes.length, 1,
          reason: 'touch-down and then a drag must not place two stamps');
      expect(canvas.strokes.single.stamp, isNotNull);
    });

    testWidgets('a swipe in bucket mode does not flood the paper',
        (tester) async {
      final canvas = await _pumpCanvas(tester);
      final paper = find.byType(CustomPaint).first;

      await tester.tap(find.byIcon(Icons.format_color_fill_rounded));
      await tester.pump();
      await tester.drag(paper, const Offset(90, 10), warnIfMissed: false);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing,
          reason: 'a swipe must not start a fill under the child’s finger');
      expect(canvas.canUndoFill, isFalse,
          reason: 'a swipe is not a tap: the bucket waits for a real tap');
      expect(canvas.strokes, isEmpty);
    });

    testWidgets('a real tap in bucket mode still fills', (tester) async {
      final canvas = await _pumpCanvas(tester);
      final paper = find.byType(CustomPaint).first;

      await tester.tap(find.byIcon(Icons.format_color_fill_rounded));
      await tester.pump();
      final centre = tester.getCenter(paper);
      await tester.runAsync(() async {
        await tester.tapAt(centre);
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      await tester.pump(const Duration(seconds: 2));

      expect(canvas.canUndoFill, isTrue,
          reason: 'the bucket still works when the child really taps');
    });
  });
}
