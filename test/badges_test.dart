import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/badges.dart';
import 'package:kids_drawing/stories_data.dart';

ProgressStore get store => ProgressStore.instance;

/// Clears the on-device progress the badges look at.
void resetProgress() {
  store.skillStars.clear();
  store.storyPage.clear();
  store.gallery.clear();
  store.dailyDate = null;
  store.dailyStreak = 0;
}

void main() {
  setUp(resetProgress);
  tearDown(resetProgress);

  group('reward badges', () {
    test('there are twelve, each unique and bilingual', () {
      expect(kBadges.length, 12);
      expect(kBadges.map((b) => b.id).toSet().length, kBadges.length);
      for (final badge in kBadges) {
        expect(badge.emoji.trim(), isNotEmpty, reason: badge.id);
        expect(badge.nameEn.trim(), isNotEmpty, reason: badge.id);
        expect(badge.nameUr.trim(), isNotEmpty, reason: badge.id);
        expect(badge.howEn.trim(), isNotEmpty, reason: badge.id);
        expect(badge.howUr.trim(), isNotEmpty, reason: badge.id);
        expect(badge.target, greaterThan(0), reason: badge.id);
      }
    });

    test('a fresh child has nothing yet', () {
      expect(unlockedBadgeCount(), 0);
      for (final badge in kBadges) {
        expect(badgeProgress(badge), 0, reason: badge.id);
        expect(badgeUnlocked(badge), isFalse, reason: badge.id);
      }
    });

    test('stars, skills, drawings and the streak unlock real badges', () {
      store.skillStars['fm-01'] = 3;
      store.skillStars['fm-02'] = 3;
      store.skillStars['fm-03'] = 3;
      store.skillStars['fm-04'] = 3;
      store.skillStars['fm-05'] = 1;
      expect(store.totalStars, 13);

      final starBadge = kBadges.firstWhere((b) => b.id == 'star-10');
      expect(badgeUnlocked(starBadge), isTrue);
      final skillBadge = kBadges.firstWhere((b) => b.id == 'skill-5');
      expect(badgeUnlocked(skillBadge), isTrue);

      store.gallery.add([<String, dynamic>{}]);
      final firstPicture = kBadges.firstWhere((b) => b.id == 'draw-1');
      expect(badgeUnlocked(firstPicture), isTrue);
      final fivePictures = kBadges.firstWhere((b) => b.id == 'draw-5');
      expect(badgeUnlocked(fivePictures), isFalse);
      expect(badgeProgress(fivePictures), 1);

      store.dailyStreak = 3;
      final threeDays = kBadges.firstWhere((b) => b.id == 'streak-3');
      expect(badgeUnlocked(threeDays), isTrue);
      final sevenDays = kBadges.firstWhere((b) => b.id == 'streak-7');
      expect(badgeUnlocked(sevenDays), isFalse);

      expect(unlockedBadgeCount(), greaterThanOrEqualTo(4));
    });

    test('finishing a story unlocks the story badges', () {
      final finished = kBadges.firstWhere((b) => b.id == 'story-1');
      for (final story in kStories) {
        store.storyPage.clear();
        // The last page is the ending: one page short is not finished.
        // (Until Phase 1 the badge arrived a page early, so the story badge
        // and the parent report disagreed about what "read it all" means.)
        store.storyPage[story.id] = story.pages.length - 1;
        expect(badgeUnlocked(finished), isFalse,
            reason: '${story.id} has one page left');
        store.storyPage[story.id] = story.pages.length;
        expect(badgeUnlocked(finished), isTrue);
      }
      final everyStory = kBadges.firstWhere((b) => b.id == 'stories-all');
      expect(badgeUnlocked(everyStory), isFalse);
      for (final story in kStories) {
        store.storyPage[story.id] = story.pages.length;
      }
      expect(badgeUnlocked(everyStory), isTrue);
    });

    test('the in-progress list only holds locked badges, nearest first', () {
      store.dailyStreak = 2; // 2 / 3 on the three-day badge
      final coming = badgesInProgress();
      expect(coming.every((b) => !badgeUnlocked(b)), isTrue);
      expect(coming.first.id, 'streak-3');
      expect(coming.length, kBadges.length);
    });
  });
}
