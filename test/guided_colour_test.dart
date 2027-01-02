import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/art_library.dart';
import 'package:kids_drawing/designs_screen.dart';
import 'package:kids_drawing/drawing_canvas.dart';
import 'package:kids_drawing/theme3d.dart';

ColouringPage get _page => kQuickPages.first;

Future<void> _openPage(WidgetTester tester, ColouringPage page) async {
  await tester.binding.setSurfaceSize(const Size(600, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: K3D.theme(),
      home: PageColouringScreen(page: page),
    ),
  );
  await tester.pump();
}

/// One paint action: a short brush stroke on the page.
Future<void> _paint(WidgetTester tester) async {
  await tester.drag(find.byType(DrawingCanvas), const Offset(40, 30));
  await tester.pump();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.instance.pageSteps.clear();
  });

  test('every step has both languages and grows gently', () {
    expect(kGuidedColourSteps.length, 3);
    for (final step in kGuidedColourSteps) {
      expect(step.$1.trim(), isNotEmpty);
      expect(step.$2.trim(), isNotEmpty);
    }
    expect(kGuidedColourTouches.length, kGuidedColourSteps.length);
    for (var i = 1; i < kGuidedColourTouches.length; i++) {
      expect(kGuidedColourTouches[i], greaterThan(kGuidedColourTouches[i - 1]));
    }
  });

  testWidgets('a colouring page opens on guided step one', (tester) async {
    await _openPage(tester, _page);

    expect(find.byType(ThreeStepBar), findsOneWidget);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text(kGuidedColourSteps.first.$1), findsOneWidget);
    expect(find.text('🖌️ 0 / 3'), findsOneWidget);
  });

  testWidgets('three paint actions finish step one and save it',
      (tester) async {
    await _openPage(tester, _page);

    await _paint(tester);
    await _paint(tester);
    expect(find.text('Step 1 of 3'), findsOneWidget);

    await _paint(tester);
    await tester.pump();

    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(find.text(kGuidedColourSteps[1].$1), findsOneWidget);
    expect(ProgressStore.instance.stepsForPage(_page.id), 1);
  });

  testWidgets('a page stopped after two steps comes back to step three',
      (tester) async {
    ProgressStore.instance.pageSteps[_page.id] = 2;

    await _openPage(tester, _page);

    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(find.text(kGuidedColourSteps.last.$1), findsOneWidget);
    // Two finished steps are ticked.
    expect(find.text('✓'), findsNWidgets(2));
  });

  testWidgets('the lamp button lets a child colour freely', (tester) async {
    await _openPage(tester, _page);
    expect(find.byType(ThreeStepBar), findsOneWidget);

    await tester.tap(find.byIcon(Icons.lightbulb));
    await tester.pump();

    expect(find.byType(ThreeStepBar), findsNothing);
    expect(find.textContaining('Step 1 of 3'), findsNothing);
  });
}
