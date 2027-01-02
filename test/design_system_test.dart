import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/design/responsive.dart';
import 'package:kids_drawing/design/tokens.dart';

/// Guards the design system itself, not any one screen: colour contrast, the
/// spacing / radius / type / motion scales, the island accent map, and the
/// landscape breakpoint maths the blueprint depends on.
///
/// A failure here means a screen somewhere has silently lost legibility or
/// started drawing a stretched card, so the messages name the token.

double _channel(double c) {
  final v = c / 255.0;
  return v <= 0.03928
      ? v / 12.92
      : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
}

/// WCAG 2.1 relative luminance.
double luminance(Color c) =>
    0.2126 * _channel(c.r * 255) +
    0.7152 * _channel(c.g * 255) +
    0.0722 * _channel(c.b * 255);

double contrastRatio(Color a, Color b) {
  final la = luminance(a);
  final lb = luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('Palette contrast (WCAG 2.1)', () {
    test('body ink on paper clears the 4.5:1 floor, headings clear AAA', () {
      expect(contrastRatio(Palette.ink700, Palette.paper1), greaterThan(7));
      expect(contrastRatio(Palette.ink500, Palette.paper1), greaterThan(4.5));
      expect(contrastRatio(Palette.ink900, Palette.paper0), greaterThan(7));
    });

    test('ink300 is a hint colour, never readable body text', () {
      expect(contrastRatio(Palette.ink300, Palette.paper1), lessThan(4.5));
    });

    test('action labels follow the documented contrast roles', () {
      // ink900 on the light peach fill is the default button label.
      expect(
          contrastRatio(Palette.onPrimaryLight, Palette.primaryLight),
          greaterThan(4.5));
      // White on the deep peach is large-label only, so 3:1 is the floor and
      // the size gate is enforced by `largeLabelMinSize`.
      final white = contrastRatio(Palette.onPrimary, Palette.primary);
      expect(white, greaterThan(3));
      expect(white, lessThan(4.5),
          reason: 'if this now passes 4.5:1, drop largeLabelMinSize');
      expect(Palette.largeLabelMinSize, greaterThanOrEqualTo(19));
    });

    test('error colour is legible where a parent must read it', () {
      expect(contrastRatio(Palette.error, Palette.paper0), greaterThan(4.5));
    });
  });

  group('Island accents', () {
    test('seven islands, seven different accents', () {
      final accents = Palette.islandAccent.values.toList();
      expect(accents.length, 7);
      expect(accents.map((c) => c.toARGB32()).toSet().length, 7,
          reason: 'two islands share an accent colour');
    });

    test('an accent is visible both on paper and under a white glyph', () {
      for (final entry in Palette.islandAccent.entries) {
        expect(contrastRatio(entry.value, Palette.paper0), greaterThan(2.4),
            reason: 'island ${entry.key} accent vanishes on paper');
        expect(contrastRatio(entry.value, Colors.white), greaterThan(2.4),
            reason: 'island ${entry.key} badge glyph is invisible');
      }
    });

    test('every accent has a tint, and ink on every tint is readable', () {
      expect(Palette.islandTint.length, Palette.islandAccent.length);
      for (final id in Palette.islandAccent.keys) {
        final tint = Palette.tintOf(id);
        expect(Palette.islandTint.containsKey(id), isTrue,
            reason: 'island $id has no tint');
        expect(contrastRatio(Palette.ink900, tint), greaterThan(7),
            reason: 'text on the $id tint is not readable');
      }
    });

    test('accentFor/tintOf resolve legacy section keys and never throw', () {
      expect(Palette.accentFor('colour-kingdom'),
          Palette.islandAccent['colour-kingdom']);
      expect(Palette.accentFor('colour'),
          Palette.islandAccent['colour-kingdom']);
      expect(Palette.accentFor('space'), Palette.islandAccent['space-galaxy']);
      expect(Palette.tintOf('stories'),
          Palette.islandTint['storybook-land']);
      // Studios and utilities are not islands: they get the neutral action.
      expect(Palette.accentFor('draw'), Palette.primary);
      expect(Palette.accentFor('no-such-id'), Palette.primary);
      expect(Palette.tintOf('no-such-id'), Palette.paper0);
    });
  });

  group('Scales', () {
    test('spacing is 4-based and strictly increasing', () {
      const steps = [
        Space.s1,
        Space.s2,
        Space.s3,
        Space.s4,
        Space.s5,
        Space.s6,
        Space.s7,
      ];
      for (var i = 1; i < steps.length; i++) {
        expect(steps[i], greaterThan(steps[i - 1]),
            reason: 'Space must stay ordered');
      }
      for (final step in steps) {
        expect(step % 4, 0, reason: 'spacing must stay on the 4 dp grid');
      }
    });

    test('the radius family is exactly 12 / 20 / 28 / pill', () {
      expect(Radii.sm, 12);
      expect(Radii.md, 20);
      expect(Radii.lg, 28);
      expect(Radii.pill, greaterThan(100));
      expect(Radii.canvas, 24);
      expect(Radii.rMd.resolve(TextDirection.ltr).topLeft.x, 20);
    });

    test('elevation gets deeper from e1 to e3, e0 is flat', () {
      expect(Elevation.e0, isEmpty);
      expect(Elevation.e1.first.blurRadius,
          lessThan(Elevation.e2.first.blurRadius));
      expect(Elevation.e2.first.blurRadius,
          lessThan(Elevation.e3.first.blurRadius));
      // One light source: every shadow falls downward.
      for (final family in [Elevation.e1, Elevation.e2, Elevation.e3]) {
        expect(family.first.offset.dy, greaterThan(0));
      }
    });

    test('type scale descends step by step', () {
      const sizes = [
        TypeScale.display,
        TypeScale.title,
        TypeScale.heading,
        TypeScale.body,
        TypeScale.caption,
        TypeScale.micro,
      ];
      for (var i = 1; i < sizes.length; i++) {
        expect(sizes[i].fontSize, lessThan(sizes[i - 1].fontSize!));
      }
    });

    test('Urdu gets +2 px, a taller line and no letter-spacing', () {
      final en = TypeScale.body;
      final ur = TypeScale.forLanguage(en, urdu: true);
      expect(ur.fontSize! - en.fontSize!, 2);
      expect(ur.letterSpacing, 0);
      expect(ur.height! * ur.fontSize!, greaterThan(en.height! * en.fontSize!));
      expect(TypeScale.forLanguage(en, urdu: false), same(en));
      // Every step survives the Urdu transform.
      for (final style in [
        TypeScale.display,
        TypeScale.title,
        TypeScale.heading,
        TypeScale.body,
        TypeScale.caption,
        TypeScale.micro,
      ]) {
        expect(TypeScale.forLanguage(style, urdu: true).fontSize, isNotNull);
      }
    });

    test('text scale window is 0.9 – 1.5', () {
      expect(TypeScale.minScale, 0.9);
      expect(TypeScale.maxScale, 1.5);
    });

    test('motion durations climb and the camera timings are exact', () {
      const durations = [
        MotionTokens.tap,
        MotionTokens.quick,
        MotionTokens.standard,
        MotionTokens.emphasis,
        MotionTokens.camera,
        MotionTokens.cameraEnter,
        MotionTokens.reveal,
      ];
      for (var i = 1; i < durations.length; i++) {
        expect(durations[i].inMilliseconds,
            greaterThan(durations[i - 1].inMilliseconds));
      }
      // Blueprint §4: world open 900 ms, focus 620 ms, portal 720 ms.
      expect(MotionTokens.reveal.inMilliseconds, 900);
      expect(MotionTokens.camera.inMilliseconds, 620);
      expect(MotionTokens.cameraEnter.inMilliseconds, 720);
      expect(MotionTokens.tap.inMilliseconds, 90);
    });
  });

  group('Breakpoints', () {
    test('shortest-side boundaries', () {
      expect(breakpointFor(const Size(640, 359)), Breakpoint.compact);
      expect(breakpointFor(const Size(640, 360)), Breakpoint.phone);
      expect(breakpointFor(const Size(800, 599)), Breakpoint.phone);
      expect(breakpointFor(const Size(1024, 600)), Breakpoint.tablet);
      expect(breakpointFor(const Size(1024, 899)), Breakpoint.tablet);
      expect(breakpointFor(const Size(1280, 900)), Breakpoint.large);
    });

    test('the four golden landscape frames resolve as planned', () {
      expect(breakpointFor(const Size(640, 360)), Breakpoint.phone);
      expect(breakpointFor(const Size(800, 480)), Breakpoint.phone);
      expect(breakpointFor(const Size(1024, 600)), Breakpoint.tablet);
      expect(breakpointFor(const Size(1280, 800)), Breakpoint.tablet);
    });

    test('edge insets are 12 / 16 / 24 / 32', () {
      expect(edgeInset(Breakpoint.compact), 12);
      expect(edgeInset(Breakpoint.phone), 16);
      expect(edgeInset(Breakpoint.tablet), 24);
      expect(edgeInset(Breakpoint.large), 32);
      expect(insetsForSize(const Size(640, 360)).left, 16);
      expect(insetsForSize(const Size(640, 360), top: 10).top, 10);
    });

    test('column counts grow with the frame and never collapse to one', () {
      expect(
          contentColumns(640 - 32, minCard: minCardWidth(Breakpoint.phone)), 3);
      expect(
          contentColumns(800 - 32, minCard: minCardWidth(Breakpoint.phone)), 4);
      expect(contentColumns(1024 - 48, minCard: minCardWidth(Breakpoint.tablet)),
          5);
      expect(contentColumns(1280 - 64, minCard: minCardWidth(Breakpoint.large)),
          6);
      expect(contentColumns(200, minCard: 190), 2,
          reason: 'a narrow frame still shows two columns');
      expect(contentColumns(3000, minCard: 120), 6,
          reason: 'six columns is the ceiling');
      expect(contentColumns(0, minCard: 148), 2);
      expect(contentColumns(double.nan, minCard: 148), 2);
      expect(contentColumns(double.infinity, minCard: 148), 2);
    });

    test('the grid delegate clamps to the device minimum card width', () {
      final phone = gridDelegateForSize(const Size(640, 360), maxCard: 100)
          as SliverGridDelegateWithMaxCrossAxisExtent;
      expect(phone.maxCrossAxisExtent, minCardWidth(Breakpoint.phone));
      final large = gridDelegateForSize(const Size(1280, 800),
          maxCard: 190, aspect: 0.82, gutter: 10)
          as SliverGridDelegateWithMaxCrossAxisExtent;
      expect(large.maxCrossAxisExtent, 190);
      expect(large.childAspectRatio, 0.82);
      expect(large.crossAxisSpacing, 10);
    });

    test('a 360 dp tall frame is short, 480 dp is not', () {
      expect(isCompactHeightForSize(const Size(640, 360)), isTrue);
      expect(isCompactHeightForSize(const Size(800, 480)), isFalse);
      expect(navBarHeightForSize(const Size(640, 360)), 60);
      expect(navBarHeightForSize(const Size(800, 480)), 64);
    });

    test('tap targets are at least 48 dp, 56 for repeat taps', () {
      expect(kMinTapTarget, greaterThanOrEqualTo(48));
      expect(kChildTapTarget, greaterThanOrEqualTo(56));
    });
  });

  group('Landscape layout', () {
    testWidgets('the home grid shows more than two cards per row at 800x480',
        (tester) async {
      tester.view.physicalSize = const Size(800, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => GridView(
              gridDelegate:
                  appGridDelegate(context, maxCard: 190, aspect: 1, gutter: 12),
              children: List.generate(
                8,
                (i) => ColoredBox(
                    key: ValueKey('card$i'), color: Colors.white),
              ),
            ),
          ),
        ),
      ));

      final columns = <double>{};
      for (var i = 0; i < 8; i++) {
        final finder = find.byKey(ValueKey('card$i'));
        if (finder.evaluate().isEmpty) break;
        columns.add(tester.getTopLeft(finder).dx);
      }
      expect(columns.length, greaterThan(2),
          reason: 'the landscape grid still renders only two columns');
    });

    testWidgets('a scrolling landscape column does not overflow at 640x360',
        (tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: LandscapeColumn(
            scrollable: true,
            header: const SizedBox(height: 56),
            children: List.generate(
              12,
              (i) => SizedBox(
                  height: 96,
                  child: Text('row $i', style: const TextStyle(fontSize: 17))),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
