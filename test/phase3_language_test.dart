import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/drawing_canvas.dart';
import 'package:kids_drawing/gallery_parent.dart';
import 'package:kids_drawing/theme3d.dart';
import 'package:kids_drawing/ui_strings.dart';

/// Phase 3 — voice, language and settings.
///
/// The defects these groups pin, as they stand today:
/// * Urdu is drawn with a font the app never ships: the theme asks for
///   "Noto Nastaliq Urdu" and `pubspec.yaml` has no `fonts:` section at all,
///   so Android quietly substitutes Naskh and the text is not what we chose.
/// * Nastaliq needs more room than a Latin line; nothing adjusts line height.
/// * The whole app is forced right-to-left, so the drawing surfaces are
///   mirrored too — a child's stroke should not depend on their language.
/// * `ParentSettingsScreen` is hard-coded English while the rest of the app
///   switches language.
Future<void> _prefs() async {
  SharedPreferences.setMockInitialValues({});
  await SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('12. the fonts the app asks for are actually shipped', () {
    test('pubspec declares Fredoka and Noto Nastaliq Urdu', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();

      expect(pubspec, contains('fonts:'),
          reason: 'asking the system for a font we do not ship is a wish');
      expect(pubspec, contains('family: Fredoka'));
      expect(pubspec, contains('family: NotoNastaliqUrdu'));
      for (final file in const [
        'Fredoka-Regular',
        'Fredoka-SemiBold',
        'Fredoka-Bold',
        'NotoNastaliqUrdu',
      ]) {
        expect(pubspec, contains('assets/fonts/$file.ttf'),
            reason: '$file must be bundled');
        expect(File('ci-assets/fonts/$file.ttf.b64').existsSync(), isTrue,
            reason: 'the build decodes ci-assets/*.b64 into assets/');
      }
    });

    test('the licence travels with the fonts (both are OFL)', () {
      expect(File('ci-assets/fonts/OFL-Fredoka.txt').existsSync(), isTrue);
      expect(
          File('ci-assets/fonts/OFL-NotoNastaliqUrdu.txt').existsSync(), isTrue);
    });
  });

  group('13. Urdu text is laid out as Urdu, drawings are not mirrored', () {
    testWidgets('a canvas is never right-to-left', (tester) async {
      await _prefs();
      await tester.pumpWidget(const Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(home: Scaffold(body: DrawingCanvas())),
      ));
      await tester.pump();

      final canvas = tester.element(find.byType(DrawingCanvas));
      expect(Directionality.of(canvas), TextDirection.ltr,
          reason: 'a mirrored canvas puts the child’s paint on the wrong side');
    });
  });

  group('15. the parent settings speak the parent’s language', () {
    testWidgets('the parent area is translated like the rest of the app',
        (tester) async {
      await _prefs();
      final settings = AppSettings.instance;
      final before = settings.language;
      addTearDown(() => settings.language = before);
      settings.language = 'ur';

      await tester.binding.setSurfaceSize(const Size(900, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MaterialApp(home: ParentSettingsScreen()));
      await tester.pump();

      expect(find.text('Parent Settings'), findsNothing,
          reason: 'the heading must not stay English in Urdu mode');
      expect(find.text('Parent Settings'), findsWidgets);
    });
  });

  group('16. every translated string is really translated', () {
    test('no ui() key is missing its Urdu line', () {
      final used = <String>{};
      for (final file in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))) {
        final source = file.readAsStringSync();
        for (final match
            in RegExp(r"\bui\('([^']*)'\)").allMatches(source)) {
          used.add(match.group(1)!);
        }
      }
      final missing =
          used.where((key) => !kUrduUi.containsKey(key)).toList()..sort();
      expect(missing, isEmpty,
          reason: 'these keys silently fall back to English: $missing');
    });
  });
}
