import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/art_library.dart';
import 'package:kids_drawing/island_screen.dart';
import 'package:kids_drawing/islands.dart';
import 'package:kids_drawing/skills_data.dart';
import 'package:kids_drawing/stories_data.dart';
import 'package:kids_drawing/world_map_screen.dart';

/// The world map is a promise: seven islands, each with content, each opening
/// the next. A promise that cannot be kept is the failure this file exists to
/// catch — the app has already shipped one locked-forever step (`colour1`),
/// and an island that names a page nobody can reach would be the same bug with
/// a nicer picture.
///
/// So the tests check the three claims that can silently rot:
///   1. every node names real content that the app can record finishing,
///   2. the unlock chain is walkable from a fresh install to all seven,
///   3. the map's layout keeps the islands apart at its own design size.
Future<void> _prefs() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await SharedPreferences.getInstance();
}

ProgressStore _freshProgress() {
  final progress = ProgressStore.instance;
  progress.resetForTest();
  progress.skillStars.clear();
  progress.pageSteps.clear();
  progress.storyPage.clear();
  return progress;
}

/// Finish a node exactly the way the app records it.
void _finish(ProgressStore progress, IslandNode node) {
  switch (node.kind) {
    case NodeKind.page:
      progress.pageSteps[node.contentId] = 1;
    case NodeKind.skill:
      progress.skillStars[node.contentId] = 1;
    case NodeKind.story:
      progress.storyPage[node.contentId] = 0;
    default:
      fail('a door cannot be finished, and must never count as a step');
  }
}

bool _isUrduScript(String text) => RegExp(r'[\u0600-\u06FF]').hasMatch(text);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await _prefs();
    AppSettings.instance.language = 'en';
  });

  tearDown(() {
    AppSettings.instance.language = 'en';
  });

  group('the islands are real', () {
    test('seven islands, seven ids, seven accents, seven silhouettes', () {
      expect(kIslands, hasLength(7));
      expect(kIslands.map((i) => i.id).toSet(), hasLength(7));
      expect(kIslands.map((i) => i.accent).toSet(), hasLength(7),
          reason: 'one accent per island, or the map loses its language');
      expect(kIslands.map((i) => i.landmark).toSet(), hasLength(7),
          reason: 'two islands sharing a silhouette are one island');
    });

    test('every island is named in both languages', () {
      for (final island in kIslands) {
        expect(island.nameEn.trim(), isNotEmpty, reason: island.id);
        expect(island.nameUr.trim(), isNotEmpty, reason: island.id);
        expect(island.nameUr, isNot(island.nameEn), reason: island.id);
        expect(_isUrduScript(island.nameUr), isTrue,
            reason: '${island.id} name is not in Urdu script');
        expect(island.taglineEn.trim(), isNotEmpty, reason: island.id);
        expect(_isUrduScript(island.taglineUr), isTrue,
            reason: '${island.id} tagline is not in Urdu script');
      }
    });

    test('every path node names content that exists', () {
      for (final island in kIslands) {
        for (final node in island.path) {
          expect(node.kind.isPath, isTrue,
              reason: '${island.id} has a door on its path');
          switch (node.kind) {
            case NodeKind.page:
              expect(
                  kColouringPages.any((p) => p.id == node.contentId), isTrue,
                  reason:
                      '${island.id} points at a page that does not exist: '
                      '${node.contentId}');
            case NodeKind.skill:
              expect(kSkills.any((s) => s.id == node.contentId), isTrue,
                  reason: '${island.id} points at a skill that does not '
                      'exist: ${node.contentId}');
            case NodeKind.story:
              expect(kStories.any((s) => s.id == node.contentId), isTrue,
                  reason: '${island.id} points at a story that does not '
                      'exist: ${node.contentId}');
            default:
              fail('a path node must be measurable');
          }
        }
      }
    });

    test('every node maps to a screen', () {
      for (final island in kIslands) {
        for (final node in island.path) {
          expect(screenFor(node), isNotNull, reason: node.contentId);
        }
        for (final door in island.doors) {
          expect(screenFor(door), isNotNull, reason: door.labelKey);
        }
      }
    });

    test('no island is thinner than six steps', () {
      // Bible §9.6: content beats decoration. An island that cannot fill a
      // path ships with lessons, not filler.
      for (final island in kIslands) {
        expect(island.path.length, greaterThanOrEqualTo(6),
            reason: '${island.id} has only ${island.path.length} steps');
      }
    });
  });

  group('the home nudge knows which world it means', () {
    test('sections whose content lives on an island are mapped', () {
      expect(islandForSection('colour')?.id, 'colour');
      expect(islandForSection('designs')?.id, 'colour');
      expect(islandForSection('games')?.id, 'colour');
      expect(islandForSection('stories')?.id, 'storybook');
      expect(islandForSection('learn')?.id, 'inventors');
    });

    test('studio work and the gallery belong to no island', () {
      // Drawing and the gallery are never locked and are reachable from
      // everywhere; sending a child to a world for them would be a lie.
      for (final section in ['draw', 'skills', 'gallery', 'islands', 'nonsense']) {
        expect(islandForSection(section), isNull, reason: section);
      }
    });

    test('every mapped island really is an island', () {
      for (final section in ['colour', 'designs', 'games', 'stories', 'learn']) {
        final island = islandForSection(section)!;
        expect(kIslands.contains(island), isTrue, reason: section);
      }
    });

    test('a mapped island that is still locked falls back to the activity', () {
      // Storybook Land is the fifth island; before it opens the home card must
      // not pretend the story step is inside a world the child cannot enter.
      final progress = _freshProgress();
      final island = islandForSection('stories')!;
      expect(islandUnlocked(kIslands.indexOf(island), progress), isFalse);
    });
  });

  group('the unlock chain', () {
    test('a fresh install has exactly one world open', () {
      final progress = _freshProgress();
      expect(islandUnlocked(0, progress), isTrue);
      for (var i = 1; i < kIslands.length; i++) {
        expect(islandUnlocked(i, progress), isFalse, reason: kIslands[i].id);
      }
      expect(openIslandCount(progress), 1);
    });

    test('three finished steps open the next island', () {
      final progress = _freshProgress();
      for (final node in kIslands[0].path.take(2)) {
        _finish(progress, node);
      }
      expect(islandUnlocked(1, progress), isFalse,
          reason: 'two steps is not three');
      _finish(progress, kIslands[0].path[2]);
      expect(islandUnlocked(1, progress), isTrue);
      expect(openIslandCount(progress), 2);
    });

    test('the whole chain walks from a fresh install to all seven', () {
      final progress = _freshProgress();
      for (var i = 0; i < kIslands.length; i++) {
        expect(islandUnlocked(i, progress), isTrue,
            reason: 'island $i (${kIslands[i].id}) was still locked after '
                'walking the chain');
        for (final node in kIslands[i].path.take(kIslandUnlockSteps)) {
          _finish(progress, node);
        }
      }
      expect(openIslandCount(progress), kIslands.length);
    });

    test('an island never closes again', () {
      final progress = _freshProgress();
      for (final node in kIslands[0].path.take(3)) {
        _finish(progress, node);
      }
      expect(islandUnlocked(1, progress), isTrue);
      // Finishing more (or playing with an older profile) must not re-lock it.
      for (final node in kIslands[0].path.skip(3)) {
        _finish(progress, node);
      }
      expect(islandUnlocked(1, progress), isTrue);
    });

    test('doors never count towards unlocking', () {
      final progress = _freshProgress();
      for (final island in kIslands) {
        for (final door in island.doors) {
          expect(door.kind.isCreativeDoor, isTrue,
              reason: '${island.id} has a measurable step (${door.kind}) in '
                  'its doors; measurable content belongs on the path');
          expect(door.isDone(progress), isFalse);
        }
        expect(island.doneCount(progress), 0);
      }
    });
  });

  group('the map fits on a screen', () {
    test('the map is landscape, because the app is', () {
      // The manifest pins sensorLandscape and main() asks for it too. A map
      // designed for a portrait phone would be a column inside a wide window.
      expect(WorldMapScreen.designSize.width,
          greaterThan(WorldMapScreen.designSize.height));
    });

    test('no two islands overlap at the design size', () {
      const size = WorldMapScreen.designSize;
      const button = WorldMapScreen.buttonSize;
      for (var a = 0; a < kIslands.length; a++) {
        for (var b = a + 1; b < kIslands.length; b++) {
          final first = Offset(kIslands[a].spot.dx * size.width,
              kIslands[a].spot.dy * size.height);
          final second = Offset(kIslands[b].spot.dx * size.width,
              kIslands[b].spot.dy * size.height);
          final dx = (first.dx - second.dx).abs();
          final dy = (first.dy - second.dy).abs();
          final clear = dx >= button.width || dy >= button.height;
          expect(clear, isTrue,
              reason: '${kIslands[a].id} and ${kIslands[b].id} sit '
                  '${dx.toStringAsFixed(0)}×${dy.toStringAsFixed(0)} apart; '
                  'a ${button.width}×${button.height} button needs that much '
                  'or more in one direction');
        }
      }
    });

    test('every island sits fully inside the map', () {
      const size = WorldMapScreen.designSize;
      const button = WorldMapScreen.buttonSize;
      for (final island in kIslands) {
        final centreX = island.spot.dx * size.width;
        final centreY = island.spot.dy * size.height;
        expect(centreX - button.width / 2, greaterThanOrEqualTo(0),
            reason: island.id);
        expect(centreX + button.width / 2, lessThanOrEqualTo(size.width),
            reason: island.id);
        expect(centreY - button.height / 2, greaterThanOrEqualTo(0),
            reason: island.id);
        expect(centreY + button.height / 2, lessThanOrEqualTo(size.height),
            reason: island.id);
      }
    });

    test('islands are spread out, not clustered', () {
      const size = WorldMapScreen.designSize;
      final centres = [
        for (final island in kIslands)
          Offset(island.spot.dx * size.width, island.spot.dy * size.height)
      ];
      var nearest = double.infinity;
      for (var a = 0; a < centres.length; a++) {
        for (var b = a + 1; b < centres.length; b++) {
          nearest = math.min(nearest, (centres[a] - centres[b]).distance);
        }
      }
      expect(nearest, greaterThan(120),
          reason: 'the closest pair is ${nearest.toStringAsFixed(0)} dp apart');
    });
  });

  group('the map screen', () {
    testWidgets('shows all seven islands, locked ones say so', (tester) async {
      _freshProgress();
      await tester.binding.setSurfaceSize(const Size(900, 420));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
          const MaterialApp(home: WorldMapScreen()));
      await tester.pump();

      for (final island in kIslands) {
        expect(find.byKey(Key('island-${island.id}')), findsOneWidget,
            reason: '${island.id} is not on the map');
      }
      // One open island, six locked.
      expect(find.byIcon(Icons.lock_rounded), findsNWidgets(6));
      expect(find.text('Colour Kingdom'), findsOneWidget);
    });

    testWidgets('a locked island explains itself and opens nothing',
        (tester) async {
      _freshProgress();
      await tester.binding.setSurfaceSize(const Size(900, 420));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MaterialApp(home: WorldMapScreen()));
      await tester.pump();

      await tester.tap(find.byKey(const Key('island-forest')));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('Colour Kingdom'), findsWidgets,
          reason: 'the dialog names the island that opens this one');
      expect(find.byType(IslandScreen), findsNothing);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('an open island opens its path', (tester) async {
      _freshProgress();
      await tester.binding.setSurfaceSize(const Size(900, 420));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MaterialApp(home: WorldMapScreen()));
      await tester.pump();

      await tester.tap(find.byKey(const Key('island-colour')));
      await tester.pumpAndSettle();

      expect(find.byType(IslandScreen), findsOneWidget);
      expect(find.text('The path'), findsOneWidget);
      expect(find.text('Apple'), findsWidgets);
    });

    testWidgets('the studio door is on the map before any island opens',
        (tester) async {
      _freshProgress();
      await tester.binding.setSurfaceSize(const Size(900, 420));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MaterialApp(home: WorldMapScreen()));
      await tester.pump();

      // Bible §9.3: nothing creative is ever locked, on any screen, ever.
      expect(find.byKey(const Key('map-studio')), findsOneWidget);
      expect(screenFor(const IslandNode.studio()), isA<FreeDrawScreen>());
    });

    testWidgets('the map speaks Urdu in Urdu mode', (tester) async {
      _freshProgress();
      AppSettings.instance.language = 'ur';
      await tester.binding.setSurfaceSize(const Size(900, 420));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MaterialApp(home: WorldMapScreen()));
      await tester.pump();

      expect(find.text('رنگوں کی بادشاہت'), findsOneWidget);
      expect(find.text('Colour Kingdom'), findsNothing);
      expect(find.text('جانوروں کا جنگل'), findsOneWidget);
    });
  });
}
