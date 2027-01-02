/// The seven islands of the world map — data and rules only, no pixels.
///
/// The design bible is `docs/islands.md`; this file is its enforceable half.
/// Two rules matter enough to live in code:
///
///   1. **Nothing invented.** Every path node names a real page, skill or
///      story id. `test/islands_test.dart` looks each one up in the registries,
///      so an island cannot promise content the app does not have.
///   2. **Nothing creative is ever locked.** Studio, the colour shelf, the
///      animal library and the games shelf are hot spots: always open on every
///      island, even one that has not unlocked yet.
///
/// Islands unlock on the previous island's third finished step (bible §9.4),
/// so a child always has two worlds to move between and never sits at a dead
/// end.
library;

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'art_library.dart';
import 'skills_data.dart';
import 'stories_data.dart';

/// How many finished steps open the next island.
const int kIslandUnlockSteps = 3;

/// What a node opens.
enum NodeKind {
  /// A colouring page ([ColouringPage]) — finished by the guided colouring
  /// screen's steps.
  page,

  /// An Art Lab skill ([DrawingSkill]) — finished by earning a star.
  skill,

  /// A story ([ColouringStory]) — finished by opening a page of it.
  story,

  /// The games shelf. Never locked, never counted as a step.
  games,

  /// The free drawing studio. Never locked, never counted as a step.
  studio,

  /// The colouring shelf. Never locked, never counted as a step.
  colourShelf,

  /// The animal (vector) library. Never locked, never counted as a step.
  animalLibrary,
}

extension NodeKindRules on NodeKind {
  /// Path nodes count towards unlocking the next island; hot spots do not.
  bool get isPath =>
      this == NodeKind.page || this == NodeKind.skill || this == NodeKind.story;

  /// Creative doors are open on every island, unlocked or not.
  bool get isCreativeDoor => !isPath;
}

/// One stone on an island's path, or one door beside it.
class IslandNode {
  const IslandNode.page(this.contentId)
      : kind = NodeKind.page,
        labelKey = null;
  const IslandNode.skill(this.contentId)
      : kind = NodeKind.skill,
        labelKey = null;
  const IslandNode.story(this.contentId)
      : kind = NodeKind.story,
        labelKey = null;
  const IslandNode.games()
      : kind = NodeKind.games,
        contentId = '',
        labelKey = 'island.games';
  const IslandNode.studio()
      : kind = NodeKind.studio,
        contentId = '',
        labelKey = 'island.studio';
  const IslandNode.colourShelf()
      : kind = NodeKind.colourShelf,
        contentId = '',
        labelKey = 'island.colourPages';
  const IslandNode.animalLibrary()
      : kind = NodeKind.animalLibrary,
        contentId = '',
        labelKey = 'island.animalLibrary';

  final NodeKind kind;

  /// The registry id for page/skill/story nodes; empty for doors.
  final String contentId;

  /// L10n key for door labels; null for path nodes, whose title comes from
  /// the registry entry itself (so a page rename never leaves a stale label).
  final String? labelKey;

  String get emoji {
    switch (kind) {
      case NodeKind.page:
        return _page?.emoji ?? '🖍️';
      case NodeKind.skill:
        return '✏️';
      case NodeKind.story:
        return '📖';
      case NodeKind.games:
        return '🎮';
      case NodeKind.studio:
        return '🎨';
      case NodeKind.colourShelf:
        return '🖍️';
      case NodeKind.animalLibrary:
        return '🦁';
    }
  }

  ColouringPage? get _page {
    for (final page in kColouringPages) {
      if (page.id == contentId) return page;
    }
    return null;
  }

  DrawingSkill? get _skill {
    for (final skill in kSkills) {
      if (skill.id == contentId) return skill;
    }
    return null;
  }

  ColouringStory? get _story {
    for (final story in kStories) {
      if (story.id == contentId) return story;
    }
    return null;
  }

  /// The registry entry this node points at, or null for a door.
  Object? get content {
    switch (kind) {
      case NodeKind.page:
        return _page;
      case NodeKind.skill:
        return _skill;
      case NodeKind.story:
        return _story;
      default:
        return null;
    }
  }

  /// Has the child finished this step? Measured from what the app actually
  /// records — a page the guide has been through, a skill with a star, a story
  /// they have opened. Doors are never "finished".
  bool isDone(ProgressStore progress) {
    switch (kind) {
      case NodeKind.page:
        return progress.stepsForPage(contentId) > 0;
      case NodeKind.skill:
        return (progress.skillStars[contentId] ?? 0) > 0;
      case NodeKind.story:
        return progress.storyPage.containsKey(contentId);
      default:
        return false;
    }
  }
}

/// The silhouette that identifies an island at a glance (bible §0).
enum IslandLandmark {
  castle,
  owlTree,
  greenhouse,
  cogs,
  bookHill,
  rocket,
  workshop,
}

class Island {
  const Island({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.taglineEn,
    required this.taglineUr,
    required this.accent,
    required this.landmark,
    required this.guide,
    required this.spot,
    required this.path,
    required this.doors,
  });

  final String id;
  final String nameEn;
  final String nameUr;
  final String taglineEn;
  final String taglineUr;

  /// The island's one accent colour; it appears nowhere else (bible §9.2).
  final Color accent;
  final IslandLandmark landmark;

  /// Character id from `characters.dart`, or null for Storybook Land, where
  /// every friend narrates.
  final String? guide;

  /// Where the island sits on the map, as a fraction of the map's width and
  /// height. The map widget and the layout test read the same numbers.
  ///
  /// The app is landscape-only, so the map is a wide two-row board, not a tall
  /// scrolling column: a child never has to scroll to find a world.
  final Offset spot;

  final List<IslandNode> path;
  final List<IslandNode> doors;

  String name(bool urdu) => urdu ? nameUr : nameEn;
  String tagline(bool urdu) => urdu ? taglineUr : taglineEn;

  int get length => path.length;

  int doneCount(ProgressStore progress) =>
      path.where((node) => node.isDone(progress)).length;

  /// The first step that is not finished — what the island's card offers.
  IslandNode? nextNode(ProgressStore progress) {
    for (final node in path) {
      if (!node.isDone(progress)) return node;
    }
    return null;
  }
}

/// The map's islands, in unlock order: four across the top row, three across
/// the bottom. Colours and landmarks are from `docs/islands.md`; page, skill
/// and story ids are from the registries.
const List<Island> kIslands = <Island>[
  Island(
    id: 'colour',
    nameEn: 'Colour Kingdom',
    nameUr: 'رنگوں کی بادشاہت',
    taglineEn: 'A town built from paint pots',
    taglineUr: 'رنگوں کے برتنوں سے بنا شہر',
    accent: Color(0xFFE85F3C),
    landmark: IslandLandmark.castle,
    guide: 'noor',
    spot: Offset(0.13, 0.27),
    path: <IslandNode>[
      IslandNode.page('quick-apple'),
      IslandNode.page('quick-flower'),
      IslandNode.page('quick-fish'),
      IslandNode.page('quick-house'),
      IslandNode.page('food-cupcake'),
      IslandNode.skill('co-01'),
      IslandNode.skill('co-02'),
      IslandNode.skill('co-03'),
    ],
    doors: <IslandNode>[
      IslandNode.games(),
      IslandNode.colourShelf(),
      IslandNode.studio(),
    ],
  ),
  Island(
    id: 'forest',
    nameEn: 'Animal Art Forest',
    nameUr: 'جانوروں کا جنگل',
    taglineEn: 'Animals walk out of the trees',
    taglineUr: 'جانور درختوں سے نکلتے ہیں',
    accent: Color(0xFF3E8E5A),
    landmark: IslandLandmark.owlTree,
    guide: 'coco',
    spot: Offset(0.37, 0.27),
    path: <IslandNode>[
      IslandNode.page('animals-cat'),
      IslandNode.page('animals-dog'),
      IslandNode.page('birds-duck'),
      IslandNode.page('animals-lion'),
      IslandNode.page('birds-owl'),
      IslandNode.skill('ap-01'),
      IslandNode.skill('ap-02'),
      IslandNode.skill('ap-03'),
    ],
    doors: <IslandNode>[
      IslandNode.animalLibrary(),
      IslandNode.games(),
      IslandNode.studio(),
    ],
  ),
  Island(
    id: 'garden',
    nameEn: 'Nature Art Garden',
    nameUr: 'قدرت کا باغ',
    taglineEn: 'Everything grows if you colour it',
    taglineUr: 'رنگ بھرو تو ہر چیز اگتی ہے',
    accent: Color(0xFF7FB069),
    landmark: IslandLandmark.greenhouse,
    guide: 'zimal',
    spot: Offset(0.61, 0.27),
    path: <IslandNode>[
      IslandNode.page('scenery-beach'),
      IslandNode.page('sea-fish'),
      IslandNode.page('scenery-mountain'),
      IslandNode.page('sea-turtle'),
      IslandNode.page('scenery-playground'),
      IslandNode.skill('na-01'),
      IslandNode.skill('na-02'),
      // The bench: Zimal's own story sits at the end of the garden's path,
      // because reading it is something the app can actually record.
      IslandNode.story('fairy-garden'),
    ],
    doors: <IslandNode>[
      IslandNode.games(),
      IslandNode.studio(),
    ],
  ),
  Island(
    id: 'shape',
    nameEn: 'Shape & Pattern Island',
    nameUr: 'شکلوں کا ٹاپو',
    taglineEn: 'Cogs, tangrams and woven paths',
    taglineUr: 'پُرزے، تھان اور بنی ہوئی راہیں',
    accent: Color(0xFF4A7BC8),
    landmark: IslandLandmark.cogs,
    guide: 'bobo',
    spot: Offset(0.85, 0.27),
    // The island used to be lessons-only: no colouring page at all. The four
    // Pattern pages (tool/pages/make_pattern_pages.py) fill that gap, so the
    // path alternates a lesson with a page to colour.
    path: <IslandNode>[
      IslandNode.skill('ls-01'),
      IslandNode.page('pattern-quilt'),
      IslandNode.skill('ls-02'),
      IslandNode.page('pattern-cogs'),
      IslandNode.page('pattern-mandala'),
      IslandNode.skill('pa-01'),
      IslandNode.page('pattern-tiles'),
      IslandNode.skill('ls-03'),
    ],
    doors: <IslandNode>[
      IslandNode.games(),
      IslandNode.studio(),
    ],
  ),
  Island(
    id: 'storybook',
    nameEn: 'Storybook Land',
    nameUr: 'کہانیوں کی دنیا',
    taglineEn: 'A hill that is an open book',
    taglineUr: 'کھلی کتاب جیسی پہاڑی',
    accent: Color(0xFFB7793F),
    landmark: IslandLandmark.bookHill,
    guide: null,
    spot: Offset(0.22, 0.73),
    path: <IslandNode>[
      IslandNode.story('lost-star'),
      IslandNode.story('rainbow-rocket'),
      IslandNode.story('fairy-garden'),
      IslandNode.story('honey-hunt'),
      IslandNode.skill('st-01'),
      IslandNode.skill('st-02'),
      IslandNode.page('fairies-unicorn'),
      IslandNode.page('fairy-dress'),
    ],
    doors: <IslandNode>[
      IslandNode.games(),
      IslandNode.studio(),
    ],
  ),
  Island(
    id: 'space',
    nameEn: 'Space Art Galaxy',
    nameUr: 'خلا کی کہکشاں',
    taglineEn: 'Art made in zero gravity',
    taglineUr: 'بے وزنی میں بنایا گیا فن',
    accent: Color(0xFF5B4B8A),
    landmark: IslandLandmark.rocket,
    guide: 'haroon',
    spot: Offset(0.47, 0.73),
    // Three pages could not carry a galaxy. The four pages from
    // tool/pages/make_space_pages.py make this island a place to colour, and
    // the skills become the last step of the path rather than most of it.
    path: <IslandNode>[
      IslandNode.page('space-rocket'),
      IslandNode.page('space-planet'),
      IslandNode.page('space-astronaut'),
      IslandNode.page('space-satellite'),
      IslandNode.page('space-ufo'),
      IslandNode.page('space-lander'),
      IslandNode.page('space-moon-stars'),
      IslandNode.skill('im-01'),
    ],
    doors: <IslandNode>[
      IslandNode.games(),
      IslandNode.studio(),
    ],
  ),
  Island(
    id: 'inventors',
    nameEn: 'Little Inventors Lab',
    nameUr: 'ایجادات کی ورکشاپ',
    taglineEn: 'Drawings that become machines',
    taglineUr: 'بنائیں جو چل پڑے',
    accent: Color(0xFF3F8C8C),
    landmark: IslandLandmark.workshop,
    guide: 'zimal',
    spot: Offset(0.72, 0.73),
    path: <IslandNode>[
      IslandNode.page('machines-car'),
      IslandNode.page('machines-tractor'),
      IslandNode.page('machines-train'),
      IslandNode.page('hero-robot'),
      IslandNode.page('hero-flying'),
      IslandNode.page('hero-superhero'),
      IslandNode.skill('fm-01'),
      IslandNode.skill('fm-02'),
    ],
    doors: <IslandNode>[
      IslandNode.games(),
      IslandNode.studio(),
    ],
  ),
];

/// Is the island at [index] open yet? The first is always open; each later one
/// opens on the previous island's third finished step (bible §9.4), which also
/// means a child can never be more than one world away from where they were.
bool islandUnlocked(int index, ProgressStore progress) {
  if (index <= 0) return true;
  if (index >= kIslands.length) return false;
  return kIslands[index - 1].doneCount(progress) >= kIslandUnlockSteps;
}

/// Which island a home-screen nudge should open, given the section of the next
/// unfinished adventure step.
///
/// Only sections whose content genuinely lives on an island are mapped:
///
///   * `colour` and `designs` are Colour Kingdom's pages and shelves;
///   * `games` is the games shelf, which is a door on every island;
///   * `stories` is Storybook Land;
///   * `learn` is the blueprint letters of Little Inventors Lab.
///
/// `draw`, `skills` and `gallery` deliberately return null: drawing and the
/// gallery are studio work that is never locked and belongs to no island, and
/// the 50 Art Lab skills are spread across five islands. A wrong guess would
/// send a child to a world that does not contain what they were promised.
Island? islandForSection(String section) {
  switch (section) {
    case 'colour':
    case 'designs':
    case 'games':
      return kIslands[0];
    case 'stories':
      return kIslands[4];
    case 'learn':
      return kIslands[6];
    default:
      return null;
  }
}

/// How many islands are open right now.
int openIslandCount(ProgressStore progress) {
  var open = 0;
  for (var i = 0; i < kIslands.length; i++) {
    if (islandUnlocked(i, progress)) open++;
  }
  return open;
}
