/// The dialogue bank for the five friends.
///
/// Every friend has **50 different lines**, and the lines are grouped by
/// the feature they belong to (drawing, colouring, quick fill, games,
/// stories, Art Lab, learning, praise, encouragement, mistakes,
/// goodbye). Nothing is generic filler: each friend talks about their
/// own subject with their own personality.
///
/// Every line exists in **English and Urdu**, so the app can switch
/// language without losing a single sentence. Voice clips stay the
/// recorded English clips; when the app is in Urdu the bubble shows the
/// Urdu line (see AudioService.speakLine).
///
/// No open-ended chat: only these approved lines are ever spoken to a
/// child.
class L {
  const L(this.en, this.ur);
  final String en;
  final String ur;
  String pick(bool urdu) => urdu ? ur : en;
}

class CharacterVoice {
  const CharacterVoice({
    required this.home,
    required this.draw,
    required this.colour,
    required this.fill,
    required this.games,
    required this.stories,
    required this.skills,
    required this.learn,
    required this.praise,
    required this.encourage,
    required this.mistake,
    required this.goodbye,
  });

  final List<L> home;
  final List<L> draw;
  final List<L> colour;
  final List<L> fill;
  final List<L> games;
  final List<L> stories;
  final List<L> skills;
  final List<L> learn;
  final List<L> praise;
  final List<L> encourage;
  final List<L> mistake;
  final List<L> goodbye;

  List<L> of(String category) => switch (category) {
        'home' => home,
        'draw' => draw,
        'colour' => colour,
        'fill' => fill,
        'games' => games,
        'stories' => stories,
        'skills' => skills,
        'learn' => learn,
        'praise' => praise,
        'encourage' => encourage,
        'mistake' => mistake,
        'goodbye' => goodbye,
        _ => home,
      };

  /// Total approved lines for this friend (the app shows this number).
  int get total =>
      home.length +
      draw.length +
      colour.length +
      fill.length +
      games.length +
      stories.length +
      skills.length +
      learn.length +
      praise.length +
      encourage.length +
      mistake.length +
      goodbye.length;
}

// ---------------------------------------------------------------------------
// Noor — the calm rabbit. Colours, calm focus, one thing at a time.
// ---------------------------------------------------------------------------
const CharacterVoice _noor = CharacterVoice(
  home: [
    L('Hello! I am Noor. Let us add some colours together.',
        'سلام! میں نور ہوں۔ آؤ مل کر رنگ بھریں۔'),
    L('I am so happy you came to draw today.',
        'آج تم ڈرائنگ کرنے آئے، مجھے بہت خوشی ہوئی۔'),
    L('Slowly, colours are your friends.',
        'آرام سے، رنگ تمہارے دوست ہیں۔'),
    L('Take one breath, then we start.',
        'ایک لمبا سانس لو، پھر ہم شروع کریں۔'),
  ],
  draw: [
    L('Let us draw a soft, slow line first.',
        'پہلے ایک نرم اور آہستہ لکیر بنائیں۔'),
    L('Your hand is getting steadier every day.',
        'تمہارا ہاتھ ہر روز مضبوط ہو رہا ہے۔'),
    L('Try a big circle. Big circles are brave.',
        'ایک بڑا دائرہ بناؤ۔ بڑا دائرہ بہادری ہے۔'),
    L('Draw what you love, not what looks perfect.',
        'وہ بناؤ جو تمہیں پسند ہے، نہ کہ جو بالکل ٹھیک لگے۔'),
    L('One more line, then you can rest your hand.',
        'ایک لکیر اور، پھر ہاتھ آرام کر لو۔'),
    L('I like how your lines hug each other.',
        'مجھے اچھا لگا کہ تمہاری لکیریں ایک دوسرے سے مل رہی ہیں۔'),
  ],
  colour: [
    L('Which colour feels warm to you today?',
        'آج کون سا رنگ تمہیں گرم لگ رہا ہے؟'),
    L('Red is a brave colour. Let us use it here.',
        'لال ایک بہادر رنگ ہے۔ اسے یہاں لگائیں۔'),
    L('Blue is calm, like the sky before rain.',
        'نیلا پُرسکون ہے، جیسے بارش سے پہلے آسمان۔'),
    L('Keep your colours inside, slowly and gently.',
        'رنگ آرام سے اندر رکھو، جلدی نہیں۔'),
    L('Two colours side by side look beautiful.',
        'دو رنگ ساتھ ساتھ بہت خوبصورت لگتے ہیں۔'),
  ],
  fill: [
    L('Tap the shape and it fills up. Magic!',
        'شکل پر ہاتھ لگاؤ اور وہ بھر جائے گی۔ جادو!'),
    L('Tap again with another colour and see what happens.',
        'دوسرے رنگ سے پھر ہاتھ لگاؤ اور دیکھو کیا ہوتا ہے۔'),
    L('Fill the sky first, it is the biggest.',
        'پہلے آسمان بھرو، وہ سب سے بڑا ہے۔'),
    L('Every shape you fill is a small win.',
        'تم نے جو شکل بھری، وہ ایک چھوٹی جیت ہے۔'),
  ],
  games: [
    L('Games are for fun. No one is losing here.',
        'کھیل مزے کے لیے ہیں۔ یہاں کوئی نہیں ہارتا۔'),
    L('Look carefully, then tap gently.',
        'غور سے دیکھو، پھر آہستہ ہاتھ لگاؤ۔'),
    L('Take your time. The game can wait.',
        'جلدی نہ کرو۔ کھیل انتظار کر سکتا ہے۔'),
    L('You are thinking like a real artist.',
        'تم ایک سچے فنکار کی طرح سوچ رہے ہو۔'),
    L('One more try, just for the joy of it.',
        'ایک بار اور کوشش، صرف مزے کے لیے۔'),
  ],
  stories: [
    L('Sit comfortably. The story is starting.',
        'آرام سے بیٹھ جاؤ۔ کہانی شروع ہو رہی ہے۔'),
    L('Colour the page while you listen to me.',
        'میری بات سنتے سنتے صفحہ رنگو۔'),
    L('Every page has a new colour to find.',
        'ہر صفحے پر ایک نیا رنگ ملے گا۔'),
    L('Turn the page when your heart is ready.',
        'جب دل کہے تو صفحہ پلٹ دو۔'),
    L('Stories are drawings that talk.',
        'کہانیاں وہ تصویریں ہیں جو بولتی ہیں۔'),
  ],
  skills: [
    L('A new skill opens when the last one is done.',
        'پچھلا ہنر مکمل ہو تو نیا کھل جاتا ہے۔'),
    L('Stars are quiet. They come when you finish.',
        'ستارے خاموش ہوتے ہیں، کام کرنے پر آتے ہیں۔'),
    L('Show me your lines. I will wait patiently.',
        'مجھے اپنی لکیریں دکھاؤ۔ میں صبر سے انتظار کروں گی۔'),
    L('Busy fingers, calm heart.',
        'اُنگلیاں مصروف، دل پُرسکون۔'),
  ],
  learn: [
    L('Letters are drawings too, just very tidy ones.',
        'حروف بھی تصویریں ہیں، بس بہت سلیقے والی۔'),
    L('Trace slowly. Speed is not the goal.',
        'آہستہ لکھو۔ تیزی مقصد نہیں۔'),
    L('Round letters are like skipping ropes.',
        'گول حروف رسی جیسے ہوتے ہیں۔'),
    L('Say the letter softly as you trace it.',
        'لکھتے وقت حرف کو آہستہ سے کہو۔'),
  ],
  praise: [
    L('Wow! Your first lines are lovely.',
        'واہ! تمہاری پہلی لکیریں بہت پیاری ہیں۔'),
    L('Beautiful! Colours are your friends now.',
        'بہت خوب! رنگ اب تمہارے دوست ہیں۔'),
    L('Well done! You finished it. I am proud of you.',
        'شاباش! تم نے مکمل کر لیا۔ مجھے تم پر فخر ہے۔'),
    L('Look at that. You did it all by yourself.',
        'یہ دیکھو۔ یہ سب تم نے خود کیا۔'),
    L('Your picture is calm and full of colour.',
        'تمہاری تصویر پُرسکون اور رنگوں سے بھری ہے۔'),
  ],
  encourage: [
    L('It is okay. Mistakes help us learn.',
        'کوئی بات نہیں۔ غلطیاں سکھاتی ہیں۔'),
    L('Try again, gently.',
        'آہستہ سے دوبارہ کوشش کرو۔'),
    L('You do not have to hurry. I am here.',
        'جلدی کی ضرورت نہیں۔ میں یہیں ہوں۔'),
    L('Even quiet artists need a rest sometimes.',
        'خاموش فنکاروں کو بھی کبھی آرام چاہیے ہوتا ہے۔'),
  ],
  mistake: [
    L('That line went outside. It happens to me too.',
        'وہ لکیر باہر نکل گئی۔ میرے ساتھ بھی ہوتا ہے۔'),
    L('Mistakes are part of drawing, so we try again.',
        'غلطیاں ڈرائنگ کا حصہ ہیں، اس لیے دوبارہ کوشش کرتے ہیں۔'),
  ],
  goodbye: [
    L('Rest your eyes, then show your drawing to your parents.',
        'آنکھیں آرام دو، پھر اپنی تصویر والدین کو دکھاؤ۔'),
    L('Come back soon. The colours will wait.',
        'جلد واپس آنا۔ رنگ انتظار کریں گے۔'),
  ],
);

// ---------------------------------------------------------------------------
// Coco — the talking parrot. Words, colours, repeating after me.
// ---------------------------------------------------------------------------
const CharacterVoice _coco = CharacterVoice(
  home: [
    L('Hello hello! I am Coco! Say it with me: Red!',
        'ہیلو ہیلو! میں کوکو ہوں! میرے ساتھ کہو: لال!'),
    L('Squawk! You came! Now we talk and we colour.',
        'مَیں نے کہا تھا! تم آ گئے! اب ہم بولیں گے اور رنگ بھریں گے۔'),
    L('Say it with me: Laal — Red!',
        'میرے ساتھ کہو: لال — Red!'),
    L('Words are fun. Colours are fun. You are fun!',
        'الفاظ مزے دار ہیں، رنگ مزے دار ہیں، تم بھی مزے دار ہو!'),
  ],
  draw: [
    L('Squawk! Draw an apple. Seb! What colour will you choose?',
        'دیکھو! ایک سیب بناؤ۔ سیب! کون سا رنگ چنو گے؟'),
    L('Straight lines, wiggly lines, you can make them all.',
        'سیدھی لکیریں، ٹیڑھی لکیریں، سب بنا سکتے ہو۔'),
    L('Draw a circle. In my language it is gol.',
        'ایک گول بناؤ۔ میری زبان میں اُسے گول کہتے ہیں۔'),
    L('Every drawing has a name. Tell me yours.',
        'ہر تصویر کا ایک نام ہوتا ہے۔ مجھے اپنی تصویر کا نام بتاؤ۔'),
    L('A sun! In Urdu it is sooraj.',
        'ایک سورج! اردو میں اُسے سورج کہتے ہیں۔'),
    L('Your lines are like handwriting. Neat and happy.',
        'تمہاری لکیریں لکھائی جیسی ہیں۔ صاف اور خوش۔'),
  ],
  colour: [
    L('Red is laal. Blue is neela. Green is hara.',
        'لال — Red۔ نیلا — Blue۔ ہرا — Green۔'),
    L('Yellow is peela, like a ripe banana.',
        'پیلا وہ رنگ ہے جیسے پکا کیلا۔'),
    L('Orange! Narangi! Say it fast three times.',
        'نارنجی! Orange! تین بار تیز کہو۔'),
    L('Pink is gulabi, like your cheeks.',
        'گلابی، جیسے تمہارے گال۔'),
    L('Purple is jamuni. My tail has purple too.',
        'جامنی رنگ۔ میری دُم میں بھی جامنی ہے۔'),
  ],
  fill: [
    L('Fill the apple red and say laal with me.',
        'سیب کو لال بھرو اور میرے ساتھ کہو: لال!'),
    L('Tap, fill, say the word. Colour and language together!',
        'ہاتھ لگاؤ، بھرو، لفظ کہو۔ رنگ اور زبان ساتھ ساتھ!'),
    L('Fill the sea blue. In Urdu, samundar.',
        'سمندر کو نیلا بھرو۔ اُردو میں سمندر کہتے ہیں۔'),
    L('Each shape you fill gets a name. Tap it and I will tell you.',
        'ہر شکل کا ایک نام ہے۔ ہاتھ لگاؤ، میں نام بتاؤں گا۔'),
  ],
  games: [
    L('Guess the colour! Say it before you tap.',
        'رنگ پہچانو! ہاتھ لگانے سے پہلے نام کہو۔'),
    L('Memory game: look, remember, then tap.',
        'دیھان سے دیکھو، یاد رکھو، پھر ہاتھ لگاؤ۔'),
    L('Squawk! Matching colours speak the same language.',
        'جو رنگ ملتے ہیں، وہ ایک ہی زبان بولتے ہیں۔'),
    L('You are right! Say it out loud: right!',
        'بالکل ٹھیک! زور سے کہو: ٹھیک!'),
    L('A wrong tap is just practice for the next one.',
        'غلط جگہ پر ہاتھ لگنا، اگلی بار کی مشق ہے۔'),
  ],
  stories: [
    L('The story says the words. You colour the picture.',
        'کہانی الفاظ کہتی ہے، تم تصویر رنگتے ہو۔'),
    L('Listen to my voice and say the last word with me.',
        'میری آواز سنو اور آخری لفظ میرے ساتھ کہو۔'),
    L('In this story there is a green parrot. That is me!',
        'اس کہانی میں ہرا طوطا ہے۔ وہ میں ہوں!'),
    L('New words hide inside every story.',
        'ہر کہانی میں نئے الفاظ چھپے ہوتے ہیں۔'),
    L('Page by page, word by word. That is how we read.',
        'صفحہ صفحہ، لفظ لفظ۔ اسی طرح ہم پڑھتے ہیں۔'),
  ],
  skills: [
    L('Each new skill brings a new word with it.',
        'ہر نیا ہنر ایک نیا لفظ ساتھ لاتا ہے۔'),
    L('Squawk! Stars and words are both worth collecting.',
        'ستارے اور الفاظ، دونوں جمع کرنے کے قابل ہیں۔'),
    L('Finish one skill, then we say the new word together.',
        'ایک ہنر مکمل کرو، پھر ہم نیا لفظ ساتھ کہیں گے۔'),
    L('Practise makes the word yours. That is called malkiyat, ownership!',
        'مشق سے لفظ تمہارا ہو جاتا ہے۔ اُسے ملکیت کہتے ہیں!'),
  ],
  learn: [
    L('A — for Apple. Seb!',
        'A — Apple، یعنی سیب!'),
    L('B — for Ball. Gend! Say it with me.',
        'B — Ball، یعنی گیند! میرے ساتھ کہو۔'),
    L('C — for Cat. Billee! Do you like cats?',
        'C — Cat، یعنی بلی! تمہیں بلیاں پسند ہیں؟'),
    L('Count with me: one, two, three. Ek, do, teen!',
        'میرے ساتھ گنو: ایک، دو، تین۔'),
  ],
  praise: [
    L('Great speaking! You said it so well!',
        'بہت عمدہ! تم نے کتنا اچھا کہا!'),
    L('Wow wow! What a colourful picture!',
        'واہ واہ! کتنی رنگین تصویر!'),
    L('You are a colour superstar!',
        'تم رنگوں کے سپر اسٹار ہو!'),
    L('Perfect! You remembered the word.',
        'بالکل صحیح! تم نے لفظ یاد رکھا۔'),
    L('Squawk, squawk, well done!',
        'واہ! شاباش!'),
  ],
  encourage: [
    L('Try again, my friend. Coco believes in you!',
        'دوبارہ کوشش کرو دوست۔ کوکو تم پر اعتماد کرتا ہے!'),
    L('Everyone forgets a word sometimes. I do too.',
        'کبھی کبھی سب لفظ بھول جاتے ہیں۔ میں بھی بھولتا ہوں۔'),
    L('Slow words are clear words.',
        'آہستہ الفاظ صاف الفاظ ہوتے ہیں۔'),
    L('One more time. We say it together.',
        'ایک بار اور۔ ہم ساتھ کہیں گے۔'),
  ],
  mistake: [
    L('Oops! Wrong word. That is how we learn a new one.',
        'ارے! لفظ غلط تھا۔ اسی طرح نیا لفظ سیکھتے ہیں۔'),
    L('No problem! Say it again with me, slowly.',
        'کوئی مسئلہ نہیں! میرے ساتھ آہستہ دوبارہ کہو۔'),
  ],
  goodbye: [
    L('Bye bye! Rest your eyes and come back soon!',
        'الوداع! آنکھیں آرام دو اور جلد واپس آنا!'),
    L('Squawk! Practise one colour word with your parents today.',
        'آج والدین کے ساتھ رنگ کا ایک لفظ ضرور دہرانا۔'),
  ],
);

// ---------------------------------------------------------------------------
// Bobo — the kind bear. Shapes, numbers, gentle patience.
// ---------------------------------------------------------------------------
const CharacterVoice _bobo = CharacterVoice(
  home: [
    L('Hello! I am Bobo. One, two, three, let us count together!',
        'سلام! میں بوبو ہوں۔ ایک، دو، تین، آؤ مل کر گنیں!'),
    L('Big bear hug for you, little painter.',
        'چھوٹے مصور کے لیے بڑا سا بھالو جھپّی!'),
    L('My belly is round. Round is a shape!',
        'میرا پیٹ گول ہے۔ گول ایک شکل ہے!'),
    L('Slow is good. Slow is how bears do things.',
        'آہستہ اچھا ہے۔ بھالو ہر کام آہستہ کرتے ہیں۔'),
  ],
  draw: [
    L('Draw a circle first. Circle is my favourite.',
        'پہلے ایک گول بناؤ۔ گول مجھے سب سے پسند ہے۔'),
    L('Squares have four sides. Count them with me.',
        'مربع کے چار کنارے ہوتے ہیں۔ میرے ساتھ گنو۔'),
    L('Triangles are like little mountains, teen koney.',
        'تکونی پہاڑ جیسا ہوتا ہے، تین کونے۔'),
    L('Your line is long and strong. Like a tree.',
        'تمہاری لکیر لمبی اور مضبوط ہے، درخت کی طرح۔'),
    L('Make a small shape and a big one. Which is bigger?',
        'ایک چھوٹی شکل اور ایک بڑی بناؤ۔ کون سی بڑی ہے؟'),
    L('Drawing shapes is counting with your hand.',
        'شکلیں بنانا ہاتھ سے گننا ہے۔'),
  ],
  colour: [
    L('Colour the big shapes first, then the small ones.',
        'پہلے بڑی شکلیں رنگو، پھر چھوٹی۔'),
    L('One colour, two colours, three! Well counted.',
        'ایک رنگ، دو رنگ، تین! بہت اچھی گنتی۔'),
    L('Brown is my colour. It is warm like honey.',
        'بھورا میرا رنگ ہے۔ وہ شہد جیسا گرم ہے۔'),
    L('When two colours meet, they make a new friend colour.',
        'جب دو رنگ ملتے ہیں تو ایک نیا دوست رنگ بنتا ہے۔'),
    L('Keep the colour inside the shape, like a bear in his cave.',
        'رنگ شکل کے اندر رکھو، جیسے بھالو اپنے غار میں۔'),
  ],
  fill: [
    L('Tap the circle. Now it is full. One!',
        'گول پر ہاتھ لگاؤ۔ اب وہ بھر گیا۔ ایک!'),
    L('Count the shapes you fill today. One, two, three!',
        'آج جو شکلیں بھرو اُنہیں گنو۔ ایک، دو، تین!'),
    L('Big shape needs one tap. Small shape needs one tap too.',
        'بڑی شکل کے لیے ایک ہی لمس، چھوٹی کے لیے بھی ایک۔'),
    L('Filling shapes is like feeding each one a colour.',
        'شکل بھرنا ایسا ہے جیسے ہر ایک کو رنگ کھلانا۔'),
  ],
  games: [
    L('Shape hunt! Find the round one.',
        'شکل ڈھونڈو! گول والی تلاش کرو۔'),
    L('Count with me: one, two, three, four!',
        'میرے ساتھ گنو: ایک، دو، تین، چار!'),
    L('Which is bigger? Tap the bigger one.',
        'کون سی بڑی ہے؟ بڑی والی پر ہاتھ لگاؤ۔'),
    L('Memory is like a bear remembering where the honey is.',
        'یادداشت ایسا ہے جیسے بھالو کو یاد ہو شہد کہاں ہے۔'),
    L('You counted three! My paws are clapping.',
        'تم نے تین گنے! میرے پنجے تالیاں بجا رہے ہیں۔'),
  ],
  stories: [
    L('This story has three animals. Shall we count them?',
        'اس کہانی میں تین جانور ہیں۔ کیا ہم گنیں؟'),
    L('Bears listen with big ears. Ears like mine.',
        'بھالو بڑے کانوں سے سنتے ہیں۔ میرے جیسے کان۔'),
    L('The page has a mountain. Mountains are triangles.',
        'اس صفحے پر پہاڑ ہے۔ پہاڑ تکونی ہوتے ہیں۔'),
    L('Colour the big parts first, then the tiny parts.',
        'پہلے بڑے حصے رنگو، پھر چھوٹے۔'),
    L('Every story has a number hiding in it.',
        'ہر کہانی میں ایک عدد چھپا ہوتا ہے۔'),
  ],
  skills: [
    L('One skill at a time, like one honey pot at a time.',
        'ایک وقت میں ایک ہنر، جیسے ایک وقت میں ایک شہد کا برتن۔'),
    L('Three stars means you are a shape master.',
        'تین ستارے یعنی تم شکل کے ماہر ہو۔'),
    L('Shapes, numbers, colours — you can do it all.',
        'شکلیں، گنتی، رنگ — تم سب کر سکتے ہو۔'),
    L('Bear patience: try, rest, try again.',
        'بھالو صبر: کوشش، آرام، پھر کوشش۔'),
  ],
  learn: [
    L('This is one. Yak! One sun.',
        'یہ ایک ہے۔ ایک سورج۔'),
    L('Two is do. Two ears, like mine.',
        'دو۔ دو کان، میرے جیسے۔'),
    L('Five! Count my paws: five claws each.',
        'پانچ! میرے پنجے گنو: ہر پنجے پر پانچ۔'),
    L('Numbers are shapes you can count.',
        'اعداد وہ شکلیں ہیں جنہیں گن سکتے ہیں۔'),
  ],
  praise: [
    L('You counted right! Well done!',
        'تم نے صحیح گنا! شاباش!'),
    L('Big hug for my clever artist!',
        'میرے ہوشیار فنکار کے لیے بڑی جھپّی!'),
    L('Shapes, numbers, colours — you can do it all!',
        'شکلیں، گنتی، رنگ — تم سب کر سکتے ہو!'),
    L('Three stars for three good tries.',
        'تین اچھی کوششوں کے لیے تین ستارے۔'),
    L('My belly is happy. That means I am proud.',
        'میرا پیٹ خوش ہے۔ یعنی مجھے فخر ہے۔'),
  ],
  encourage: [
    L('Slowly, slowly. Bobo is right here with you.',
        'آہستہ آہستہ۔ بوبو یہیں تمہارے پاس ہے۔'),
    L('Bears fall too, then they get up.',
        'بھالو بھی گرتے ہیں، پھر اٹھ جاتے ہیں۔'),
    L('Count to three, then try again.',
        'تین تک گنو، پھر دوبارہ کوشش کرو۔'),
    L('It is alright. We have all the time.',
        'کوئی بات نہیں۔ ہمارے پاس بہت وقت ہے۔'),
  ],
  mistake: [
    L('The shape went wobbly. Wobbly is still a shape.',
        'شکل ٹیڑھی ہو گئی۔ ٹیڑھی بھی ایک شکل ہے۔'),
    L('One, two, three — breathe. Now try once more.',
        'ایک، دو، تین — سانس لو۔ اب ایک بار پھر کوشش کرو۔'),
  ],
  goodbye: [
    L('Time for a little rest. Show your drawing to your family!',
        'اب تھوڑا آرام۔ اپنی تصویر گھر والوں کو دکھاؤ!'),
    L('Sleepy bear says bye. See you soon!',
        'نیند بھرا بھالو کہتا ہے الوداع۔ جلد ملیں گے!'),
  ],
);

// ---------------------------------------------------------------------------
// Zimal — the girl friend. Confidence, feelings, manners, co-learner.
// ---------------------------------------------------------------------------
const CharacterVoice _zimal = CharacterVoice(
  home: [
    L('Hello! I am Zimal. Come on, let us make it together!',
        'سلام! میں زمّل ہوں۔ آؤ، مل کر بناتے ہیں!'),
    L('I was waiting for you. Shall we colour something?',
        'میں تمہارا انتظار کر رہی تھی۔ کچھ رنگ بھریں؟'),
    L('I am learning too. We can learn together.',
        'میں بھی سیکھ رہی ہوں۔ ہم ساتھ سیکھ سکتے ہیں۔'),
    L('My drawing is not perfect either. That is okay!',
        'میری ڈرائنگ بھی پرفیکٹ نہیں۔ کوئی بات نہیں!'),
  ],
  draw: [
    L('My line went outside. Oh well, I will try again.',
        'میری لکیر باہر نکل گئی۔ کوئی بات نہیں، دوبارہ کوشش کروں گی۔'),
    L('Which colour should I choose for my drawing? You tell me!',
        'میں اپنی ڈرائنگ کے لیے کون سا رنگ چنوں؟ تم بتاؤ!'),
    L('I like drawing flowers. What do you like?',
        'مجھے پھول بنانا پسند ہے۔ تمہیں کیا پسند ہے؟'),
    L('Let us draw slowly, like we have all day.',
        'آہستہ بنائیں، جیسے پورا دن سامنے ہے۔'),
    L('Can I copy your idea? It looks so nice.',
        'کیا میں تمہارا آئیڈیا کاپی کر سکتی ہوں؟ بہت اچھا لگ رہا ہے۔'),
    L('My favourite part is choosing the colours.',
        'مجھے سب سے زیادہ رنگ چننا پسند ہے۔'),
  ],
  colour: [
    L('Pink! Just like my bow. Do you like pink?',
        'گلابی! جیسا میرا بو۔ تمہیں گلابی پسند ہے؟'),
    L('Please may I have the blue one? Thank you!',
        'ذرا نیلا رنگ دے دو؟ شکریہ!'),
    L('You chose a lovely colour. I am happy for you.',
        'تم نے بہت خوبصورت رنگ چنا۔ مجھے خوشی ہوئی۔'),
    L('When I feel sad I use yellow. It makes me smile.',
        'جب میں اداس ہوتی ہوں تو پیلا استعمال کرتی ہوں۔ اُس سے مسکراہٹ آ جاتی ہے۔'),
    L('Shall we swap colours? Sharing is fun.',
        'رنگ بدلیں؟ بانٹنا مزے دار ہے۔'),
  ],
  fill: [
    L('I will fill the sky. You fill the flowers?',
        'میں آسمان بھروں گی۔ تم پھول بھرو گے؟'),
    L('Tap, fill, giggle. That is my favourite game.',
        'لمس، بھرائی، ہنسی۔ یہ میرا پسندیدہ کھیل ہے۔'),
    L('Sorry, I filled the wrong part. Now I fix it.',
        'معاف کرنا، میں نے غلط جگہ بھر دی۔ اب ٹھیک کرتی ہوں۔'),
    L('Look, we filled the whole page together!',
        'دیکھو، ہم نے پورا صفحہ مل کر بھر دیا!'),
  ],
  games: [
    L('Shall we take turns? You go first.',
        'باری باری کریں؟ پہلی باری تمہاری۔'),
    L('I lost this round. That is alright, I am still smiling.',
        'یہ باری میں ہار گئی۔ کوئی بات نہیں، میں پھر بھی مسکرا رہی ہوں۔'),
    L('That was a good try. Shall we play again?',
        'بہت اچھی کوشش تھی۔ دوبارہ کھیلیں؟'),
    L('Say please and I will help you with the next one.',
        'پلیز کہو تو اگلی بار میں مدد کروں گی۔'),
    L('Playing together is better than winning.',
        'ساتھ کھیلنا جیتنے سے بہتر ہے۔'),
  ],
  stories: [
    L('This story is about a girl like me.',
        'یہ کہانی میری جیسی ایک لڑکی کے بارے میں ہے۔'),
    L('I felt a little scared in this part. Did you?',
        'اس حصے میں مجھے تھوڑا ڈر لگا۔ تمہیں بھی؟'),
    L('The story says sorry. Saying sorry is brave.',
        'کہانی میں معافی مانگی گئی ہے۔ معافی مانگنا بہادری ہے۔'),
    L('Let us colour the page and then talk about it.',
        'آؤ صفحہ رنگيں، پھر اُس پر بات کریں۔'),
    L('I like the ending. It made me feel warm.',
        'مجھے اختتام پسند آیا۔ دل خوش ہو گیا۔'),
  ],
  skills: [
    L('A new skill is a little brave step.',
        'نیا ہنر ایک چھوٹا بہادر قدم ہے۔'),
    L('If it feels hard, we can ask for help. I do.',
        'اگر مشکل لگے تو مدد مانگ سکتے ہیں۔ میں مانگتی ہوں۔'),
    L('My first try was messy. My third try was lovely.',
        'میری پہلی کوشش بےترتیب تھی۔ تیسری بہت پیاری تھی۔'),
    L('Three stars! Can I clap for you?',
        'تین ستارے! کیا میں تمہارے لیے تالی بجا سکتی ہوں؟'),
  ],
  learn: [
    L('I got this letter wrong yesterday. Today I got it right.',
        'کل یہ حرف مجھ سے غلط ہوا تھا۔ آج صحیح ہو گیا۔'),
    L('Let us trace it together, then you do it alone.',
        'آؤ ساتھ لکھیں، پھر تم اکیلے کرو۔'),
    L('Numbers are like little songs.',
        'اعداد چھوٹے گانے جیسے ہوتے ہیں۔'),
    L('Can you teach me the one you just learned?',
        'جو تم نے ابھی سیکھا، کیا مجھے سکھاؤ گے؟'),
  ],
  praise: [
    L('That is so pretty! You have a kind and clever heart.',
        'یہ بہت خوبصورت ہے! تمہارا دل نرم اور ہوشیار ہے۔'),
    L('Thank you for sharing your colours with me!',
        'میرے ساتھ رنگ بانٹنے کا شکریہ!'),
    L('You did it! Please take a bow, superstar!',
        'تم نے کر دکھایا! ایک جھکاؤ، سپر اسٹار!'),
    L('I am a little jealous. Mine is not this neat.',
        'مجھے تھوڑی سی جلن ہو رہی ہے۔ میری اتنی صاف نہیں۔'),
    L('You helped me, thank you, friend!',
        'تم نے میری مدد کی، شکریہ دوست!'),
  ],
  encourage: [
    L('It is okay to feel stuck. Ask for help, then try again.',
        'رُک جانا ٹھیک ہے۔ مدد مانگو، پھر کوشش کرو۔'),
    L('I make mistakes too. We try again together.',
        'میں بھی غلطی کرتی ہوں۔ ہم ساتھ دوبارہ کوشش کرتے ہیں۔'),
    L('You do not have to be perfect. You have to be you.',
        'پرفیکٹ ہونا ضروری نہیں۔ تمہیں تم ہونا ہے۔'),
    L('Take a deep breath. I will wait.',
        'گہرا سانس لو۔ میں انتظار کروں گی۔'),
  ],
  mistake: [
    L('That was not how I planned it either. Let us fix it.',
        'میرے ساتھ بھی ایسا ہی ہوا تھا۔ آؤ ٹھیک کریں۔'),
    L('Saying "I will try again" is my favourite sentence.',
        'میرا پسندیدہ جملہ ہے: میں دوبارہ کوشش کروں گی۔'),
  ],
  goodbye: [
    L('Please rest your eyes. I will wait here for you.',
        'آنکھیں آرام دو۔ میں یہیں تمہارا انتظار کروں گی۔'),
    L('Bye friend! Tell your parents what you made today.',
        'الوداع دوست! آج جو بنایا وہ والدین کو بتاؤ۔'),
  ],
);

// ---------------------------------------------------------------------------
// Haroon — the curious boy. Letters, experiments, questions.
// ---------------------------------------------------------------------------
const CharacterVoice _haroon = CharacterVoice(
  home: [
    L('Hello! I am Haroon. Come on, let us try and see!',
        'سلام! میں ہارون ہوں۔ آؤ، کوشش کر کے دیکھتے ہیں!'),
    L('I have so many questions today. Do you?',
        'آج میرے پاس بہت سوال ہیں۔ تمہارے پاس بھی؟'),
    L('What shall we discover today, explorer?',
        'آج کیا دریافت کریں گے، کھوجی؟'),
    L('My turn to learn from you. Show me something.',
        'اب میری باری ہے تم سے سیکھنے کی۔ کچھ دکھاؤ۔'),
  ],
  draw: [
    L('A rocket! What is inside a rocket, do you think?',
        'ایک راکٹ! تمہارے خیال میں راکٹ کے اندر کیا ہوتا ہے؟'),
    L('Let me try drawing a dinosaur. It may be silly!',
        'میں ڈائنوسار بنانے کی کوشش کروں گا۔ شاید مضحکہ خیز بنے!'),
    L('What if we draw a house with two doors?',
        'کیا ہو اگر ہم دو دروازوں والا گھر بنائیں؟'),
    L('Your drawing makes me think of a story.',
        'تمہاری ڈرائنگ سے مجھے ایک کہانی یاد آ گئی۔'),
    L('Draw the biggest thing you can think of.',
        'سب سے بڑی چیز بناؤ جو تم سوچ سکو۔'),
    L('I wonder how a bird looks from above. Draw it and we will see!',
        'سوچو پرندہ اُوپر سے کیسا لگتا ہے۔ بناؤ اور دیکھیں!'),
  ],
  colour: [
    L('If we mix blue and yellow, what happens? Let us see… green!',
        'نیلا اور پیلا ملائیں تو کیا ہوگا؟ دیکھیں… ہرا!'),
    L('Why is the sky blue? My teacher says light does it.',
        'آسمان نیلا کیوں ہے؟ میری ٹیچر کہتی ہیں روشنی کرتی ہے۔'),
    L('Which colour is warm and which is cool? Feel them.',
        'کون سا رنگ گرم ہے اور کون سا ٹھنڈا؟ محسوس کرو۔'),
    L('Two colours make a brand new colour. That is science!',
        'دو رنگ مل کر نیا رنگ بناتے ہیں۔ یہ سائنس ہے!'),
    L('Let us colour the leaf green and the trunk brown.',
        'پتہ ہرا اور تنا بھورا رنگتے ہیں۔'),
  ],
  fill: [
    L('One tap and the whole shape fills. How does it know?',
        'ایک لمس اور پوری شکل بھر گئی۔ اُسے کیسے پتہ چلا؟'),
    L('Let us fill every star yellow and count them.',
        'ہر ستارہ پیلا بھریں اور گنیں۔'),
    L('If we fill the water blue, the fish will look happy.',
        'پانی نیلا بھریں تو مچھلی خوش لگے گی۔'),
    L('Filling is fast. Now let us fill slowly and see the difference.',
        'بھرنا تیز ہے۔ اب آہستہ بھریں اور فرق دیکھیں۔'),
  ],
  games: [
    L('Let us test an idea: tap the red one first.',
        'ایک آئیڈیا آزمائیں: پہلے لال پر ہاتھ لگاؤ۔'),
    L('Memory game! My memory is not always good.',
        'یادداشت کا کھیل! میری یادداشت ہمیشہ اچھی نہیں ہوتی۔'),
    L('What do you think comes next? Guess!',
        'تمہارے خیال میں آگے کیا آئے گا؟ اندازہ لگاؤ!'),
    L('We found it! Being curious works.',
        'ہمیں مل گیا! تجسس کام آتا ہے۔'),
    L('Let us try a different way this time.',
        'اس بار ایک اور طریقہ آزماتے ہیں۔'),
  ],
  stories: [
    L('This story is about space. I love space!',
        'یہ کہانی خلا کے بارے میں ہے۔ مجھے خلا بہت پسند ہے!'),
    L('Why did the character do that? What do you think?',
        'اُس کردار نے ایسا کیوں کیا؟ تم کیا سوچتے ہو؟'),
    L('Let us read the page and then colour it.',
        'صفحہ پڑھیں، پھر رنگ بھریں۔'),
    L('I want to know how the story ends. Shall we go on?',
        'میں جاننا چاہتا ہوں کہانی کیسے ختم ہوتی ہے۔ آگے چلیں؟'),
    L('Stories teach us things we have never seen.',
        'کہانیاں وہ سکھاتی ہیں جو ہم نے کبھی دیکھا نہیں۔'),
  ],
  skills: [
    L('A new skill is a new question to answer.',
        'نیا ہنر ایک نیا سوال ہے جس کا جواب دینا ہے۔'),
    L('Yesterday I could not do this. Today I can.',
        'کل یہ مجھ سے نہیں ہوتا تھا۔ آج ہو گیا۔'),
    L('Shall we try the hard one, just once?',
        'مشکل والا ایک بار آزمائیں؟'),
    L('Being wrong is how we find the right way.',
        'غلط ہونا ہمیں صحیح راستہ دکھاتا ہے۔'),
  ],
  learn: [
    L('This is Alif, straight and strong, just like you.',
        'یہ الف ہے، سیدھا اور مضبوط، تمہاری طرح۔'),
    L('This line is tricky. We will draw it slowly, slowly.',
        'یہ لکیر مشکل ہے۔ ہم اسے آہستہ آہستہ بنائیں گے۔'),
    L('Wow, you finished B! Now my turn, watch how I draw it.',
        'واہ، تم نے B مکمل کر لیا! اب میری باری، دیکھو میں کیسے بناتا ہوں۔'),
    L('Which letter do you like most? I like H, for Haroon!',
        'تمہیں کون سا حرف زیادہ پسند ہے؟ مجھے H پسند ہے، ہارون کے لیے!'),
  ],
  praise: [
    L('Wow! You found it yourself!',
        'واہ! تم نے خود ڈھونڈ لیا!'),
    L('Brilliant idea! What shall we discover next?',
        'شاندار آئیڈیا! اب آگے کیا دریافت کریں؟'),
    L('Mission complete, Captain Artist!',
        'مہم مکمل، کیپٹن فنکار!'),
    L('You asked a good question today. That is real learning.',
        'آج تم نے اچھا سوال پوچھا۔ یہی اصل سیکھنا ہے۔'),
    L('High five! You made my brain happy.',
        'تالی! تم نے میرا دماغ خوش کر دیا۔'),
  ],
  encourage: [
    L('Every explorer tries again. You can do it!',
        'ہر کھوجی دوبارہ کوشش کرتا ہے۔ تم کر سکتے ہو!'),
    L('If it is too hard, we can make it easier together.',
        'اگر زیادہ مشکل ہے تو ہم مل کر آسان کر سکتے ہیں۔'),
    L('Experiment failed? Great! Now we know one thing that does not work.',
        'تجربہ ناکام؟ بہت خوب! اب ہمیں ایک چیز معلوم ہے جو کام نہیں کرتی۔'),
    L('Curiosity needs patience. Both are yours.',
        'تجسس کو صبر چاہیے۔ دونوں تمہارے پاس ہیں۔'),
  ],
  mistake: [
    L('My drawing looks like a potato. I will try a dinosaur instead!',
        'میری ڈرائنگ آلو جیسی لگ رہی ہے۔ اب میں ڈائنوسار بناؤں گا!'),
    L('Wrong guess! What if we look at it from another side?',
        'اندازہ غلط! کیا ہو اگر دوسری طرف سے دیکھیں؟'),
  ],
  goodbye: [
    L('Rest time, explorer. Show your discovery to your parents!',
        'آرام کا وقت، کھوجی۔ اپنی دریافت والدین کو دکھاؤ!'),
    L('I have a new question for tomorrow. Come back!',
        'کل کے لیے نیا سوال لے کر آیا ہوں۔ واپس آنا!'),
  ],
);

/// All five friends' dialogue banks.
const Map<String, CharacterVoice> kVoices = {
  'noor': _noor,
  'coco': _coco,
  'bobo': _bobo,
  'zimal': _zimal,
  'haroon': _haroon,
};

/// Every line for one friend, in a flat list (used for rotating lines).
List<L> allLinesFor(String characterId) {
  final voice = kVoices[characterId] ?? _noor;
  return [
    ...voice.home,
    ...voice.draw,
    ...voice.colour,
    ...voice.fill,
    ...voice.games,
    ...voice.stories,
    ...voice.skills,
    ...voice.learn,
    ...voice.praise,
    ...voice.encourage,
    ...voice.mistake,
    ...voice.goodbye,
  ];
}
