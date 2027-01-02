import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/canvas/drawing_canvas.dart';
import 'package:kids_drawing/data/pages.dart';
import 'package:kids_drawing/screens/canvas_screen.dart';
import 'package:kids_drawing/screens/colour_categories.dart';
import 'package:kids_drawing/screens/colour_pages.dart';
import 'package:kids_drawing/store/pictures.dart';
import 'package:kids_drawing/store/settings.dart';

/// Colour: doors -> pages -> a page you can fill. Nothing locked, two taps.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SettingsStore.instance.resetForTest(language: 'en');
    PicturesStore.instance.useFilesForTest(null);
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('every door is on screen and none is locked', (tester) async {
    await pump(tester, const ColourCategoriesScreen());
    for (final category in kArtCategories) {
      expect(find.text(category.name(false)), findsWidgets,
          reason: category.id);
    }
    // No padlock, no lock icon, no "finish three pages" text anywhere.
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
  });

  testWidgets('a door opens its own pages', (tester) async {
    await pump(tester, const ColourCategoriesScreen());
    await tester.tap(find.byKey(const ValueKey('door-animals')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ColourPagesScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('page-tile')),
        findsNWidgets(pagesFor('animals').length));
  });

  testWidgets('a page opens the canvas with that page underneath',
      (tester) async {
    final page = pagesFor('animals').first;
    await pump(tester, CanvasScreen(titleKey: 'colour.title', page: page));
    expect(find.byType(DrawingCanvas), findsOneWidget);
    final canvas = tester.widget<DrawingCanvas>(find.byType(DrawingCanvas));
    expect(canvas.backgroundAsset, page.asset);
    expect(canvas.backgroundAsset, contains(page.id));
  });

  testWidgets('a blank Draw canvas has no page behind it', (tester) async {
    await pump(tester, const CanvasScreen(titleKey: 'draw.title'));
    final canvas = tester.widget<DrawingCanvas>(find.byType(DrawingCanvas));
    expect(canvas.backgroundAsset, isNull);
  });
}
