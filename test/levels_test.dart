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

  testWidgets('a one-job activity has no level bar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: const GamesScreen()),
    );
    await tester.pump();

    await tester.tap(find.text('Finish the Picture'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('1'), findsNothing);
    expect(find.text('Finish the Picture'), findsWidgets);
  });
}
