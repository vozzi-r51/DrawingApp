import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/l10n.dart';
import 'package:kids_drawing/parent_report.dart';
import 'package:kids_drawing/profile.dart';

/// The parent report was the last screen that stayed English in Urdu mode: its
/// sentences are built from numbers ("3 stars", "2 of 8 first steps"), so a
/// plain string map could not hold them and they were simply left in English.
///
/// These tests pin the fix: every sentence the report prints exists in both
/// languages, numbers are written in the script the parent reads, and a name
/// typed in either script is inserted untouched.
Future<void> _prefs() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await SharedPreferences.getInstance();
  // An empty name exercises the translated fallback; a test that wants a name
  // sets one explicitly.
  PlayerStore.instance.profile.name = '';
}

Future<void> _seedProgress() async {
  final progress = ProgressStore.instance;
  progress.resetForTest();
  progress.skillStars
    ..clear()
    ..['colour1'] = 3
    ..['letters-a'] = 1;
  progress.pageSteps
    ..clear()
    ..['colouring-1'] = 2;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    AppSettings.instance.language = 'en';
  });

  group('sentences with numbers in them', () {
    test('placeholders are filled, in the right script', () async {
      await _prefs();
      AppSettings.instance.language = 'en';
      expect(tIn('parents.report.steps', {'a': 3, 'b': 8}),
          '3 of 8 first steps');

      AppSettings.instance.language = 'ur';
      final urdu = tIn('parents.report.steps', {'a': 3, 'b': 8});
      expect(urdu, '۸ میں سے ۳ پہلے قدم');
      expect(urdu.contains('3'), isFalse,
          reason: 'a Latin numeral in an Urdu sentence reads as a bug');
    });

    test('a name is inserted exactly as typed', () async {
      await _prefs();
      AppSettings.instance.language = 'ur';
      expect(tIn('parents.report.title', {'name': 'Ayesha'}),
          contains('Ayesha'));
      expect(tIn('parents.report.title', {'name': 'عائشہ'}),
          contains('عائشہ'));
    });

    test('an unknown key renders empty, never crashes', () async {
      await _prefs();
      // `t()` has always returned an empty string for a key it does not know,
      // and screens rely on that. The guard against a *missing* key is the
      // coverage test below, not a runtime fallback that would print
      // 'parents.report.notAKey' in a child's face.
      expect(tIn('parents.report.notAKey', {'n': 1}), isEmpty);
    });
  });

  group('the report speaks Urdu in Urdu mode', () {
    testWidgets('no English sentence survives', (tester) async {
      await _prefs();
      await _seedProgress();
      AppSettings.instance.language = 'ur';

      await tester.binding.setSurfaceSize(const Size(900, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: ParentReport())));
      await tester.pump();

      for (final english in const [
        'drawings saved',
        'first steps',
        'story pages',
        'Art Lab skills',
        'with 3 stars',
        'guided pages',
        'your child',
        'Everything here is stored',
      ]) {
        expect(find.textContaining(english), findsNothing,
            reason: '"$english" is still English in Urdu mode');
      }

      // ...and the numbers really are Urdu numerals: 3 + 1 seeded stars.
      expect(find.textContaining('۴ ستارے'), findsOneWidget);
      expect(find.textContaining('آپ کا بچہ'), findsOneWidget);
    });

    testWidgets('English is unchanged', (tester) async {
      await _prefs();
      await _seedProgress();
      AppSettings.instance.language = 'en';

      await tester.binding.setSurfaceSize(const Size(900, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: ParentReport())));
      await tester.pump();

      expect(find.textContaining('4 stars'), findsOneWidget);
      expect(find.textContaining('first steps'), findsWidgets);
      expect(find.textContaining('your child'), findsWidgets);
    });
  });

  group('every L10n line is really translated', () {
    test('both languages exist and neither is blank', () {
      final broken = <String>[];
      for (final key in L10n.keys) {
        final pair = L10n.pairFor(key)!;
        if (pair.length != 2 || pair[0].trim().isEmpty || pair[1].trim().isEmpty) {
          broken.add(key);
        }
      }
      expect(broken..sort(), isEmpty);
    });

    test('no Urdu line is left as English', () async {
      await _prefs();
      // A language names itself in its own script, so those two are allowed.
      const allowed = <String>{'parents.english', 'parents.urdu', 'app.title'};
      final unfinished = <String>[];
      for (final key in L10n.keys) {
        if (allowed.contains(key)) continue;
        final pair = L10n.pairFor(key)!;
        final english = pair[0];
        final urdu = pair[1];
        final looksEnglish = RegExp(r'^[A-Za-z0-9 ,.!?()\-—’{}/:]+$');
        if (urdu == english && looksEnglish.hasMatch(english)) {
          unfinished.add(key);
        }
      }
      expect(unfinished..sort(), isEmpty,
          reason: 'these still show English in Urdu mode: $unfinished');
    });
  });
}
