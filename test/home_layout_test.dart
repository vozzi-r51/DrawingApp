import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/app.dart';
import 'package:kids_drawing/l10n.dart';
import 'package:kids_drawing/screens/canvas_screen.dart';
import 'package:kids_drawing/screens/colour_categories.dart';
import 'package:kids_drawing/store/pictures.dart';
import 'package:kids_drawing/store/settings.dart';

/// The Home layout contract, walked at every phone size that matters.
///
/// The number in the brief — "240 dp doorway cards" — cannot be a fixed height:
/// two of them plus the mascot and the strip need 868 dp and a 360×740 phone
/// has 668 after the system bars. So the doors flex and the decoration shrinks,
/// and this file is what keeps that honest: no overflow, no vertical scrolling,
/// doors big enough to hit with a thumb, all at four sizes and a 1.3 text scale.
Future<void> _pumpHome(
  WidgetTester tester, {
  Size size = const Size(360, 740),
  double textScale = 1.0,
  String language = 'en',
  bool reduceMotion = false,
}) async {
  SettingsStore.instance.resetForTest(language: language);
  PicturesStore.instance.useFilesForTest(null);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  if (reduceMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  await tester.pumpWidget(const KidsDrawingApp());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Size _sizeOf(WidgetTester tester, String key) =>
    tester.getSize(find.byKey(ValueKey(key)));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('nothing overflows and nothing scrolls', () {
    for (final size in const [
      Size(360, 740),
      Size(360, 640),
      Size(320, 568),
      Size(412, 915),
    ]) {
      testWidgets('${size.width.toInt()}×${size.height.toInt()}',
          (tester) async {
        await _pumpHome(tester, size: size);
        expect(tester.takeException(), isNull);
        // The strip is a Row, not a scroller: a child never has to discover a
        // horizontal drag to see their own pictures.
        expect(find.byType(Scrollable), findsNothing,
            reason: 'Home must not scroll at $size');
      });
    }

    testWidgets('360×640 with the largest supported text scale',
        (tester) async {
      await _pumpHome(tester, size: const Size(360, 640), textScale: 1.3);
      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsNothing);
    });

    testWidgets('Urdu is right-to-left and still fits 360×740',
        (tester) async {
      await _pumpHome(tester, language: 'ur');
      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsNothing);
      expect(find.text('ڈرائنگ'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(Scaffold).last)),
        TextDirection.rtl,
      );
    });
  });

  group('the doors are big enough to hit', () {
    testWidgets('both doors clear 132 dp tall and 300 dp wide at 360×740',
        (tester) async {
      await _pumpHome(tester);
      for (final key in ['door-draw', 'door-colour']) {
        final size = _sizeOf(tester, key);
        expect(size.height, greaterThanOrEqualTo(132), reason: key);
        expect(size.width, greaterThanOrEqualTo(300), reason: key);
        expect(size.height, greaterThanOrEqualTo(72), reason: 'A2 $key');
      }
    });

    testWidgets('the two doors share the height equally', (tester) async {
      await _pumpHome(tester);
      final draw = _sizeOf(tester, 'door-draw').height;
      final colour = _sizeOf(tester, 'door-colour').height;
      expect((draw - colour).abs(), lessThan(1));
    });

    testWidgets('on a real 360×740 phone each door lands on 240 dp',
        (tester) async {
      // The brief's number, arrived at instead of hard-coded: with 72 dp of
      // system bars the mascot and strip shrink and the doors take 240 dp each.
      await _pumpHome(tester, size: const Size(360, 668));
      final height = _sizeOf(tester, 'door-draw').height;
      expect(height, inInclusiveRange(230, 245));
    });

    testWidgets('on a short phone the doors give way, never the layout',
        (tester) async {
      await _pumpHome(tester, size: const Size(360, 568));
      final height = _sizeOf(tester, 'door-draw').height;
      expect(height, greaterThanOrEqualTo(132));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the pictures strip is a 72 dp target at least',
        (tester) async {
      await _pumpHome(tester, size: const Size(360, 640));
      final strip = _sizeOf(tester, 'pictures-strip');
      expect(strip.height, greaterThanOrEqualTo(72));
    });
  });

  group('the mascot waves, cheaply', () {
    testWidgets('it moves over time', (tester) async {
      await _pumpHome(tester);
      final first = tester
          .widget<Transform>(find.byKey(const ValueKey('mascot-rotation')))
          .transform
          .storage
          .join(',');
      await tester.pump(const Duration(milliseconds: 500));
      final second = tester
          .widget<Transform>(find.byKey(const ValueKey('mascot-rotation')))
          .transform
          .storage
          .join(',');
      expect(second, isNot(first));
    });

    testWidgets('reduced motion stops it dead', (tester) async {
      await _pumpHome(tester, reduceMotion: true);
      final first = tester
          .widget<Transform>(find.byKey(const ValueKey('mascot-rotation')))
          .transform
          .storage
          .join(',');
      await tester.pump(const Duration(milliseconds: 900));
      final second = tester
          .widget<Transform>(find.byKey(const ValueKey('mascot-rotation')))
          .transform
          .storage
          .join(',');
      expect(second, first);
    });
  });

  group('the doors still do their job', () {
    testWidgets('Draw opens the canvas, one tap', (tester) async {
      await _pumpHome(tester);
      await tester.tap(find.byKey(const ValueKey('door-draw')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CanvasScreen), findsOneWidget);
    });

    testWidgets('Colour opens the doors', (tester) async {
      await _pumpHome(tester);
      await tester.tap(find.byKey(const ValueKey('door-colour')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ColourCategoriesScreen), findsOneWidget);
    });
  });
}
