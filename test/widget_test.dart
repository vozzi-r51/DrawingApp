import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/dialogues.dart';
import 'package:kids_drawing/main.dart';
import 'package:kids_drawing/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('new child sees onboarding first', (tester) async {
    SharedPreferences.setMockInitialValues({});
    PlayerStore.instance.onboarded = false;
    AppSettings.instance.language = 'en';
    await tester.pumpWidget(const KidsDrawingApp());
    await tester.pump();

    // Onboarding welcome step, no bottom navigation yet.
    expect(find.text('Hello, little artist!'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.text('Noor'), findsOneWidget);
  });

  testWidgets('onboarded child opens on home with friends and tabs',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    PlayerStore.instance.onboarded = true;
    PlayerStore.instance.profile.name = 'Ayesha';
    AppSettings.instance.language = 'en';
    await tester.pumpWidget(const KidsDrawingApp());
    await tester.pump();

    expect(find.text('Kids Drawing'), findsWidgets);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Draw'), findsWidgets);
    expect(find.text('Designs'), findsWidgets);
    expect(find.text('Games'), findsWidgets);
    expect(find.text('Gallery'), findsWidgets);
    expect(find.text('Noor'), findsWidgets);
    expect(find.text('Zimal'), findsWidgets);
    expect(find.text('Haroon'), findsWidgets);
    // The child's own name is greeted on home.
    expect(find.textContaining('Ayesha'), findsWidgets);
    // One journey: a single "today" card, and the map as a tile rather than a
    // second card with a second progress bar.
    expect(find.text("Today's adventure"), findsOneWidget);
    expect(find.text('Explore the islands'), findsNothing);
    await tester.scrollUntilVisible(find.text('The islands'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('The islands'), findsOneWidget);
  });

  testWidgets('switching to Urdu shows Urdu UI right to left', (tester) async {
    SharedPreferences.setMockInitialValues({});
    PlayerStore.instance.onboarded = true;
    AppSettings.instance.language = 'ur';
    await tester.pumpWidget(const KidsDrawingApp());
    await tester.pump();

    expect(find.text('گھر'), findsWidgets); // Home
    expect(find.text('کھیل'), findsWidgets); // Games
    expect(find.text('نور'), findsWidgets); // Noor
    expect(find.text('زِمَل'), findsWidgets); // Zimal
    final direction = Directionality.of(
      tester.element(find.text('گھر').first),
    );
    expect(direction, TextDirection.rtl);
    AppSettings.instance.language = 'en';
  });

  test('every friend has 50+ different bilingual lines', () {
    for (final entry in kVoices.entries) {
      final voice = entry.value;
      expect(voice.total, greaterThanOrEqualTo(50),
          reason: '${entry.key} must have at least 50 lines');
      final all = allLinesFor(entry.key);
      final english = all.map((l) => l.en).toList();
      expect(english.toSet().length, english.length,
          reason: '${entry.key} lines must all be different');
      for (final line in all) {
        expect(line.ur.trim(), isNotEmpty,
            reason: '${entry.key}: Urdu missing for "${line.en}"');
        expect(line.en.trim(), isNotEmpty);
      }
    }
  });

  test('the screens children use most get ten lines each', () {
    for (final entry in kVoices.entries) {
      final voice = entry.value;
      for (final feature in ['games', 'stories', 'skills', 'learn']) {
        expect(voice.of(feature).length, greaterThanOrEqualTo(10),
            reason: '${entry.key} needs ten "$feature" lines');
      }
      // Every line in a feature list is different from the others.
      for (final feature in ['games', 'stories', 'skills', 'learn', 'draw']) {
        final lines = voice.of(feature).map((l) => l.en).toList();
        expect(lines.toSet().length, lines.length,
            reason: '${entry.key} has a duplicate "$feature" line');
      }
    }
  });

  test('adventure path unlocks one step at a time', () async {
    SharedPreferences.setMockInitialValues({});
    final store = PlayerStore.instance;
    await store.load();
    await store.resetPath();
    store.profile = ChildProfile(name: 'Test', age: 5);

    expect(store.isUnlocked('draw'), isTrue);
    expect(store.isUnlocked('designs'), isFalse);

    await store.complete('draw1');
    expect(store.isUnlocked('colour'), isTrue);
    expect(store.isUnlocked('designs'), isFalse);

    await store.complete('colour1');
    expect(store.isUnlocked('designs'), isTrue);
    expect(store.nextStep?.id, 'designs1');
  });
}
