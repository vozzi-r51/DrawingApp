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

  test('every friend has 50 different bilingual lines', () {
    for (final entry in kVoices.entries) {
      final voice = entry.value;
      expect(voice.total, 50, reason: '${entry.key} must have 50 lines');
      final all = allLinesFor(entry.key);
      final english = all.map((l) => l.en).toList();
      expect(english.toSet().length, 50,
          reason: '${entry.key} lines must all be different');
      for (final line in all) {
        expect(line.ur.trim(), isNotEmpty,
            reason: '${entry.key}: Urdu missing for "${line.en}"');
        expect(line.en.trim(), isNotEmpty);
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
