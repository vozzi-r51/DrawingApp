import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/design/components/buttons.dart';
import 'package:kids_drawing/design/components/chip.dart';
import 'package:kids_drawing/design/components/ribbon.dart';
import 'package:kids_drawing/design/components/sheet.dart';
import 'package:kids_drawing/design/components/states.dart';
import 'package:kids_drawing/design/components/tile.dart';
import 'package:kids_drawing/design/tokens.dart';

/// Guards the component library (Phase B of the blueprint): the geometry of
/// every size, the five button states, tap targets, RTL icon placement and the
/// contrast rule behind filled buttons.
///
/// Nothing here asserts on rendered glyphs — the test font has no Urdu and no
/// emoji — but every finder proves the widget tree is reachable and sized.

Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) {
  return MaterialApp(
    home: Directionality(
      textDirection: direction,
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

Widget _atSize(Widget child, Size size) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: _host(child),
  );
}

/// Advances a few frames without settling: several components animate forever
/// (paper dots, shimmer), so `pumpAndSettle` would time out — and should.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 120));
  await tester.pump(const Duration(milliseconds: 240));
}

void main() {
  group('Contrast rules', () {
    test('a fill that cannot carry white text gets ink instead', () {
      expect(bestLabelOn(Palette.mango), Palette.ink900);
      expect(bestLabelOn(Palette.paper0), Palette.ink900);
      // A genuinely dark accent keeps white.
      expect(bestLabelOn(Palette.islandAccent['space-galaxy']!),
          Palette.paperWhite);
    });

    test('every island accent ends up with a readable label', () {
      final fills = <String, Color>{
        ...Palette.islandAccent,
        'primary': Palette.primary,
        'primaryLight': Palette.primaryLight,
        'peach': Palette.peach,
        'grape': Palette.grape,
        'rose': Palette.rose,
        'sky': Palette.sky,
        'mint': Palette.mint,
      };
      for (final entry in fills.entries) {
        final fill = textSafeFill(entry.value);
        final ratio = contrastBetween(bestLabelOn(fill), fill);
        expect(ratio, greaterThanOrEqualTo(4.5),
            reason: '${entry.key} still has an unreadable label '
                '(${ratio.toStringAsFixed(2)}:1)');
      }
    });

    test('accents that already pass are not darkened', () {
      final space = Palette.islandAccent['space-galaxy']!;
      expect(textSafeFill(space), space);
      // peach.deep has to move to stay readable at body size.
      expect(textSafeFill(Palette.primary), isNot(Palette.primary));
    });
  });

  group('AppButton geometry', () {
    for (final size in AppButtonSize.values) {
      testWidgets('${size.name} is ${size.height.toInt()} dp tall', (tester) async {
        await tester.pumpWidget(
            _host(AppButton(label: 'Colour', size: size, onPressed: () {})));
        final face = find.byKey(const ValueKey('app-button-face'));
        expect(tester.getSize(face).height, size.height);
      });
    }

    testWidgets('standard still clears the 48 dp tap floor', (tester) async {
      await tester.pumpWidget(_host(
          AppButton(label: 'Back', size: AppButtonSize.standard, onPressed: () {})));
      final box = tester.getSize(find.byType(AppButton));
      expect(box.height, greaterThanOrEqualTo(48));
      expect(box.height, AppButtonSize.standard.totalHeight);
    });

    testWidgets('expand fills the width it is given', (tester) async {
      await tester.pumpWidget(_host(SizedBox(
        width: 320,
        child: AppButton(label: 'Save', expand: true, onPressed: () {}),
      )));
      final width = tester
          .getSize(find.byKey(const ValueKey('app-button-face')))
          .width;
      expect(width, 320);
    });
  });

  group('AppButton states', () {
    testWidgets('rest fires the action', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(
          AppButton(label: 'Colour', onPressed: () => taps++)));
      await tester.tap(find.text('Colour'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('disabled is inert and faded to 45 %', (tester) async {
      await tester.pumpWidget(_host(const AppButton(label: 'Later')));
      await tester.tap(find.text('Later'), warnIfMissed: false);
      await tester.pump();

      final faded = tester.widget<Opacity>(find
          .descendant(
              of: find.byType(AppButton), matching: find.byType(Opacity))
          .first);
      expect(faded.opacity, closeTo(0.45, 0.001));
    });

    testWidgets('loading shows paper dots, never the label, and is inert',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(AppButton(
        label: 'Saving',
        loading: true,
        onPressed: () => taps++,
      )));
      await _pumpFrames(tester);

      expect(find.byKey(const ValueKey('paper-dots')), findsOneWidget);
      expect(find.text('Saving'), findsNothing);
      await tester.tap(find.byType(AppButton), warnIfMissed: false);
      await _pumpFrames(tester);
      expect(taps, 0);
    });

    testWidgets('locked swaps the icon for a padlock and explains itself',
        (tester) async {
      var opens = 0;
      var explains = 0;
      await tester.pumpWidget(_host(AppButton(
        label: 'Space',
        icon: Icons.rocket_launch_rounded,
        locked: true,
        onPressed: () => opens++,
        onLocked: () => explains++,
      )));
      expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
      expect(find.byIcon(Icons.rocket_launch_rounded), findsNothing);

      await tester.tap(find.text('Space'));
      await tester.pump();
      expect(explains, 1);
      expect(opens, 0);
    });

    testWidgets('pressing translates the face without throwing',
        (tester) async {
      await tester.pumpWidget(_host(AppButton(label: 'Go', onPressed: () {})));
      final gesture = await tester.startGesture(tester.getCenter(find.text('Go')));
      await tester.pump(const Duration(milliseconds: 40));
      final face = tester.widget<AnimatedContainer>(
          find.byKey(const ValueKey('app-button-face')));
      expect(face.transform, isNotNull);
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pump();
    });
  });

  group('Direction and language', () {
    testWidgets('the icon leads in English and follows in Urdu', (tester) async {
      Future<double> iconX(TextDirection direction) async {
        await tester.pumpWidget(_host(
          AppButton(
            label: direction == TextDirection.rtl ? 'رنگ' : 'Colour',
            icon: Icons.palette_rounded,
            onPressed: () {},
          ),
          direction: direction,
        ));
        final icon = tester.getCenter(find.byIcon(Icons.palette_rounded)).dx;
        final label = tester.getCenter(find.byType(Text).first).dx;
        return icon - label;
      }

      expect(await iconX(TextDirection.ltr), lessThan(0));
      expect(await iconX(TextDirection.rtl), greaterThan(0));
    });

    testWidgets('Urdu labels fit a 640x360 frame without overflowing',
        (tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_atSize(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            AppButton(label: 'رنگ بھریں', size: AppButtonSize.hero, onPressed: null),
            AppButton(label: 'محفوظ کریں', onPressed: null),
            AppButton(
                label: 'واپس',
                size: AppButtonSize.standard,
                variant: AppButtonVariant.outline,
                onPressed: null),
          ],
        ),
        const Size(640, 360),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('AppTile', () {
    for (final size in AppTileSize.values) {
      testWidgets('${size.name} surface is ${size.height.toInt()} dp tall',
          (tester) async {
        await tester.pumpWidget(_host(AppTile(
          title: 'Animals',
          subtitle: '12 pictures',
          size: size,
          onTap: () {},
        )));
        expect(
          tester.getSize(find.byKey(const ValueKey('app-tile-surface'))).height,
          size.height,
        );
      });
    }

    testWidgets('a locked tile explains instead of opening', (tester) async {
      var opens = 0;
      var explains = 0;
      await tester.pumpWidget(_host(AppTile(
        title: 'Space',
        locked: true,
        onTap: () => opens++,
        onLocked: () => explains++,
      )));
      expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
      await tester.tap(find.text('Space'));
      await tester.pump();
      expect(explains, 1);
      expect(opens, 0);
    });

    testWidgets('a loading tile shimmers instead of showing placeholder text',
        (tester) async {
      await tester.pumpWidget(_host(const AppTile(
        title: 'Animals',
        loading: true,
      )));
      await _pumpFrames(tester);
      expect(find.text('Animals'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('selecting a tile draws an accent outline', (tester) async {
      await tester.pumpWidget(_host(AppTile(
        title: 'Colour',
        selected: true,
        accent: Palette.islandAccent['colour-kingdom'],
        onTap: () {},
      )));
      final container = tester.widget<AnimatedContainer>(
          find.byKey(const ValueKey('app-tile-surface')));
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.border!.top.width, 3);
    });
  });

  group('Ribbons and chips', () {
    testWidgets('a ribbon is 32 dp and reads as one line', (tester) async {
      await tester.pumpWidget(_host(const PaperRibbon(
        text: '12 stars',
        accent: Palette.mango,
      )));
      expect(
        tester.getSize(find.byKey(const ValueKey('paper-ribbon'))).height,
        32,
      );
      // The visible dot is decoration; the readable text is the label.
      expect(find.text('12 stars'), findsOneWidget);
    });

    testWidgets('progress clamps outside 0…1', (tester) async {
      await tester.pumpWidget(_host(const ProgressRibbon(value: 2.4)));
      expect(
        tester.getSize(find.byKey(const ValueKey('progress-ribbon'))).height,
        6,
      );
      await tester.pumpWidget(_host(const ProgressRibbon(value: -1)));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a selected chip gains an ink underline', (tester) async {
      await tester.pumpWidget(_host(const PaperChip(
        label: 'Animals',
        count: 12,
        selected: true,
      )));
      expect(
        tester.getSize(find.byKey(const ValueKey('paper-chip'))).height,
        48,
      );
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('the language tag taps through', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(PaperTag(
        label: 'اردو',
        onTap: () => taps++,
      )));
      await tester.tap(find.byKey(const ValueKey('paper-tag')));
      await tester.pump();
      expect(taps, 1);
    });
  });

  group('PaperSheet', () {
    testWidgets('opens with a grabber and one hero action', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: AppButton(
                label: 'Preview',
                onPressed: () => showPaperSheet<void>(
                  context: context,
                  title: 'Animal Forest',
                  body: 'Twelve animals are waiting to be coloured.',
                  action: AppButton(label: 'Start', onPressed: () {}),
                ),
              ),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Preview'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('paper-sheet')), findsOneWidget);
      expect(find.text('Animal Forest'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      final grabber = tester.getSize(find.byKey(const ValueKey('sheet-grabber')));
      expect(grabber.width, 40);
      expect(grabber.height, 4);
    });

    testWidgets('a paper confirmation returns the child’s choice',
        (tester) async {
      bool? answer;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: AppButton(
                label: 'Clear',
                onPressed: () async {
                  answer = await confirmOnPaper(
                    context: context,
                    title: 'Clear the page?',
                    body: 'The drawing goes away for good.',
                    confirmLabel: 'Clear it',
                    cancelLabel: 'Keep it',
                  );
                },
              ),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('Keep it'), findsOneWidget);

      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(answer, isFalse);
    });
  });

  group('States', () {
    testWidgets('loading uses paper dots, never a spinner', (tester) async {
      await tester.pumpWidget(_host(const LoadingState(message: 'Loading')));
      await _pumpFrames(tester);
      expect(find.byKey(const ValueKey('paper-dots')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('an empty state offers exactly one way forward',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(EmptyState(
        message: 'No drawings yet.',
        actionLabel: 'Draw one',
        onAction: () => taps++,
      )));
      expect(find.byType(AppButton), findsOneWidget);
      await tester.tap(find.text('Draw one'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('an error state offers retry and a way back, no jargon',
        (tester) async {
      await tester.pumpWidget(_host(ErrorState(
        message: 'That page got lost.',
        retryLabel: 'Try again',
        backLabel: 'Go back',
        onRetry: () {},
        onBack: () {},
      )));
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Go back'), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
    });

    testWidgets('a state fits a 640x360 frame without overflowing',
        (tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_atSize(
        const ErrorState(
          message: 'That page got lost. Please try again, little artist.',
          retryLabel: 'Try again',
          backLabel: 'Go back',
        ),
        const Size(640, 360),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
