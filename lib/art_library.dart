/// The new artwork library.
///
/// The old "procedural outline" designs (shapes assembled by random
/// maths) were replaced by real, hand-composed colouring pages: each one
/// is a professionally drawn line-art illustration with thick black
/// outlines, pure white background and large closed regions that fill
/// perfectly with the bucket tool.
///
/// Pages live in `assets/art/pages/<id>.png` and are stored base64-encoded
/// in `ci-assets/art/pages/` (decoded by CI before the build), exactly like
/// the avatars and the voice clips.
library;

/// One browsing category (Animals, Birds, …).
class ArtCategory {
  const ArtCategory(this.id, this.nameEn, this.nameUr, this.emoji);

  final String id;
  final String nameEn;
  final String nameUr;
  final String emoji;

  String name(bool urdu) => urdu ? nameUr : nameEn;
}

const List<ArtCategory> kArtCategories = [
  ArtCategory('animals', 'Animals', 'جانور', '🦁'),
  ArtCategory('birds', 'Birds', 'پرندے', '🦜'),
  ArtCategory('jungle', 'Jungle', 'جنگل', '🌴'),
  ArtCategory('scenery', 'Scenery', 'منظر', '🏔️'),
  ArtCategory('fairies', 'Fairies', 'پریاں', '🧚'),
  ArtCategory('superheroes', 'Superheroes', 'ہیرو', '🦸'),
  ArtCategory('machines', 'Machines', 'مشینیں', '🚜'),
  ArtCategory('food', 'Fruits & Food', 'پھل اور کھانا', '🍎'),
  ArtCategory('sea', 'Sea Life', 'سمندری زندگی', '🐠'),
  ArtCategory('space', 'Space', 'خلا', '🚀'),
  // Shape & Pattern Island's own pages: geometry you can colour, which the
  // island had none of until these four existed (docs/islands.md §4).
  ArtCategory('patterns', 'Patterns', 'نمونے', '🧩'),
];

ArtCategory artCategoryById(String id) => kArtCategories
    .firstWhere((c) => c.id == id, orElse: () => kArtCategories.first);

/// One ready-made colouring page.
class ColouringPage {
  const ColouringPage({
    required this.id,
    required this.categoryId,
    required this.titleEn,
    required this.titleUr,
    required this.emoji,
    this.quick = false,
  });

  final String id;
  final String categoryId;
  final String titleEn;
  final String titleUr;
  final String emoji;

  /// True for the four very simple pages shown in Quick Colour.
  final bool quick;

  /// Line-art illustration (black outlines on white).
  String get asset => 'assets/art/pages/$id.png';

  String title(bool urdu) => urdu ? titleUr : titleEn;
}

const List<ColouringPage> kColouringPages = [
  ColouringPage(
    id: 'animals-cat',
    categoryId: 'animals',
    titleEn: 'Smiling Cat',
    titleUr: 'مسکراتی بلی',
    emoji: '🐱',
  ),
  ColouringPage(
    id: 'birds-parrot',
    categoryId: 'birds',
    titleEn: 'Parrot on a Branch',
    titleUr: 'شاخ پر طوطا',
    emoji: '🦜',
  ),
  ColouringPage(
    id: 'jungle-elephant',
    categoryId: 'jungle',
    titleEn: 'Baby Elephant',
    titleUr: 'ہاتھی کا بچہ',
    emoji: '🐘',
  ),
  ColouringPage(
    id: 'scenery-mountain',
    categoryId: 'scenery',
    titleEn: 'Mountain Village',
    titleUr: 'پہاڑی گاؤں',
    emoji: '🏔️',
  ),
  ColouringPage(
    id: 'fairy-dress',
    categoryId: 'fairies',
    titleEn: 'Little Fairy',
    titleUr: 'چھوٹی پری',
    emoji: '🧚',
  ),
  ColouringPage(
    id: 'hero-superhero',
    categoryId: 'superheroes',
    titleEn: 'Little Superhero',
    titleUr: 'چھوٹا ہیرو',
    emoji: '🦸',
  ),
  ColouringPage(
    id: 'machines-tractor',
    categoryId: 'machines',
    titleEn: 'Happy Tractor',
    titleUr: 'خوش ٹریکٹر',
    emoji: '🚜',
  ),
  ColouringPage(
    id: 'fruits-basket',
    categoryId: 'food',
    titleEn: 'Fruit Basket',
    titleUr: 'پھلوں کی ٹوکری',
    emoji: '🍎',
  ),
  ColouringPage(
    id: 'sea-fish',
    categoryId: 'sea',
    titleEn: 'Fish and Starfish',
    titleUr: 'مچھلی اور ستارہ مچھلی',
    emoji: '🐠',
  ),
  ColouringPage(
    id: 'space-rocket',
    categoryId: 'space',
    titleEn: 'Rocket to Space',
    titleUr: 'راکٹ خلا میں',
    emoji: '🚀',
  ),
  ColouringPage(
    id: 'animals-dog',
    categoryId: 'animals',
    titleEn: 'Happy Puppy',
    titleUr: 'خوش پِلّا',
    emoji: '🐶',
  ),
  ColouringPage(
    id: 'birds-owl',
    categoryId: 'birds',
    titleEn: 'Sleepy Owl',
    titleUr: 'نیند بھرا اُلّو',
    emoji: '🦉',
  ),
  ColouringPage(
    id: 'jungle-tiger',
    categoryId: 'jungle',
    titleEn: 'Tiger Cub',
    titleUr: 'چیتے کا بچہ',
    emoji: '🐯',
  ),
  ColouringPage(
    id: 'scenery-beach',
    categoryId: 'scenery',
    titleEn: 'Sunny Beach',
    titleUr: 'دھوپ والا ساحل',
    emoji: '🏖️',
  ),
  ColouringPage(
    id: 'hero-flying',
    categoryId: 'superheroes',
    titleEn: 'Flying Hero',
    titleUr: 'اُڑتا ہیرو',
    emoji: '🦸‍♀️',
  ),
  ColouringPage(
    id: 'hero-robot',
    categoryId: 'superheroes',
    titleEn: 'Robot Friend',
    titleUr: 'روبوٹ دوست',
    emoji: '🤖',
  ),
  ColouringPage(
    id: 'machines-car',
    categoryId: 'machines',
    titleEn: 'Friendly Car',
    titleUr: 'پیاری گاڑی',
    emoji: '🚗',
  ),
  ColouringPage(
    id: 'space-astronaut',
    categoryId: 'space',
    titleEn: 'Little Astronaut',
    titleUr: 'چھوٹا خلا باز',
    emoji: '👨‍🚀',
  ),
  ColouringPage(
    id: 'quick-apple',
    categoryId: 'food',
    titleEn: 'Apple',
    titleUr: 'سیب',
    emoji: '🍎',
    quick: true,
  ),
  ColouringPage(
    id: 'quick-fish',
    categoryId: 'sea',
    titleEn: 'Fish',
    titleUr: 'مچھلی',
    emoji: '🐟',
    quick: true,
  ),
  ColouringPage(
    id: 'quick-house',
    categoryId: 'scenery',
    titleEn: 'House',
    titleUr: 'گھر',
    emoji: '🏠',
    quick: true,
  ),
  ColouringPage(
    id: 'quick-flower',
    categoryId: 'fairies',
    titleEn: 'Flower',
    titleUr: 'پھول',
    emoji: '🌸',
    quick: true,
  ),
  ColouringPage(
    id: 'animals-lion',
    categoryId: 'animals',
    titleEn: 'Lion Cub',
    titleUr: 'شیر کا بچہ',
    emoji: '🦁',
  ),
  ColouringPage(
    id: 'animals-panda',
    categoryId: 'animals',
    titleEn: 'Panda',
    titleUr: 'پانڈا',
    emoji: '🐼',
  ),
  ColouringPage(
    id: 'birds-duck',
    categoryId: 'birds',
    titleEn: 'Little Duck',
    titleUr: 'چھوٹی بطخ',
    emoji: '🦆',
  ),
  ColouringPage(
    id: 'jungle-dino',
    categoryId: 'jungle',
    titleEn: 'Baby Dinosaur',
    titleUr: 'ڈائنوسار کا بچہ',
    emoji: '🦕',
  ),
  ColouringPage(
    id: 'fairies-unicorn',
    categoryId: 'fairies',
    titleEn: 'Unicorn',
    titleUr: 'سینگ والا گھوڑا',
    emoji: '🦄',
  ),
  ColouringPage(
    id: 'machines-train',
    categoryId: 'machines',
    titleEn: 'Toy Train',
    titleUr: 'کھلونا ریل',
    emoji: '🚂',
  ),
  ColouringPage(
    id: 'food-cupcake',
    categoryId: 'food',
    titleEn: 'Cupcake',
    titleUr: 'کپ کیک',
    emoji: '🧁',
  ),
  ColouringPage(
    id: 'sea-turtle',
    categoryId: 'sea',
    titleEn: 'Sea Turtle',
    titleUr: 'سمندری کچھوا',
    emoji: '🐢',
  ),
  ColouringPage(
    id: 'space-ufo',
    categoryId: 'space',
    titleEn: 'Friendly UFO',
    titleUr: 'خلائی طشتری',
    emoji: '🛸',
  ),
  ColouringPage(
    id: 'scenery-playground',
    categoryId: 'scenery',
    titleEn: 'Playground',
    titleUr: 'کھیل کا میدان',
    emoji: '🛝',
  ),
  // --- Patterns: the four pages drawn by tool/pages/make_pattern_pages.py ---
  ColouringPage(
    id: 'pattern-quilt',
    categoryId: 'patterns',
    titleEn: 'Patchwork Quilt',
    titleUr: 'پیوندی رضائی',
    emoji: '🧵',
  ),
  ColouringPage(
    id: 'pattern-cogs',
    categoryId: 'patterns',
    titleEn: 'Cog Garden',
    titleUr: 'پُرزوں کا باغ',
    emoji: '⚙️',
  ),
  ColouringPage(
    id: 'pattern-mandala',
    categoryId: 'patterns',
    titleEn: 'Sun Mandala',
    titleUr: 'سورج کا گول پھول',
    emoji: '🌻',
  ),
  ColouringPage(
    id: 'pattern-tiles',
    categoryId: 'patterns',
    titleEn: 'Stained-Glass Window',
    titleUr: 'رنگین کھڑکی',
    emoji: '🪟',
  ),
  // --- Space: the four pages drawn by tool/pages/make_space_pages.py ---
  ColouringPage(
    id: 'space-planet',
    categoryId: 'space',
    titleEn: 'Ringed Planet',
    titleUr: 'چھلے والا سیارہ',
    emoji: '🪐',
  ),
  ColouringPage(
    id: 'space-satellite',
    categoryId: 'space',
    titleEn: 'Satellite',
    titleUr: 'مصنوعی چاند',
    emoji: '📡',
  ),
  ColouringPage(
    id: 'space-lander',
    categoryId: 'space',
    titleEn: 'Moon Lander',
    titleUr: 'چاند پر اُترنے والا',
    emoji: '🛬',
  ),
  ColouringPage(
    id: 'space-moon-stars',
    categoryId: 'space',
    titleEn: 'Moon and Stars',
    titleUr: 'چاند اور تارے',
    emoji: '🌙',
  ),
];

List<ColouringPage> pagesForCategory(String categoryId) =>
    kColouringPages.where((p) => p.categoryId == categoryId).toList();

/// Search in English titles, Urdu titles and ids.
List<ColouringPage> searchPages(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return kColouringPages;
  return kColouringPages.where((p) {
    return p.titleEn.toLowerCase().contains(q) ||
        p.titleUr.contains(q) ||
        p.id.contains(q) ||
        artCategoryById(p.categoryId).nameEn.toLowerCase().contains(q);
  }).toList();
}

/// The four very simple first pages used by Quick Colour.
List<ColouringPage> get kQuickPages =>
    kColouringPages.where((p) => p.quick).toList();

/// How many pages exist (shown on the home card).
int get totalColouringPages => kColouringPages.length;

/// Guided colouring: three gentle steps that any page can follow, so a
/// child who does not know where to start still has a way in. Each entry
/// is (English, اردو).
const List<(String, String)> kGuidedColourSteps = [
  ('Fill the big shapes first.', 'پہلے بڑی شکلیں بھرو۔'),
  ('Now the small bits.', 'اب ننھے حصے بھرو۔'),
  ('Add your own touch: dots, lines or a sky.', 'اپنا کچھ شامل کرو: نقطے، لکیریں یا آسمان۔'),
];

/// Paint actions (a brush stroke or a bucket fill, both count the same)
/// needed to finish each guided step — a little more each time, never a
/// test: three fills is a few seconds of tapping.
const List<int> kGuidedColourTouches = [3, 6, 10];
