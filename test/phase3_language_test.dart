import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/drawing_canvas.dart';
import 'package:kids_drawing/gallery_parent.dart';
import 'package:kids_drawing/audio_service.dart';
import 'package:kids_drawing/l10n.dart';
import 'package:kids_drawing/theme3d.dart';
import 'package:kids_drawing/voice_policy.dart';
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
    testWidgets('both languages use the font we chose', (tester) async {
      final english = K3D.theme().textTheme;
      expect(english.bodyMedium?.fontFamily, 'Fredoka');

      final urdu = K3D.theme(urdu: true).textTheme;
      expect(urdu.bodyMedium?.fontFamily, 'NotoNastaliqUrdu',
          reason: 'Nastaliq is the whole point of bundling it');
    });

    test('Nastaliq gets more line height than Latin', () {
      final latin = K3D.theme().textTheme.bodyMedium!;
      final nastaliq = K3D.theme(urdu: true).textTheme.bodyMedium!;
      expect(latin.fontSize, nastaliq.fontSize,
          reason: 'the type scale must not change with the language');
      expect(nastaliq.height, greaterThan(latin.height ?? 1.0),
          reason: 'Nastaliq descenders are cut without extra leading');
    });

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

  group('14. a friend does not speak English over Urdu text', () {
    test('the rule is explicit, not accidental', () {
      expect(voiceClipAllowed(isUrdu: true, voiceOn: true), isFalse,
          reason: 'no Urdu recordings exist, so silence is the honest choice');
      expect(voiceClipAllowed(isUrdu: false, voiceOn: true), isTrue);
      expect(voiceClipAllowed(isUrdu: false, voiceOn: false), isFalse,
          reason: 'a parent who muted the voice still gets silence');
    });

    testWidgets('Urdu shows the Urdu line and asks for no clip',
        (tester) async {
      await _prefs();
      final settings = AppSettings.instance;
      final before = settings.language;
      addTearDown(() => settings.language = before);
      settings.language = 'ur';

      final audio = AudioService.instance;
      final clipsBefore = audio.clipsRequested;
      final lineBefore = audio.lastLine.value;

      // Fire and forget, exactly as the screens call it.
      audio.say('noor', 'praise');
      await tester.pump();

      final line = audio.lastLine.value;
      expect(line?.en, isNot(''), reason: 'the bubble still says something');
      expect(line?.en, isNot(equals(lineBefore?.en)));
      expect(audio.clipsRequested, clipsBefore,
          reason: 'an English clip under an Urdu bubble is a lie');

      audio.lastLine.value = lineBefore;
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
      await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: ParentSettingsScreen())));
      await tester.pump();

      expect(find.text('Parent Settings'), findsNothing,
          reason: 'the heading must not stay English in Urdu mode');
      expect(find.text(t('parents.title')), findsWidgets);
    });
  });

  group('16. every translated string is really translated', () {
    test('no ui() key is missing its Urdu line', () {
      // Adjacent literals are one string to Dart, so a call written across
      // two lines (`ui('one ' 'two')`) must be read as one key — otherwise the
      // very strings most likely to be forgotten are the ones the gate skips.
      final call = RegExp(r"\bui\(\s*((?:'(?:[^'\\]|\\.)*'\s*)+)\)");
      final piece = RegExp(r"'((?:[^'\\]|\\.)*)'");
      final used = <String>{};
      for (final file in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))) {
        final source = file.readAsStringSync();
        for (final match in call.allMatches(source)) {
          used.add(piece
              .allMatches(match.group(1)!)
              .map((p) => p.group(1)!)
              .join());
        }
      }
      final missing =
          used.where((key) => !kUrduUi.containsKey(key)).toList()..sort();
      expect(missing, isEmpty,
          reason: 'these keys silently fall back to English: $missing');
    });

    test('every t() key has both languages, and neither is empty', () {
      final used = <String>{};
      for (final file in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))) {
        final source = file.readAsStringSync();
        for (final match in RegExp(r"\bt\('([^']*)'\)").allMatches(source)) {
          used.add(match.group(1)!);
        }
      }
      expect(used, isNotEmpty);
      final broken = <String>[];
      for (final key in used) {
        final pair = L10n.pairFor(key);
        if (pair == null || pair.length != 2) {
          broken.add(key);
          continue;
        }
        for (final line in pair) {
          if (line.trim().isEmpty) broken.add(key);
        }
      }
      expect(broken..sort(), isEmpty,
          reason: 'these keys would show a blank or English line: $broken');
    });

    test('no Urdu line is left as plain English by accident', () {
      // A handful of strings are meant to be identical in both languages
      // (numbers, the word Urdu itself, format names). Everything else that is
      // still Latin is a translation we owe a child.
      const allowed = <String>{'English', 'اردو', 'PNG', 'Roboto'};
      final unfinished = <String>[];
      for (final entry in kUrduUi.entries) {
        if (allowed.contains(entry.key)) continue;
        final urdu = entry.value;
        if (urdu == entry.key &&
            RegExp(r'^[A-Za-z0-9 ,.!?()\-—’]+$').hasMatch(entry.key)) {
          unfinished.add(entry.key);
        }
      }
      expect(unfinished..sort(), isEmpty,
          reason: 'these show English text in Urdu mode: $unfinished');
    });
  });

  group('17. the canvas can be used with a screen reader', () {
    testWidgets('every tool announces itself and the colours are named',
        (tester) async {
      await _prefs();
      // Wide enough that every tool is laid out and has semantics.
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: DrawingCanvas())));
      await tester.pump();

      final handle = tester.ensureSemantics();
      for (final label in const ['Fill', 'Eraser', 'Undo', 'Save']) {
        expect(find.bySemanticsLabel(label), findsWidgets,
            reason: 'an icon-only button with no label is silent');
      }
      handle.dispose();
    });
  });
}
