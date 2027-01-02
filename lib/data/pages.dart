import 'package:flutter/material.dart';

/// The colouring library: seven doors, forty pages, no locks.
///
/// Owner decision D1(a): the six named categories the brief asks for
/// (Animals, Birds, Sea, Machines, Space, Patterns) plus a seventh "More" door
/// for the sixteen pages that belong to none of them (jungle, scenery, fairies,
/// superheroes, fruit). Splitting or dropping those sixteen would either lose
/// artwork the brief says to keep, or tell a child "More" is a category when it
/// is really "the rest" — so the seventh door is the honest choice.
class ArtCategory {
  const ArtCategory(this.id, this.nameEn, this.nameUr, this.accent);

  final String id;
  final String nameEn;
  final String nameUr;
  final Color accent;

  String name(bool urdu) => urdu ? nameUr : nameEn;

  /// The page whose picture stands for this door on the category card. Using a
  /// real page instead of an icon keeps one visual language: the child sees
  /// exactly the kind of picture that waits behind the door.
  String get coverPageId => switch (id) {
        'animals' => 'animals-cat',
        'birds' => 'birds-parrot',
        'sea' => 'sea-fish',
        'machines' => 'machines-tractor',
        'space' => 'space-rocket',
        'patterns' => 'pattern-quilt',
        'more' => 'jungle-elephant',
        _ => 'animals-cat',
      };
}

const List<ArtCategory> kArtCategories = [
  ArtCategory('animals', 'Animals', 'جانور', Color(0xFF3E8E5A)),
  ArtCategory('birds', 'Birds', 'پرندے', Color(0xFFB7793F)),
  ArtCategory('sea', 'Sea', 'سمندر', Color(0xFF2E8BC0)),
  ArtCategory('machines', 'Machines', 'مشینیں', Color(0xFF4A7BC8)),
  ArtCategory('space', 'Space', 'خلا', Color(0xFF5B4B8A)),
  ArtCategory('patterns', 'Patterns', 'نمونے', Color(0xFF3F8C8C)),
  ArtCategory('more', 'More', 'مزید', Color(0xFFE85F3C)),
  // D2(a), pending P4: the 21 vector animals become pages here once they are
  // exported to PNG, so the app keeps one colouring engine.
];

/// One ready-made colouring page: black line art on white, 1024×1024.
class ColouringPage {
  const ColouringPage({
    required this.id,
    required this.categoryId,
    required this.titleEn,
    required this.titleUr,
  });

  final String id;
  final String categoryId;
  final String titleEn;
  final String titleUr;

  String get asset => 'assets/art/pages/$id.png';

  String title(bool urdu) => urdu ? titleUr : titleEn;
}

/// All forty pages. Order is the order a child sees them inside a door.
const List<ColouringPage> kColouringPages = [
  ColouringPage(
    id: 'animals-cat',
    categoryId: 'animals',
    titleEn: 'Smiling Cat',
    titleUr: 'مسکراتی بلی',
  ),
  ColouringPage(
    id: 'animals-dog',
    categoryId: 'animals',
    titleEn: 'Happy Puppy',
    titleUr: 'خوش پِلّا',
  ),
  ColouringPage(
    id: 'animals-lion',
    categoryId: 'animals',
    titleEn: 'Lion Cub',
    titleUr: 'شیر کا بچہ',
  ),
  ColouringPage(
    id: 'animals-panda',
    categoryId: 'animals',
    titleEn: 'Panda',
    titleUr: 'پانڈا',
  ),
  ColouringPage(
    id: 'birds-duck',
    categoryId: 'birds',
    titleEn: 'Little Duck',
    titleUr: 'چھوٹی بطخ',
  ),
  ColouringPage(
    id: 'birds-owl',
    categoryId: 'birds',
    titleEn: 'Sleepy Owl',
    titleUr: 'نیند بھرا اُلّو',
  ),
  ColouringPage(
    id: 'birds-parrot',
    categoryId: 'birds',
    titleEn: 'Parrot on a Branch',
    titleUr: 'شاخ پر طوطا',
  ),
  ColouringPage(
    id: 'quick-fish',
    categoryId: 'sea',
    titleEn: 'Fish',
    titleUr: 'مچھلی',
  ),
  ColouringPage(
    id: 'sea-fish',
    categoryId: 'sea',
    titleEn: 'Fish and Starfish',
    titleUr: 'مچھلی اور ستارہ مچھلی',
  ),
  ColouringPage(
    id: 'sea-turtle',
    categoryId: 'sea',
    titleEn: 'Sea Turtle',
    titleUr: 'سمندری کچھوا',
  ),
  ColouringPage(
    id: 'machines-car',
    categoryId: 'machines',
    titleEn: 'Friendly Car',
    titleUr: 'پیاری گاڑی',
  ),
  ColouringPage(
    id: 'machines-tractor',
    categoryId: 'machines',
    titleEn: 'Happy Tractor',
    titleUr: 'خوش ٹریکٹر',
  ),
  ColouringPage(
    id: 'machines-train',
    categoryId: 'machines',
    titleEn: 'Toy Train',
    titleUr: 'کھلونا ریل',
  ),
  ColouringPage(
    id: 'space-astronaut',
    categoryId: 'space',
    titleEn: 'Little Astronaut',
    titleUr: 'چھوٹا خلا باز',
  ),
  ColouringPage(
    id: 'space-lander',
    categoryId: 'space',
    titleEn: 'Moon Lander',
    titleUr: 'چاند پر اُترنے والا',
  ),
  ColouringPage(
    id: 'space-moon-stars',
    categoryId: 'space',
    titleEn: 'Moon and Stars',
    titleUr: 'چاند اور تارے',
  ),
  ColouringPage(
    id: 'space-planet',
    categoryId: 'space',
    titleEn: 'Ringed Planet',
    titleUr: 'چھلے والا سیارہ',
  ),
  ColouringPage(
    id: 'space-rocket',
    categoryId: 'space',
    titleEn: 'Rocket to Space',
    titleUr: 'راکٹ خلا میں',
  ),
  ColouringPage(
    id: 'space-satellite',
    categoryId: 'space',
    titleEn: 'Satellite',
    titleUr: 'مصنوعی چاند',
  ),
  ColouringPage(
    id: 'space-ufo',
    categoryId: 'space',
    titleEn: 'Friendly UFO',
    titleUr: 'خلائی طشتری',
  ),
  ColouringPage(
    id: 'pattern-cogs',
    categoryId: 'patterns',
    titleEn: 'Cog Garden',
    titleUr: 'پُرزوں کا باغ',
  ),
  ColouringPage(
    id: 'pattern-mandala',
    categoryId: 'patterns',
    titleEn: 'Sun Mandala',
    titleUr: 'سورج کا گول پھول',
  ),
  ColouringPage(
    id: 'pattern-quilt',
    categoryId: 'patterns',
    titleEn: 'Patchwork Quilt',
    titleUr: 'پیوندی رضائی',
  ),
  ColouringPage(
    id: 'pattern-tiles',
    categoryId: 'patterns',
    titleEn: 'Stained-Glass Window',
    titleUr: 'رنگین کھڑکی',
  ),
  ColouringPage(
    id: 'fairies-unicorn',
    categoryId: 'more',
    titleEn: 'Unicorn',
    titleUr: 'سینگ والا گھوڑا',
  ),
  ColouringPage(
    id: 'fairy-dress',
    categoryId: 'more',
    titleEn: 'Little Fairy',
    titleUr: 'چھوٹی پری',
  ),
  ColouringPage(
    id: 'food-cupcake',
    categoryId: 'more',
    titleEn: 'Cupcake',
    titleUr: 'کپ کیک',
  ),
  ColouringPage(
    id: 'fruits-basket',
    categoryId: 'more',
    titleEn: 'Fruit Basket',
    titleUr: 'پھلوں کی ٹوکری',
  ),
  ColouringPage(
    id: 'hero-flying',
    categoryId: 'more',
    titleEn: 'Flying Hero',
    titleUr: 'اُڑتا ہیرو',
  ),
  ColouringPage(
    id: 'hero-robot',
    categoryId: 'more',
    titleEn: 'Robot Friend',
    titleUr: 'روبوٹ دوست',
  ),
  ColouringPage(
    id: 'hero-superhero',
    categoryId: 'more',
    titleEn: 'Little Superhero',
    titleUr: 'چھوٹا ہیرو',
  ),
  ColouringPage(
    id: 'jungle-dino',
    categoryId: 'more',
    titleEn: 'Baby Dinosaur',
    titleUr: 'ڈائنوسار کا بچہ',
  ),
  ColouringPage(
    id: 'jungle-elephant',
    categoryId: 'more',
    titleEn: 'Baby Elephant',
    titleUr: 'ہاتھی کا بچہ',
  ),
  ColouringPage(
    id: 'jungle-tiger',
    categoryId: 'more',
    titleEn: 'Tiger Cub',
    titleUr: 'چیتے کا بچہ',
  ),
  ColouringPage(
    id: 'quick-apple',
    categoryId: 'more',
    titleEn: 'Apple',
    titleUr: 'سیب',
  ),
  ColouringPage(
    id: 'quick-flower',
    categoryId: 'more',
    titleEn: 'Flower',
    titleUr: 'پھول',
  ),
  ColouringPage(
    id: 'quick-house',
    categoryId: 'more',
    titleEn: 'House',
    titleUr: 'گھر',
  ),
  ColouringPage(
    id: 'scenery-beach',
    categoryId: 'more',
    titleEn: 'Sunny Beach',
    titleUr: 'دھوپ والا ساحل',
  ),
  ColouringPage(
    id: 'scenery-mountain',
    categoryId: 'more',
    titleEn: 'Mountain Village',
    titleUr: 'پہاڑی گاؤں',
  ),
  ColouringPage(
    id: 'scenery-playground',
    categoryId: 'more',
    titleEn: 'Playground',
    titleUr: 'کھیل کا میدان',
  ),
];

/// The pages behind one door.
List<ColouringPage> pagesFor(String categoryId) =>
    kColouringPages.where((p) => p.categoryId == categoryId).toList();

/// One page by id, or null when an old index points at something gone.
ColouringPage? pageById(String id) {
  for (final page in kColouringPages) {
    if (page.id == id) return page;
  }
  return null;
}

int get totalColouringPages => kColouringPages.length;
