/// Elite upgrade — colouring stories narrated page by page.
///
/// Each page pairs one narration line with a colourable outline (motif +
/// seed, drawn by the catalogue painter). The English narration lines are
/// the exact text the character voice clips are generated from, so they
/// must not be edited without regenerating the audio.
class StoryPage {
  const StoryPage({
    required this.titleEn,
    required this.narrationEn,
    required this.motif,
    required this.seed,
  });

  final String titleEn;
  final String narrationEn;

  /// Catalogue motif drawn for this page, e.g. 'moonStar', 'rocket'.
  final String motif;
  final int seed;
}

class ColouringStory {
  const ColouringStory({
    required this.id,
    required this.titleEn,
    required this.narrator,
    required this.pages,
  });

  final String id;
  final String titleEn;

  /// Narrating character: noor, coco, bobo, zimal or haroon.
  final String narrator;
  final List<StoryPage> pages;
}

const List<ColouringStory> kStories = [
  ColouringStory(
    id: 'lost-star',
    titleEn: 'Noor and the Lost Star',
    narrator: 'noor',
    pages: [
      StoryPage(
        titleEn: 'A Star Falls',
        narrationEn:
            'One quiet evening, Noor saw a little star fall behind the mango tree.',
        motif: 'bigTree',
        seed: 7101,
      ),
      StoryPage(
        titleEn: 'Do Not Worry',
        narrationEn:
            'The star was small and shy. Noor said, do not worry, I will help you.',
        motif: 'moonStar',
        seed: 7102,
      ),
      StoryPage(
        titleEn: 'The Silver River',
        narrationEn:
            'They walked past the river, where the fish danced in silver light.',
        motif: 'fish',
        seed: 7103,
      ),
      StoryPage(
        titleEn: 'Bobo and the Ladder',
        narrationEn: 'Bobo the bear gave them a ladder made of strong bamboo.',
        motif: 'bear',
        seed: 7104,
      ),
      StoryPage(
        titleEn: 'Up, Up, Up',
        narrationEn:
            'Noor climbed up, up, up, and placed the star back in the sky.',
        motif: 'moonStar',
        seed: 7105,
      ),
      StoryPage(
        titleEn: 'Thank You, Noor',
        narrationEn:
            'The star twinkled thank you, and Noor smiled all the way home.',
        motif: 'rabbit',
        seed: 7106,
      ),
    ],
  ),
  ColouringStory(
    id: 'rainbow-rocket',
    titleEn: 'Haroon and the Rainbow Rocket',
    narrator: 'haroon',
    pages: [
      StoryPage(
        titleEn: 'Boxes and Dreams',
        narrationEn:
            'Haroon built a rocket from boxes, bottles and big dreams.',
        motif: 'rocket',
        seed: 7201,
      ),
      StoryPage(
        titleEn: 'Every Colour',
        narrationEn: 'Zimal painted it with every colour of the rainbow.',
        motif: 'rocket',
        seed: 7202,
      ),
      StoryPage(
        titleEn: 'Blast Off!',
        narrationEn: 'Coco counted down. Three, two, one, blast off!',
        motif: 'rocket',
        seed: 7203,
      ),
      StoryPage(
        titleEn: 'Cotton Candy Clouds',
        narrationEn: 'They flew past clouds that looked like cotton candy.',
        motif: 'bird',
        seed: 7204,
      ),
      StoryPage(
        titleEn: 'Parathas on the Moon',
        narrationEn:
            'On the moon they planted a flag and shared warm parathas.',
        motif: 'moonStar',
        seed: 7205,
      ),
      StoryPage(
        titleEn: 'Tomorrow, the Universe',
        narrationEn:
            'Home again, Haroon said, tomorrow we draw the whole universe.',
        motif: 'planet',
        seed: 7206,
      ),
    ],
  ),
  ColouringStory(
    id: 'fairy-garden',
    titleEn: 'Zimal and the Fairy Garden',
    narrator: 'zimal',
    pages: [
      StoryPage(
        titleEn: 'The Hidden Garden',
        narrationEn: "Behind Zimal's house there was a garden no one had seen.",
        motif: 'flowerBush',
        seed: 7301,
      ),
      StoryPage(
        titleEn: 'The Tiny Fairy',
        narrationEn: 'A tiny fairy with flower wings was watering the roses.',
        motif: 'fairy',
        seed: 7302,
      ),
      StoryPage(
        titleEn: 'Will You Help?',
        narrationEn:
            'The fairy said, colours make flowers happy. Will you help?',
        motif: 'fairy',
        seed: 7303,
      ),
      StoryPage(
        titleEn: 'Pink, Yellow, Purple',
        narrationEn: 'Zimal coloured the tulips pink, yellow and purple.',
        motif: 'flowerBush',
        seed: 7304,
      ),
      StoryPage(
        titleEn: 'The Garden Sings',
        narrationEn: 'Butterflies came dancing, and the garden began to sing.',
        motif: 'fairy',
        seed: 7305,
      ),
      StoryPage(
        titleEn: 'One More Flower',
        narrationEn:
            'Every evening now, Zimal colours one more flower for her friend.',
        motif: 'flowerBush',
        seed: 7306,
      ),
    ],
  ),
];
