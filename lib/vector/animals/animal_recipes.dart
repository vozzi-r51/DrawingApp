import 'dart:ui';

import 'animal_composer.dart';

/// One animal in the library: its recipe, and the facts it teaches.
///
/// The facts are not decoration — every page is a small lesson. A child sees
/// the animal, hears its name, and learns where it lives, what it eats and
/// what sound it makes, in English or Urdu. That is what makes the library
/// useful rather than just pretty.
class AnimalRecipe {
  const AnimalRecipe({
    required this.id,
    required this.titleEn,
    required this.titleUr,
    required this.habitatEn,
    required this.habitatUr,
    required this.foodEn,
    required this.foodUr,
    required this.soundEn,
    required this.soundUr,
    required this.seed,
    required this.build,
  });

  /// Stable page id, also the prefix of every region on the page.
  final String id;
  final String titleEn;
  final String titleUr;
  final String habitatEn;
  final String habitatUr;
  final String foodEn;
  final String foodUr;
  final String soundEn;
  final String soundUr;

  /// Varies the sky: sun side, cloud side, an extra cloud, the prop.
  final int seed;

  /// Composes the page and returns its SVG.
  final String Function() build;
}

const Color _lionBody = Color(0xFFF5B24B);
const Color _tigerBody = Color(0xFFF08A3C);
const Color _catBody = Color(0xFF9AA7C7);
const Color _rabbitBody = Color(0xFFEDE6DA);
const Color _giraffeBody = Color(0xFFF2C14E);
const Color _pandaBody = Color(0xFFFFFFFF);
const Color _bearBody = Color(0xFFB07B4F);
const Color _dogBody = Color(0xFFE0A96D);
const Color _deerBody = Color(0xFFD9A66B);
const Color _monkeyBody = Color(0xFFA9744F);
const Color _horseBody = Color(0xFFC08A5A);
const Color _cowBody = Color(0xFFFFFFFF);
const Color _sheepWool = Color(0xFFF7F3EA);
const Color _sheepFace = Color(0xFF4B4B55);
const Color _pigBody = Color(0xFFF7B6C2);
const Color _frogBody = Color(0xFF8FD16A);
const Color _duckBody = Color(0xFFFFD166);
const Color _penguinBody = Color(0xFF3A4A63);
const Color _owlBody = Color(0xFFA9744F);
const Color _fishBody = Color(0xFFFF9F1C);
const Color _turtleShell = Color(0xFF7FB069);

const Color _inkSoft = Color(0xFF3A2A2A);
const Color _muzzleCream = Color(0xFFFFF6E0);

AnimalScene _page(String species, String? extra, int seed,
    {Color sky = kSkyBlue,
    Color hillBack = kHillLight,
    Color hillFront = kHillMid,
    Color ground = kGrassGreen}) {
  final sc = AnimalScene(species, sky: sky, hillBack: hillBack, hillFront: hillFront, ground: ground);
  sc.background(seed: seed, extra: extra);
  return sc;
}

/// The twenty animals, in the order a child meets them.
final List<AnimalRecipe> kAnimalRecipes = <AnimalRecipe>[
  AnimalRecipe(
    id: 'lion',
    titleEn: 'Lion',
    titleUr: 'شیر',
    habitatEn: 'Grasslands',
    habitatUr: 'گھاس کے میدان',
    foodEn: 'Meat',
    foodUr: 'گوشت',
    soundEn: 'Roar',
    soundUr: 'دہاڑ',
    seed: 0,
    build: () {
      final sc = _page('lion', 'flower', 0);
      sc.spotFill = const Color(0xFFC98B2B);
      mammal(sc,
          prefix: 'lion',
          body: _lionBody,
          ear: 'round',
          earSize: 18,
          earInner: const Color(0xFFE7A03C),
          earFill: _lionBody,
          mane: 'ring',
          maneFill: const Color(0xFFD9822B),
          muzzle: (30, 22),
          nose: 'heart',
          tail: 'thin',
          tailFill: _lionBody,
          belly: const Color(0xFFFFD9A0));
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'tiger',
    titleEn: 'Tiger',
    titleUr: 'باگھ',
    habitatEn: 'Jungle',
    habitatUr: 'جنگل',
    foodEn: 'Meat',
    foodUr: 'گوشت',
    soundEn: 'Growl',
    soundUr: 'گرجنا',
    seed: 1,
    build: () {
      final sc = _page('tiger', 'bush', 1);
      sc.spotFill = _inkSoft;
      sc.stripeFill = _inkSoft;
      mammal(sc,
          prefix: 'tiger',
          body: _tigerBody,
          ear: 'round',
          earSize: 17,
          earInner: const Color(0xFFF7C6A0),
          muzzle: (32, 22),
          nose: 'round',
          tail: 'thin',
          belly: const Color(0xFFFFE0B8),
          bodySpots: const [(-0.55, -0.22, 10.0), (0.55, -0.22, 10.0), (0.0, -0.46, 9.0)],
          stripes: const [
            (-0.36, -0.80, 11.0, 5.0, -12.0),
            (0.36, -0.80, 11.0, 5.0, 12.0),
            (-0.90, 0.16, 9.0, 5.0, 78.0),
            (0.90, 0.16, 9.0, 5.0, -78.0),
          ]);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'cat',
    titleEn: 'Cat',
    titleUr: 'بلی',
    habitatEn: 'Home',
    habitatUr: 'گھر',
    foodEn: 'Fish',
    foodUr: 'مچھلی',
    soundEn: 'Meow',
    soundUr: 'میاؤں',
    seed: 2,
    build: () {
      final sc = _page('cat', 'flower', 2);
      mammal(sc,
          prefix: 'cat',
          body: _catBody,
          ear: 'pointy',
          earSize: 20,
          earInner: const Color(0xFFF3B7CD),
          muzzle: (26, 18),
          nose: 'heart',
          tail: 'thin',
          belly: const Color(0xFFDCE3F2));
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'rabbit',
    titleEn: 'Rabbit',
    titleUr: 'خرگوش',
    habitatEn: 'Garden',
    habitatUr: 'باغ',
    foodEn: 'Carrots',
    foodUr: 'گاجر',
    soundEn: 'Squeak',
    soundUr: 'چوں چوں',
    seed: 3,
    build: () {
      final sc = _page('rabbit', 'butterfly', 3);
      mammal(sc,
          prefix: 'rabbit',
          body: _rabbitBody,
          ear: 'long',
          earSize: 36,
          earInner: const Color(0xFFF3B7CD),
          muzzle: (22, 16),
          nose: 'heart',
          tail: 'puff',
          belly: const Color(0xFFFFFDF7),
          headRx: 58,
          headRy: 54);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'giraffe',
    titleEn: 'Giraffe',
    titleUr: 'زرافہ',
    habitatEn: 'Savannah',
    habitatUr: 'کھلی زمین',
    foodEn: 'Leaves',
    foodUr: 'پتے',
    soundEn: 'Hum',
    soundUr: 'ہم ہم',
    seed: 4,
    build: () {
      final sc = _page('giraffe', 'flower', 4);
      sc.spotFill = const Color(0xFFC98B2B);
      mammal(sc,
          prefix: 'giraffe',
          body: _giraffeBody,
          ear: 'tiny',
          earSize: 24,
          horns: 'giraffe',
          headCy: 104,
          headRx: 52,
          headRy: 48,
          bodyRy: 54,
          neck: 56,
          muzzle: (24, 16),
          nose: 'round',
          tail: 'thin',
          belly: const Color(0xFFFFE7A8),
          bodySpots: const [
            (-0.55, -0.2, 10.0),
            (0.5, -0.3, 9.0),
            (0.1, 0.35, 11.0),
            (-0.35, 0.45, 13.0),
            (0.62, 0.18, 11.0),
          ],
          spots: const [(-0.55, -0.55, 9.0), (0.5, -0.6, 8.0)]);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'panda',
    titleEn: 'Panda',
    titleUr: 'پانڈا',
    habitatEn: 'Bamboo forest',
    habitatUr: 'بانس کا جنگل',
    foodEn: 'Bamboo',
    foodUr: 'بانس',
    soundEn: 'Squeak',
    soundUr: 'چیں چیں',
    seed: 5,
    build: () {
      final sc = _page('panda', 'bush', 5);
      sc.spotFill = _inkSoft;
      mammal(sc,
          prefix: 'panda',
          body: _pandaBody,
          ear: 'round',
          earSize: 25,
          earInner: _inkSoft,
          earFill: _inkSoft,
          muzzle: (24, 18),
          nose: 'round',
          belly: const Color(0xFFF2F2F2),
          tail: 'puff',
          tailFill: const Color(0xFFF2F2F2),
          spots: const [(-0.44, -0.14, 17.0), (0.44, -0.14, 17.0)]);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'bear',
    titleEn: 'Bear',
    titleUr: 'ریچھ',
    habitatEn: 'Forest',
    habitatUr: 'جنگل',
    foodEn: 'Honey',
    foodUr: 'شہد',
    soundEn: 'Growl',
    soundUr: 'گرجنا',
    seed: 6,
    build: () {
      final sc = _page('bear', 'bush', 6);
      mammal(sc,
          prefix: 'bear',
          body: _bearBody,
          ear: 'round',
          earSize: 20,
          earInner: const Color(0xFFD9A97A),
          muzzle: (28, 20),
          nose: 'round',
          tail: 'puff',
          belly: const Color(0xFFE5C79E));
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'dog',
    titleEn: 'Dog',
    titleUr: 'کتا',
    habitatEn: 'Home',
    habitatUr: 'گھر',
    foodEn: 'Bones',
    foodUr: 'ہڈی',
    soundEn: 'Woof',
    soundUr: 'بھونک',
    seed: 7,
    build: () {
      final sc = _page('dog', 'flower', 7);
      sc.spotFill = const Color(0xFF8B5E3B);
      mammal(sc,
          prefix: 'dog',
          body: _dogBody,
          ear: 'floppy',
          earSize: 22,
          earInner: const Color(0xFFC98B5A),
          muzzle: (30, 20),
          nose: 'round',
          tail: 'bushy',
          belly: const Color(0xFFF7DDBB),
          bodySpots: const [(-0.5, 0.1, 11.0)]);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'deer',
    titleEn: 'Deer',
    titleUr: 'ہرن',
    habitatEn: 'Forest',
    habitatUr: 'جنگل',
    foodEn: 'Grass',
    foodUr: 'گھاس',
    soundEn: 'Bleat',
    soundUr: 'میمیاں',
    seed: 8,
    build: () {
      final sc = _page('deer', 'butterfly', 8);
      sc.spotFill = const Color(0xFFC98B5A);
      mammal(sc,
          prefix: 'deer',
          body: _deerBody,
          ear: 'tiny',
          earSize: 20,
          antlers: 'deer',
          muzzle: (24, 17),
          nose: 'round',
          tail: 'puff',
          belly: const Color(0xFFF3DCBE),
          bodySpots: const [
            (-0.5, -0.1, 10.0),
            (0.45, 0.05, 10.0),
            (0.0, 0.42, 9.0),
            (0.62, -0.38, 9.0),
          ]);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'monkey',
    titleEn: 'Monkey',
    titleUr: 'بندر',
    habitatEn: 'Jungle',
    habitatUr: 'جنگل',
    foodEn: 'Fruit',
    foodUr: 'پھل',
    soundEn: 'Chatter',
    soundUr: 'چیں چیں',
    seed: 9,
    build: () {
      final sc = _page('monkey', 'bush', 9);
      mammal(sc,
          prefix: 'monkey',
          body: _monkeyBody,
          ear: 'round',
          earSize: 19,
          earInner: const Color(0xFFF3C6A5),
          muzzle: (34, 26),
          nose: 'round',
          tail: 'curly',
          belly: const Color(0xFFEBC9A0),
          headRy: 58);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'horse',
    titleEn: 'Horse',
    titleUr: 'گھوڑا',
    habitatEn: 'Farm',
    habitatUr: 'کھیت',
    foodEn: 'Hay',
    foodUr: 'بھوسا',
    soundEn: 'Neigh',
    soundUr: 'ہنہنانا',
    seed: 10,
    build: () {
      final sc = _page('horse', 'flower', 10);
      mammal(sc,
          prefix: 'horse',
          body: _horseBody,
          ear: 'pointy',
          earSize: 16,
          mane: 'tuft',
          maneFill: const Color(0xFF6B4A2F),
          muzzle: (30, 20),
          nose: 'round',
          tail: 'bushy',
          tailFill: const Color(0xFF6B4A2F),
          belly: const Color(0xFFE8C9A6),
          headRy: 60,
          headRx: 54);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'cow',
    titleEn: 'Cow',
    titleUr: 'گائے',
    habitatEn: 'Farm',
    habitatUr: 'کھیت',
    foodEn: 'Grass',
    foodUr: 'گھاس',
    soundEn: 'Moo',
    soundUr: 'میمیاں',
    seed: 11,
    build: () {
      final sc = _page('cow', 'bush', 11);
      sc.spotFill = _inkSoft;
      mammal(sc,
          prefix: 'cow',
          body: _cowBody,
          ear: 'floppy',
          earSize: 22,
          earInner: const Color(0xFFF3B7CD),
          earFill: const Color(0xFFFFE1E8),
          horns: 'cow',
          muzzle: (38, 24),
          muzzleFill: const Color(0xFFFFE1E8),
          nose: 'round',
          tail: 'thin',
          belly: const Color(0xFFFFE6EC),
          bodySpots: const [(-0.5, -0.15, 13.0), (0.45, 0.2, 12.0), (0.05, -0.42, 10.0)]);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'sheep',
    titleEn: 'Sheep',
    titleUr: 'بھیڑ',
    habitatEn: 'Farm',
    habitatUr: 'کھیت',
    foodEn: 'Grass',
    foodUr: 'گھاس',
    soundEn: 'Baa',
    soundUr: 'بیاں',
    seed: 12,
    build: () {
      final sc = _page('sheep', 'flower', 12);
      mammal(sc,
          prefix: 'sheep',
          body: _sheepWool,
          headFill: _sheepFace,
          ear: 'floppy',
          earSize: 20,
          earInner: const Color(0xFF8A8A96),
          muzzle: (22, 16),
          nose: 'round',
          bodyShape: 'wool',
          belly: const Color(0xFFFFFFFF),
          tail: 'puff',
          tailFill: _sheepWool);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'pig',
    titleEn: 'Pig',
    titleUr: 'سؤر',
    habitatEn: 'Farm',
    habitatUr: 'کھیت',
    foodEn: 'Vegetables',
    foodUr: 'سبزیاں',
    soundEn: 'Oink',
    soundUr: 'اُوں اُوں',
    seed: 13,
    build: () {
      final sc = _page('pig', 'bush', 13);
      mammal(sc,
          prefix: 'pig',
          body: _pigBody,
          ear: 'pointy',
          earSize: 18,
          earInner: const Color(0xFFE88FA0),
          nose: 'pig',
          tail: 'curly',
          belly: const Color(0xFFFFD9E0));
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'frog',
    titleEn: 'Frog',
    titleUr: 'مینڈک',
    habitatEn: 'Pond',
    habitatUr: 'تالاب',
    foodEn: 'Insects',
    foodUr: 'کیڑے',
    soundEn: 'Croak',
    soundUr: 'ٹر ٹر',
    seed: 14,
    build: () {
      final sc = _page('frog', 'flower', 14);
      mammal(sc,
          prefix: 'frog',
          body: _frogBody,
          ear: 'none',
          headRx: 80,
          headRy: 52,
          headCy: 196,
          bodyRx: 76,
          bodyRy: 46,
          bodyCy: 296,
          nose: 'none',
          belly: const Color(0xFFE4F5C9),
          headSpaced: 46,
          mouthWidth: 26);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'duck',
    titleEn: 'Duck',
    titleUr: 'بطخ',
    habitatEn: 'Pond',
    habitatUr: 'تالاب',
    foodEn: 'Seeds',
    foodUr: 'بیج',
    soundEn: 'Quack',
    soundUr: 'کواک',
    seed: 15,
    build: () {
      final sc = _page('duck', 'flower', 15);
      bird(sc,
          prefix: 'duck',
          body: _duckBody,
          belly: const Color(0xFFFFF3D0),
          wingFill: const Color(0xFFF2B33D),
          beak: 'duck',
          feet: 'webbed',
          headR: 46);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'penguin',
    titleEn: 'Penguin',
    titleUr: 'پینگوئن',
    habitatEn: 'Ice',
    habitatUr: 'برف',
    foodEn: 'Fish',
    foodUr: 'مچھلی',
    soundEn: 'Squawk',
    soundUr: 'کیں کیں',
    seed: 16,
    build: () {
      final sc = _page('penguin', 'bubbles', 16,
          sky: const Color(0xFFCFE9F7),
          hillBack: const Color(0xFFE8F6FD),
          hillFront: const Color(0xFFBFE3F2),
          ground: const Color(0xFFDCEFF8));
      bird(sc,
          prefix: 'penguin',
          body: _penguinBody,
          belly: const Color(0xFFFFFFFF),
          wingFill: const Color(0xFF2C3A50),
          beak: 'short',
          feet: 'webbed',
          headR: 44,
          facePatch: const Color(0xFFFFFFFF));
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'owl',
    titleEn: 'Owl',
    titleUr: 'الو',
    habitatEn: 'Trees',
    habitatUr: 'درخت',
    foodEn: 'Insects',
    foodUr: 'کیڑے',
    soundEn: 'Hoot',
    soundUr: 'ہو ہو',
    seed: 17,
    build: () {
      final sc = _page('owl', 'butterfly', 17);
      bird(sc,
          prefix: 'owl',
          body: _owlBody,
          belly: const Color(0xFFF3DCBE),
          wingFill: const Color(0xFF8A5A3B),
          beak: 'owl',
          feet: 'none',
          tuft: 'owl',
          headR: 52,
          eyeSpaced: 27,
          eyeScale: 1.5);
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'fish',
    titleEn: 'Fish',
    titleUr: 'مچھلی',
    habitatEn: 'Sea',
    habitatUr: 'سمندر',
    foodEn: 'Seaweed',
    foodUr: 'سمندری گھاس',
    soundEn: 'Blub',
    soundUr: 'بلبل',
    seed: 18,
    build: () {
      final sc = _page('fish', 'bubbles', 18,
          sky: const Color(0xFFA8E1F5),
          hillBack: const Color(0xFF8FD3EF),
          hillFront: const Color(0xFFF2DFA8),
          ground: const Color(0xFFEFD79B));
      fish(sc, prefix: 'fish', body: _fishBody, finFill: const Color(0xFFFFC15E));
      return sc.buildSvg();
    },
  ),
  AnimalRecipe(
    id: 'turtle',
    titleEn: 'Turtle',
    titleUr: 'کچھوا',
    habitatEn: 'Sea shore',
    habitatUr: 'سمندر کا کنارہ',
    foodEn: 'Seaweed',
    foodUr: 'سمندری گھاس',
    soundEn: 'Splash',
    soundUr: 'چھپاک',
    seed: 19,
    build: () {
      final sc = _page('turtle', 'bubbles', 19);
      turtle(sc,
          prefix: 'turtle', shell: _turtleShell, skin: const Color(0xFFA8D5A2));
      return sc.buildSvg();
    },
  ),
];

/// The colour used for a muzzle on a plain animal (kept here so recipes stay
/// short and consistent).
Color get kMuzzleCream => _muzzleCream;
