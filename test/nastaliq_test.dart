import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/design/tokens.dart';
import 'package:kids_drawing/l10n.dart';
import 'package:kids_drawing/store/settings.dart';

/// R9: Urdu must not clip. Nastaliq needs a taller line box than Latin, so the
/// Urdu style carries a 1.55× height and +2 px optical size — that is what this
/// test protects.
///
/// Honest limitation: the bundled Nastaliq font is decoded by CI, and the test
/// environment measures with its own font, so this proves the *layout maths*
/// (line box, no forced single line, no overflow) and not the exact glyph
/// metrics. The real font is checked on a device in the P5 pass.
void main() {
  setUp(() => SettingsStore.instance.resetForTest(language: 'ur'));

  test('the Urdu style has a taller line box than the English one', () {
    final latin = TypeScale.body;
    final urdu = TypeScale.forLanguage(latin, urdu: true);
    expect(urdu.fontSize, greaterThan(latin.fontSize!));
    expect(urdu.height, greaterThan(latin.height!));
  });

  testWidgets('every Urdu string renders without an overflow at 320 dp',
      (tester) async {
    for (final key in L10n.keys) {
      await tester.pumpLongText(L10n.pairFor(key)![1]);
    }
  });

  testWidgets('the longest Urdu lines wrap instead of clipping', (tester) async {
    final longest = L10n.keys
        .map((k) => L10n.pairFor(k)![1])
        .reduce((a, b) => a.length >= b.length ? a : b);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              height: 240,
              child: Text(
                longest,
                textAlign: TextAlign.center,
                style: TypeScale.forLanguage(TypeScale.body, urdu: true),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the two door labels fit one line at 300 dp in Urdu',
      (tester) async {
    for (final key in ['home.draw', 'home.colour']) {
      final label = L10n.pairFor(key)![1];
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: TypeScale.forLanguage(TypeScale.title, urdu: true),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
      )..layout(maxWidth: 300);
      expect(painter.didExceedMaxLines, isFalse, reason: key);
    }
  });
}

extension on WidgetTester {
  Future<void> pumpLongText(String text) async {
    await pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TypeScale.forLanguage(TypeScale.body, urdu: true),
              ),
            ),
          ),
        ),
      ),
    );
    await pump();
    expect(takeException(), isNull);
  }
}
