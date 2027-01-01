import 'dart:math';

import 'package:flutter/material.dart';

/// Elite upgrade — the big colouring catalogue.
///
/// Ten friendly categories with 144 procedurally composed designs each
/// (1,440 total). Every design is a real, colourable outline drawn by
/// [DesignOutlinePainter] from its motif + seed, so the whole catalogue
/// ships with no image assets. Categories carry a gentle interest tag
/// ("Girls love", "Boys love", "Everyone") purely as a browsing hint —
/// nothing is ever locked; every child can colour everything.

class DesignCategory {
  const DesignCategory({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.emoji,
    required this.interest,
  });

  final String id;
  final String nameEn;
  final String nameUr;
  final String emoji;

  /// Short browsing hint: 'Everyone', 'Girls love' or 'Boys love'.
  final String interest;
}

class ColouringDesign {
  const ColouringDesign({
    required this.id,
    required this.categoryId,
    required this.nameEn,
    required this.nameUr,
    required this.motif,
    required this.seed,
  });

  final String id;
  final String categoryId;
  final String nameEn;
  final String nameUr;

  /// Which outline scene [DesignOutlinePainter] draws, e.g. 'cat', 'rocket'.
  final String motif;

  /// Deterministic seed that varies the scene (sizes, counts, decorations).
  final int seed;
}

const List<DesignCategory> kCategories = [
  DesignCategory(
      id: 'animals',
      nameEn: 'Animals',
      nameUr: 'Janwar',
      emoji: '🦁',
      interest: 'Everyone'),
  DesignCategory(
      id: 'birds',
      nameEn: 'Birds',
      nameUr: 'Parinday',
      emoji: '🦜',
      interest: 'Everyone'),
  DesignCategory(
      id: 'jungle',
      nameEn: 'Jungle',
      nameUr: 'Jangal',
      emoji: '🌴',
      interest: 'Everyone'),
  DesignCategory(
      id: 'scenery',
      nameEn: 'Mountains & Scenery',
      nameUr: 'Pahar aur Manzar',
      emoji: '🏔️',
      interest: 'Everyone'),
  DesignCategory(
      id: 'fairies',
      nameEn: 'Fairies & Dressing',
      nameUr: 'Pariyan aur Libaas',
      emoji: '🧚',
      interest: 'Girls love'),
  DesignCategory(
      id: 'superheroes',
      nameEn: 'Superheroes',
      nameUr: 'Super Hero',
      emoji: '🦸',
      interest: 'Boys love'),
  DesignCategory(
      id: 'machines',
      nameEn: 'Machines & Vehicles',
      nameUr: 'Machinein aur Gariyan',
      emoji: '🚗',
      interest: 'Boys love'),
  DesignCategory(
      id: 'food',
      nameEn: 'Fruits & Food',
      nameUr: 'Phal aur Khana',
      emoji: '🍎',
      interest: 'Everyone'),
  DesignCategory(
      id: 'sea',
      nameEn: 'Sea Life',
      nameUr: 'Samandar ki Duniya',
      emoji: '🐠',
      interest: 'Everyone'),
  DesignCategory(
      id: 'space',
      nameEn: 'Space',
      nameUr: 'Khala',
      emoji: '🚀',
      interest: 'Everyone'),
];

class _Subject {
  const _Subject(this.en, this.ur, this.motif);
  final String en;
  final String ur;
  final String motif;
}

/// (English, Roman Urdu) word pairs used to compose design names.
const List<(String, String)> _adjectives = [
  ('Happy', 'Khush'),
  ('Little', 'Chhota'),
  ('Brave', 'Bahadur'),
  ('Sleepy', 'Neend Bhara'),
  ('Dancing', 'Nachta'),
  ('Smiling', 'Muskarata'),
  ('Magic', 'Jadooi'),
  ('Rainbow', 'Qaus-e-Qazah Wala'),
  ('Baby', 'Nanha'),
  ('Super', 'Super'),
  ('Friendly', 'Dostana'),
  ('Twinkling', 'Chamkta'),
];

const Map<String, List<_Subject>> _subjects = {
  'animals': [
    _Subject('Cat', 'Billi', 'cat'),
    _Subject('Dog', 'Kutta', 'dog'),
    _Subject('Rabbit', 'Khargosh', 'rabbit'),
    _Subject('Elephant', 'Haathi', 'elephant'),
    _Subject('Lion', 'Sher', 'lion'),
    _Subject('Panda', 'Panda', 'panda'),
    _Subject('Bear', 'Bhalu', 'bear'),
    _Subject('Fox', 'Lomri', 'fox'),
    _Subject('Tiger', 'Cheeta', 'lion'),
    _Subject('Monkey', 'Bandar', 'bear'),
    _Subject('Horse', 'Ghora', 'dog'),
    _Subject('Pig', 'Suar', 'panda'),
  ],
  'birds': [
    _Subject('Sparrow', 'Chirya', 'bird'),
    _Subject('Owl', 'Ullu', 'owl'),
    _Subject('Parrot', 'Tota', 'parrot'),
    _Subject('Penguin', 'Penguin', 'penguin'),
    _Subject('Duck', 'Batakh', 'duck'),
    _Subject('Peacock', 'Mor', 'peacock'),
    _Subject('Flamingo', 'Gulabi Bagla', 'bird'),
    _Subject('Chick', 'Chooza', 'duck'),
    _Subject('Eagle', 'Uqaab', 'parrot'),
    _Subject('Robin', 'Laal Chirya', 'bird'),
    _Subject('Pigeon', 'Kabootar', 'bird'),
    _Subject('Swan', 'Hans', 'duck'),
  ],
  'jungle': [
    _Subject('Big Tree', 'Bara Darakht', 'bigTree'),
    _Subject('Palm Tree', 'Khajoor ka Darakht', 'palmTree'),
    _Subject('Jungle', 'Jangal', 'jungleLayers'),
    _Subject('Monkey Tree', 'Bandar Wala Darakht', 'bigTree'),
    _Subject('Banana Tree', 'Kelay ka Darakht', 'palmTree'),
    _Subject('Flower Bush', 'Phoolon ki Jhaari', 'flowerBush'),
    _Subject('Vine Swing', 'Bel ka Jhoola', 'vine'),
    _Subject('Mango Tree', 'Aam ka Darakht', 'bigTree'),
    _Subject('Bamboo Grove', 'Baans ka Jhund', 'bamboo'),
    _Subject('Rainforest', 'Barsati Jangal', 'jungleLayers'),
    _Subject('Coconut Palms', 'Nariyal ke Darakht', 'palmTree'),
    _Subject('Hidden Waterfall', 'Chhupa Aabshar', 'jungleLayers'),
  ],
  'scenery': [
    _Subject('Mountains', 'Pahar', 'mountains'),
    _Subject('House on a Hill', 'Pahari par Ghar', 'houseHill'),
    _Subject('River Bridge', 'Darya ka Pul', 'riverBridge'),
    _Subject('Waterfall', 'Aabshar', 'waterfall'),
    _Subject('Sunrise Valley', 'Subah ki Waadi', 'mountains'),
    _Subject('Village', 'Gaon', 'houseHill'),
    _Subject('Lake', 'Jheel', 'riverBridge'),
    _Subject('Snowy Peaks', 'Barf Wale Pahar', 'mountains'),
    _Subject('Windmill Hill', 'Hawa Chakki Wali Pahari', 'houseHill'),
    _Subject('Rainbow Falls', 'Qaus-e-Qazah Aabshar', 'waterfall'),
    _Subject('Camping Hills', 'Khema Pahariyan', 'mountains'),
    _Subject('Stone Bridge', 'Pathar ka Pul', 'riverBridge'),
  ],
  'fairies': [
    _Subject('Fairy', 'Pari', 'fairy'),
    _Subject('Princess Dress', 'Shehzadi ka Libaas', 'dress'),
    _Subject('Magic Wand', 'Jadoo ki Chhari', 'wand'),
    _Subject('Castle', 'Mehal', 'castle'),
    _Subject('Flower Fairy', 'Phool Pari', 'fairy'),
    _Subject('Party Dress', 'Dawat ka Libaas', 'dress'),
    _Subject('Crown', 'Taaj', 'crown'),
    _Subject('Ball Gown', 'Mehfil ka Libaas', 'dress'),
    _Subject('Star Fairy', 'Sitara Pari', 'fairy'),
    _Subject('Crystal Shoes', 'Sheeshay ke Jootay', 'shoes'),
    _Subject('Rainbow Castle', 'Qaus-e-Qazah Mehal', 'castle'),
    _Subject('Butterfly Fairy', 'Titli Pari', 'fairy'),
  ],
  'superheroes': [
    _Subject('Superhero', 'Super Hero', 'hero'),
    _Subject('Shield', 'Dhaal', 'shield'),
    _Subject('Hero Mask', 'Hero ka Naqaab', 'mask'),
    _Subject('City Hero', 'Sheher ka Hero', 'heroCity'),
    _Subject('Cape Hero', 'Chadar Wala Hero', 'hero'),
    _Subject('Star Shield', 'Sitara Dhaal', 'shield'),
    _Subject('Lightning Hero', 'Bijli Hero', 'hero'),
    _Subject('Hero Girl', 'Hero Larki', 'hero'),
    _Subject('Night Hero', 'Raat ka Hero', 'heroCity'),
    _Subject('Power Mask', 'Taaqat ka Naqaab', 'mask'),
    _Subject('Sky Hero', 'Aasmaan ka Hero', 'heroCity'),
    _Subject('Heart Shield', 'Dil Dhaal', 'shield'),
  ],
  'machines': [
    _Subject('Car', 'Gaari', 'car'),
    _Subject('Train', 'Rail Gaari', 'train'),
    _Subject('Robot', 'Robot', 'robot'),
    _Subject('Aeroplane', 'Jahaz', 'plane'),
    _Subject('Truck', 'Truck', 'truck'),
    _Subject('Excavator', 'Khudai Machine', 'excavator'),
    _Subject('Bus', 'Bus', 'bus'),
    _Subject('Helicopter', 'Helicopter', 'helicopter'),
    _Subject('Fire Truck', 'Aag Bujhane Wala Truck', 'truck'),
    _Subject('Tractor', 'Tractor', 'tractor'),
    _Subject('Bicycle', 'Cycle', 'bicycle'),
    _Subject('Boat', 'Kashti', 'boat'),
  ],
  'food': [
    _Subject('Apple', 'Seb', 'fruit'),
    _Subject('Banana Bunch', 'Kelay ka Guchha', 'banana'),
    _Subject('Ice Cream', 'Ice Cream', 'iceCream'),
    _Subject('Cupcake', 'Cupcake', 'cupcake'),
    _Subject('Pizza', 'Pizza', 'pizza'),
    _Subject('Watermelon', 'Tarbooz', 'watermelon'),
    _Subject('Strawberry', 'Strawberry', 'fruit'),
    _Subject('Birthday Cake', 'Salgirah ka Cake', 'cake'),
    _Subject('Burger', 'Burger', 'burger'),
    _Subject('Grapes', 'Angoor', 'grapes'),
    _Subject('Donut', 'Donut', 'donut'),
    _Subject('Pineapple', 'Ananaas', 'pineapple'),
  ],
  'sea': [
    _Subject('Fish', 'Machli', 'fish'),
    _Subject('Whale', 'Whale', 'whale'),
    _Subject('Octopus', 'Octopus', 'octopus'),
    _Subject('Turtle', 'Kachhua', 'turtle'),
    _Subject('Crab', 'Kekra', 'crab'),
    _Subject('Seahorse', 'Samandari Ghora', 'seahorse'),
    _Subject('Dolphin', 'Dolphin', 'whale'),
    _Subject('Starfish', 'Sitara Machli', 'starfish'),
    _Subject('Jellyfish', 'Jellyfish', 'jellyfish'),
    _Subject('Shark', 'Shark', 'fish'),
    _Subject('Shell', 'Seep', 'shell'),
    _Subject('Goldfish', 'Sunehri Machli', 'fish'),
  ],
  'space': [
    _Subject('Rocket', 'Rocket', 'rocket'),
    _Subject('Planet', 'Sayyara', 'planet'),
    _Subject('Astronaut', 'Khala Baaz', 'astronaut'),
    _Subject('UFO', 'Uran Tashtari', 'ufo'),
    _Subject('Moon', 'Chaand', 'moonStar'),
    _Subject('Saturn', 'Zuhal Sayyara', 'planet'),
    _Subject('Star', 'Sitara', 'moonStar'),
    _Subject('Space Station', 'Khalai Station', 'ufo'),
    _Subject('Comet', 'Dumdaar Sitara', 'comet'),
    _Subject('Alien Friend', 'Khalai Dost', 'alien'),
    _Subject('Telescope', 'Doorbeen', 'telescope'),
    _Subject('Galaxy', 'Kehkashan', 'planet'),
  ],
};

/// Per-category settings appended to some names: (English, Roman Urdu).
const Map<String, List<(String, String)>> _settings = {
  'animals': [
    ('in the Garden', 'Bagh Mein'),
    ('at the Park', 'Park Mein'),
    ('under the Tree', 'Darakht Ke Neeche'),
    ('with a Balloon', 'Ghubbaray Ke Saath'),
    ('and Friends', 'aur Dost'),
    ('on a Picnic', 'Picnic Par'),
  ],
  'birds': [
    ('on a Branch', 'Tehni Par'),
    ('in the Sky', 'Aasmaan Mein'),
    ('at Sunrise', 'Subah Ke Waqt'),
    ('in the Nest', 'Ghoslay Mein'),
    ('over the Lake', 'Jheel Ke Upar'),
    ('and Friends', 'aur Dost'),
  ],
  'jungle': [
    ('in the Morning', 'Subah Ke Waqt'),
    ('after the Rain', 'Baarish Ke Baad'),
    ('with Butterflies', 'Titliyon Ke Saath'),
    ('under the Rainbow', 'Qaus-e-Qazah Ke Neeche'),
    ('at Sunset', 'Shaam Ke Waqt'),
    ('full of Flowers', 'Phoolon Se Bhara'),
  ],
  'scenery': [
    ('at Sunrise', 'Subah Ke Waqt'),
    ('under the Rainbow', 'Qaus-e-Qazah Ke Neeche'),
    ('in Spring', 'Bahaar Mein'),
    ('at Sunset', 'Shaam Ke Waqt'),
    ('with Clouds', 'Badalon Ke Saath'),
    ('in Winter', 'Sardiyon Mein'),
  ],
  'fairies': [
    ('in the Garden', 'Bagh Mein'),
    ('under the Stars', 'Sitaron Ke Neeche'),
    ('at the Ball', 'Mehfil Mein'),
    ('with Sparkles', 'Chamak Ke Saath'),
    ('in the Clouds', 'Badalon Mein'),
    ('and Butterflies', 'aur Titliyan'),
  ],
  'superheroes': [
    ('to the Rescue', 'Bachane Aaya'),
    ('in the City', 'Sheher Mein'),
    ('in the Sky', 'Aasmaan Mein'),
    ('at Night', 'Raat Ko'),
    ('with Friends', 'Doston Ke Saath'),
    ('on a Mission', 'Mission Par'),
  ],
  'machines': [
    ('on the Road', 'Sarak Par'),
    ('in the City', 'Sheher Mein'),
    ('at Work', 'Kaam Par'),
    ('on a Trip', 'Safar Par'),
    ('in the Morning', 'Subah Ke Waqt'),
    ('and Friends', 'aur Dost'),
  ],
  'food': [
    ('at the Picnic', 'Picnic Par'),
    ('in the Basket', 'Tokri Mein'),
    ('for the Party', 'Dawat Ke Liye'),
    ('in the Garden', 'Bagh Mein'),
    ('with Sprinkles', 'Chamak Ke Saath'),
    ('for Friends', 'Doston Ke Liye'),
  ],
  'sea': [
    ('in the Ocean', 'Samandar Mein'),
    ('among the Bubbles', 'Bulbulon Mein'),
    ('near the Coral', 'Moongay Ke Paas'),
    ('under the Waves', 'Lehron Ke Neeche'),
    ('and Friends', 'aur Dost'),
    ('at the Beach', 'Saahil Par'),
  ],
  'space': [
    ('among the Stars', 'Sitaron Mein'),
    ('near the Moon', 'Chaand Ke Paas'),
    ('in the Galaxy', 'Kehkashan Mein'),
    ('at Night', 'Raat Ko'),
    ('on a Journey', 'Safar Par'),
    ('and Friends', 'aur Dost'),
  ],
};

/// 12 subjects × 12 adjectives = 144 designs per category, 1,440 total.
final List<ColouringDesign> kDesigns = _buildDesigns();

List<ColouringDesign> _buildDesigns() {
  final designs = <ColouringDesign>[];
  final seenNames = <String>{};
  for (var c = 0; c < kCategories.length; c++) {
    final category = kCategories[c];
    final subjects = _subjects[category.id]!;
    final settings = _settings[category.id]!;
    var n = 0;
    for (var s = 0; s < subjects.length; s++) {
      for (var a = 0; a < _adjectives.length; a++) {
        final subject = subjects[s];
        final adjective = _adjectives[a];
        final setting = settings[(s + a) % settings.length];
        // Rotate three name shapes so the catalogue reads naturally.
        var nameEn = switch ((s + a) % 3) {
          0 => '${adjective.$1} ${subject.en}',
          1 => '${subject.en} ${setting.$1}',
          _ => '${adjective.$1} ${subject.en} ${setting.$1}',
        };
        var nameUr = switch ((s + a) % 3) {
          0 => '${adjective.$2} ${subject.ur}',
          1 => '${subject.ur} ${setting.$2}',
          _ => '${adjective.$2} ${subject.ur} ${setting.$2}',
        };
        if (!seenNames.add(nameEn)) {
          // Fall back to the full three-part name, which is always unique.
          nameEn = '${adjective.$1} ${subject.en} ${setting.$1}';
          nameUr = '${adjective.$2} ${subject.ur} ${setting.$2}';
          seenNames.add(nameEn);
        }
        n++;
        designs.add(ColouringDesign(
          id: '${category.id}-${n.toString().padLeft(3, '0')}',
          categoryId: category.id,
          nameEn: nameEn,
          nameUr: nameUr,
          motif: subject.motif,
          seed: (c + 1) * 100000 + s * 1000 + a * 37 + 11,
        ));
      }
    }
    assert(n >= 120, '${category.id} has only $n designs');
  }
  assert(seenNames.length == designs.length, 'design names must be unique');
  return designs;
}

List<ColouringDesign> designsForCategory(String categoryId) =>
    kDesigns.where((d) => d.categoryId == categoryId).toList();

/// Matches English name, Roman Urdu name, or the category name (both
/// languages). Empty query returns everything.
List<ColouringDesign> searchDesigns(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return List.of(kDesigns);
  final categoryNames = {
    for (final c in kCategories) c.id: '${c.nameEn} ${c.nameUr}'.toLowerCase(),
  };
  return kDesigns
      .where((d) =>
          d.nameEn.toLowerCase().contains(q) ||
          d.nameUr.toLowerCase().contains(q) ||
          (categoryNames[d.categoryId]?.contains(q) ?? false))
      .toList();
}

/// Small live thumbnail of a design's outline.
class DesignThumbnail extends StatelessWidget {
  const DesignThumbnail({super.key, required this.design});

  final ColouringDesign design;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: DesignOutlinePainter(design: design),
        size: Size.infinite,
      ),
    );
  }
}

/// Draws a design's colourable outline procedurally from motif + seed.
///
/// Thick friendly strokes and closed-ish shapes so little hands can colour
/// inside. The background is not painted; the caller provides it (white).
class DesignOutlinePainter extends CustomPainter {
  const DesignOutlinePainter({required this.design});

  final ColouringDesign design;

  @override
  void paint(Canvas canvas, Size size) {
    final d = _Draw(canvas, size, Random(design.seed));
    _decorate(d);
    switch (design.motif) {
      case 'cat':
      case 'dog':
      case 'rabbit':
      case 'elephant':
      case 'lion':
      case 'panda':
      case 'bear':
      case 'fox':
        _animal(d, design.motif);
      case 'bird':
      case 'owl':
      case 'parrot':
      case 'penguin':
      case 'duck':
      case 'peacock':
        _bird(d, design.motif);
      case 'bigTree':
      case 'palmTree':
      case 'jungleLayers':
      case 'flowerBush':
      case 'vine':
      case 'bamboo':
        _jungle(d, design.motif);
      case 'mountains':
      case 'houseHill':
      case 'riverBridge':
      case 'waterfall':
        _scenery(d, design.motif);
      case 'fairy':
      case 'dress':
      case 'wand':
      case 'castle':
      case 'crown':
      case 'shoes':
        _fairy(d, design.motif);
      case 'hero':
      case 'shield':
      case 'mask':
      case 'heroCity':
        _hero(d, design.motif);
      case 'car':
      case 'train':
      case 'robot':
      case 'plane':
      case 'truck':
      case 'excavator':
      case 'bus':
      case 'helicopter':
      case 'tractor':
      case 'bicycle':
      case 'boat':
        _machine(d, design.motif);
      case 'fruit':
      case 'banana':
      case 'iceCream':
      case 'cupcake':
      case 'pizza':
      case 'watermelon':
      case 'cake':
      case 'burger':
      case 'grapes':
      case 'donut':
      case 'pineapple':
        _food(d, design.motif);
      case 'fish':
      case 'whale':
      case 'octopus':
      case 'turtle':
      case 'crab':
      case 'seahorse':
      case 'starfish':
      case 'jellyfish':
      case 'shell':
        _sea(d, design.motif);
      case 'rocket':
      case 'planet':
      case 'astronaut':
      case 'ufo':
      case 'moonStar':
      case 'comet':
      case 'alien':
      case 'telescope':
        _space(d, design.motif);
      default:
        _animal(d, 'cat');
    }
  }

  @override
  bool shouldRepaint(DesignOutlinePainter oldDelegate) =>
      oldDelegate.design.id != design.id ||
      oldDelegate.design.seed != design.seed;

  // --- decorations, seeded so every design feels a little different ---

  void _decorate(_Draw d) {
    final r = d.r;
    switch (design.categoryId) {
      case 'space':
      case 'superheroes':
        for (var i = 0; i < 7 + r.nextInt(6); i++) {
          d.sparkle(r.nextDouble() * d.w, r.nextDouble() * d.h * 0.7,
              d.u * (0.02 + r.nextDouble() * 0.025));
        }
        d.circle(d.w * 0.88, d.h * 0.14, d.u * 0.05); // little moon buddy
      case 'sea':
        for (var i = 0; i < 6 + r.nextInt(6); i++) {
          d.circle(r.nextDouble() * d.w, r.nextDouble() * d.h,
              d.u * (0.015 + r.nextDouble() * 0.03));
        }
        d.waves(d.h * 0.9);
      case 'fairies':
        for (var i = 0; i < 6 + r.nextInt(5); i++) {
          d.sparkle(r.nextDouble() * d.w, r.nextDouble() * d.h * 0.8,
              d.u * (0.02 + r.nextDouble() * 0.02));
        }
        d.groundFlowers();
      case 'food':
        for (var i = 0; i < 5 + r.nextInt(4); i++) {
          d.heart(
              r.nextDouble() * d.w, r.nextDouble() * d.h * 0.55, d.u * 0.035);
        }
      default:
        d.sun(d.w * (0.12 + r.nextDouble() * 0.08), d.h * 0.15, d.u * 0.07);
        d.cloud(d.w * (0.68 + r.nextDouble() * 0.14), d.h * 0.13, d.u * 0.09);
        if (r.nextBool()) d.cloud(d.w * 0.3, d.h * 0.1, d.u * 0.06);
        d.groundFlowers();
    }
  }

  // --- animals: big friendly faces, ear shape carries the species ---

  void _animal(_Draw d, String kind) {
    final cx = d.w / 2, cy = d.h * 0.46, r = d.u * 0.27;
    // Body and feet behind the head.
    d.ellipse(cx, cy + r * 1.25, r * 0.72, r * 0.55);
    d.ellipse(cx - r * 0.55, cy + r * 1.78, r * 0.34, r * 0.18);
    d.ellipse(cx + r * 0.55, cy + r * 1.78, r * 0.34, r * 0.18);
    switch (kind) {
      case 'cat':
      case 'fox':
        d.poly([
          (cx - r * 0.85, cy - r * 0.55),
          (cx - r * 0.95, cy - r * 1.25),
          (cx - r * 0.25, cy - r * 0.9),
        ]);
        d.poly([
          (cx + r * 0.85, cy - r * 0.55),
          (cx + r * 0.95, cy - r * 1.25),
          (cx + r * 0.25, cy - r * 0.9),
        ]);
        d.poly([
          (cx - r * 0.72, cy - r * 0.72),
          (cx - r * 0.78, cy - r * 1.05),
          (cx - r * 0.42, cy - r * 0.85),
        ]);
        d.poly([
          (cx + r * 0.72, cy - r * 0.72),
          (cx + r * 0.78, cy - r * 1.05),
          (cx + r * 0.42, cy - r * 0.85),
        ]);
      case 'dog':
        d.ellipse(cx - r * 1.0, cy - r * 0.25, r * 0.3, r * 0.62, 0.25);
        d.ellipse(cx + r * 1.0, cy - r * 0.25, r * 0.3, r * 0.62, -0.25);
      case 'rabbit':
        d.ellipse(cx - r * 0.45, cy - r * 1.45, r * 0.24, r * 0.72, -0.15);
        d.ellipse(cx + r * 0.45, cy - r * 1.45, r * 0.24, r * 0.72, 0.15);
        d.ellipse(cx - r * 0.45, cy - r * 1.45, r * 0.11, r * 0.48, -0.15);
        d.ellipse(cx + r * 0.45, cy - r * 1.45, r * 0.11, r * 0.48, 0.15);
      case 'elephant':
        d.ellipse(cx - r * 1.05, cy - r * 0.1, r * 0.42, r * 0.66, 0.2);
        d.ellipse(cx + r * 1.05, cy - r * 0.1, r * 0.42, r * 0.66, -0.2);
      case 'lion':
        for (var i = 0; i < 12; i++) {
          final a = i * pi / 6;
          d.circle(cx + cos(a) * r * 1.08, cy + sin(a) * r * 1.08, r * 0.34);
        }
      case 'panda':
      case 'bear':
        d.circle(cx - r * 0.78, cy - r * 0.78, r * 0.36);
        d.circle(cx + r * 0.78, cy - r * 0.78, r * 0.36);
        d.circle(cx - r * 0.78, cy - r * 0.78, r * 0.17);
        d.circle(cx + r * 0.78, cy - r * 0.78, r * 0.17);
    }
    d.circle(cx, cy, r);
    if (kind == 'panda') {
      d.ellipse(cx - r * 0.38, cy - r * 0.15, r * 0.2, r * 0.27, 0.4);
      d.ellipse(cx + r * 0.38, cy - r * 0.15, r * 0.2, r * 0.27, -0.4);
    }
    if (kind == 'fox') {
      d.path([
        (cx - r, cy + r * 0.1),
        (cx - r * 0.45, cy + r * 0.55),
        (cx, cy + r * 0.95),
        (cx + r * 0.45, cy + r * 0.55),
        (cx + r, cy + r * 0.1),
      ]);
    }
    d.face(cx, cy - r * 0.08, r * 0.62);
    if (kind == 'elephant') {
      d.path([
        (cx - r * 0.18, cy + r * 0.25),
        (cx - r * 0.2, cy + r * 0.95),
        (cx + r * 0.05, cy + r * 1.15),
        (cx + r * 0.22, cy + r * 0.9),
        (cx + r * 0.18, cy + r * 0.25),
      ]);
      d.line(cx - r * 0.17, cy + r * 0.6, cx + r * 0.19, cy + r * 0.6);
    } else if (kind == 'cat' || kind == 'fox') {
      d.poly([
        (cx - r * 0.13, cy + r * 0.18),
        (cx + r * 0.13, cy + r * 0.18),
        (cx, cy + r * 0.36),
      ]);
      for (final s in [-1, 1]) {
        d.line(
            cx + s * r * 0.35, cy + r * 0.25, cx + s * r * 0.95, cy + r * 0.12);
        d.line(
            cx + s * r * 0.35, cy + r * 0.38, cx + s * r * 0.95, cy + r * 0.45);
      }
    } else {
      d.ellipse(cx, cy + r * 0.42, r * 0.42, r * 0.3);
      d.ellipse(cx, cy + r * 0.28, r * 0.16, r * 0.11);
    }
    if (kind == 'rabbit') {
      d.rect(cx - r * 0.13, cy + r * 0.52, r * 0.26, r * 0.24, r * 0.05);
      d.line(cx, cy + r * 0.52, cx, cy + r * 0.76);
    }
    // Belly patch with a seeded pattern.
    d.ellipse(cx, cy + r * 1.3, r * 0.42, r * 0.36);
    if (d.r.nextBool()) {
      d.heart(cx, cy + r * 1.28, r * 0.2);
    } else {
      d.star(cx, cy + r * 1.3, r * 0.22);
    }
  }

  // --- birds ---

  void _bird(_Draw d, String kind) {
    final cx = d.w / 2, cy = d.h * 0.52, r = d.u * 0.24;
    switch (kind) {
      case 'owl':
        d.poly([
          (cx - r * 0.9, cy - r * 1.15),
          (cx - r * 0.55, cy - r * 1.7),
          (cx - r * 0.15, cy - r * 1.2),
        ]);
        d.poly([
          (cx + r * 0.9, cy - r * 1.15),
          (cx + r * 0.55, cy - r * 1.7),
          (cx + r * 0.15, cy - r * 1.2),
        ]);
        d.ellipse(cx, cy, r * 1.05, r * 1.35);
        d.ellipse(cx - r * 1.02, cy + r * 0.25, r * 0.3, r * 0.8, 0.2);
        d.ellipse(cx + r * 1.02, cy + r * 0.25, r * 0.3, r * 0.8, -0.2);
        d.circle(cx - r * 0.42, cy - r * 0.62, r * 0.36);
        d.circle(cx + r * 0.42, cy - r * 0.62, r * 0.36);
        d.circle(cx - r * 0.42, cy - r * 0.62, r * 0.13);
        d.circle(cx + r * 0.42, cy - r * 0.62, r * 0.13);
        d.poly([
          (cx - r * 0.16, cy - r * 0.3),
          (cx + r * 0.16, cy - r * 0.3),
          (cx, cy - r * 0.02),
        ]);
        for (var i = 0; i < 3; i++) {
          d.arc(cx, cy + r * (0.25 + i * 0.34), r * 0.55, 0.15 * pi, 0.7 * pi);
        }
        d.branch(cx, cy + r * 1.55, r * 2.6);
      case 'penguin':
        d.ellipse(cx, cy, r * 1.0, r * 1.4);
        d.ellipse(cx, cy + r * 0.42, r * 0.66, r * 0.92);
        d.ellipse(cx - r * 1.05, cy + r * 0.1, r * 0.26, r * 0.78, 0.35);
        d.ellipse(cx + r * 1.05, cy + r * 0.1, r * 0.26, r * 0.78, -0.35);
        d.face(cx, cy - r * 0.78, r * 0.55);
        d.poly([
          (cx - r * 0.2, cy - r * 0.55),
          (cx + r * 0.2, cy - r * 0.55),
          (cx, cy - r * 0.28),
        ]);
        d.ellipse(cx - r * 0.45, cy + r * 1.5, r * 0.34, r * 0.16);
        d.ellipse(cx + r * 0.45, cy + r * 1.5, r * 0.34, r * 0.16);
        d.scarf(cx, cy - r * 0.18, r * 0.85);
      case 'duck':
        d.ellipse(cx - r * 0.15, cy + r * 0.55, r * 1.35, r * 0.85);
        d.circle(cx + r * 0.85, cy - r * 0.55, r * 0.62);
        d.ellipse(cx + r * 1.55, cy - r * 0.42, r * 0.42, r * 0.24);
        d.circle(cx + r * 0.95, cy - r * 0.72, r * 0.1);
        d.ellipse(cx - r * 0.3, cy + r * 0.55, r * 0.75, r * 0.45, -0.2);
        d.poly([
          (cx - r * 1.45, cy + r * 0.25),
          (cx - r * 1.95, cy - r * 0.25),
          (cx - r * 1.3, cy + r * 0.75),
        ]);
        d.waves(cy + r * 1.55);
        d.waves(cy + r * 1.95);
      case 'peacock':
        for (var i = -3; i <= 3; i++) {
          final a = -pi / 2 + i * 0.34;
          final tx = cx + cos(a) * r * 1.85, ty = cy + sin(a) * r * 1.85;
          d.line(cx, cy + r * 0.6, tx, ty);
          d.ellipse(tx, ty, r * 0.3, r * 0.42, a + pi / 2);
          d.circle(tx, ty, r * 0.14);
        }
        d.ellipse(cx, cy + r * 0.75, r * 0.55, r * 0.8);
        d.circle(cx, cy - r * 0.35, r * 0.42);
        for (var i = -1; i <= 1; i++) {
          d.line(cx, cy - r * 0.72, cx + i * r * 0.3, cy - r * 1.15);
          d.circle(cx + i * r * 0.3, cy - r * 1.22, r * 0.11);
        }
        d.poly([
          (cx - r * 0.14, cy - r * 0.28),
          (cx + r * 0.14, cy - r * 0.28),
          (cx, cy - r * 0.05),
        ]);
        d.circle(cx - r * 0.18, cy - r * 0.48, r * 0.07);
        d.circle(cx + r * 0.18, cy - r * 0.48, r * 0.07);
      case 'parrot':
        d.ellipse(cx, cy + r * 0.35, r * 0.85, r * 1.25);
        d.circle(cx + r * 0.25, cy - r * 0.95, r * 0.6);
        d.path([
          (cx + r * 0.75, cy - r * 1.15),
          (cx + r * 1.3, cy - r * 0.95),
          (cx + r * 0.95, cy - r * 0.45),
          (cx + r * 0.6, cy - r * 0.7),
        ], close: true);
        for (var i = 0; i < 3; i++) {
          d.arc(cx + r * 0.1, cy - r * 1.35, r * (0.28 + i * 0.16), pi * 1.05,
              pi * 0.75);
        }
        d.circle(cx + r * 0.42, cy - r * 1.05, r * 0.1);
        d.ellipse(cx - r * 0.25, cy + r * 0.4, r * 0.5, r * 0.9, 0.25);
        d.poly([
          (cx - r * 0.35, cy + r * 1.45),
          (cx - r * 0.75, cy + r * 2.3),
          (cx - r * 0.05, cy + r * 2.25),
          (cx + r * 0.25, cy + r * 1.5),
        ]);
        d.branch(cx, cy + r * 1.68, r * 2.4);
      default: // songbird on a branch
        d.ellipse(cx, cy + r * 0.3, r * 1.05, r * 1.2, -0.15);
        d.circle(cx + r * 0.55, cy - r * 0.85, r * 0.62);
        d.poly([
          (cx + r * 1.1, cy - r * 0.95),
          (cx + r * 1.65, cy - r * 0.75),
          (cx + r * 1.08, cy - r * 0.55),
        ]);
        d.circle(cx + r * 0.72, cy - r * 0.98, r * 0.1);
        d.ellipse(cx - r * 0.25, cy + r * 0.35, r * 0.55, r * 0.85, 0.3);
        d.poly([
          (cx - r * 0.8, cy + r * 1.15),
          (cx - r * 1.5, cy + r * 1.95),
          (cx - r * 0.45, cy + r * 1.6),
        ]);
        d.arc(cx, cy + r * 0.75, r * 0.62, 0.1 * pi, 0.8 * pi);
        d.branch(cx, cy + r * 1.62, r * 2.7);
    }
  }

  // --- jungle ---

  void _jungle(_Draw d, String kind) {
    final cx = d.w / 2, base = d.h * 0.88, u = d.u;
    switch (kind) {
      case 'palmTree':
        for (final (ox, s) in [(-0.22, 1.0), (0.2, 0.78)]) {
          final tx = cx + ox * d.w;
          d.path([
            (tx - u * 0.035, base),
            (tx - u * 0.01, base - u * 0.42 * s),
            (tx + u * 0.07 * s, base - u * 0.58 * s),
          ]);
          d.path([
            (tx + u * 0.045, base),
            (tx + u * 0.07, base - u * 0.42 * s),
            (tx + u * 0.13 * s, base - u * 0.56 * s),
          ]);
          final topX = tx + u * 0.1 * s, topY = base - u * 0.58 * s;
          for (var i = 0; i < 6; i++) {
            final a = pi * (0.05 + i * 0.18);
            d.arc(topX + cos(a) * u * 0.14 * s, topY - sin(a) * u * 0.05,
                u * 0.15 * s, a - 0.5, 1.1);
          }
          d.circle(topX - u * 0.03, topY + u * 0.045, u * 0.035);
          d.circle(topX + u * 0.04, topY + u * 0.05, u * 0.035);
        }
        d.groundLine(base);
      case 'jungleLayers':
        d.hill(base, u * 0.34, 0.25);
        d.hill(base, u * 0.2, 0.72);
        for (var i = 0; i < 5; i++) {
          final tx =
              d.w * (0.12 + i * 0.19) + (d.r.nextDouble() - 0.5) * u * 0.05;
          final th = u * (0.2 + d.r.nextDouble() * 0.14);
          d.tree(tx, base - u * 0.06, th);
        }
        d.groundLine(base);
      case 'flowerBush':
        for (var i = 0; i < 7; i++) {
          final a = pi * (i / 6);
          d.circle(cx + cos(a) * u * 0.3, base - u * 0.12 - sin(a) * u * 0.24,
              u * 0.17);
        }
        d.circle(cx, base - u * 0.3, u * 0.2);
        for (var i = 0; i < 8; i++) {
          d.flower(cx + (d.r.nextDouble() - 0.5) * u * 0.62,
              base - u * (0.14 + d.r.nextDouble() * 0.4), u * 0.045);
        }
        d.butterfly(cx + u * 0.3, base - u * 0.62, u * 0.07);
        d.groundLine(base);
      case 'vine':
        d.tree(d.w * 0.14, base, u * 0.62);
        d.tree(d.w * 0.86, base, u * 0.55);
        d.path([
          (d.w * 0.14, base - u * 0.58),
          (cx, base - u * 0.44),
          (d.w * 0.86, base - u * 0.52),
        ]);
        for (var i = 0; i < 5; i++) {
          final vx = d.w * (0.26 + i * 0.12);
          final len = u * (0.14 + d.r.nextDouble() * 0.14);
          d.path([(vx, base - u * 0.5), (vx + u * 0.03, base - u * 0.5 + len)]);
          d.leaf(vx + u * 0.05, base - u * 0.5 + len, u * 0.045);
        }
        // Swing in the middle.
        d.line(cx - u * 0.09, base - u * 0.46, cx - u * 0.09, base - u * 0.16);
        d.line(cx + u * 0.09, base - u * 0.46, cx + u * 0.09, base - u * 0.16);
        d.rect(cx - u * 0.13, base - u * 0.16, u * 0.26, u * 0.035, u * 0.015);
        d.groundLine(base);
      case 'bamboo':
        for (var i = 0; i < 6; i++) {
          final bx = d.w * (0.16 + i * 0.135);
          final bh = u * (0.52 + d.r.nextDouble() * 0.22);
          d.rect(bx - u * 0.028, base - bh, u * 0.056, bh, u * 0.02);
          for (var j = 1; j < 4; j++) {
            d.line(bx - u * 0.028, base - bh * j / 4, bx + u * 0.028,
                base - bh * j / 4);
          }
          d.leaf(bx + u * 0.07, base - bh + u * 0.06, u * 0.06);
          d.leaf(bx - u * 0.07, base - bh + u * 0.14, u * 0.05);
        }
        d.groundLine(base);
      default: // bigTree
        d.path([
          (cx - u * 0.055, base),
          (cx - u * 0.035, base - u * 0.34),
          (cx - u * 0.16, base - u * 0.46),
        ]);
        d.path([
          (cx + u * 0.055, base),
          (cx + u * 0.035, base - u * 0.34),
          (cx + u * 0.16, base - u * 0.46),
        ]);
        d.line(
            cx - u * 0.045, base - u * 0.16, cx + u * 0.045, base - u * 0.16);
        for (final (ox, oy, rr) in [
          (0.0, -0.62, 0.24),
          (-0.2, -0.5, 0.17),
          (0.2, -0.5, 0.17),
          (-0.11, -0.72, 0.16),
          (0.12, -0.72, 0.15),
        ]) {
          d.circle(cx + ox * u, base + oy * u, rr * u);
        }
        for (var i = 0; i < 7; i++) {
          d.circle(cx + (d.r.nextDouble() - 0.5) * u * 0.5,
              base - u * (0.45 + d.r.nextDouble() * 0.35), u * 0.032);
        }
        // A little swing hanging from a branch.
        d.line(cx + u * 0.24, base - u * 0.44, cx + u * 0.24, base - u * 0.2);
        d.rect(cx + u * 0.17, base - u * 0.2, u * 0.14, u * 0.03, u * 0.012);
        d.groundLine(base);
    }
  }

  // --- scenery ---

  void _scenery(_Draw d, String kind) {
    final cx = d.w / 2, base = d.h * 0.88, u = d.u;
    switch (kind) {
      case 'houseHill':
        d.hill(base, u * 0.3, 0.5);
        final hx = cx, hy = base - u * 0.3;
        d.rect(hx - u * 0.17, hy - u * 0.24, u * 0.34, u * 0.26, u * 0.01);
        d.poly([
          (hx - u * 0.22, hy - u * 0.24),
          (hx, hy - u * 0.46),
          (hx + u * 0.22, hy - u * 0.24),
        ]);
        d.rect(hx + u * 0.1, hy - u * 0.44, u * 0.06, u * 0.12, u * 0.01);
        d.rect(hx - u * 0.055, hy - u * 0.15, u * 0.11, u * 0.17, u * 0.04);
        d.circle(hx + u * 0.03, hy - u * 0.07, u * 0.012);
        for (final s in [-1, 1]) {
          d.rect(hx + s * u * 0.13 - u * 0.04, hy - u * 0.2, u * 0.08, u * 0.08,
              u * 0.01);
          d.line(hx + s * u * 0.13, hy - u * 0.2, hx + s * u * 0.13,
              hy - u * 0.12);
        }
        d.tree(d.w * 0.16, base - u * 0.05, u * 0.34);
        d.tree(d.w * 0.85, base - u * 0.03, u * 0.27);
        d.path([
          (hx - u * 0.05, hy + u * 0.02),
          (hx - u * 0.12, base),
        ]);
        d.path([
          (hx + u * 0.05, hy + u * 0.02),
          (hx + u * 0.12, base),
        ]);
        d.groundLine(base);
      case 'riverBridge':
        d.hill(base - u * 0.16, u * 0.26, 0.18);
        d.hill(base - u * 0.16, u * 0.22, 0.85);
        d.arc(cx, base - u * 0.02, u * 0.3, pi, pi); // bridge arch
        d.line(cx - u * 0.34, base - u * 0.3, cx + u * 0.34, base - u * 0.3);
        for (var i = 0; i <= 6; i++) {
          final bx = cx - u * 0.3 + i * u * 0.1;
          d.line(bx, base - u * 0.3, bx, base - u * 0.2);
        }
        d.line(cx - u * 0.34, base - u * 0.2, cx + u * 0.34, base - u * 0.2);
        d.waves(base - u * 0.08);
        d.waves(base + u * 0.02);
        d.tree(d.w * 0.13, base - u * 0.2, u * 0.3);
        d.tree(d.w * 0.88, base - u * 0.18, u * 0.26);
      case 'waterfall':
        d.poly([
          (d.w * 0.08, base),
          (d.w * 0.14, base - u * 0.62),
          (cx - u * 0.13, base - u * 0.62),
          (cx - u * 0.13, base),
        ]);
        d.poly([
          (d.w * 0.92, base),
          (d.w * 0.86, base - u * 0.62),
          (cx + u * 0.13, base - u * 0.62),
          (cx + u * 0.13, base),
        ]);
        for (var i = 0; i < 4; i++) {
          final fx = cx - u * 0.09 + i * u * 0.06;
          d.path([
            (fx, base - u * 0.62),
            (fx + u * 0.015, base - u * 0.32),
            (fx, base - u * 0.06),
          ]);
        }
        d.ellipse(cx, base - u * 0.03, u * 0.3, u * 0.07);
        d.arc(cx, base - u * 0.55, u * 0.42, pi, pi); // rainbow
        d.arc(cx, base - u * 0.55, u * 0.34, pi, pi);
        d.tree(d.w * 0.2, base - u * 0.58, u * 0.22);
        d.tree(d.w * 0.8, base - u * 0.58, u * 0.2);
        d.groundLine(base);
      default: // mountains
        d.poly([
          (d.w * 0.04, base),
          (d.w * 0.3, base - u * 0.52),
          (d.w * 0.56, base),
        ]);
        d.poly([
          (d.w * 0.38, base),
          (d.w * 0.66, base - u * 0.66),
          (d.w * 0.96, base),
        ]);
        // Snow caps.
        d.path([
          (d.w * 0.245, base - u * 0.415),
          (d.w * 0.3, base - u * 0.52),
          (d.w * 0.355, base - u * 0.415),
          (d.w * 0.32, base - u * 0.38),
          (d.w * 0.3, base - u * 0.425),
          (d.w * 0.275, base - u * 0.38),
        ], close: true);
        d.path([
          (d.w * 0.595, base - u * 0.53),
          (d.w * 0.66, base - u * 0.66),
          (d.w * 0.725, base - u * 0.53),
          (d.w * 0.69, base - u * 0.49),
          (d.w * 0.66, base - u * 0.54),
          (d.w * 0.63, base - u * 0.49),
        ], close: true);
        // River winding down to a lake.
        d.path([
          (cx - u * 0.04, base - u * 0.3),
          (cx + u * 0.05, base - u * 0.16),
          (cx - u * 0.03, base - u * 0.04),
        ]);
        d.path([
          (cx + u * 0.05, base - u * 0.3),
          (cx + u * 0.14, base - u * 0.16),
          (cx + u * 0.06, base - u * 0.04),
        ]);
        for (var i = 0; i < 4; i++) {
          d.tree(d.w * (0.1 + i * 0.24), base - u * 0.02,
              u * (0.16 + d.r.nextDouble() * 0.08));
        }
        d.groundLine(base);
    }
  }

  // --- fairies & dressing ---

  void _fairy(_Draw d, String kind) {
    final cx = d.w / 2, cy = d.h * 0.5, u = d.u;
    switch (kind) {
      case 'dress':
        d.path([
          (cx - u * 0.09, cy - u * 0.42),
          (cx + u * 0.09, cy - u * 0.42),
          (cx + u * 0.07, cy - u * 0.12),
          (cx + u * 0.3, cy + u * 0.38),
          (cx + u * 0.18, cy + u * 0.44),
          (cx, cy + u * 0.36),
          (cx - u * 0.18, cy + u * 0.44),
          (cx - u * 0.3, cy + u * 0.38),
          (cx - u * 0.07, cy - u * 0.12),
        ], close: true);
        d.arc(cx, cy - u * 0.42, u * 0.09, 0, pi); // neckline
        d.line(cx - u * 0.075, cy - u * 0.12, cx + u * 0.075, cy - u * 0.12);
        d.bow(cx, cy - u * 0.12, u * 0.07);
        for (var i = 0; i < 3; i++) {
          d.arc(cx, cy + u * (0.02 + i * 0.13), u * (0.16 + i * 0.055),
              0.12 * pi, 0.76 * pi);
        }
        for (var i = 0; i < 6; i++) {
          d.flower(cx + (d.r.nextDouble() - 0.5) * u * 0.36,
              cy + u * (0.05 + d.r.nextDouble() * 0.3), u * 0.035);
        }
        d.line(cx, cy - u * 0.42, cx, cy - u * 0.52); // hanger
        d.arc(cx + u * 0.035, cy - u * 0.55, u * 0.035, pi, pi * 1.2);
      case 'wand':
        d.line(cx - u * 0.16, cy + u * 0.42, cx + u * 0.06, cy - u * 0.08);
        d.line(cx - u * 0.09, cy + u * 0.45, cx + u * 0.12, cy - u * 0.04);
        d.star(cx + u * 0.14, cy - u * 0.24, u * 0.24);
        d.circle(cx + u * 0.14, cy - u * 0.24, u * 0.07);
        d.bow(cx - u * 0.02, cy + u * 0.12, u * 0.08);
        for (var i = 0; i < 6; i++) {
          d.sparkle(cx + (d.r.nextDouble() - 0.5) * u * 0.85,
              cy - u * 0.3 + d.r.nextDouble() * u * 0.7, u * 0.04);
        }
      case 'castle':
        final base = d.h * 0.88;
        d.rect(cx - u * 0.2, base - u * 0.48, u * 0.4, u * 0.48, u * 0.01);
        for (final s in [-1, 1]) {
          d.rect(cx + s * u * 0.3 - u * 0.09, base - u * 0.58, u * 0.18,
              u * 0.58, u * 0.01);
          d.poly([
            (cx + s * u * 0.3 - u * 0.13, base - u * 0.58),
            (cx + s * u * 0.3, base - u * 0.8),
            (cx + s * u * 0.3 + u * 0.13, base - u * 0.58),
          ]);
          d.line(cx + s * u * 0.3, base - u * 0.8, cx + s * u * 0.3,
              base - u * 0.9);
          d.poly([
            (cx + s * u * 0.3, base - u * 0.9),
            (cx + s * u * 0.3 + u * 0.1, base - u * 0.86),
            (cx + s * u * 0.3, base - u * 0.82),
          ]);
          d.rect(cx + s * u * 0.3 - u * 0.035, base - u * 0.46, u * 0.07,
              u * 0.11, u * 0.03);
        }
        for (var i = 0; i < 4; i++) {
          d.rect(cx - u * 0.2 + i * u * 0.115, base - u * 0.56, u * 0.07,
              u * 0.08, u * 0.01);
        }
        d.path([
          (cx - u * 0.08, base),
          (cx - u * 0.08, base - u * 0.16),
          (cx, base - u * 0.24),
          (cx + u * 0.08, base - u * 0.16),
          (cx + u * 0.08, base),
        ]);
        d.heart(cx, base - u * 0.36, u * 0.07);
        d.groundLine(base);
      case 'crown':
        d.path([
          (cx - u * 0.34, cy + u * 0.22),
          (cx - u * 0.38, cy - u * 0.2),
          (cx - u * 0.17, cy + u * 0.02),
          (cx, cy - u * 0.3),
          (cx + u * 0.17, cy + u * 0.02),
          (cx + u * 0.38, cy - u * 0.2),
          (cx + u * 0.34, cy + u * 0.22),
        ], close: true);
        d.line(cx - u * 0.34, cy + u * 0.1, cx + u * 0.34, cy + u * 0.1);
        d.circle(cx - u * 0.38, cy - u * 0.27, u * 0.055);
        d.circle(cx, cy - u * 0.38, u * 0.065);
        d.circle(cx + u * 0.38, cy - u * 0.27, u * 0.055);
        d.heart(cx, cy - u * 0.02, u * 0.09);
        d.circle(cx - u * 0.2, cy + u * 0.16, u * 0.04);
        d.circle(cx + u * 0.2, cy + u * 0.16, u * 0.04);
        d.circle(cx, cy + u * 0.16, u * 0.045);
      case 'shoes':
        for (final s in [-1, 1]) {
          final sx = cx + s * u * 0.2;
          d.path([
            (sx - u * 0.16, cy + u * 0.18),
            (sx - u * 0.14, cy - u * 0.1),
            (sx - u * 0.02, cy + u * 0.02),
            (sx + u * 0.18, cy + u * 0.1),
            (sx + u * 0.18, cy + u * 0.2),
            (sx + u * 0.05, cy + u * 0.2),
            (sx + u * 0.03, cy + u * 0.34),
            (sx - u * 0.05, cy + u * 0.34),
            (sx - u * 0.08, cy + u * 0.2),
          ], close: true);
          d.bow(sx + u * 0.1, cy + u * 0.02, u * 0.055);
          d.star(sx - u * 0.08, cy + u * 0.08, u * 0.04);
        }
      default: // fairy
        d.ellipse(cx - u * 0.27, cy - u * 0.22, u * 0.2, u * 0.11, -0.6);
        d.ellipse(cx + u * 0.27, cy - u * 0.22, u * 0.2, u * 0.11, 0.6);
        d.ellipse(cx - u * 0.24, cy - u * 0.02, u * 0.16, u * 0.09, 0.5);
        d.ellipse(cx + u * 0.24, cy - u * 0.02, u * 0.16, u * 0.09, -0.5);
        // Dress skirt.
        d.path([
          (cx - u * 0.07, cy - u * 0.08),
          (cx + u * 0.07, cy - u * 0.08),
          (cx + u * 0.24, cy + u * 0.34),
          (cx + u * 0.12, cy + u * 0.4),
          (cx, cy + u * 0.32),
          (cx - u * 0.12, cy + u * 0.4),
          (cx - u * 0.24, cy + u * 0.34),
        ], close: true);
        d.line(cx - u * 0.06, cy - u * 0.24, cx + u * 0.06, cy - u * 0.24);
        d.path([
          (cx - u * 0.07, cy - u * 0.24),
          (cx - u * 0.07, cy - u * 0.08),
          (cx + u * 0.07, cy - u * 0.08),
          (cx + u * 0.07, cy - u * 0.24),
        ]);
        // Arms, one holding a wand.
        d.line(cx - u * 0.07, cy - u * 0.2, cx - u * 0.22, cy - u * 0.02);
        d.line(cx + u * 0.07, cy - u * 0.2, cx + u * 0.24, cy - u * 0.34);
        d.line(cx + u * 0.24, cy - u * 0.34, cx + u * 0.32, cy - u * 0.46);
        d.star(cx + u * 0.35, cy - u * 0.52, u * 0.09);
        // Legs and shoes.
        d.line(cx - u * 0.06, cy + u * 0.38, cx - u * 0.1, cy + u * 0.52);
        d.line(cx + u * 0.06, cy + u * 0.38, cx + u * 0.14, cy + u * 0.5);
        d.ellipse(cx - u * 0.12, cy + u * 0.54, u * 0.055, u * 0.03);
        d.ellipse(cx + u * 0.17, cy + u * 0.52, u * 0.055, u * 0.03);
        // Head, hair, bun, crown.
        d.circle(cx, cy - u * 0.38, u * 0.14);
        d.arc(cx, cy - u * 0.4, u * 0.145, pi * 0.95, pi * 1.1);
        d.circle(cx, cy - u * 0.56, u * 0.07);
        d.face(cx, cy - u * 0.36, u * 0.1);
        for (var i = 0; i < 4; i++) {
          d.flower(cx + (d.r.nextDouble() - 0.5) * u * 0.3,
              cy + u * (0.08 + d.r.nextDouble() * 0.24), u * 0.032);
        }
    }
  }

  // --- superheroes ---

  void _hero(_Draw d, String kind) {
    final cx = d.w / 2, cy = d.h * 0.5, u = d.u;
    switch (kind) {
      case 'shield':
        d.shieldPath(cx, cy, u * 0.36);
        d.shieldPath(cx, cy, u * 0.27);
        if (d.r.nextBool()) {
          d.star(cx, cy - u * 0.04, u * 0.17);
        } else {
          d.heart(cx, cy - u * 0.03, u * 0.16);
        }
      case 'mask':
        d.path([
          (cx - u * 0.4, cy - u * 0.12),
          (cx - u * 0.18, cy - u * 0.26),
          (cx, cy - u * 0.16),
          (cx + u * 0.18, cy - u * 0.26),
          (cx + u * 0.4, cy - u * 0.12),
          (cx + u * 0.34, cy + u * 0.16),
          (cx + u * 0.12, cy + u * 0.24),
          (cx, cy + u * 0.12),
          (cx - u * 0.12, cy + u * 0.24),
          (cx - u * 0.34, cy + u * 0.16),
        ], close: true);
        d.ellipse(cx - u * 0.19, cy - u * 0.02, u * 0.1, u * 0.065, -0.15);
        d.ellipse(cx + u * 0.19, cy - u * 0.02, u * 0.1, u * 0.065, 0.15);
        d.star(cx, cy - u * 0.17, u * 0.06);
        d.line(cx - u * 0.4, cy - u * 0.1, cx - u * 0.5, cy - u * 0.04);
        d.line(cx + u * 0.4, cy - u * 0.1, cx + u * 0.5, cy - u * 0.04);
      case 'heroCity':
        final base = d.h * 0.9;
        for (var i = 0; i < 4; i++) {
          final bx = d.w * (0.06 + i * 0.24);
          final bh = u * (0.3 + d.r.nextDouble() * 0.22);
          d.rect(bx, base - bh, d.w * 0.18, bh, u * 0.01);
          for (var wy = 0; wy < 3; wy++) {
            for (var wx = 0; wx < 2; wx++) {
              d.rect(
                  bx + d.w * 0.03 + wx * d.w * 0.08,
                  base - bh + u * 0.06 + wy * u * 0.13,
                  d.w * 0.045,
                  u * 0.07,
                  u * 0.008);
            }
          }
        }
        d.groundLine(base);
        _flyingHero(d, cx, cy - u * 0.22, u * 0.3);
      default: // standing hero with cape
        d.path([
          (cx - u * 0.13, cy - u * 0.3),
          (cx - u * 0.42, cy + u * 0.42),
          (cx - u * 0.2, cy + u * 0.34),
          (cx, cy + u * 0.46),
          (cx + u * 0.2, cy + u * 0.34),
          (cx + u * 0.42, cy + u * 0.42),
          (cx + u * 0.13, cy - u * 0.3),
        ], close: true);
        // Legs and boots.
        d.path([
          (cx - u * 0.11, cy + u * 0.14),
          (cx - u * 0.13, cy + u * 0.44),
          (cx - u * 0.02, cy + u * 0.44),
          (cx, cy + u * 0.2),
          (cx + u * 0.02, cy + u * 0.44),
          (cx + u * 0.13, cy + u * 0.44),
          (cx + u * 0.11, cy + u * 0.14),
        ], close: true);
        d.line(cx - u * 0.125, cy + u * 0.36, cx - u * 0.025, cy + u * 0.36);
        d.line(cx + u * 0.025, cy + u * 0.36, cx + u * 0.125, cy + u * 0.36);
        // Torso, belt, emblem.
        d.path([
          (cx - u * 0.16, cy - u * 0.28),
          (cx + u * 0.16, cy - u * 0.28),
          (cx + u * 0.11, cy + u * 0.14),
          (cx - u * 0.11, cy + u * 0.14),
        ], close: true);
        d.line(cx - u * 0.115, cy + u * 0.06, cx + u * 0.115, cy + u * 0.06);
        d.circle(cx, cy - u * 0.12, u * 0.1);
        d.star(cx, cy - u * 0.12, u * 0.075);
        // Arms raised.
        d.line(cx - u * 0.16, cy - u * 0.24, cx - u * 0.34, cy - u * 0.44);
        d.line(cx + u * 0.16, cy - u * 0.24, cx + u * 0.34, cy - u * 0.44);
        d.circle(cx - u * 0.36, cy - u * 0.47, u * 0.05);
        d.circle(cx + u * 0.36, cy - u * 0.47, u * 0.05);
        // Head with mask band and hair swoop.
        d.circle(cx, cy - u * 0.42, u * 0.15);
        d.arc(cx, cy - u * 0.44, u * 0.15, pi, pi);
        d.path([
          (cx - u * 0.15, cy - u * 0.47),
          (cx + u * 0.15, cy - u * 0.47),
          (cx + u * 0.14, cy - u * 0.36),
          (cx - u * 0.14, cy - u * 0.36),
        ], close: true);
        d.circle(cx - u * 0.06, cy - u * 0.415, u * 0.025);
        d.circle(cx + u * 0.06, cy - u * 0.415, u * 0.025);
        d.arc(cx, cy - u * 0.36, u * 0.06, 0.15 * pi, 0.7 * pi);
    }
  }

  void _flyingHero(_Draw d, double cx, double cy, double s) {
    // Cape streaming behind, fist forward — classic flying pose.
    d.path([
      (cx - s * 0.1, cy - s * 0.25),
      (cx - s * 1.15, cy - s * 0.55),
      (cx - s * 0.95, cy + s * 0.05),
      (cx - s * 1.2, cy + s * 0.35),
      (cx - s * 0.15, cy + s * 0.3),
    ], close: true);
    d.ellipse(cx, cy, s * 0.55, s * 0.3, -0.25);
    d.circle(cx + s * 0.62, cy - s * 0.22, s * 0.3);
    d.arc(cx + s * 0.62, cy - s * 0.26, s * 0.3, pi, pi);
    d.circle(cx + s * 0.7, cy - s * 0.2, s * 0.05);
    d.line(cx + s * 0.35, cy + s * 0.05, cx + s * 0.95, cy - s * 0.05);
    d.circle(cx + s * 1.02, cy - s * 0.06, s * 0.13);
    d.line(cx - s * 0.45, cy + s * 0.18, cx - s * 0.95, cy + s * 0.45);
    d.ellipse(cx - s * 1.02, cy + s * 0.48, s * 0.16, s * 0.09, 0.5);
    d.star(cx + s * 0.05, cy - s * 0.05, s * 0.18);
  }

  // --- machines & vehicles ---

  void _machine(_Draw d, String kind) {
    final cx = d.w / 2, cy = d.h * 0.54, u = d.u;
    final ground = cy + u * 0.34;
    switch (kind) {
      case 'car':
      case 'bus':
        final tall = kind == 'bus';
        d.path([
          (cx - u * 0.42, ground - u * 0.06),
          (cx - u * 0.42, cy - u * (tall ? 0.3 : 0.02)),
          if (!tall) (cx - u * 0.2, cy - u * 0.04),
          if (!tall) (cx - u * 0.12, cy - u * 0.26),
          if (tall) (cx - u * 0.36, cy - u * 0.36),
          (cx + u * (tall ? 0.36 : 0.16), cy - u * (tall ? 0.36 : 0.26)),
          if (!tall) (cx + u * 0.26, cy - u * 0.04),
          (cx + u * 0.42, cy - u * (tall ? 0.3 : 0.0)),
          (cx + u * 0.42, ground - u * 0.06),
        ], close: true);
        if (tall) {
          for (var i = 0; i < 4; i++) {
            d.rect(cx - u * 0.34 + i * u * 0.185, cy - u * 0.3, u * 0.14,
                u * 0.16, u * 0.02);
          }
          d.line(cx - u * 0.42, cy + u * 0.02, cx + u * 0.42, cy + u * 0.02);
        } else {
          d.path([
            (cx - u * 0.08, cy - u * 0.22),
            (cx - u * 0.01, cy - u * 0.22),
            (cx - u * 0.01, cy - u * 0.06),
            (cx - u * 0.14, cy - u * 0.06),
          ], close: true);
          d.path([
            (cx + u * 0.03, cy - u * 0.22),
            (cx + u * 0.13, cy - u * 0.22),
            (cx + u * 0.2, cy - u * 0.06),
            (cx + u * 0.03, cy - u * 0.06),
          ], close: true);
          d.circle(cx + u * 0.38, cy + u * 0.08, u * 0.035);
          d.line(cx + u * 0.02, cy + u * 0.06, cx + u * 0.09, cy + u * 0.06);
        }
        d.wheel(cx - u * 0.26, ground - u * 0.04, u * 0.095);
        d.wheel(cx + u * 0.26, ground - u * 0.04, u * 0.095);
        d.road(ground + u * 0.07);
      case 'truck':
        d.rect(cx - u * 0.44, cy - u * 0.34, u * 0.52, u * 0.52, u * 0.02);
        d.star(cx - u * 0.18, cy - u * 0.08, u * 0.13);
        d.path([
          (cx + u * 0.1, ground - u * 0.08),
          (cx + u * 0.1, cy - u * 0.2),
          (cx + u * 0.28, cy - u * 0.2),
          (cx + u * 0.44, cy + u * 0.02),
          (cx + u * 0.44, ground - u * 0.08),
        ], close: true);
        d.path([
          (cx + u * 0.15, cy - u * 0.15),
          (cx + u * 0.26, cy - u * 0.15),
          (cx + u * 0.36, cy - u * 0.01),
          (cx + u * 0.15, cy - u * 0.01),
        ], close: true);
        d.wheel(cx - u * 0.28, ground - u * 0.04, u * 0.095);
        d.wheel(cx + u * 0.28, ground - u * 0.04, u * 0.095);
        d.road(ground + u * 0.07);
      case 'train':
        d.rect(cx - u * 0.42, cy - u * 0.08, u * 0.5, u * 0.26, u * 0.1);
        d.rect(cx + u * 0.08, cy - u * 0.34, u * 0.3, u * 0.52, u * 0.02);
        d.rect(cx + u * 0.15, cy - u * 0.27, u * 0.16, u * 0.16, u * 0.02);
        d.path([
          (cx - u * 0.34, cy - u * 0.08),
          (cx - u * 0.36, cy - u * 0.3),
          (cx - u * 0.24, cy - u * 0.3),
          (cx - u * 0.22, cy - u * 0.08),
        ], close: true);
        d.circle(cx - u * 0.3, cy - u * 0.42, u * 0.07);
        d.circle(cx - u * 0.2, cy - u * 0.54, u * 0.09);
        d.circle(cx - u * 0.42, cy + u * 0.05, u * 0.045);
        d.poly([
          (cx - u * 0.44, ground - u * 0.02),
          (cx - u * 0.3, cy + u * 0.18),
          (cx - u * 0.3, ground - u * 0.02),
        ]);
        d.wheel(cx - u * 0.22, ground - u * 0.05, u * 0.1);
        d.wheel(cx + u * 0.02, ground - u * 0.05, u * 0.1);
        d.wheel(cx + u * 0.24, ground - u * 0.07, u * 0.12);
        d.road(ground + u * 0.07);
      case 'robot':
        d.line(cx, cy - u * 0.42, cx, cy - u * 0.54);
        d.circle(cx, cy - u * 0.58, u * 0.045);
        d.rect(cx - u * 0.2, cy - u * 0.42, u * 0.4, u * 0.32, u * 0.07);
        d.circle(cx - u * 0.09, cy - u * 0.28, u * 0.05);
        d.circle(cx + u * 0.09, cy - u * 0.28, u * 0.05);
        d.rect(cx - u * 0.1, cy - u * 0.17, u * 0.2, u * 0.05, u * 0.02);
        d.rect(cx - u * 0.24, cy - u * 0.06, u * 0.48, u * 0.36, u * 0.05);
        d.heart(cx, cy + u * 0.06, u * 0.09);
        for (var i = 0; i < 3; i++) {
          d.circle(cx - u * 0.12 + i * u * 0.12, cy + u * 0.21, u * 0.035);
        }
        for (final s in [-1, 1]) {
          d.path([
            (cx + s * u * 0.24, cy),
            (cx + s * u * 0.38, cy + u * 0.12),
            (cx + s * u * 0.36, cy + u * 0.28),
          ]);
          d.circle(cx + s * u * 0.36, cy + u * 0.32, u * 0.055);
          d.rect(cx + s * u * 0.16 - u * 0.06, cy + u * 0.3, u * 0.12, u * 0.16,
              u * 0.02);
          d.ellipse(cx + s * u * 0.16, cy + u * 0.5, u * 0.1, u * 0.045);
        }
      case 'plane':
        d.ellipse(cx, cy, u * 0.46, u * 0.15, -0.08);
        d.poly([
          (cx - u * 0.05, cy + u * 0.05),
          (cx - u * 0.28, cy + u * 0.34),
          (cx + u * 0.08, cy + u * 0.3),
          (cx + u * 0.14, cy + u * 0.08),
        ]);
        d.poly([
          (cx - u * 0.4, cy - u * 0.06),
          (cx - u * 0.48, cy - u * 0.34),
          (cx - u * 0.28, cy - u * 0.3),
          (cx - u * 0.24, cy - u * 0.08),
        ]);
        for (var i = 0; i < 5; i++) {
          d.circle(cx - u * 0.22 + i * u * 0.13, cy - u * 0.045, u * 0.04);
        }
        d.arc(cx + u * 0.34, cy - u * 0.02, u * 0.09, -0.4 * pi, 0.8 * pi);
        d.star(cx - u * 0.38, cy - u * 0.2, u * 0.05);
      case 'helicopter':
        d.ellipse(cx - u * 0.05, cy, u * 0.3, u * 0.24);
        d.arc(cx + u * 0.08, cy - u * 0.02, u * 0.17, -0.45 * pi, 0.9 * pi);
        d.path([
          (cx - u * 0.3, cy - u * 0.08),
          (cx - u * 0.52, cy - u * 0.2),
          (cx - u * 0.52, cy - u * 0.02),
          (cx - u * 0.3, cy + u * 0.06),
        ], close: true);
        d.ellipse(cx - u * 0.52, cy - u * 0.11, u * 0.035, u * 0.13);
        d.line(cx - u * 0.05, cy - u * 0.24, cx - u * 0.05, cy - u * 0.36);
        d.line(cx - u * 0.48, cy - u * 0.38, cx + u * 0.38, cy - u * 0.38);
        d.line(cx - u * 0.2, cy + u * 0.22, cx - u * 0.24, cy + u * 0.36);
        d.line(cx + u * 0.12, cy + u * 0.22, cx + u * 0.16, cy + u * 0.36);
        d.line(cx - u * 0.34, cy + u * 0.38, cx + u * 0.26, cy + u * 0.38);
        d.circle(cx - u * 0.14, cy + u * 0.02, u * 0.045);
      case 'excavator':
        d.rect(cx - u * 0.4, ground - u * 0.14, u * 0.52, u * 0.15, u * 0.07);
        for (var i = 0; i < 4; i++) {
          d.circle(cx - u * 0.3 + i * u * 0.13, ground - u * 0.065, u * 0.045);
        }
        d.rect(cx - u * 0.36, cy - u * 0.12, u * 0.4, u * 0.2, u * 0.03);
        d.rect(cx - u * 0.3, cy - u * 0.4, u * 0.24, u * 0.28, u * 0.03);
        d.rect(cx - u * 0.25, cy - u * 0.35, u * 0.14, u * 0.15, u * 0.02);
        d.path([
          (cx + u * 0.02, cy - u * 0.1),
          (cx + u * 0.3, cy - u * 0.42),
          (cx + u * 0.48, cy - u * 0.1),
        ]);
        d.path([
          (cx + u * 0.08, cy - u * 0.02),
          (cx + u * 0.32, cy - u * 0.3),
          (cx + u * 0.44, cy - u * 0.04),
        ]);
        d.path([
          (cx + u * 0.4, cy - u * 0.08),
          (cx + u * 0.56, cy + u * 0.04),
          (cx + u * 0.44, cy + u * 0.16),
          (cx + u * 0.36, cy + u * 0.04),
        ], close: true);
        d.road(ground + u * 0.05);
      case 'tractor':
        d.rect(cx - u * 0.34, cy - u * 0.38, u * 0.3, u * 0.34, u * 0.03);
        d.rect(cx - u * 0.28, cy - u * 0.32, u * 0.18, u * 0.18, u * 0.02);
        d.path([
          (cx - u * 0.04, cy - u * 0.04),
          (cx + u * 0.34, cy - u * 0.04),
          (cx + u * 0.38, cy + u * 0.16),
          (cx - u * 0.04, cy + u * 0.16),
        ], close: true);
        d.line(cx + u * 0.26, cy - u * 0.04, cx + u * 0.26, cy - u * 0.26);
        d.circle(cx + u * 0.26, cy - u * 0.32, u * 0.05);
        d.wheel(cx - u * 0.2, ground - u * 0.1, u * 0.16);
        d.wheel(cx + u * 0.3, ground - u * 0.04, u * 0.09);
        d.road(ground + u * 0.07);
      case 'bicycle':
        d.wheel(cx - u * 0.3, ground - u * 0.14, u * 0.15);
        d.wheel(cx + u * 0.3, ground - u * 0.14, u * 0.15);
        d.path([
          (cx - u * 0.3, ground - u * 0.14),
          (cx - u * 0.12, cy - u * 0.18),
          (cx + u * 0.16, cy - u * 0.16),
          (cx + u * 0.3, ground - u * 0.14),
        ]);
        d.path([
          (cx - u * 0.12, cy - u * 0.18),
          (cx - u * 0.02, ground - u * 0.16),
          (cx + u * 0.16, cy - u * 0.16),
        ]);
        d.line(cx - u * 0.2, cy - u * 0.24, cx - u * 0.04, cy - u * 0.24);
        d.line(cx + u * 0.16, cy - u * 0.16, cx + u * 0.2, cy - u * 0.28);
        d.arc(cx + u * 0.24, cy - u * 0.3, u * 0.07, pi * 0.9, pi * 0.9);
        d.circle(cx - u * 0.02, ground - u * 0.16, u * 0.05);
        d.basket(cx + u * 0.34, cy - u * 0.12, u * 0.09);
        d.road(ground + u * 0.03);
      default: // boat
        d.path([
          (cx - u * 0.4, cy + u * 0.14),
          (cx + u * 0.4, cy + u * 0.14),
          (cx + u * 0.28, cy + u * 0.36),
          (cx - u * 0.28, cy + u * 0.36),
        ], close: true);
        d.line(cx - u * 0.36, cy + u * 0.22, cx + u * 0.36, cy + u * 0.22);
        d.line(cx, cy + u * 0.14, cx, cy - u * 0.46);
        d.poly([
          (cx + u * 0.04, cy - u * 0.44),
          (cx + u * 0.04, cy + u * 0.08),
          (cx + u * 0.34, cy + u * 0.08),
        ]);
        d.poly([
          (cx - u * 0.04, cy - u * 0.36),
          (cx - u * 0.04, cy + u * 0.08),
          (cx - u * 0.28, cy + u * 0.08),
        ]);
        d.poly([
          (cx, cy - u * 0.46),
          (cx + u * 0.14, cy - u * 0.41),
          (cx, cy - u * 0.36),
        ]);
        d.circle(cx - u * 0.16, cy + u * 0.29, u * 0.04);
        d.circle(cx + u * 0.16, cy + u * 0.29, u * 0.04);
        d.waves(cy + u * 0.48);
    }
  }

  // --- fruits & food ---

  void _food(_Draw d, String kind) {
    final cx = d.w / 2, cy = d.h * 0.52, u = d.u;
    switch (kind) {
      case 'banana':
        for (var i = -1; i <= 1; i++) {
          d.path([
            (cx + i * u * 0.1, cy - u * 0.34),
            (cx + i * u * 0.16 - u * 0.2, cy + u * 0.1),
            (cx + i * u * 0.1 - u * 0.05, cy + u * 0.4),
            (cx + i * u * 0.1 + u * 0.12, cy + u * 0.38),
            (cx + i * u * 0.16 + u * 0.02, cy + u * 0.05),
            (cx + i * u * 0.1 + u * 0.07, cy - u * 0.3),
          ], close: true);
        }
        d.rect(cx - u * 0.05, cy - u * 0.44, u * 0.1, u * 0.12, u * 0.03);
      case 'iceCream':
        d.poly([
          (cx - u * 0.2, cy + u * 0.02),
          (cx + u * 0.2, cy + u * 0.02),
          (cx, cy + u * 0.48),
        ]);
        for (var i = 0; i < 3; i++) {
          d.line(cx - u * 0.15 + i * u * 0.05, cy + u * 0.08 + i * u * 0.11,
              cx + u * 0.05 + i * u * 0.02, cy + u * 0.2 + i * u * 0.1);
          d.line(cx + u * 0.15 - i * u * 0.05, cy + u * 0.08 + i * u * 0.11,
              cx - u * 0.05 - i * u * 0.02, cy + u * 0.2 + i * u * 0.1);
        }
        d.circle(cx - u * 0.14, cy - u * 0.08, u * 0.15);
        d.circle(cx + u * 0.14, cy - u * 0.08, u * 0.15);
        d.circle(cx, cy - u * 0.24, u * 0.17);
        d.circle(cx, cy - u * 0.45, u * 0.07);
        d.path([(cx, cy - u * 0.5), (cx + u * 0.08, cy - u * 0.58)]);
        d.face(cx, cy - u * 0.22, u * 0.1);
      case 'cupcake':
        d.path([
          (cx - u * 0.24, cy + u * 0.05),
          (cx + u * 0.24, cy + u * 0.05),
          (cx + u * 0.17, cy + u * 0.42),
          (cx - u * 0.17, cy + u * 0.42),
        ], close: true);
        for (var i = -2; i <= 2; i++) {
          d.line(cx + i * u * 0.09, cy + u * 0.07, cx + i * u * 0.07,
              cy + u * 0.4);
        }
        d.arc(cx, cy + u * 0.06, u * 0.27, pi, pi);
        d.arc(cx, cy - u * 0.1, u * 0.19, pi, pi);
        d.arc(cx, cy - u * 0.24, u * 0.11, pi, pi);
        d.circle(cx, cy - u * 0.4, u * 0.065);
        for (var i = 0; i < 7; i++) {
          d.sparkle(cx + (d.r.nextDouble() - 0.5) * u * 0.4,
              cy - u * 0.05 - d.r.nextDouble() * u * 0.22, u * 0.028);
        }
      case 'pizza':
        d.poly([
          (cx - u * 0.38, cy - u * 0.3),
          (cx + u * 0.38, cy - u * 0.3),
          (cx, cy + u * 0.46),
        ]);
        d.arc(cx, cy - u * 0.3, u * 0.38, pi, pi);
        d.path([
          (cx - u * 0.33, cy - u * 0.18),
          (cx + u * 0.33, cy - u * 0.18),
        ]);
        for (final (ox, oy) in [
          (-0.16, -0.02),
          (0.14, 0.02),
          (0.0, 0.22),
          (-0.05, -0.12)
        ]) {
          d.circle(cx + ox * u, cy + oy * u, u * 0.07);
        }
        d.leaf(cx + u * 0.2, cy + u * 0.18, u * 0.06);
        d.leaf(cx - u * 0.22, cy + u * 0.12, u * 0.05);
      case 'watermelon':
        d.arc(cx, cy - u * 0.05, u * 0.42, 0, pi);
        d.line(cx - u * 0.42, cy - u * 0.05, cx + u * 0.42, cy - u * 0.05);
        d.arc(cx, cy - u * 0.05, u * 0.34, 0, pi);
        for (var i = 0; i < 9; i++) {
          final sx = cx + (d.r.nextDouble() - 0.5) * u * 0.56;
          final sy = cy + u * 0.04 + d.r.nextDouble() * u * 0.22;
          d.ellipse(sx, sy, u * 0.02, u * 0.032);
        }
        d.leaf(cx + u * 0.1, cy - u * 0.16, u * 0.07);
      case 'cake':
        d.rect(cx - u * 0.36, cy + u * 0.08, u * 0.72, u * 0.3, u * 0.03);
        d.rect(cx - u * 0.27, cy - u * 0.18, u * 0.54, u * 0.26, u * 0.03);
        for (var i = 0; i < 5; i++) {
          d.arc(cx - u * 0.29 + i * u * 0.145, cy + u * 0.1, u * 0.07, 0, pi);
        }
        for (var i = -1; i <= 1; i++) {
          final kx = cx + i * u * 0.16;
          d.rect(kx - u * 0.03, cy - u * 0.38, u * 0.06, u * 0.2, u * 0.015);
          d.ellipse(kx, cy - u * 0.45, u * 0.035, u * 0.06);
        }
        for (var i = 0; i < 6; i++) {
          d.circle(cx - u * 0.3 + i * u * 0.12, cy + u * 0.26, u * 0.032);
        }
        d.line(cx - u * 0.44, cy + u * 0.42, cx + u * 0.44, cy + u * 0.42);
      case 'burger':
        d.arc(cx, cy - u * 0.08, u * 0.38, pi, pi);
        d.line(cx - u * 0.38, cy - u * 0.08, cx + u * 0.38, cy - u * 0.08);
        for (var i = 0; i < 7; i++) {
          d.ellipse(
              cx - u * 0.27 + i * u * 0.09,
              cy - u * 0.24 - (i.isEven ? u * 0.05 : 0),
              u * 0.025,
              u * 0.04,
              0.5);
        }
        d.wavyBand(cx, cy + u * 0.02, u * 0.4);
        d.rect(cx - u * 0.37, cy + u * 0.1, u * 0.74, u * 0.11, u * 0.05);
        d.path([
          (cx - u * 0.38, cy + u * 0.24),
          (cx + u * 0.38, cy + u * 0.24),
          (cx + u * 0.32, cy + u * 0.4),
          (cx - u * 0.32, cy + u * 0.4),
        ], close: true);
        d.face(cx, cy - u * 0.2, u * 0.13);
      case 'grapes':
        d.path([(cx, cy - u * 0.3), (cx + u * 0.04, cy - u * 0.46)]);
        d.leaf(cx + u * 0.16, cy - u * 0.42, u * 0.11);
        final rows = [3, 4, 3, 2, 1];
        for (var row = 0; row < rows.length; row++) {
          final count = rows[row];
          for (var i = 0; i < count; i++) {
            d.circle(cx + (i - (count - 1) / 2) * u * 0.17,
                cy - u * 0.2 + row * u * 0.155, u * 0.095);
          }
        }
      case 'donut':
        d.circle(cx, cy, u * 0.38);
        d.circle(cx, cy, u * 0.15);
        d.path([
          for (var i = 0; i <= 12; i++)
            (
              cx + cos(i * pi / 6) * u * (0.3 + (i.isEven ? 0.045 : -0.01)),
              cy + sin(i * pi / 6) * u * (0.3 + (i.isEven ? 0.045 : -0.01)),
            ),
        ], close: true);
        for (var i = 0; i < 12; i++) {
          final a = d.r.nextDouble() * 2 * pi;
          final rr = u * (0.2 + d.r.nextDouble() * 0.13);
          d.line(cx + cos(a) * rr, cy + sin(a) * rr,
              cx + cos(a) * rr + u * 0.045, cy + sin(a) * rr + u * 0.02);
        }
        d.face(cx, cy - u * 0.26, u * 0.09);
      case 'pineapple':
        d.ellipse(cx, cy + u * 0.12, u * 0.27, u * 0.36);
        for (var i = -2; i <= 2; i++) {
          d.path([
            (cx + i * u * 0.11 - u * 0.1, cy - u * 0.14),
            (cx + i * u * 0.11 + u * 0.12, cy + u * 0.4),
          ]);
          d.path([
            (cx + i * u * 0.11 + u * 0.1, cy - u * 0.14),
            (cx + i * u * 0.11 - u * 0.12, cy + u * 0.4),
          ]);
        }
        for (var i = -2; i <= 2; i++) {
          d.path([
            (cx, cy - u * 0.22),
            (cx + i * u * 0.11, cy - u * 0.5),
            (cx + i * u * 0.05, cy - u * 0.24),
          ], close: true);
        }
        d.face(cx, cy + u * 0.08, u * 0.13);
      default: // fruit (apple / strawberry)
        d.path([
          (cx, cy - u * 0.18),
          (cx - u * 0.3, cy - u * 0.34),
          (cx - u * 0.42, cy + u * 0.05),
          (cx - u * 0.2, cy + u * 0.42),
          (cx, cy + u * 0.36),
          (cx + u * 0.2, cy + u * 0.42),
          (cx + u * 0.42, cy + u * 0.05),
          (cx + u * 0.3, cy - u * 0.34),
        ], close: true);
        d.path([(cx, cy - u * 0.2), (cx + u * 0.05, cy - u * 0.42)]);
        d.leaf(cx + u * 0.18, cy - u * 0.4, u * 0.12);
        d.face(cx, cy + u * 0.02, u * 0.17);
        d.arc(cx - u * 0.24, cy - u * 0.05, u * 0.1, pi * 0.6, pi * 0.7);
    }
  }

  // --- sea life ---

  void _sea(_Draw d, String kind) {
    final cx = d.w / 2, cy = d.h * 0.52, u = d.u;
    switch (kind) {
      case 'whale':
        d.path([
          (cx - u * 0.44, cy + u * 0.05),
          (cx - u * 0.3, cy - u * 0.24),
          (cx + u * 0.18, cy - u * 0.28),
          (cx + u * 0.42, cy - u * 0.05),
          (cx + u * 0.3, cy + u * 0.22),
          (cx - u * 0.2, cy + u * 0.28),
        ], close: true);
        d.poly([
          (cx - u * 0.42, cy),
          (cx - u * 0.62, cy - u * 0.26),
          (cx - u * 0.56, cy + u * 0.02),
          (cx - u * 0.64, cy + u * 0.24),
        ]);
        d.ellipse(cx + u * 0.05, cy + u * 0.3, u * 0.16, u * 0.07, 0.4);
        d.circle(cx + u * 0.3, cy - u * 0.05, u * 0.04);
        d.arc(cx + u * 0.32, cy + u * 0.02, u * 0.09, 0.1 * pi, 0.7 * pi);
        for (var i = 0; i < 3; i++) {
          d.arc(cx - u * 0.05, cy - u * 0.3, u * (0.08 + i * 0.07), pi * 1.15,
              pi * 0.7);
        }
        d.path([
          (cx - u * 0.25, cy + u * 0.2),
          (cx + u * 0.1, cy + u * 0.26),
          (cx + u * 0.34, cy + u * 0.12),
        ]);
      case 'octopus':
        d.arc(cx, cy - u * 0.02, u * 0.32, pi, pi);
        d.path([
          (cx - u * 0.32, cy - u * 0.02),
          (cx - u * 0.34, cy + u * 0.14),
          (cx + u * 0.34, cy + u * 0.14),
          (cx + u * 0.32, cy - u * 0.02),
        ]);
        for (var i = 0; i < 4; i++) {
          final tx = cx - u * 0.27 + i * u * 0.18;
          d.path([
            (tx, cy + u * 0.14),
            (tx - u * 0.05, cy + u * 0.34),
            (tx + u * 0.04, cy + u * 0.46),
          ]);
          d.path([
            (tx + u * 0.1, cy + u * 0.14),
            (tx + u * 0.06, cy + u * 0.34),
            (tx + u * 0.13, cy + u * 0.44),
          ]);
          d.circle(tx + u * 0.05, cy + u * 0.3, u * 0.028);
        }
        d.face(cx, cy - u * 0.14, u * 0.17);
        d.circle(cx - u * 0.16, cy - u * 0.28, u * 0.045);
        d.circle(cx + u * 0.18, cy - u * 0.24, u * 0.04);
        d.bow(cx + u * 0.24, cy - u * 0.32, u * 0.06);
      case 'turtle':
        d.arc(cx - u * 0.05, cy + u * 0.12, u * 0.38, pi, pi);
        d.line(cx - u * 0.43, cy + u * 0.12, cx + u * 0.33, cy + u * 0.12);
        d.circle(cx - u * 0.05, cy - u * 0.08, u * 0.13);
        for (var i = 0; i < 5; i++) {
          final a = pi + i * pi / 4;
          d.line(
              cx - u * 0.05 + cos(a) * u * 0.13,
              cy - u * 0.08 + sin(a) * u * 0.13,
              cx - u * 0.05 + cos(a) * u * 0.34,
              cy + u * 0.12 + sin(a) * u * 0.34);
        }
        d.circle(cx + u * 0.46, cy - u * 0.02, u * 0.14);
        d.circle(cx + u * 0.5, cy - u * 0.06, u * 0.035);
        d.arc(cx + u * 0.47, cy + u * 0.02, u * 0.06, 0.1 * pi, 0.7 * pi);
        d.ellipse(cx - u * 0.28, cy + u * 0.24, u * 0.14, u * 0.07, 0.4);
        d.ellipse(cx + u * 0.22, cy + u * 0.24, u * 0.14, u * 0.07, -0.4);
      case 'crab':
        d.ellipse(cx, cy + u * 0.08, u * 0.34, u * 0.24);
        for (final s in [-1, 1]) {
          d.line(cx + s * u * 0.12, cy - u * 0.12, cx + s * u * 0.14,
              cy - u * 0.3);
          d.circle(cx + s * u * 0.14, cy - u * 0.36, u * 0.07);
          d.circle(cx + s * u * 0.14, cy - u * 0.36, u * 0.028);
          // Claw: big circle with a notch.
          d.circle(cx + s * u * 0.48, cy - u * 0.18, u * 0.16);
          d.poly([
            (cx + s * u * 0.48, cy - u * 0.18),
            (cx + s * u * 0.64, cy - u * 0.3),
            (cx + s * u * 0.6, cy - u * 0.12),
          ]);
          d.path([
            (cx + s * u * 0.3, cy - u * 0.05),
            (cx + s * u * 0.44, cy - u * 0.12),
          ]);
          for (var i = 0; i < 3; i++) {
            d.path([
              (cx + s * u * 0.3, cy + u * (0.12 + i * 0.08)),
              (cx + s * u * 0.5, cy + u * (0.16 + i * 0.1)),
              (cx + s * u * 0.56, cy + u * (0.3 + i * 0.1)),
            ]);
          }
        }
        d.arc(cx, cy + u * 0.04, u * 0.12, 0.15 * pi, 0.7 * pi);
        d.circle(cx - u * 0.2, cy + u * 0.08, u * 0.045);
        d.circle(cx + u * 0.2, cy + u * 0.08, u * 0.045);
      case 'seahorse':
        d.path([
          (cx + u * 0.05, cy - u * 0.42),
          (cx + u * 0.3, cy - u * 0.36),
          (cx + u * 0.34, cy - u * 0.26),
          (cx + u * 0.14, cy - u * 0.2),
          (cx + u * 0.2, cy + u * 0.05),
          (cx + u * 0.12, cy + u * 0.3),
          (cx - u * 0.12, cy + u * 0.42),
          (cx - u * 0.24, cy + u * 0.3),
          (cx - u * 0.1, cy + u * 0.22),
          (cx - u * 0.02, cy + u * 0.3),
          (cx - u * 0.14, cy + u * 0.1),
          (cx - u * 0.16, cy - u * 0.2),
          (cx - u * 0.05, cy - u * 0.4),
        ], close: true);
        d.circle(cx + u * 0.08, cy - u * 0.32, u * 0.04);
        for (var i = 0; i < 4; i++) {
          d.arc(cx + u * 0.02, cy - u * 0.08 + i * u * 0.13, u * 0.15,
              -0.35 * pi, 0.7 * pi);
        }
        d.ellipse(cx - u * 0.24, cy - u * 0.05, u * 0.1, u * 0.17, 0.4);
        for (var i = 0; i < 3; i++) {
          d.poly([
            (cx - u * 0.08 + i * u * 0.02, cy - u * 0.44),
            (cx - u * 0.02 + i * u * 0.05, cy - u * 0.56),
            (cx + u * 0.04 + i * u * 0.02, cy - u * 0.42),
          ]);
        }
      case 'starfish':
        d.star(cx, cy, u * 0.42, inner: 0.62, round: true);
        d.face(cx, cy - u * 0.03, u * 0.15);
        for (var i = 0; i < 5; i++) {
          final a = -pi / 2 + i * 2 * pi / 5;
          d.circle(cx + cos(a) * u * 0.3, cy + sin(a) * u * 0.3, u * 0.035);
        }
      case 'jellyfish':
        d.arc(cx, cy - u * 0.05, u * 0.34, pi, pi);
        d.wavyBand(cx, cy - u * 0.05, u * 0.34);
        d.arc(cx, cy - u * 0.05, u * 0.24, pi, pi);
        for (var i = 0; i < 5; i++) {
          final tx = cx - u * 0.26 + i * u * 0.13;
          d.path([
            (tx, cy + u * 0.02),
            (tx + u * 0.05, cy + u * 0.2),
            (tx - u * 0.04, cy + u * 0.38),
            (tx + u * 0.03, cy + u * 0.5),
          ]);
        }
        d.face(cx, cy - u * 0.18, u * 0.15);
        d.bow(cx + u * 0.22, cy - u * 0.34, u * 0.06);
      case 'shell':
        d.path([
          (cx, cy + u * 0.36),
          (cx - u * 0.4, cy + u * 0.05),
          (cx - u * 0.34, cy - u * 0.3),
          (cx, cy - u * 0.42),
          (cx + u * 0.34, cy - u * 0.3),
          (cx + u * 0.4, cy + u * 0.05),
        ], close: true);
        for (var i = -2; i <= 2; i++) {
          d.path([
            (cx, cy + u * 0.36),
            (cx + i * u * 0.16, cy - u * (0.36 - i.abs() * 0.05)),
          ]);
        }
        d.arc(cx, cy + u * 0.36, u * 0.3, pi * 1.15, pi * 0.7);
        d.arc(cx, cy + u * 0.36, u * 0.18, pi * 1.15, pi * 0.7);
        d.pearl(cx, cy + u * 0.44, u * 0.07);
      default: // fish
        d.path([
          (cx - u * 0.28, cy),
          (cx - u * 0.02, cy - u * 0.3),
          (cx + u * 0.34, cy - u * 0.18),
          (cx + u * 0.42, cy),
          (cx + u * 0.34, cy + u * 0.18),
          (cx - u * 0.02, cy + u * 0.3),
        ], close: true);
        d.poly([
          (cx - u * 0.28, cy),
          (cx - u * 0.56, cy - u * 0.26),
          (cx - u * 0.5, cy),
          (cx - u * 0.56, cy + u * 0.26),
        ]);
        d.poly([
          (cx - u * 0.05, cy - u * 0.28),
          (cx + u * 0.1, cy - u * 0.44),
          (cx + u * 0.2, cy - u * 0.24),
        ]);
        d.ellipse(cx + u * 0.02, cy + u * 0.1, u * 0.14, u * 0.08, 0.5);
        d.circle(cx + u * 0.28, cy - u * 0.07, u * 0.045);
        d.arc(cx + u * 0.36, cy + u * 0.05, u * 0.06, 0.2 * pi, 0.6 * pi);
        for (var i = 0; i < 3; i++) {
          d.arc(
              cx - u * 0.12 + i * u * 0.13, cy, u * 0.17, -0.4 * pi, 0.8 * pi);
        }
        d.arc(cx + u * 0.18, cy, u * 0.2, -0.42 * pi, 0.84 * pi);
    }
  }

  // --- space ---

  void _space(_Draw d, String kind) {
    final cx = d.w / 2, cy = d.h * 0.52, u = d.u;
    switch (kind) {
      case 'planet':
        d.ellipse(cx, cy, u * 0.52, u * 0.15, -0.18);
        d.circle(cx, cy, u * 0.3);
        d.ellipse(cx, cy, u * 0.52, u * 0.15, -0.18, true);
        d.circle(cx - u * 0.13, cy - u * 0.1, u * 0.07);
        d.circle(cx + u * 0.14, cy + u * 0.12, u * 0.055);
        d.circle(cx + u * 0.05, cy - u * 0.18, u * 0.04);
        d.face(cx, cy + u * 0.02, u * 0.14);
      case 'astronaut':
        d.rect(cx - u * 0.3, cy - u * 0.18, u * 0.6, u * 0.44, u * 0.08);
        d.circle(cx, cy - u * 0.26, u * 0.24);
        d.circle(cx, cy - u * 0.26, u * 0.17);
        d.face(cx, cy - u * 0.24, u * 0.11);
        d.path([
          (cx - u * 0.16, cy - u * 0.02),
          (cx + u * 0.16, cy - u * 0.02),
          (cx + u * 0.14, cy + u * 0.3),
          (cx - u * 0.14, cy + u * 0.3),
        ], close: true);
        d.rect(cx - u * 0.09, cy + u * 0.05, u * 0.18, u * 0.14, u * 0.02);
        d.circle(cx - u * 0.04, cy + u * 0.12, u * 0.028);
        d.circle(cx + u * 0.04, cy + u * 0.12, u * 0.028);
        for (final s in [-1, 1]) {
          d.path([
            (cx + s * u * 0.15, cy + u * 0.02),
            (cx + s * u * 0.34, cy - u * 0.12),
          ]);
          d.circle(cx + s * u * 0.37, cy - u * 0.15, u * 0.06);
          d.path([
            (cx + s * u * 0.08, cy + u * 0.3),
            (cx + s * u * 0.13, cy + u * 0.48),
          ]);
          d.ellipse(cx + s * u * 0.15, cy + u * 0.51, u * 0.09, u * 0.04);
        }
        d.flag(cx + u * 0.34, cy + u * 0.52, u * 0.3);
      case 'ufo':
        d.arc(cx, cy - u * 0.06, u * 0.24, pi, pi);
        d.circle(cx, cy - u * 0.16, u * 0.1);
        d.circle(cx - u * 0.035, cy - u * 0.18, u * 0.028);
        d.circle(cx + u * 0.035, cy - u * 0.18, u * 0.028);
        d.ellipse(cx, cy + u * 0.02, u * 0.46, u * 0.15);
        for (var i = 0; i < 5; i++) {
          d.circle(cx - u * 0.32 + i * u * 0.16, cy + u * 0.05, u * 0.04);
        }
        d.path([
          (cx - u * 0.2, cy + u * 0.14),
          (cx - u * 0.34, cy + u * 0.48),
          (cx + u * 0.34, cy + u * 0.48),
          (cx + u * 0.2, cy + u * 0.14),
        ]);
        d.star(cx, cy + u * 0.34, u * 0.08);
      case 'moonStar':
        d.path([
          (cx + u * 0.28, cy - u * 0.4),
          (cx - u * 0.3, cy - u * 0.32),
          (cx - u * 0.42, cy + u * 0.08),
          (cx - u * 0.18, cy + u * 0.4),
          (cx + u * 0.3, cy + u * 0.42),
          (cx - u * 0.02, cy + u * 0.18),
          (cx - u * 0.1, cy - u * 0.12),
        ], close: true);
        d.circle(cx - u * 0.2, cy + u * 0.12, u * 0.06);
        d.circle(cx - u * 0.12, cy - u * 0.22, u * 0.045);
        d.arc(cx - u * 0.16, cy - u * 0.02, u * 0.05, 0.1 * pi, 0.8 * pi);
        d.star(cx + u * 0.32, cy - u * 0.18, u * 0.17);
        d.face(cx + u * 0.32, cy - u * 0.18, u * 0.07);
        d.star(cx + u * 0.18, cy + u * 0.3, u * 0.09);
      case 'comet':
        for (var i = 0; i < 4; i++) {
          d.path([
            (cx + u * 0.18, cy - u * 0.18 + i * u * 0.1),
            (cx - u * 0.48, cy - u * 0.34 + i * u * 0.17),
          ]);
        }
        d.circle(cx + u * 0.24, cy, u * 0.24);
        d.circle(cx + u * 0.15, cy - u * 0.09, u * 0.06);
        d.circle(cx + u * 0.33, cy + u * 0.1, u * 0.05);
        d.face(cx + u * 0.26, cy + u * 0.02, u * 0.11);
      case 'alien':
        d.path([
          (cx - u * 0.26, cy - u * 0.34),
          (cx + u * 0.26, cy - u * 0.34),
          (cx + u * 0.2, cy - u * 0.02),
          (cx, cy + u * 0.12),
          (cx - u * 0.2, cy - u * 0.02),
        ], close: true);
        d.ellipse(cx - u * 0.12, cy - u * 0.16, u * 0.075, u * 0.11, 0.4);
        d.ellipse(cx + u * 0.12, cy - u * 0.16, u * 0.075, u * 0.11, -0.4);
        d.arc(cx, cy - u * 0.04, u * 0.07, 0.15 * pi, 0.7 * pi);
        for (final s in [-1, 1]) {
          d.path([
            (cx + s * u * 0.14, cy - u * 0.34),
            (cx + s * u * 0.24, cy - u * 0.52),
          ]);
          d.circle(cx + s * u * 0.26, cy - u * 0.56, u * 0.045);
        }
        d.path([
          (cx - u * 0.13, cy + u * 0.1),
          (cx + u * 0.13, cy + u * 0.1),
          (cx + u * 0.17, cy + u * 0.42),
          (cx - u * 0.17, cy + u * 0.42),
        ], close: true);
        d.star(cx, cy + u * 0.26, u * 0.09);
        for (final s in [-1, 1]) {
          d.path([
            (cx + s * u * 0.14, cy + u * 0.16),
            (cx + s * u * 0.34, cy + u * 0.3),
          ]);
          d.circle(cx + s * u * 0.37, cy + u * 0.32, u * 0.05);
        }
      case 'telescope':
        d.path([
          (cx - u * 0.34, cy + u * 0.06),
          (cx + u * 0.22, cy - u * 0.34),
          (cx + u * 0.34, cy - u * 0.2),
          (cx - u * 0.2, cy + u * 0.2),
        ], close: true);
        d.line(cx + u * 0.16, cy - u * 0.3, cx + u * 0.28, cy - u * 0.16);
        d.line(cx - u * 0.24, cy + u * 0.0, cx - u * 0.12, cy + u * 0.14);
        d.circle(cx, cy + u * 0.14, u * 0.06);
        d.line(cx, cy + u * 0.18, cx - u * 0.26, cy + u * 0.52);
        d.line(cx, cy + u * 0.18, cx + u * 0.26, cy + u * 0.52);
        d.line(cx, cy + u * 0.18, cx, cy + u * 0.52);
        d.star(cx + u * 0.42, cy - u * 0.42, u * 0.11);
        d.circle(cx - u * 0.4, cy - u * 0.36, u * 0.09);
      default: // rocket
        d.path([
          (cx, cy - u * 0.5),
          (cx + u * 0.2, cy - u * 0.22),
          (cx + u * 0.2, cy + u * 0.22),
          (cx - u * 0.2, cy + u * 0.22),
          (cx - u * 0.2, cy - u * 0.22),
        ], close: true);
        d.arc(cx, cy - u * 0.26, u * 0.2, pi * 1.08, pi * 0.84);
        d.circle(cx, cy - u * 0.08, u * 0.11);
        d.circle(cx, cy - u * 0.08, u * 0.075);
        d.star(cx, cy + u * 0.12, u * 0.07);
        for (final s in [-1, 1]) {
          d.path([
            (cx + s * u * 0.2, cy + u * 0.02),
            (cx + s * u * 0.38, cy + u * 0.34),
            (cx + s * u * 0.2, cy + u * 0.34),
          ], close: true);
        }
        d.path([
          (cx - u * 0.11, cy + u * 0.24),
          (cx, cy + u * 0.52),
          (cx + u * 0.11, cy + u * 0.24),
        ], close: true);
        d.path([
          (cx - u * 0.055, cy + u * 0.26),
          (cx, cy + u * 0.42),
          (cx + u * 0.055, cy + u * 0.26),
        ], close: true);
    }
  }
}

/// Small drawing helper: one friendly stroke style, normalised helpers.
class _Draw {
  _Draw(this.canvas, this.size, this.r);

  final Canvas canvas;
  final Size size;
  final Random r;

  double get w => size.width;
  double get h => size.height;
  double get u => min(w, h);

  Paint get _paint => Paint()
    ..color = const Color(0xFF263238)
    ..style = PaintingStyle.stroke
    ..strokeWidth = max(2.5, u * 0.014)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void line(double x1, double y1, double x2, double y2) =>
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), _paint);

  void circle(double cx, double cy, double radius) =>
      canvas.drawCircle(Offset(cx, cy), radius, _paint);

  void ellipse(double cx, double cy, double rx, double ry,
      [double angle = 0, bool front = false]) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angle);
    if (front) {
      // Only the lower arc, so a planet ring passes in front.
      canvas.drawArc(
          Rect.fromLTRB(-rx, -ry, rx, ry), 0.08 * pi, 0.84 * pi, false, _paint);
    } else {
      canvas.drawOval(Rect.fromLTRB(-rx, -ry, rx, ry), _paint);
    }
    canvas.restore();
  }

  void rect(double x, double y, double width, double height, double radius) {
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, width, height), Radius.circular(radius)),
        _paint);
  }

  void arc(double cx, double cy, double radius, double start, double sweep) {
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        start, sweep, false, _paint);
  }

  /// Smooth closed-or-open path through points (quadratic midpoints).
  void path(List<(double, double)> points, {bool close = false}) {
    if (points.length < 2) return;
    final p = Path()..moveTo(points.first.$1, points.first.$2);
    for (var i = 1; i < points.length - 1; i++) {
      final midX = (points[i].$1 + points[i + 1].$1) / 2;
      final midY = (points[i].$2 + points[i + 1].$2) / 2;
      p.quadraticBezierTo(points[i].$1, points[i].$2, midX, midY);
    }
    p.lineTo(points.last.$1, points.last.$2);
    if (close) p.close();
    canvas.drawPath(p, _paint);
  }

  void poly(List<(double, double)> points) => path(points, close: true);

  void face(double cx, double cy, double s) {
    circle(cx - s * 0.42, cy - s * 0.18, s * 0.11);
    circle(cx + s * 0.42, cy - s * 0.18, s * 0.11);
    arc(cx, cy + s * 0.08, s * 0.42, 0.15 * pi, 0.7 * pi);
    circle(cx - s * 0.78, cy + s * 0.22, s * 0.16);
    circle(cx + s * 0.78, cy + s * 0.22, s * 0.16);
  }

  void star(double cx, double cy, double radius,
      {double inner = 0.45, bool round = false}) {
    final points = <(double, double)>[];
    for (var i = 0; i < 10; i++) {
      final a = -pi / 2 + i * pi / 5;
      final rr = i.isEven ? radius : radius * inner;
      points.add((cx + cos(a) * rr, cy + sin(a) * rr));
    }
    if (round) {
      path(points, close: true);
    } else {
      final p = Path()..moveTo(points.first.$1, points.first.$2);
      for (final pt in points.skip(1)) {
        p.lineTo(pt.$1, pt.$2);
      }
      p.close();
      canvas.drawPath(p, _paint);
    }
  }

  void heart(double cx, double cy, double s) {
    path([
      (cx, cy + s * 0.85),
      (cx - s * 1.05, cy - s * 0.05),
      (cx - s * 0.62, cy - s * 0.72),
      (cx, cy - s * 0.28),
      (cx + s * 0.62, cy - s * 0.72),
      (cx + s * 1.05, cy - s * 0.05),
    ], close: true);
  }

  void sparkle(double cx, double cy, double s) {
    path([
      (cx, cy - s),
      (cx + s * 0.22, cy - s * 0.22),
      (cx + s, cy),
      (cx + s * 0.22, cy + s * 0.22),
      (cx, cy + s),
      (cx - s * 0.22, cy + s * 0.22),
      (cx - s, cy),
      (cx - s * 0.22, cy - s * 0.22),
    ], close: true);
  }

  void flower(double cx, double cy, double s) {
    for (var i = 0; i < 5; i++) {
      final a = -pi / 2 + i * 2 * pi / 5;
      circle(cx + cos(a) * s * 0.85, cy + sin(a) * s * 0.85, s * 0.62);
    }
    circle(cx, cy, s * 0.5);
  }

  void leaf(double cx, double cy, double s) {
    path([
      (cx - s, cy + s * 0.5),
      (cx - s * 0.2, cy - s * 0.7),
      (cx + s, cy - s * 0.5),
      (cx + s * 0.2, cy + s * 0.7),
    ], close: true);
    line(cx - s * 0.8, cy + s * 0.4, cx + s * 0.8, cy - s * 0.4);
  }

  void bow(double cx, double cy, double s) {
    ellipse(cx - s * 0.75, cy, s * 0.7, s * 0.45, 0.4);
    ellipse(cx + s * 0.75, cy, s * 0.7, s * 0.45, -0.4);
    circle(cx, cy, s * 0.34);
  }

  void butterfly(double cx, double cy, double s) {
    ellipse(cx - s * 0.8, cy - s * 0.35, s * 0.75, s * 0.5, -0.5);
    ellipse(cx + s * 0.8, cy - s * 0.35, s * 0.75, s * 0.5, 0.5);
    ellipse(cx - s * 0.65, cy + s * 0.45, s * 0.55, s * 0.4, 0.5);
    ellipse(cx + s * 0.65, cy + s * 0.45, s * 0.55, s * 0.4, -0.5);
    ellipse(cx, cy, s * 0.22, s * 0.85);
    line(cx, cy - s * 0.8, cx - s * 0.45, cy - s * 1.25);
    line(cx, cy - s * 0.8, cx + s * 0.45, cy - s * 1.25);
  }

  void sun(double cx, double cy, double radius) {
    circle(cx, cy, radius);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      line(cx + cos(a) * radius * 1.25, cy + sin(a) * radius * 1.25,
          cx + cos(a) * radius * 1.65, cy + sin(a) * radius * 1.65);
    }
    face(cx, cy, radius * 0.62);
  }

  void cloud(double cx, double cy, double s) {
    path([
      (cx - s * 1.3, cy + s * 0.45),
      (cx - s * 1.35, cy - s * 0.1),
      (cx - s * 0.75, cy - s * 0.25),
      (cx - s * 0.45, cy - s * 0.75),
      (cx + s * 0.25, cy - s * 0.8),
      (cx + s * 0.7, cy - s * 0.35),
      (cx + s * 1.3, cy - s * 0.15),
      (cx + s * 1.3, cy + s * 0.45),
    ], close: true);
  }

  void groundLine(double y) {
    line(w * 0.04, y, w * 0.96, y);
    for (var i = 0; i < 9; i++) {
      final gx = w * (0.08 + i * 0.105) + (r.nextDouble() - 0.5) * u * 0.03;
      path([(gx, y), (gx - u * 0.015, y - u * 0.045)]);
      path([(gx + u * 0.02, y), (gx + u * 0.035, y - u * 0.05)]);
    }
  }

  void groundFlowers() {
    final y = h * 0.93;
    for (var i = 0; i < 4; i++) {
      final fx = w * (0.1 + i * 0.27) + (r.nextDouble() - 0.5) * u * 0.06;
      line(fx, y, fx, y - u * 0.07);
      flower(fx, y - u * 0.1, u * 0.032);
    }
  }

  void waves(double y) {
    for (var i = 0; i < 5; i++) {
      arc(w * (0.12 + i * 0.19), y, u * 0.07, pi, pi);
    }
  }

  void wavyBand(double cx, double cy, double halfWidth) {
    final points = <(double, double)>[];
    for (var i = 0; i <= 8; i++) {
      points.add((
        cx - halfWidth + i * halfWidth / 4,
        cy + (i.isEven ? -u * 0.025 : u * 0.025),
      ));
    }
    path(points);
  }

  void hill(double base, double height, double centerFrac) {
    path([
      (w * (centerFrac - 0.55), base),
      (w * centerFrac, base - height),
      (w * (centerFrac + 0.55), base),
    ]);
  }

  void tree(double cx, double base, double height) {
    line(cx - height * 0.05, base, cx - height * 0.03, base - height * 0.45);
    line(cx + height * 0.05, base, cx + height * 0.03, base - height * 0.45);
    circle(cx, base - height * 0.72, height * 0.34);
    circle(cx - height * 0.26, base - height * 0.55, height * 0.23);
    circle(cx + height * 0.26, base - height * 0.55, height * 0.23);
  }

  void branch(double cx, double y, double length) {
    line(cx - length / 2, y, cx + length / 2, y - u * 0.03);
    leaf(cx - length * 0.38, y - u * 0.05, u * 0.04);
    leaf(cx + length * 0.4, y - u * 0.07, u * 0.045);
    flower(cx + length * 0.22, y - u * 0.06, u * 0.035);
  }

  void scarf(double cx, double cy, double halfWidth) {
    path([
      (cx - halfWidth, cy),
      (cx, cy + u * 0.05),
      (cx + halfWidth, cy),
    ]);
    path([
      (cx + halfWidth * 0.55, cy + u * 0.03),
      (cx + halfWidth * 0.62, cy + u * 0.22),
      (cx + halfWidth * 0.85, cy + u * 0.2),
      (cx + halfWidth * 0.8, cy + u * 0.01),
    ], close: true);
  }

  void wheel(double cx, double cy, double radius) {
    circle(cx, cy, radius);
    circle(cx, cy, radius * 0.45);
    for (var i = 0; i < 4; i++) {
      final a = i * pi / 4 + 0.4;
      line(cx + cos(a) * radius * 0.45, cy + sin(a) * radius * 0.45,
          cx + cos(a) * radius * 0.95, cy + sin(a) * radius * 0.95);
    }
  }

  void road(double y) {
    line(w * 0.03, y, w * 0.97, y);
    for (var i = 0; i < 5; i++) {
      line(w * (0.08 + i * 0.2), y + u * 0.035, w * (0.16 + i * 0.2),
          y + u * 0.035);
    }
  }

  void basket(double cx, double cy, double s) {
    path([
      (cx - s, cy - s * 0.6),
      (cx + s, cy - s * 0.6),
      (cx + s * 0.75, cy + s * 0.7),
      (cx - s * 0.75, cy + s * 0.7),
    ], close: true);
    line(cx - s * 0.35, cy - s * 0.6, cx - s * 0.28, cy + s * 0.7);
    line(cx + s * 0.35, cy - s * 0.6, cx + s * 0.28, cy + s * 0.7);
    flower(cx, cy - s * 0.85, s * 0.42);
  }

  void shieldPath(double cx, double cy, double s) {
    path([
      (cx - s, cy - s * 0.85),
      (cx + s, cy - s * 0.85),
      (cx + s, cy + s * 0.1),
      (cx + s * 0.55, cy + s * 0.75),
      (cx, cy + s * 1.05),
      (cx - s * 0.55, cy + s * 0.75),
      (cx - s, cy + s * 0.1),
    ], close: true);
  }

  void pearl(double cx, double cy, double radius) {
    circle(cx, cy, radius);
    arc(cx - radius * 0.25, cy - radius * 0.25, radius * 0.45, pi * 0.8,
        pi * 0.7);
  }

  void flag(double cx, double base, double height) {
    line(cx, base, cx, base - height);
    poly([
      (cx, base - height),
      (cx + height * 0.55, base - height * 0.85),
      (cx, base - height * 0.7),
    ]);
    line(cx - height * 0.22, base, cx + height * 0.22, base);
  }
}
