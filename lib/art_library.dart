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
  });

  final String id;
  final String categoryId;
  final String titleEn;
  final String titleUr;
  final String emoji;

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

/// How many pages exist (shown on the home card).
int get totalColouringPages => kColouringPages.length;
