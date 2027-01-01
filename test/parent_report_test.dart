import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/games.dart';
import 'package:kids_drawing/parent_report.dart';
import 'package:kids_drawing/profile.dart';
import 'package:kids_drawing/theme3d.dart';

void main() {
  testWidgets('parent report renders the finished-work summary', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: ParentReport(),
          ),
        ),
      ),
    );
    expect(find.textContaining('has finished'), findsOneWidget);
    expect(find.text('First steps'), findsOneWidget);
    // Every adventure step is listed, done or not.
    expect(find.byIcon(Icons.check_circle_rounded),
        findsNWidgets(kAdventure.where((s) => PlayerStore.instance.isDone(s.id)).length));
    expect(find.textContaining('Art Lab skills tried'), findsOneWidget);
  });

  testWidgets('games list shows all ten games with friends', (tester) async {
    // A tall surface so the whole list is laid out in one frame.
    await tester.binding.setSurfaceSize(const Size(600, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: const GamesScreen()),
    );
    await tester.pump();
    for (final title in const [
      'Colour by Number',
      'Guess the Colour',
      'Shape Hunt',
      'Memory Colour Match',
      'Finish the Picture',
      'Bubble Pop',
      'Odd One Out',
      'Count and Tap',
      'First Letter',
      'Pattern Path',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
  });
}
