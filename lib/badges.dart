import 'app_state.dart';
import 'profile.dart';
import 'stories_data.dart';

/// Reward badges — the child's own shelf of little trophies.
///
/// Every badge is worked out from progress already stored on the device
/// (stars, drawings, story pages, first steps, streak). Nothing is
/// uploaded, nothing expires, and a badge can never be "lost": once it is
/// earned it stays earned, even if the child later deletes a drawing.
enum BadgeKind {
  drawings,
  stars,
  steps,
  storyPages,
  storyFinished,
  allStories,
  skillsTried,
  streak,
}

class Badge {
  const Badge({
    required this.id,
    required this.emoji,
    required this.nameEn,
    required this.nameUr,
    required this.howEn,
    required this.howUr,
    required this.kind,
    required this.target,
  });

  final String id;
  final String emoji;
  final String nameEn;
  final String nameUr;

  /// How to earn it, in one short line for the parent and the child.
  final String howEn;
  final String howUr;

  final BadgeKind kind;
  final int target;

  String name(bool urdu) => urdu ? nameUr : nameEn;
  String how(bool urdu) => urdu ? howUr : howEn;
}

/// How many story pages the child has read in one story.
int _storyPagesRead(String storyId) {
  final store = ProgressStore.instance;
  final story = kStories.firstWhere((s) => s.id == storyId);
  final unlocked = store.unlockedPage(storyId);
  final max = story.pages.length - 1;
  if (unlocked < 0) return 0;
  return unlocked > max ? max : unlocked;
}

/// How far along the child is on a badge right now (always ≥ 0).
int badgeProgress(Badge badge) {
  final progress = ProgressStore.instance;
  final player = PlayerStore.instance;
  switch (badge.kind) {
    case BadgeKind.drawings:
      return progress.gallery.length;
    case BadgeKind.stars:
      return progress.totalStars;
    case BadgeKind.steps:
      return kAdventure.where((s) => player.isDone(s.id)).length;
    case BadgeKind.storyPages:
      var pages = 0;
      for (final story in kStories) {
        pages += _storyPagesRead(story.id);
      }
      return pages;
    case BadgeKind.storyFinished:
      return kStories
          .where((story) =>
              progress.unlockedPage(story.id) >= story.pages.length - 1)
          .length;
    case BadgeKind.allStories:
      return kStories
          .where((story) =>
              progress.unlockedPage(story.id) >= story.pages.length - 1)
          .length;
    case BadgeKind.skillsTried:
      return progress.skillStars.values.where((s) => s > 0).length;
    case BadgeKind.streak:
      return progress.dailyStreak;
  }
}

bool badgeUnlocked(Badge badge) => badgeProgress(badge) >= badge.target;

/// The shelf, easiest first.
const List<Badge> kBadges = [
  Badge(
    id: 'step-1',
    emoji: '🧩',
    nameEn: 'First step',
    nameUr: 'پہلا قدم',
    howEn: 'Finish one first step on the adventure path.',
    howUr: 'مہم کا ایک پہلا قدم مکمل کرو۔',
    kind: BadgeKind.steps,
    target: 1,
  ),
  Badge(
    id: 'draw-1',
    emoji: '🎨',
    nameEn: 'First picture',
    nameUr: 'پہلی تصویر',
    howEn: 'Save your very first drawing.',
    howUr: 'اپنی پہلی ڈرائنگ محفوظ کرو۔',
    kind: BadgeKind.drawings,
    target: 1,
  ),
  Badge(
    id: 'page-3',
    emoji: '📖',
    nameEn: 'Story pages',
    nameUr: 'کہانی کے صفحے',
    howEn: 'Colour three story pages.',
    howUr: 'کہانی کے تین صفحے رنگو۔',
    kind: BadgeKind.storyPages,
    target: 3,
  ),
  Badge(
    id: 'streak-3',
    emoji: '🔥',
    nameEn: 'Three days',
    nameUr: 'تین دن',
    howEn: "Finish today's job three days in a row.",
    howUr: 'تین دن لگاتار آج کا کام مکمل کرو۔',
    kind: BadgeKind.streak,
    target: 3,
  ),
  Badge(
    id: 'star-10',
    emoji: '⭐',
    nameEn: 'Ten stars',
    nameUr: 'دس ستارے',
    howEn: 'Collect ten stars in Art Lab.',
    howUr: 'آرٹ لیب میں دس ستارے جمع کرو۔',
    kind: BadgeKind.stars,
    target: 10,
  ),
  Badge(
    id: 'skill-5',
    emoji: '✏️',
    nameEn: 'Five skills',
    nameUr: 'پانچ ہنر',
    howEn: 'Try five different Art Lab skills.',
    howUr: 'آرٹ لیب کے پانچ مختلف ہنر آزماؤ۔',
    kind: BadgeKind.skillsTried,
    target: 5,
  ),
  Badge(
    id: 'story-1',
    emoji: '🏅',
    nameEn: 'One whole story',
    nameUr: 'ایک پوری کہانی',
    howEn: 'Colour every page of any story.',
    howUr: 'کسی بھی کہانی کے سارے صفحے رنگو۔',
    kind: BadgeKind.storyFinished,
    target: 1,
  ),
  Badge(
    id: 'draw-5',
    emoji: '🖼️',
    nameEn: 'Five pictures',
    nameUr: 'پانچ تصویریں',
    howEn: 'Save five drawings in the gallery.',
    howUr: 'گیلری میں پانچ ڈرائنگز محفوظ کرو۔',
    kind: BadgeKind.drawings,
    target: 5,
  ),
  Badge(
    id: 'step-all',
    emoji: '🗺️',
    nameEn: 'Whole adventure',
    nameUr: 'پوری مہم',
    howEn: 'Finish all the first steps.',
    howUr: 'سارے پہلے قدم مکمل کرو۔',
    kind: BadgeKind.steps,
    target: 8,
  ),
  Badge(
    id: 'star-50',
    emoji: '🌟',
    nameEn: 'Fifty stars',
    nameUr: 'پچاس ستارے',
    howEn: 'Collect fifty stars in Art Lab.',
    howUr: 'آرٹ لیب میں پچاس ستارے جمع کرو۔',
    kind: BadgeKind.stars,
    target: 50,
  ),
  Badge(
    id: 'streak-7',
    emoji: '🚀',
    nameEn: 'Seven days',
    nameUr: 'سات دن',
    howEn: "Finish today's job seven days in a row.",
    howUr: 'سات دن لگاتار آج کا کام مکمل کرو۔',
    kind: BadgeKind.streak,
    target: 7,
  ),
  Badge(
    id: 'stories-all',
    emoji: '🏛️',
    nameEn: 'Every story',
    nameUr: 'ساری کہانیاں',
    howEn: 'Colour every page of all four stories.',
    howUr: 'چاروں کہانیوں کے سارے صفحے رنگو۔',
    kind: BadgeKind.allStories,
    target: 4,
  ),
];

/// How many badges are earned right now.
int unlockedBadgeCount() => kBadges.where(badgeUnlocked).length;

/// Badges the child can see progress on: locked ones, nearest first.
List<Badge> badgesInProgress() {
  final locked = kBadges.where((b) => !badgeUnlocked(b)).toList()
    ..sort((a, b) =>
        (badgeProgress(b) / b.target).compareTo(badgeProgress(a) / a.target));
  return locked;
}
