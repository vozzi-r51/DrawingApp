import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/games.dart';
import 'package:kids_drawing/theme3d.dart';

void main() {
  testWidgets('a round-based game opens with the three-level bar',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: const GamesScreen()),
    );
    await tester.pump();

    await tester.tap(find.text('Bubble Pop'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Level bar: current level plus the two still to come.
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    // The game itself is on screen (the list underneath keeps its card).
    expect(find.text('Bubble Pop'), findsWidgets);
  });

  testWidgets('the drawing game has levels too', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: const GamesScreen()),
    );
    await tester.pump();

    await tester.tap(find.text('Finish the Picture'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The guide-filled game also shows the 1-2-3 level bar.
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('colour by number opens on level one of three', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: const GamesScreen()),
    );
    await tester.pump();

    await tester.tap(find.text('Colour by Number'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Level 3 is only in the bar: colours 3-5 are pre-filled at level one.
    expect(find.text('3'), findsOneWidget);
  });
}
