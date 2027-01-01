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
    this.titleUr,
    this.narrationUr,
  });

  final String titleEn;
  final String narrationEn;

  /// اردو — shown on screen. The voice clips stay in English.
  final String? titleUr;
  final String? narrationUr;

  String title(bool urdu) =>
      urdu && (titleUr?.isNotEmpty ?? false) ? titleUr! : titleEn;

  String narration(bool urdu) =>
      urdu && (narrationUr?.isNotEmpty ?? false) ? narrationUr! : narrationEn;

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
    this.titleUr,
  });

  final String id;
  final String titleEn;

  /// اردو title (falls back to English).
  final String? titleUr;

  String title(bool urdu) =>
      urdu && (titleUr?.isNotEmpty ?? false) ? titleUr! : titleEn;

  /// Narrating character: noor, coco, bobo, zimal or haroon.
  final String narrator;
  final List<StoryPage> pages;
}

const List<ColouringStory> kStories = [
  ColouringStory(
    id: 'lost-star',
    titleEn: 'Noor and the Lost Star',
    titleUr: 'نور اور کھویا ہوا ستارہ',
    narrator: 'noor',
    pages: [
      StoryPage(
        titleEn: 'A Star Falls',
        titleUr: 'ستارہ گرا',
        narrationUr:
            'ایک خاموش شام، نور نے دیکھا کہ ایک چھوٹا ستارہ آم کے درخت کے پیچھے گر گیا۔',
        narrationEn:
            'One quiet evening, Noor saw a little star fall behind the mango tree.',
        motif: 'bigTree',
        seed: 7101,
      ),
      StoryPage(
        titleEn: 'Do Not Worry',
        narrationEn:
            'The star was small and shy. Noor said, do not worry, I will help you.',
        titleUr: 'فکر نہ کرو',
        narrationUr:
            'ستارہ چھوٹا اور شرمیلا تھا۔ نور نے کہا، فکر نہ کرو، میں تمہاری مدد کروں گا۔',
        motif: 'moonStar',
        seed: 7102,
      ),
      StoryPage(
        titleEn: 'The Silver River',
        narrationEn:
            'They walked past the river, where the fish danced in silver light.',
        titleUr: 'چاندی کا دریا',
        narrationUr:
            'وہ دریا کے پاس سے گزرے، جہاں مچھلیاں چاندی کی روشنی میں ناچ رہی تھیں۔',
        motif: 'fish',
        seed: 7103,
      ),
      StoryPage(
        titleEn: 'Bobo and the Ladder',
        narrationEn: 'Bobo the bear gave them a ladder made of strong bamboo.',
        titleUr: 'بوبو اور سیڑھی',
        narrationUr:
            'بوبو بھالو نے اُنہیں مضبوط بانس کی سیڑھی دی۔',
        motif: 'bear',
        seed: 7104,
      ),
      StoryPage(
        titleEn: 'Up, Up, Up',
        narrationEn:
            'Noor climbed up, up, up, and placed the star back in the sky.',
        titleUr: 'اوپر، اوپر، اوپر',
        narrationUr:
            'نور اوپر، اوپر، اوپر چڑھا اور ستارے کو واپس آسمان میں رکھ دیا۔',
        motif: 'moonStar',
        seed: 7105,
      ),
      StoryPage(
        titleEn: 'Thank You, Noor',
        narrationEn:
            'The star twinkled thank you, and Noor smiled all the way home.',
        titleUr: 'شکریہ نور',
        narrationUr:
            'ستارہ شکریے سے ٹمٹمایا اور نور گھر تک مسکراتا رہا۔',
        motif: 'rabbit',
        seed: 7106,
      ),
    ],
  ),
  ColouringStory(
    id: 'rainbow-rocket',
    titleEn: 'Haroon and the Rainbow Rocket',
    titleUr: 'ہارون اور قوسِ قزح والا راکٹ',
    narrator: 'haroon',
    pages: [
      StoryPage(
        titleEn: 'Boxes and Dreams',
        titleUr: 'ڈبے اور خواب',
        narrationUr:
            'ہارون نے ڈبوں، بوتلوں اور بڑے خوابوں سے راکٹ بنایا۔',
        narrationEn:
            'Haroon built a rocket from boxes, bottles and big dreams.',
        motif: 'rocket',
        seed: 7201,
      ),
      StoryPage(
        titleEn: 'Every Colour',
        narrationEn: 'Zimal painted it with every colour of the rainbow.',
        titleUr: 'ہر رنگ',
        narrationUr:
            'زِمال نے اُسے قوسِ قزح کے سارے رنگوں سے رنگا۔',
        motif: 'rocket',
        seed: 7202,
      ),
      StoryPage(
        titleEn: 'Blast Off!',
        narrationEn: 'Coco counted down. Three, two, one, blast off!',
        titleUr: 'اُڑان!',
        narrationUr:
            'کوکو نے گنا۔ تین، دو، ایک، اُڑان!',
        motif: 'rocket',
        seed: 7203,
      ),
      StoryPage(
        titleEn: 'Cotton Candy Clouds',
        narrationEn: 'They flew past clouds that looked like cotton candy.',
        titleUr: 'روئی جیسے بادل',
        narrationUr:
            'وہ روئی کے گالے جیسے بادلوں کے پاس سے اُڑے۔',
        motif: 'bird',
        seed: 7204,
      ),
      StoryPage(
        titleEn: 'Parathas on the Moon',
        narrationEn:
            'On the moon they planted a flag and shared warm parathas.',
        titleUr: 'چاند پر پراٹھے',
        narrationUr:
            'چاند پر اُنہوں نے جھنڈا لگایا اور گرم پراٹھے بانٹ کر کھائے۔',
        motif: 'moonStar',
        seed: 7205,
      ),
      StoryPage(
        titleEn: 'Tomorrow, the Universe',
        narrationEn:
            'Home again, Haroon said, tomorrow we draw the whole universe.',
        titleUr: 'کل، ساری کائنات',
        narrationUr:
            'گھر واپس آ کر ہارون نے کہا، کل ہم پوری کائنات بنائیں گے۔',
        motif: 'planet',
        seed: 7206,
      ),
    ],
  ),
  ColouringStory(
    id: 'fairy-garden',
    titleEn: 'Zimal and the Fairy Garden',
    titleUr: 'زِمال اور پریوں کا باغ',
    narrator: 'zimal',
    pages: [
      StoryPage(
        titleEn: 'The Hidden Garden',
        titleUr: 'چھپا ہوا باغ',
        narrationUr:
            'زِمال کے گھر کے پیچھے ایک باغ تھا جسے کسی نے نہیں دیکھا تھا۔',
        narrationEn: "Behind Zimal's house there was a garden no one had seen.",
        motif: 'flowerBush',
        seed: 7301,
      ),
      StoryPage(
        titleEn: 'The Tiny Fairy',
        narrationEn: 'A tiny fairy with flower wings was watering the roses.',
        titleUr: 'ننھی پری',
        narrationUr:
            'پھولوں کے پر والی ایک ننھی پری گلابوں کو پانی دے رہی تھی۔',
        motif: 'fairy',
        seed: 7302,
      ),
      StoryPage(
        titleEn: 'Will You Help?',
        narrationEn:
            'The fairy said, colours make flowers happy. Will you help?',
        titleUr: 'کیا تم مدد کرو گی؟',
        narrationUr:
            'پری نے کہا، رنگ پھولوں کو خوش کرتے ہیں۔ کیا تم مدد کرو گی؟',
        motif: 'fairy',
        seed: 7303,
      ),
      StoryPage(
        titleEn: 'Pink, Yellow, Purple',
        narrationEn: 'Zimal coloured the tulips pink, yellow and purple.',
        titleUr: 'گلابی، پیلا، جامنی',
        narrationUr:
            'زِمال نے گلِ لالہ کو گلابی، پیلے اور جامنی رنگ سے رنگا۔',
        motif: 'flowerBush',
        seed: 7304,
      ),
      StoryPage(
        titleEn: 'The Garden Sings',
        narrationEn: 'Butterflies came dancing, and the garden began to sing.',
        titleUr: 'باغ گانے لگا',
        narrationUr:
            'تتلیاں ناچتی آئیں اور باغ گانے لگا۔',
        motif: 'fairy',
        seed: 7305,
      ),
      StoryPage(
        titleEn: 'One More Flower',
        narrationEn:
            'Every evening now, Zimal colours one more flower for her friend.',
        titleUr: 'ایک اور پھول',
        narrationUr:
            'اب ہر شام زِمال اپنی دوست کے لیے ایک اور پھول رنگتی ہے۔',
        motif: 'flowerBush',
        seed: 7306,
      ),
    ],
  ),
  ColouringStory(
    id: 'honey-hunt',
    titleEn: 'Bobo and the Honey Hunt',
    titleUr: 'بوبو اور شہد کی تلاش',
    narrator: 'bobo',
    pages: [
      StoryPage(
        titleEn: 'The Empty Jar',
        titleUr: 'خالی برتن',
        narrationUr:
            'بوبو کا شہد کا برتن خالی تھا۔ وہ پیٹ پر ہاتھ رکھ کر حیران رہ گیا۔',
        narrationEn:
            'Bobo found his honey jar empty. He put his paw on his tummy and wondered.',
        motif: 'bigTree',
        seed: 7401,
      ),
      StoryPage(
        titleEn: 'Follow the Bees',
        titleUr: 'مکھیوں کے پیچھے',
        narrationUr:
            'تین چھوٹی مکھیاں اُڑیں اور بوبو جنگل کے راستے پر اُن کے پیچھے چل پڑا۔',
        narrationEn:
            'Three little bees buzzed past, and Bobo followed them along the forest path.',
        motif: 'flowerBush',
        seed: 7402,
      ),
      StoryPage(
        titleEn: 'The Tall Tree',
        titleUr: 'اونچا درخت',
        narrationUr:
            'مکھیاں سب سے اونچے درخت پر رہتی تھیں۔ بوبو اوپر دیکھتا رہ گیا۔',
        narrationEn:
            'The bees lived high in the tallest tree. Bobo looked up and up and up.',
        motif: 'bigTree',
        seed: 7403,
      ),
      StoryPage(
        titleEn: 'Coco Helps',
        titleUr: 'کوکو نے مدد کی',
        narrationUr: 'کوکو اُڑ کر اوپر گئی اور شہد کا چھتہ نیچے لے آئی۔',
        narrationEn:
            'Coco the parrot flew high and brought the honeycomb down to her friend.',
        motif: 'flowerBush',
        seed: 7404,
      ),
      StoryPage(
        titleEn: 'A Sweet Sharing',
        titleUr: 'میٹھی تقسیم',
        narrationUr:
            'اُنہوں نے شہد اپنے سارے دوستوں میں بانٹ دیا اور سب ہنسنے لگے۔',
        narrationEn:
            'They shared the honey with all their friends, and everyone laughed and licked their paws.',
        motif: 'moonStar',
        seed: 7405,
      ),
      StoryPage(
        titleEn: 'Goodnight, Bobo',
        titleUr: 'شب بخیر بوبو',
        narrationUr: 'رات کو بوبو ستاروں کے نیچے پیٹ بھر کر خوشی سے سو گیا۔',
        narrationEn:
            'That night Bobo slept under the stars with a happy tummy and a smile.',
        motif: 'moonStar',
        seed: 7406,
      ),
    ],
  ),
];

/// Line-art page art for each story page (new hand-drawn artwork).
///
/// All 18 pages now have their own hand-drawn line art.
const Map<String, List<String>> kStoryPageAssets = {
  'lost-star': [
    'assets/art/stories/story1-p1.png',
    'assets/art/stories/story1-p2.png',
    'assets/art/stories/story1-p3.png',
    'assets/art/stories/story1-p4.png',
    'assets/art/stories/story1-p5.png',
    'assets/art/stories/story1-p6.png',
  ],
  'rainbow-rocket': [
    'assets/art/stories/story2-p1.png',
    'assets/art/stories/story2-p2.png',
    'assets/art/stories/story2-p3.png',
    'assets/art/stories/story2-p4.png',
    'assets/art/stories/story2-p5.png',
    'assets/art/stories/story2-p6.png',
  ],
  'honey-hunt': [
    'assets/art/stories/story4-p1.png',
    'assets/art/stories/story4-p2.png',
    'assets/art/stories/story4-p3.png',
    'assets/art/stories/story4-p4.png',
    'assets/art/stories/story4-p5.png',
    'assets/art/stories/story4-p6.png',
  ],
  'fairy-garden': [
    'assets/art/stories/story3-p1.png',
    'assets/art/stories/story3-p2.png',
    'assets/art/stories/story3-p3.png',
    'assets/art/stories/story3-p4.png',
    'assets/art/stories/story3-p5.png',
    'assets/art/stories/story3-p6.png',
  ],
};

/// Art for one story page (falls back to the first colouring page).
String storyPageAsset(String storyId, int pageIndex) {
  final list = kStoryPageAssets[storyId];
  if (list == null || list.isEmpty) return 'assets/art/pages/quick-flower.png';
  return list[pageIndex % list.length];
}
