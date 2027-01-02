import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/l10n.dart';
import 'package:kids_drawing/store/settings.dart';

/// R9: one language at a time, never a half-translated screen.
void main() {
  setUp(() => SettingsStore.instance.resetForTest(language: 'en'));
  tearDown(() => SettingsStore.instance.resetForTest(language: 'en'));

  test('every key has an English and an Urdu line', () {
    final missing = <String>[];
    for (final key in L10n.keys) {
      final pair = L10n.pairFor(key)!;
      expect(pair.length, 2, reason: '$key needs two languages');
      if (pair[0].trim().isEmpty || pair[1].trim().isEmpty) missing.add(key);
    }
    expect(missing, isEmpty, reason: 'empty translations: $missing');
  });

  test('the two languages are actually different text', () {
    // A copy-paste slip that leaves English in the Urdu column is invisible in
    // review and glaring to a child, so the Urdu column must contain Arabic
    // script. One key is allowed to match: the language's own name, which a
    // parent must recognise in either language.
    const sameByDesign = {'lang.en'};
    final suspicious = <String>[];
    final letters = RegExp(r'[\u0600-\u06FF]');
    for (final key in L10n.keys) {
      final pair = L10n.pairFor(key)!;
      if (sameByDesign.contains(key)) continue;
      if (pair[0] == pair[1] && !letters.hasMatch(pair[1])) suspicious.add(key);
    }
    expect(suspicious, isEmpty, reason: 'not translated: $suspicious');
  });

  test('switching language changes the words and the direction', () {
    SettingsStore.instance.resetForTest(language: 'en');
    expect(t('home.draw'), 'Draw');
    expect(appTextDirection, TextDirection.ltr);

    SettingsStore.instance.resetForTest(language: 'ur');
    expect(t('home.draw'), 'ڈرائنگ');
    expect(appTextDirection, TextDirection.rtl);
    expect(t('home.draw'), isNot('Draw'));
  });

  test('interpolated lines fill their holes and use Urdu digits', () {
    SettingsStore.instance.resetForTest(language: 'en');
    expect(tIn('tool.brushSize', {'n': 14}), contains('14'));
    SettingsStore.instance.resetForTest(language: 'ur');
    expect(tIn('tool.brushSize', {'n': 14}), contains('۱۴'));
  });

  test('an unknown key is empty, never a placeholder', () {
    expect(t('no.such.key'), isEmpty);
  });
}
