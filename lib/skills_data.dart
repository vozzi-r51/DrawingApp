/// Elite upgrade — 50 guided drawing & colouring skills for ages 3-7.
///
/// Each skill is a gentle 2-5 minute activity led by one of the five
/// characters (noor, coco, bobo, zimal, haroon). There is no wrong state,
/// score or timer: finishing, scribbling over, or wandering off to draw
/// something else are all a success.
class DrawingSkill {
  const DrawingSkill({
    required this.id,
    required this.titleEn,
    required this.group,
    required this.promptEn,
    required this.character,
    this.titleUr,
    this.promptUr,
  });

  final String id;
  final String titleEn;

  /// اردو نام (falls back to English when empty).
  final String? titleUr;

  /// Skill group, e.g. 'Fine Motor', 'Colours', 'Storytelling'.
  final String group;

  final String promptEn;

  /// اردو ہدایت (falls back to English when empty).
  final String? promptUr;

  /// Title in the chosen language.
  String title(bool urdu) =>
      urdu && (titleUr?.isNotEmpty ?? false) ? titleUr! : titleEn;

  /// Prompt in the chosen language.
  String prompt(bool urdu) =>
      urdu && (promptUr?.isNotEmpty ?? false) ? promptUr! : promptEn;

  /// Who leads the activity: noor, coco, bobo, zimal or haroon.
  final String character;

  /// The three gentle steps of this skill: the skill's own prompt first,
  /// then two small stretches chosen by the skill's group. Doing the same
  /// activity again therefore always has a fresh, kind purpose — and it is
  /// how the three stars on the card fill up.
  List<SkillStep> get steps {
    final stretch = kStretchSteps[group] ?? kFallbackSteps;
    return [
      SkillStep(en: promptEn, ur: promptUr ?? promptEn),
      for (final step in stretch.take(2)) SkillStep(en: step.$1, ur: step.$2),
    ];
  }
}

/// One gentle step of a [DrawingSkill]. Never a test: any version of it,
/// however wobbly, counts as done.
class SkillStep {
  const SkillStep({required this.en, required this.ur});

  final String en;
  final String ur;

  String text(bool urdu) => urdu && ur.isNotEmpty ? ur : en;
}

/// How many gentle steps each Art Lab skill has.
const int kSkillSteps = 3;

/// Steps two and three for each skill group: (English, اردو).
const Map<String, List<(String, String)>> kStretchSteps = {
  'Fine Motor': [
    (
      'Do it once more, slower, in a different colour.',
      'ایک بار پھر کرو، آہستہ آہستہ، کسی دوسرے رنگ میں۔',
    ),
    (
      'Make the same shape big, then tiny.',
      'وہی شکل پہلے بڑی، پھر ننھی بناؤ۔',
    ),
  ],
  'Lines & Shapes': [
    (
      'Draw the same line three ways: straight, wiggly, round.',
      'وہی لکیر تین طرح کھینچو: سیدھی، لہراتی، گول۔',
    ),
    (
      'Hide one shape inside another shape.',
      'ایک شکل کو دوسری شکل کے اندر چھپا دو۔',
    ),
  ],
  'Colours': [
    (
      'Colour it again with the colours left in the box.',
      'اِسے دوبارہ اُن رنگوں سے رنگو جو ڈبے میں بچے ہیں۔',
    ),
    (
      'Make it rainbow: many colours, side by side.',
      'اِسے اندردھنش بناؤ: بہت سے رنگ، ایک دوسرے کے ساتھ۔',
    ),
  ],
  'Patterns': [
    (
      'Repeat your pattern one more time, the same way.',
      'اپنا نمونہ ایک بار پھر اُسی طرح دہراؤ۔',
    ),
    (
      'Change one thing in the pattern and keep it going.',
      'نمونے میں ایک چیز بدلو اور اُسے جاری رکھو۔',
    ),
  ],
  'Nature': [
    (
      'Add the sky around it: sun, cloud or stars.',
      'اِس کے گرد آسمان شامل کرو: سورج، بادل یا ستارے۔',
    ),
    (
      'Add the ground and one small thing living there.',
      'زمین شامل کرو اور وہاں رہنے والی ایک ننھی چیز۔',
    ),
  ],
  'Animals & People': [
    (
      'Give it a face: two eyes and a smile.',
      'اِسے چہرہ دو: دو آنکھیں اور ایک مسکراہٹ۔',
    ),
    (
      'Draw a friend standing next to it.',
      'اِس کے پاس کھڑا ایک دوست بناؤ۔',
    ),
  ],
  'Imagination': [
    (
      'Change one part into something impossible.',
      'ایک حصہ کسی ناممکن چیز میں بدل دو۔',
    ),
    (
      'Draw the place where your idea lives.',
      'جہاں تمہارا خیال رہتا ہے، وہ جگہ بناؤ۔',
    ),
  ],
  'Storytelling': [
    (
      'Draw what happened just before this picture.',
      'اِس تصویر سے ذرا پہلے کیا ہوا، وہ بناؤ۔',
    ),
    (
      'Draw what happens next.',
      'اگے کیا ہوگا، وہ بناؤ۔',
    ),
  ],
};

/// Used only if a future skill arrives in a group with no stretch steps.
const List<(String, String)> kFallbackSteps = [
  (
    'Do it once more in your favourite colour.',
    'اِسے ایک بار پھر اپنے پسندیدہ رنگ میں کرو۔',
  ),
  (
    'Add one thing of your own to the picture.',
    'تصویر میں اپنا ایک نئی چیز شامل کرو۔',
  ),
];

const List<DrawingSkill> kSkills = [
  DrawingSkill(
    id: "fm-01",
    titleUr: "اُنگلی کے نقطے",
    promptUr:
        "انگلی رنگ میں ڈبو کر دس نقطے ایک لائن میں بناؤ، پھر اُنہیں لہراتی لکیر سے جوڑ دو۔",
    titleEn: "Finger Dots",
    group: "Fine Motor",
    promptEn:
        "Dip your finger in paint and make ten dots in a row, then join them with a wiggly line.",
    character: "noor",
  ),
  DrawingSkill(
    id: "fm-02",
    titleUr: "دریا پر لکیر",
    promptUr:
        "دریا کی لہراتی لکیر پر آہستہ آہستہ لکیر کھینچو، کناروں کے اندر رہو۔",
    titleEn: "Trace the River",
    group: "Fine Motor",
    promptEn:
        "Slowly trace the wavy river line with your crayon, staying inside the banks.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "fm-03",
    titleUr: "ستارے چپکاؤ",
    promptUr:
        "ہر کاغذی ستارہ دو انگلیوں سے پکڑو اور رات کے آسمان میں جہاں چاہو چپکا دو۔",
    titleEn: "Pinch and Stick Stars",
    group: "Fine Motor",
    promptEn:
        "Pinch each paper star between two fingers and stick it anywhere in the night sky.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "fm-04",
    titleUr: "بڑے اور چھوٹے دائرے",
    promptUr:
        "تین بڑے دائرے اور تین چھوٹے دائرے بناؤ۔ ایک چھوٹا دائرہ بڑے کے اندر رکھ سکتے ہو؟",
    titleEn: "Big Circles, Small Circles",
    group: "Fine Motor",
    promptEn:
        "Draw three big circles and three tiny circles. Can you put a tiny one inside a big one?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "fm-05",
    titleUr: "راستے پر کاٹو",
    promptUr:
        "محفوظ قینچی سے نقطوں والے راستے پر کاٹتے جاؤ تاکہ خرگوش گاجر تک پہنچ جائے۔",
    titleEn: "Cut Along the Path",
    group: "Fine Motor",
    promptEn:
        "With safe scissors, snip along the dotted path to help the rabbit reach the carrot.",
    character: "noor",
  ),
  DrawingSkill(
    id: "fm-06",
    titleUr: "نقطوں کو جوڑو",
    promptUr:
        "۱ سے ۱۰ تک نقطے جوڑو اور دیکھو سمندر کا کون سا دوست بنتا ہے۔",
    titleEn: "Dot to Dot Fish",
    group: "Fine Motor",
    promptEn: "Join the dots from 1 to 10 and see which sea friend appears.",
    character: "coco",
  ),
  DrawingSkill(
    id: "fm-07",
    titleUr: "بادل گھماؤ",
    promptUr:
        "ہر بادل کو نرم گول گھماووں سے بھرو، روئی کی طرح گول گول۔",
    titleEn: "Scribble Clouds",
    group: "Fine Motor",
    promptEn:
        "Fill each cloud with soft round scribbles, round and round like cotton candy.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "ls-01",
    titleUr: "سیدھی اور لہراتی لکیر",
    promptUr:
        "سڑک جیسی دو سیدھی لکیریں بناؤ، پھر سانپ جیسی دو لہراتی لکیریں۔",
    titleEn: "Straight and Wiggly",
    group: "Lines & Shapes",
    promptEn:
        "Draw two straight lines like a road, then two wiggly lines like a snake.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ls-02",
    titleUr: "شکلوں کا گھر",
    promptUr:
        "ایک چوکور، تکون چھت اور گول کھڑکی سے گھر بناؤ۔",
    titleEn: "Shape House",
    group: "Lines & Shapes",
    promptEn:
        "Build a house from a square, a triangle roof, and a circle window.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "ls-03",
    titleUr: "ٹیڑھے پہاڑ",
    promptUr:
        "صفحے پر ٹیڑھی لکیریں بنا کر پورا پہاڑی سلسلہ اُگاؤ۔",
    titleEn: "Zigzag Mountains",
    group: "Lines & Shapes",
    promptEn:
        "Make zigzag lines across the page to grow a whole mountain range.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ls-04",
    titleUr: "گول سورج، تکون درخت",
    promptUr:
        "تکون کرنوں والا گول سورج بناؤ اور اُس کے پاس تکون درخت۔",
    titleEn: "Circle Sun, Triangle Tree",
    group: "Lines & Shapes",
    promptEn:
        "Draw a circle sun with triangle rays and a triangle tree beside it.",
    character: "noor",
  ),
  DrawingSkill(
    id: "ls-05",
    titleUr: "لمبوتری ریل",
    promptUr:
        "چار لمبوترے جوڑ کر ریل بناؤ، پھر گول پہیے لگاؤ۔",
    titleEn: "Rectangle Train",
    group: "Lines & Shapes",
    promptEn:
        "Link four rectangles together to make a train, then add circle wheels.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ls-06",
    titleUr: "گھومتا گھونگا",
    promptUr:
        "گول گول گھومتی لکیر بناؤ، پھر گھونگے کا سر اور مسکراہٹ بنا دو۔",
    titleEn: "Spiral Snail",
    group: "Lines & Shapes",
    promptEn:
        "Draw a spiral that goes round and round, then give it a snail head and smile.",
    character: "coco",
  ),
  DrawingSkill(
    id: "ls-07",
    titleUr: "شکلوں کا روبوٹ",
    promptUr:
        "صرف چوکور، لمبوترے اور گول شکلوں سے روبوٹ بناؤ۔ کتنی شکلیں استعمال کیں؟",
    titleEn: "Shape Robot",
    group: "Lines & Shapes",
    promptEn:
        "Make a robot using only squares, rectangles and circles. How many shapes did you use?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "co-01",
    titleUr: "قوسِ قزح کی ترتیب",
    promptUr:
        "قوسِ قزح کی پٹیاں ایک ایک کر کے رنگو۔ ہر رنگ کا نام زور سے بولو۔",
    titleEn: "Rainbow Order",
    group: "Colours",
    promptEn:
        "Colour the rainbow stripes one by one. Say each colour name out loud as you go.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "co-02",
    titleUr: "گرم سورج، ٹھنڈا سمندر",
    promptUr:
        "سورج کو گرم لال اور پیلے رنگ سے، سمندر کو ٹھنڈے نیلے اور ہرے سے رنگو۔",
    titleEn: "Warm Sun, Cool Sea",
    group: "Colours",
    promptEn:
        "Colour the sun with warm reds and yellows, and the sea with cool blues and greens.",
    character: "coco",
  ),
  DrawingSkill(
    id: "co-03",
    titleUr: "نیا رنگ بناؤ",
    promptUr:
        "نیلا اور پیلا رنگ ملاؤ۔ کون سا نیا رنگ ملا؟ اُس سے ایک پتہ رنگو۔",
    titleEn: "Mix a New Colour",
    group: "Colours",
    promptEn:
        "Mix blue and yellow paint together. What new colour did you discover? Paint a leaf with it.",
    character: "noor",
  ),
  DrawingSkill(
    id: "co-04",
    titleUr: "ایک رنگ کی دنیا",
    promptUr:
        "اپنا پسندیدہ رنگ چنو اور پوری تصویر صرف اُس کے ہلکے اور گہرے سایوں سے بناؤ۔",
    titleEn: "One Colour World",
    group: "Colours",
    promptEn:
        "Choose your favourite colour and draw a whole picture using only its light and dark shades.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "co-05",
    titleUr: "رنگ ڈھونڈو",
    promptUr:
        "ارد گرد کوئی لال، کوئی ہرا اور کوئی نیلی چیز ڈھونڈو، پھر تینوں بناؤ۔",
    titleEn: "Colour Hunt",
    group: "Colours",
    promptEn:
        "Find something red, something green and something blue around you, then draw all three.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "co-06",
    titleUr: "ڈھلتے سورج کا آسمان",
    promptUr:
        "نارنجی، گلابی اور جامنی رنگ آسمان پر ملاؤ اور سونے والا سورج بناؤ۔",
    titleEn: "Sunset Sky",
    group: "Colours",
    promptEn:
        "Blend orange, pink and purple across the sky to paint a sleepy sunset.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "pa-01",
    titleUr: "نقطہ نقطہ لکیر",
    promptUr:
        "کنارے پر نقطہ، نقطہ، لکیر دہراؤ تاکہ چاروں طرف پورا ہو جائے۔",
    titleEn: "Dot Dot Dash",
    group: "Patterns",
    promptEn:
        "Repeat dot, dot, dash along the border until it goes all the way around.",
    character: "coco",
  ),
  DrawingSkill(
    id: "pa-02",
    titleUr: "دھاری دار مفلر",
    promptUr:
        "مفلر پر دہرائی ہوئی دھاریاں رنگو: لال، پیلا، لال، پیلا۔",
    titleEn: "Stripey Scarf",
    group: "Patterns",
    promptEn:
        "Colour the scarf with stripes that repeat: red, yellow, red, yellow.",
    character: "noor",
  ),
  DrawingSkill(
    id: "pa-03",
    titleUr: "دھبے دار بھنورا",
    promptUr:
        "بھنورے کو نمونے میں دھبے دو: ہر پر پر بڑا، چھوٹا، بڑا، چھوٹا۔",
    titleEn: "Spotty Ladybird",
    group: "Patterns",
    promptEn:
        "Give the ladybird spots in a pattern: big, small, big, small on each wing.",
    character: "coco",
  ),
  DrawingSkill(
    id: "pa-04",
    titleUr: "خانے دار کمبل",
    promptUr:
        "کمبل کے خانے شطرنج کی طرح رنگو: ایک گہرا، ایک ہلکا، بار بار۔",
    titleEn: "Checker Blanket",
    group: "Patterns",
    promptEn:
        "Colour the blanket squares like a chessboard, one dark, one light, again and again.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "pa-05",
    titleUr: "پھولوں کی زنجیر",
    promptUr:
        "پھولوں کی دہرائی ہوئی زنجیر بناؤ: گلِ لالہ، ڈیزی، گلِ لالہ، ڈیزی۔",
    titleEn: "Flower Chain",
    group: "Patterns",
    promptEn:
        "Draw a chain of flowers that repeats: tulip, daisy, tulip, daisy, across the garden.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "pa-06",
    titleUr: "لہریں اور ٹیڑھی لکیریں",
    promptUr:
        "سمندر کو لہروں کی قطاروں سے بھرو، پھر باری باری ٹیڑھی لکیروں سے۔",
    titleEn: "Waves and Zigzags",
    group: "Patterns",
    promptEn:
        "Fill the sea with rows of waves, then rows of zigzags, taking turns.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "na-01",
    titleUr: "میرا پسندیدہ درخت",
    promptUr:
        "موٹے تنے، بہت سی شاخوں اور لٹکتے پھلوں والا درخت بناؤ۔",
    titleEn: "My Favourite Tree",
    group: "Nature",
    promptEn:
        "Draw a tree with a thick trunk, many branches, and fruit hanging down.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "na-02",
    titleUr: "بارش اور پانی کے تالاب",
    promptUr:
        "بادل سے بارش بناؤ اور چھلانگ لگانے کے لیے بڑے تالاب۔",
    titleEn: "Rain and Puddles",
    group: "Nature",
    promptEn:
        "Draw rain falling from a cloud and big puddles for splashing boots.",
    character: "noor",
  ),
  DrawingSkill(
    id: "na-03",
    titleUr: "پہاڑوں کی صبح",
    promptUr:
        "اونچے پہاڑ بناؤ، اوپر برف اور درمیان سے جھانکتا چھوٹا سورج۔",
    titleEn: "Mountain Morning",
    group: "Nature",
    promptEn:
        "Draw tall mountains with snow on top and a small sun peeking between them.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "na-04",
    titleUr: "پانچ پھولوں کا باغ",
    promptUr:
        "پانچ مختلف پھول بناؤ، ہر ایک کا اپنا رنگ اور اپنی شکل۔",
    titleEn: "Garden of Five Flowers",
    group: "Nature",
    promptEn:
        "Draw five different flowers, each with its own colour and shape.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "na-05",
    titleUr: "دریا کا سفر",
    promptUr:
        "پہاڑوں سے نکلتا، درختوں کے پاس سے گزرتا دریا سمندر تک بناؤ۔",
    titleEn: "River Journey",
    group: "Nature",
    promptEn:
        "Draw a river winding from the mountains, past trees, all the way to the sea.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "na-06",
    titleUr: "رات کا آسمان",
    promptUr:
        "چاند، دس ستارے اور لمبی دُم والا ایک ٹوٹتا ستارہ بناؤ۔",
    titleEn: "Night Sky",
    group: "Nature",
    promptEn:
        "Draw the moon, ten stars, and one shooting star with a long tail.",
    character: "noor",
  ),
  DrawingSkill(
    id: "ap-01",
    titleUr: "خوش بلی کا چہرہ",
    promptUr:
        "تکون کانوں، مونچھوں اور بڑی مسکراہٹ والا بلی کا چہرہ بناؤ۔",
    titleEn: "Happy Cat Face",
    group: "Animals & People",
    promptEn: "Draw a cat face with triangle ears, whiskers, and a big smile.",
    character: "noor",
  ),
  DrawingSkill(
    id: "ap-02",
    titleUr: "میرا خاندان",
    promptUr:
        "اپنے خاندان کے لوگ ہاتھ تھامے ہوئے بناؤ۔ سب سے لمبا کون ہے؟",
    titleEn: "My Family",
    group: "Animals & People",
    promptEn:
        "Draw the people in your family holding hands. Who is the tallest?",
    character: "zimal",
  ),
  DrawingSkill(
    id: "ap-03",
    titleUr: "ٹہنی پر چڑیا",
    promptUr:
        "پتوں والی ٹہنی پر بیٹھی گول چڑیا بناؤ اور ایک چھوٹا سا گھونسلا۔",
    titleEn: "Bird on a Branch",
    group: "Animals & People",
    promptEn:
        "Draw a round bird sitting on a branch with leaves and a tiny nest.",
    character: "coco",
  ),
  DrawingSkill(
    id: "ap-04",
    titleUr: "ہاتھیوں کی قطار",
    promptUr:
        "قطار میں چلتے دو ہاتھی بناؤ، ایک بڑا اور ایک چھوٹا۔",
    titleEn: "Elephant Parade",
    group: "Animals & People",
    promptEn: "Draw two elephants walking in a line, one big and one small.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "ap-05",
    titleUr: "میں اور میرا دوست",
    promptUr:
        "خود کو اور اپنے بہترین دوست کو پسندیدہ کھیل کھیلتے ہوئے بناؤ۔",
    titleEn: "Me and My Friend",
    group: "Animals & People",
    promptEn: "Draw yourself and your best friend playing your favourite game.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ap-06",
    titleUr: "مچھلی کے دوست",
    promptUr:
        "تین مچھلیاں ساتھ تیرتی ہوئی بناؤ، ہر ایک الگ سائز اور رنگ کی۔",
    titleEn: "Fish Friends",
    group: "Animals & People",
    promptEn:
        "Draw three fish swimming together, each a different size and colour.",
    character: "coco",
  ),
  DrawingSkill(
    id: "im-01",
    titleUr: "بادلوں کا قلعہ",
    promptUr:
        "بادلوں پر تیرتا قلعہ بناؤ، جھنڈے اور قوسِ قزح کا پل۔",
    titleEn: "Castle in the Clouds",
    group: "Imagination",
    promptEn:
        "Draw a castle floating on clouds with flags and a rainbow bridge.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "im-02",
    titleUr: "چاند کی طرف راکٹ",
    promptUr:
        "چاند کی طرف اُڑتا راکٹ بناؤ۔ کھڑکی سے کون ہاتھ ہلا رہا ہے؟",
    titleEn: "Rocket to the Moon",
    group: "Imagination",
    promptEn:
        "Draw a rocket flying to the moon. Who is waving from the window?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "im-03",
    titleUr: "جادوئی باغ",
    promptUr:
        "گھروں سے اونچے پھول اور پرندوں جتنے بڑے تتلیے بناؤ۔",
    titleEn: "Magic Garden",
    group: "Imagination",
    promptEn:
        "Draw flowers taller than houses and butterflies as big as birds.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "im-04",
    titleUr: "پانی کے نیچے گھر",
    promptUr:
        "سمندر کے نیچے گھر بناؤ جس کی کھڑکیوں سے مچھلیاں جھانکتی ہیں۔",
    titleEn: "Underwater House",
    group: "Imagination",
    promptEn: "Draw a house under the sea where fish look through the windows.",
    character: "coco",
  ),
  DrawingSkill(
    id: "im-05",
    titleUr: "میں سپر ہیرو",
    promptUr:
        "خود کو کیپ والا سپر ہیرو بناؤ۔ تمہاری خاص طاقت کیا ہے؟",
    titleEn: "Superhero Me",
    group: "Imagination",
    promptEn:
        "Draw yourself as a superhero with a cape. What is your super power?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "im-06",
    titleUr: "دوست ڈریگن",
    promptUr:
        "دوستانہ ڈریگن بناؤ جو آگ کی جگہ بلبل چھوڑتا ہے۔",
    titleEn: "Dragon Friend",
    group: "Imagination",
    promptEn: "Draw a friendly dragon who breathes bubbles instead of fire.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "st-01",
    titleUr: "کھویا ہوا غبارہ",
    promptUr:
        "گھروں کے اوپر اُڑتا غبارہ بناؤ۔ یہ کہاں اُترے گا؟",
    titleEn: "The Lost Balloon",
    group: "Storytelling",
    promptEn: "Draw a balloon flying away over the houses. Where will it land?",
    character: "noor",
  ),
  DrawingSkill(
    id: "st-02",
    titleUr: "بھالو نے شہد ڈھونڈا",
    promptUr:
        "درخت کے نیچے شہد کا برتن ڈھونڈتا بوبو بناؤ۔ اُس کا خوش چہرہ دکھاؤ۔",
    titleEn: "Bear Finds Honey",
    group: "Storytelling",
    promptEn:
        "Draw Bobo finding a honey pot under a tree. Show his happy face.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "st-03",
    titleUr: "کوکو نے تیرنا سیکھا",
    promptUr:
        "تالاب میں بطخوں کے ساتھ چھپاک چھپاک کرتا کوکو طوطا بناؤ۔",
    titleEn: "Coco Learns to Swim",
    group: "Storytelling",
    promptEn: "Draw Coco the parrot splashing in a pond with duck friends.",
    character: "coco",
  ),
  DrawingSkill(
    id: "st-04",
    titleUr: "بارش میں پکنک",
    promptUr:
        "بڑی چھتری کے نیچے پکنک بناؤ جب چاروں طرف بارش ہو رہی ہو۔",
    titleEn: "The Rainy Picnic",
    group: "Storytelling",
    promptEn: "Draw a picnic under a big umbrella while rain falls all around.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "st-05",
    titleUr: "نور نے بیج بو دیا",
    promptUr:
        "نور کو چھوٹا بیج لگاتے بناؤ، پھر وہ پھول بناؤ جو اُس سے اُگے گا۔",
    titleEn: "Noor Plants a Seed",
    group: "Storytelling",
    promptEn:
        "Draw Noor planting a tiny seed, then draw the flower it grows into.",
    character: "noor",
  ),
  DrawingSkill(
    id: "st-06",
    titleUr: "اپنا دن بناؤ",
    promptUr:
        "اپنے دن کی تین تصویریں بناؤ: صبح، دوپہر اور رات، کامک کی طرح۔",
    titleEn: "Draw Your Day",
    group: "Storytelling",
    promptEn:
        "Draw three pictures of your day: morning, afternoon and night, like a comic.",
    character: "haroon",
  ),
];
