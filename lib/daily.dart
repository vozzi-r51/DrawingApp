import 'art_library.dart';
import 'skills_data.dart';
import 'stories_data.dart';

/// A tiny, calm "today's job" for the home screen.
///
/// The task is picked from the whole app by the calendar date, so it
/// changes every day with **no network, no account and no server** — the
/// same day always gives the same task, even offline. There is no timer
/// and no penalty: a missed day simply chooses a new task tomorrow.
class DailyTask {
  const DailyTask({
    required this.kind,
    required this.section,
    required this.emoji,
    required this.titleEn,
    required this.titleUr,
    required this.hintEn,
    required this.hintUr,
    this.pageId,
    this.skillId,
    this.storyId,
    this.gameId,
  });

  /// page | story | skill | game | draw
  final String kind;

  /// Section id understood by the app shell: designs, stories, skills,
  /// games, draw.
  final String section;

  final String emoji;
  final String titleEn;
  final String titleUr;
  final String hintEn;
  final String hintUr;

  /// Only for [kind] == 'page': the exact colouring page to open.
  final String? pageId;

  /// The exact activity this job names, so finishing *that* activity can mark
  /// the job done. Null for [kind] == 'draw', which any saved picture finishes.
  final String? skillId;
  final String? storyId;
  final String? gameId;

  String title(bool urdu) => urdu ? titleUr : titleEn;
  String hint(bool urdu) => urdu ? hintUr : hintEn;

  /// The colouring page for this task, when there is one.
  ColouringPage? get page {
    final id = pageId;
    if (id == null) return null;
    for (final page in kColouringPages) {
      if (page.id == id) return page;
    }
    return null;
  }
}

/// One-sentence drawing prompts that need nothing but the child's finger.
const List<(String, String)> kDailyPrompts = [
  ('Draw a big sun and a tiny sun.', 'ایک بڑا سورج اور ایک ننھا سورج بناؤ۔'),
  ('Draw your favourite fruit.', 'اپنا پسندیدہ پھل بناؤ۔'),
  ('Draw a fish with three colours.', 'تین رنگوں والی مچھلی بناؤ۔'),
  ('Draw a house with a red door.', 'لال دروازے والا گھر بناؤ۔'),
  ('Draw a cat and a little mouse.', 'بلی اور ننھا چوہا بناؤ۔'),
  ('Draw the moon and five stars.', 'چاند اور پانچ ستارے بناؤ۔'),
  ('Draw a flower taller than you.', 'اپنے سے اونچا پھول بناؤ۔'),
  ('Draw rain and one umbrella.', 'بارش اور ایک چھتری بناؤ۔'),
  ('Draw your family holding hands.', 'اپنے خاندان کو ہاتھ تھامے بناؤ۔'),
  ('Draw a car with four wheels.', 'چار پہیوں والی گاڑی بناؤ۔'),
  ('Draw a happy face and a sleepy face.', 'ایک خوش چہرہ اور ایک سویا چہرہ بناؤ۔'),
  ('Draw a tree with ten leaves.', 'دس پتوں والا درخت بناؤ۔'),
];

/// (emoji, English name, اردو name, section)
const List<(String, String, String, String)> kDailyGames = [
  ('🎨', 'Colour by Number', 'نمبر سے رنگ بھرو', 'games'),
  ('🍎', 'Guess the Colour', 'رنگ پہچانو', 'games'),
  ('🔎', 'Shape Hunt', 'شکل ڈھونڈو', 'games'),
  ('🫧', 'Bubble Pop', 'بلبل پھوڑو', 'games'),
  ('👀', 'Odd One Out', 'الگ تصویر چنو', 'games'),
  ('🔢', 'Count and Tap', 'گنو اور دباؤ', 'games'),
];

/// Today's task. Deterministic for a given date, different every day.
DailyTask dailyTaskFor(DateTime day) {
  final seed = day.year * 10000 + day.month * 100 + day.day;
  final pages = kColouringPages.where((p) => !p.quick).toList();
  final skills = kSkills;
  final stories = kStories;

  switch (seed % 5) {
    case 0:
      final page = pages[seed % pages.length];
      return DailyTask(
        kind: 'page',
        section: 'designs',
        emoji: page.emoji,
        pageId: page.id,
        titleEn: 'Colour ${page.titleEn}',
        titleUr: '${page.titleUr} رنگو',
        hintEn: 'Open the page and tap the parts to fill them with colour.',
        hintUr: 'صفحہ کھولو اور حصوں پر ہاتھ لگا کر رنگ بھرو۔',
      );
    case 1:
      final skill = skills[(seed ~/ 3) % skills.length];
      return DailyTask(
        kind: 'skill',
        section: 'skills',
        skillId: skill.id,
        emoji: '⭐',
        titleEn: skill.titleEn,
        titleUr: skill.titleUr ?? skill.titleEn,
        hintEn: skill.promptEn,
        hintUr: skill.promptUr ?? skill.promptEn,
      );
    case 2:
      final story = stories[seed % stories.length];
      return DailyTask(
        kind: 'story',
        section: 'stories',
        storyId: story.id,
        emoji: '📖',
        titleEn: 'Read ${story.titleEn}',
        titleUr: '${story.titleUr ?? story.titleEn} پڑھو',
        hintEn: 'Colour one page and the story moves forward by itself.',
        hintUr: 'ایک صفحہ رنگو، کہانی خود آگے بڑھ جائے گی۔',
      );
    case 3:
      final game = kDailyGames[seed % kDailyGames.length];
      return DailyTask(
        kind: 'game',
        section: game.$4,
        gameId: game.$2,
        emoji: game.$1,
        titleEn: 'Play ${game.$2}',
        titleUr: '${game.$3} کھیلو',
        hintEn: 'No timer, no losing — only kind hints.',
        hintUr: 'کوئی وقت نہیں، کوئی ہار نہیں — صرف پیار بھرے اشارے۔',
      );
    default:
      final prompt = kDailyPrompts[seed % kDailyPrompts.length];
      return DailyTask(
        kind: 'draw',
        section: 'draw',
        emoji: '✏️',
        titleEn: prompt.$1,
        titleUr: prompt.$2,
        hintEn: 'Draw it big, then save it in the gallery.',
        hintUr: 'اِسے بڑا بناؤ، پھر گیلری میں محفوظ کرو۔',
      );
  }
}

/// Today's task in the device's own calendar.
DailyTask get todaysTask => dailyTaskFor(DateTime.now());
