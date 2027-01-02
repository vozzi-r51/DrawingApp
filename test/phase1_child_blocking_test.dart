import 'dart:io';
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/daily.dart';
import 'package:kids_drawing/games.dart';
import 'package:kids_drawing/main.dart';
import 'package:kids_drawing/profile.dart';
import 'package:kids_drawing/skills_screen.dart';
import 'package:kids_drawing/stories_data.dart';
import 'package:kids_drawing/stories_screen.dart';

/// Phase 1 — the six bugs that block a child, each pinned to the behaviour a
/// child needs rather than to the code that happens to produce it today.
///
/// Every group here failed before its fix; the reason each one was failing is
/// in the comment above it.
Future<void> _freshStore() async {
  SharedPreferences.setMockInitialValues({});
  await PlayerStore.instance.resetPath();
  PlayerStore.instance.profile = ChildProfile(name: 'Ayesha', age: 5);
  await ProgressStore.instance.load();
  ProgressStore.instance.resetForTest();
}

void main() {
  group('1. the gallery is never locked', () {
    test('a brand-new child can open the gallery', () async {
      await _freshStore();
      // Before the fix the gallery sat at the end of the adventure path, so a
      // child who had drawn nothing was refused entry to their own art.
      expect(PlayerStore.instance.isUnlocked('gallery'), isTrue);
      expect(PlayerStore.instance.unlockedSections(), contains('gallery'));
    });

    test('the path still opens gently — designs wait their turn', () async {
      await _freshStore();
      expect(PlayerStore.instance.isUnlocked('draw'), isTrue);
      expect(PlayerStore.instance.isUnlocked('designs'), isFalse);
    });
  });

  group('2. a bucket fill counts for story and skill progress', () {
    test('a page coloured with the bucket can move the story on', () {
      // A fill clears the brush strokes, so stroke points stay at zero.
      expect(storyPageReady(strokePoints: 0, fills: 1), isTrue);
      expect(storyPageReady(strokePoints: 0, fills: 0), isFalse,
          reason: 'an untouched page must not count');
      expect(storyPageReady(strokePoints: kStoryCoverageNeeded, fills: 0),
          isTrue);
    });

    test('a bucket fill earns the skill star', () {
      expect(skillStepReady(points: 0, fills: 1, needed: 32), isTrue);
      expect(skillStepReady(points: 0, fills: 0, needed: 32), isFalse);
      expect(skillStepReady(points: 32, fills: 0, needed: 32), isTrue);
    });
  });

  group('3. a story never borrows another story’s audio', () {
    test('honey-hunt has no recordings, so it stays silent', () {
      // Bobo's story is story 4; there are no bobo/story4 clips on disk. It
      // used to fall through to story 1 and play Noor's pages instead.
      expect(storyClipKeyFor('honey-hunt', 0), isNull);

      final honey = kStories.firstWhere((s) => s.id == 'honey-hunt');
      expect(honey.narrator, 'bobo');
    });

    test('the three recorded stories keep their own clip numbers', () {
      expect(storyClipKeyFor('lost-star', 0), 'story1_p1');
      expect(storyClipKeyFor('rainbow-rocket', 2), 'story2_p3');
      expect(storyClipKeyFor('fairy-garden', 5), 'story3_p6');
    });

    test('every clip a story asks for belongs to that story', () {
      for (final story in kStories) {
        final prefix = storyClipKeyFor(story.id, 0);
        if (prefix == null) continue;
        expect(prefix.endsWith('_p1'), isTrue);
        // The number in the clip key must not collide with another story.
        final numbers = <String>{};
        for (final other in kStories) {
          final key = storyClipKeyFor(other.id, 0);
          if (key == null) continue;
          expect(numbers.add(key), isTrue,
              reason: '${other.id} reuses the clip family $key');
        }
      }
    });
  });

  group('4. every game celebrates and can be played again', () {
    test('levels stop at three', () {
      expect(kGameLevels, 3);
      expect(gameLevelAfterWin(1), 2);
      expect(gameLevelAfterWin(2), 3);
      expect(gameLevelAfterWin(3), 3);
      expect(gameLevelAfterWin(7), kGameLevels);
    });

    test('all ten games show the celebration overlay when finished', () {
      // Five games were built without the overlay, so finishing the last level
      // only changed a line of text. Reading the source is the only way to
      // guard all ten without solving every game in a test.
      final source = File('lib/games.dart').readAsStringSync();
      final overlays = RegExp(r'_Celebration\(').allMatches(source).length;
      expect(overlays, greaterThanOrEqualTo(11),
          reason: 'ten games plus the class definition');
      final replays = RegExp(r'onReplay:').allMatches(source).length;
      expect(replays, greaterThanOrEqualTo(10),
          reason: 'every game needs a Play Again route');
    });
  });

  group('5. story page counts are honest', () {
    test('a fresh child has read nothing', () async {
      await _freshStore();
      expect(ProgressStore.instance.storyPagesRead('lost-star'), 0);
      // Before the fix every unread story counted as one page (0 + 1).
      expect(ProgressStore.instance.totalStoryPagesRead, 0);
    });

    test('counts never go past the end of a story', () async {
      await _freshStore();
      await ProgressStore.instance.unlockPage('lost-star', 99);
      final story = kStories.firstWhere((s) => s.id == 'lost-star');
      expect(ProgressStore.instance.storyPagesRead('lost-star'),
          story.pages.length);
      expect(ProgressStore.instance.totalStoryPagesRead,
          lessThanOrEqualTo(kStories.fold<int>(0, (a, s) => a + s.pages.length)));
    });

    test('reading every page is exactly the story length', () async {
      await _freshStore();
      final story = kStories.firstWhere((s) => s.id == 'lost-star');
      await ProgressStore.instance.unlockPage('lost-star', story.pages.length);
      expect(ProgressStore.instance.storyPagesRead('lost-star'),
          story.pages.length);
    });
  });

  group('6. today’s job is done only when the job is done', () {
    testWidgets('opening the daily card does not finish it', (tester) async {
      // A tall frame so the home list builds the card (children are laid out
      // lazily and an off-screen card is not in the element tree).
      tester.view.physicalSize = const Size(700, 2200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      // load() reads the (empty) mock preferences, so onboarded must be set
      // after it or the app opens on onboarding instead of home.
      await PlayerStore.instance.load();
      PlayerStore.instance.onboarded = true;
      await ProgressStore.instance.load();
      AppSettings.instance.language = 'en';

      await tester.pumpWidget(const KidsDrawingApp());
      await tester.pump();

      final task = todaysTask;
      expect(ProgressStore.instance.dailyDoneToday, isFalse);

      final card = find.text(task.title(false));
      expect(card, findsWidgets);
      await tester.ensureVisible(card.first);
      await tester.pump();
      await tester.tap(card.first, warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Opening a job is not finishing a job.
      expect(ProgressStore.instance.dailyDoneToday, isFalse);
    });
  });
}
