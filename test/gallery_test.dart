import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/gallery_parent.dart';
import 'package:kids_drawing/home.dart';
import 'package:kids_drawing/theme3d.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A saved drawing is a list of strokes: {c: colour, w: width, p: [x,y,…]}.
List<Map<String, dynamic>> sampleDrawing() => [
      {
        'c': 0xFF1E88E5,
        'w': 10.0,
        'p': [40.0, 40.0, 200.0, 240.0, 380.0, 120.0],
      },
      {
        'c': 0xFFE53935,
        'w': 14.0,
        'p': [300.0, 300.0, 340.0, 340.0],
      },
    ];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.instance.gallery.clear();
  });
  tearDown(() => ProgressStore.instance.gallery.clear());

  testWidgets('the gallery shows saved art and opens the show-off viewer',
      (tester) async {
    ProgressStore.instance.gallery.add(sampleDrawing());
    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: const Scaffold(body: GalleryScreen())),
    );
    await tester.pump(const Duration(milliseconds: 500));

    // The friend is present above the grid.
    expect(find.byType(CharacterHeader), findsOneWidget);

    await tester.tap(find.byType(InkWell).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The viewer frames the art and names it.
    expect(find.text('My art'), findsOneWidget);
    expect(find.textContaining('art 1'), findsOneWidget);
  });

  testWidgets('an empty gallery still has a friend and a kind message',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: const Scaffold(body: GalleryScreen())),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(CharacterHeader), findsOneWidget);
    expect(find.textContaining('Your gallery is empty'), findsOneWidget);
  });
}
