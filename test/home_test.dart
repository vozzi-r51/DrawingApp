import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/app.dart';
import 'package:kids_drawing/canvas/drawing_canvas.dart';
import 'package:kids_drawing/l10n.dart';
import 'package:kids_drawing/screens/colour_categories.dart';
import 'package:kids_drawing/screens/gallery.dart';
import 'package:kids_drawing/screens/parent_sheet.dart';
import 'package:kids_drawing/store/pictures.dart';
import 'package:kids_drawing/store/settings.dart';

/// P1/P2 gate for Home: two doors, one tap each, nothing else.
Future<void> _pumpHome(WidgetTester tester) async {
  SettingsStore.instance.resetForTest(language: 'en');
  PicturesStore.instance.useFilesForTest(null);
  await tester.binding.setSurfaceSize(const Size(400, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const KidsDrawingApp());
  await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home is a phone-shaped screen with two big doors', (tester) async {
    await _pumpHome(tester);
    expect(find.text('Draw'), findsOneWidget);
    expect(find.text('Colour'), findsOneWidget);
    expect(find.text('My Pictures'), findsWidgets);
    // No menu list, no statistics, no progress bar anywhere.
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('one tap on Draw reaches the canvas (A1)', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.text('Draw'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(DrawingCanvas), findsOneWidget);
  });

  testWidgets('one tap on Colour reaches the doors', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.text('Colour'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ColourCategoriesScreen), findsOneWidget);
  });

  testWidgets('the pictures strip opens My Pictures', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.byIcon(Icons.photo_library_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GalleryScreen), findsOneWidget);
  });

  testWidgets('settings are behind the grown-up gate', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.byKey(const ValueKey('settings-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ParentGateDialog), findsOneWidget);
    expect(find.text(t('parent.language')), findsNothing);
  });

  testWidgets('answering the gate opens the parent area', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.byKey(const ValueKey('settings-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.widgetWithText(TextButton, '1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.widgetWithText(TextButton, '3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(t('parent.language')), findsOneWidget);
  });

  testWidgets('a wrong answer keeps the gate closed', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.byKey(const ValueKey('settings-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // Two digits, because the answer is two digits (6 + 7): a single digit is
    // an unfinished answer, not a wrong one, and must not scold the parent.
    await tester.tap(find.widgetWithText(TextButton, '1'));
    await tester.pump();
    await tester.tap(find.widgetWithText(TextButton, '9'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(t('parent.gateWrong')), findsOneWidget);
    expect(find.text(t('parent.language')), findsNothing);
  });

  // This test found a real fault, not just a test artefact: `home: const
  // HomeScreen()` is an identical const child, so the framework skipped it and
  // Home kept its English words after a parent switched language. The app is
  // now keyed on the language; keep this test.
  testWidgets('Urdu turns the whole home around (R9)', (tester) async {
    await _pumpHome(tester);
    SettingsStore.instance.resetForTest(language: 'ur');
    await tester.pumpWidget(const KidsDrawingApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('ڈرائنگ'), findsOneWidget);
    expect(find.text('Draw'), findsNothing);
    final direction = Directionality.of(
      tester.element(find.byType(Scaffold).last),
    );
    expect(direction, TextDirection.rtl);
  });
}
