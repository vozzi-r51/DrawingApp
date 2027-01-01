/// Elite upgrade — colouring stories narrated page by page.
///
/// Each page pairs one narration line with a colourable outline (motif +
/// seed, drawn by the catalogue painter). The English narration lines are
/// the exact text the character voice clips are generated from, so they
/// must not be edited without regenerating the audio.
class StoryPage {
  const StoryPage({
    required this.titleEn,
    required this.titleUr,
    required this.narrationEn,
    required this.narrationUr,
    required this.motif,
    required this.seed,
  });

  final String titleEn;
  final String titleUr;
  final String narrationEn;
  final String narrationUr;

  /// Catalogue motif drawn for this page, e.g. 'moonStar', 'rocket'.
  final String motif;
  final int seed;
}

class ColouringStory {
  const ColouringStory({
    required this.id,
    required this.titleEn,
    required this.titleUr,
    required this.narrator,
    required this.pages,
  });

  final String id;
  final String titleEn;
  final String titleUr;

  /// Narrating character: noor, coco, bobo, zimal or haroon.
  final String narrator;
  final List<StoryPage> pages;
}

const List<ColouringStory> kStories = [
  ColouringStory(
    id: 'lost-star',
    titleEn: 'Noor and the Lost Star',
    titleUr: 'Noor aur Khoya Hua Sitara',
    narrator: 'noor',
    pages: [
      StoryPage(
        titleEn: 'A Star Falls',
        titleUr: 'Sitara Gira',
        narrationEn:
            'One quiet evening, Noor saw a little star fall behind the mango tree.',
        narrationUr:
            'Ek khamosh shaam, Noor ne dekha ke ek chhota sa sitara aam ke darakht ke peeche gir gaya.',
        motif: 'bigTree',
        seed: 7101,
      ),
      StoryPage(
        titleEn: 'Do Not Worry',
        titleUr: 'Fikar Na Karo',
        narrationEn:
            'The star was small and shy. Noor said, do not worry, I will help you.',
        narrationUr:
            'Sitara chhota sa aur sharmila tha. Noor ne kaha, fikar na karo, main tumhari madad karungi.',
        motif: 'moonStar',
        seed: 7102,
      ),
      StoryPage(
        titleEn: 'The Silver River',
        titleUr: 'Chandi Jaisa Darya',
        narrationEn:
            'They walked past the river, where the fish danced in silver light.',
        narrationUr:
            'Woh darya ke paas se guzray, jahan machliyan chandi jaisi roshni mein naach rahi theen.',
        motif: 'fish',
        seed: 7103,
      ),
      StoryPage(
        titleEn: 'Bobo and the Ladder',
        titleUr: 'Bobo aur Seerhi',
        narrationEn: 'Bobo the bear gave them a ladder made of strong bamboo.',
        narrationUr:
            'Bobo bhalu ne unhein mazboot baans ki bani hui seerhi di.',
        motif: 'bear',
        seed: 7104,
      ),
      StoryPage(
        titleEn: 'Up, Up, Up',
        titleUr: 'Upar, Upar, Upar',
        narrationEn:
            'Noor climbed up, up, up, and placed the star back in the sky.',
        narrationUr:
            'Noor upar, upar, upar charhti gayi, aur sitaray ko wapas aasmaan mein rakh diya.',
        motif: 'moonStar',
        seed: 7105,
      ),
      StoryPage(
        titleEn: 'Thank You, Noor',
        titleUr: 'Shukriya, Noor',
        narrationEn:
            'The star twinkled thank you, and Noor smiled all the way home.',
        narrationUr:
            'Sitaray ne chamak kar shukriya kaha, aur Noor ghar tak muskurati rahi.',
        motif: 'rabbit',
        seed: 7106,
      ),
    ],
  ),
  ColouringStory(
    id: 'rainbow-rocket',
    titleEn: 'Haroon and the Rainbow Rocket',
    titleUr: 'Haroon aur Qaus-e-Qazah Rocket',
    narrator: 'haroon',
    pages: [
      StoryPage(
        titleEn: 'Boxes and Dreams',
        titleUr: 'Dabbay aur Khawab',
        narrationEn:
            'Haroon built a rocket from boxes, bottles and big dreams.',
        narrationUr:
            'Haroon ne dabbon, botalon aur baray khawabon se ek rocket banaya.',
        motif: 'rocket',
        seed: 7201,
      ),
      StoryPage(
        titleEn: 'Every Colour',
        titleUr: 'Har Rang',
        narrationEn: 'Zimal painted it with every colour of the rainbow.',
        narrationUr: 'Zimal ne use qaus-e-qazah ke har rang se ranga.',
        motif: 'rocket',
        seed: 7202,
      ),
      StoryPage(
        titleEn: 'Blast Off!',
        titleUr: 'Uran Bharo!',
        narrationEn: 'Coco counted down. Three, two, one, blast off!',
        narrationUr: 'Coco ne ulti ginti gini. Teen, do, ek, uran bharo!',
        motif: 'rocket',
        seed: 7203,
      ),
      StoryPage(
        titleEn: 'Cotton Candy Clouds',
        titleUr: 'Budhi Ke Baal Jaisay Badal',
        narrationEn: 'They flew past clouds that looked like cotton candy.',
        narrationUr:
            'Woh un badalon ke paas se uray jo budhi ke baal jaisay lagtay thay.',
        motif: 'bird',
        seed: 7204,
      ),
      StoryPage(
        titleEn: 'Parathas on the Moon',
        titleUr: 'Chaand Par Parathay',
        narrationEn:
            'On the moon they planted a flag and shared warm parathas.',
        narrationUr:
            'Chaand par unhon ne jhanda lagaya aur garam parathay baant kar khaye.',
        motif: 'moonStar',
        seed: 7205,
      ),
      StoryPage(
        titleEn: 'Tomorrow, the Universe',
        titleUr: 'Kal, Poori Kainaat',
        narrationEn:
            'Home again, Haroon said, tomorrow we draw the whole universe.',
        narrationUr:
            'Ghar wapas aa kar Haroon ne kaha, kal hum poori kainaat ki tasveer banayenge.',
        motif: 'planet',
        seed: 7206,
      ),
    ],
  ),
  ColouringStory(
    id: 'fairy-garden',
    titleEn: 'Zimal and the Fairy Garden',
    titleUr: 'Zimal aur Pariyon Ka Bagh',
    narrator: 'zimal',
    pages: [
      StoryPage(
        titleEn: 'The Hidden Garden',
        titleUr: 'Chhupa Hua Bagh',
        narrationEn: "Behind Zimal's house there was a garden no one had seen.",
        narrationUr:
            'Zimal ke ghar ke peeche ek aisa bagh tha jo kisi ne nahi dekha tha.',
        motif: 'flowerBush',
        seed: 7301,
      ),
      StoryPage(
        titleEn: 'The Tiny Fairy',
        titleUr: 'Nanhi Pari',
        narrationEn: 'A tiny fairy with flower wings was watering the roses.',
        narrationUr:
            'Phoolon jaisay paron wali ek nanhi pari gulabon ko pani de rahi thi.',
        motif: 'fairy',
        seed: 7302,
      ),
      StoryPage(
        titleEn: 'Will You Help?',
        titleUr: 'Kya Tum Madad Karogi?',
        narrationEn:
            'The fairy said, colours make flowers happy. Will you help?',
        narrationUr:
            'Pari ne kaha, rang phoolon ko khush karte hain. Kya tum madad karogi?',
        motif: 'fairy',
        seed: 7303,
      ),
      StoryPage(
        titleEn: 'Pink, Yellow, Purple',
        titleUr: 'Gulabi, Peela, Jamni',
        narrationEn: 'Zimal coloured the tulips pink, yellow and purple.',
        narrationUr: 'Zimal ne gul-e-lala ko gulabi, peela aur jamni ranga.',
        motif: 'flowerBush',
        seed: 7304,
      ),
      StoryPage(
        titleEn: 'The Garden Sings',
        titleUr: 'Bagh Gaane Laga',
        narrationEn: 'Butterflies came dancing, and the garden began to sing.',
        narrationUr: 'Titliyan naachti hui aayen, aur bagh gaane laga.',
        motif: 'fairy',
        seed: 7305,
      ),
      StoryPage(
        titleEn: 'One More Flower',
        titleUr: 'Ek Aur Phool',
        narrationEn:
            'Every evening now, Zimal colours one more flower for her friend.',
        narrationUr:
            'Ab har shaam, Zimal apni dost ke liye ek aur phool rangti hai.',
        motif: 'flowerBush',
        seed: 7306,
      ),
    ],
  ),
];
