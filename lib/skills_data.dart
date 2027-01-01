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
    required this.titleUr,
    required this.group,
    required this.promptEn,
    required this.promptUr,
    required this.character,
  });

  final String id;
  final String titleEn;
  final String titleUr;

  /// Skill group, e.g. 'Fine Motor', 'Colours', 'Storytelling'.
  final String group;

  final String promptEn;
  final String promptUr;

  /// Who leads the activity: noor, coco, bobo, zimal or haroon.
  final String character;
}

const List<DrawingSkill> kSkills = [
  DrawingSkill(
    id: "fm-01",
    titleEn: "Finger Dots",
    titleUr: "Ungli Ke Nuqtay",
    group: "Fine Motor",
    promptEn:
        "Dip your finger in paint and make ten dots in a row, then join them with a wiggly line.",
    promptUr:
        "Ungli rang mein dubo kar ek qataar mein das nuqtay banao, phir unhein tedhi medhi lakeer se jor do.",
    character: "noor",
  ),
  DrawingSkill(
    id: "fm-02",
    titleEn: "Trace the River",
    titleUr: "Darya Par Lakeer Chalao",
    group: "Fine Motor",
    promptEn:
        "Slowly trace the wavy river line with your crayon, staying inside the banks.",
    promptUr:
        "Apni crayon se darya ki lehrati lakeer par aahista aahista chalo, kinaron ke andar rehte hue.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "fm-03",
    titleEn: "Pinch and Stick Stars",
    titleUr: "Sitaray Chipkao",
    group: "Fine Motor",
    promptEn:
        "Pinch each paper star between two fingers and stick it anywhere in the night sky.",
    promptUr:
        "Har kaghaz ka sitara do ungliyon se pakro aur raat ke aasmaan mein kahin bhi chipka do.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "fm-04",
    titleEn: "Big Circles, Small Circles",
    titleUr: "Baray Gheray, Chhotay Gheray",
    group: "Fine Motor",
    promptEn:
        "Draw three big circles and three tiny circles. Can you put a tiny one inside a big one?",
    promptUr:
        "Teen baray gheray aur teen chhotay gheray banao. Kya tum chhota ghera baray ke andar bana sakte ho?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "fm-05",
    titleEn: "Cut Along the Path",
    titleUr: "Rastay Par Kaato",
    group: "Fine Motor",
    promptEn:
        "With safe scissors, snip along the dotted path to help the rabbit reach the carrot.",
    promptUr:
        "Mehfooz qainchi se nuqton wale rastay par kaato taake khargosh gajar tak pohanch jaye.",
    character: "noor",
  ),
  DrawingSkill(
    id: "fm-06",
    titleEn: "Dot to Dot Fish",
    titleUr: "Nuqtay Jor Kar Machli",
    group: "Fine Motor",
    promptEn: "Join the dots from 1 to 10 and see which sea friend appears.",
    promptUr:
        "1 se 10 tak nuqtay joro aur dekho samandar ka kaun sa dost saamne aata hai.",
    character: "coco",
  ),
  DrawingSkill(
    id: "fm-07",
    titleEn: "Scribble Clouds",
    titleUr: "Badal Bharo",
    group: "Fine Motor",
    promptEn:
        "Fill each cloud with soft round scribbles, round and round like cotton candy.",
    promptUr:
        "Har badal ko naram gol gol lakeeron se bharo, bilkul budhi ke baal ki tarah gol gol.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "ls-01",
    titleEn: "Straight and Wiggly",
    titleUr: "Seedhi aur Tedhi Lakeerein",
    group: "Lines & Shapes",
    promptEn:
        "Draw two straight lines like a road, then two wiggly lines like a snake.",
    promptUr:
        "Do seedhi lakeerein sarak ki tarah banao, phir do tedhi medhi lakeerein saanp ki tarah.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ls-02",
    titleEn: "Shape House",
    titleUr: "Shaklon Wala Ghar",
    group: "Lines & Shapes",
    promptEn:
        "Build a house from a square, a triangle roof, and a circle window.",
    promptUr: "Ek murabba, tikoni chhat aur gol khirki se ghar banao.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "ls-03",
    titleEn: "Zigzag Mountains",
    titleUr: "Zigzag Pahar",
    group: "Lines & Shapes",
    promptEn:
        "Make zigzag lines across the page to grow a whole mountain range.",
    promptUr:
        "Safhay par zigzag lakeerein banao taake paharon ka poora silsila ban jaye.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ls-04",
    titleEn: "Circle Sun, Triangle Tree",
    titleUr: "Gol Sooraj, Tikona Darakht",
    group: "Lines & Shapes",
    promptEn:
        "Draw a circle sun with triangle rays and a triangle tree beside it.",
    promptUr:
        "Gol sooraj banao tikoni kirnon ke saath, aur uske paas ek tikona darakht bhi.",
    character: "noor",
  ),
  DrawingSkill(
    id: "ls-05",
    titleEn: "Rectangle Train",
    titleUr: "Mustateel Rail Gaari",
    group: "Lines & Shapes",
    promptEn:
        "Link four rectangles together to make a train, then add circle wheels.",
    promptUr:
        "Chaar mustateel jor kar rail gaari banao, phir gol pahiye lagao.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ls-06",
    titleEn: "Spiral Snail",
    titleUr: "Gol Ghumta Ghonga",
    group: "Lines & Shapes",
    promptEn:
        "Draw a spiral that goes round and round, then give it a snail head and smile.",
    promptUr:
        "Ek aisi lakeer banao jo gol gol ghoomti jaye, phir use ghongay ka sar aur muskurahat do.",
    character: "coco",
  ),
  DrawingSkill(
    id: "ls-07",
    titleEn: "Shape Robot",
    titleUr: "Shaklon Wala Robot",
    group: "Lines & Shapes",
    promptEn:
        "Make a robot using only squares, rectangles and circles. How many shapes did you use?",
    promptUr:
        "Sirf murabbay, mustateel aur gheron se robot banao. Tum ne kitni shaklein istemal keen?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "co-01",
    titleEn: "Rainbow Order",
    titleUr: "Qaus-e-Qazah Ki Tarteeb",
    group: "Colours",
    promptEn:
        "Colour the rainbow stripes one by one. Say each colour name out loud as you go.",
    promptUr:
        "Qaus-e-qazah ki pattiyan ek ek karke rango. Har rang ka naam zor se bolo.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "co-02",
    titleEn: "Warm Sun, Cool Sea",
    titleUr: "Garam Sooraj, Thanda Samandar",
    group: "Colours",
    promptEn:
        "Colour the sun with warm reds and yellows, and the sea with cool blues and greens.",
    promptUr:
        "Sooraj ko garam laal aur peelay rangon se rango, aur samandar ko thanday neelay aur haray rangon se.",
    character: "coco",
  ),
  DrawingSkill(
    id: "co-03",
    titleEn: "Mix a New Colour",
    titleUr: "Naya Rang Banao",
    group: "Colours",
    promptEn:
        "Mix blue and yellow paint together. What new colour did you discover? Paint a leaf with it.",
    promptUr:
        "Neelay aur peelay rang ko milao. Kaun sa naya rang bana? Us se ek patta rango.",
    character: "noor",
  ),
  DrawingSkill(
    id: "co-04",
    titleEn: "One Colour World",
    titleUr: "Ek Rang Ki Duniya",
    group: "Colours",
    promptEn:
        "Choose your favourite colour and draw a whole picture using only its light and dark shades.",
    promptUr:
        "Apna pasandeeda rang chuno aur sirf uske halkay aur gehre rangon se poori tasveer banao.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "co-05",
    titleEn: "Colour Hunt",
    titleUr: "Rang Ki Talaash",
    group: "Colours",
    promptEn:
        "Find something red, something green and something blue around you, then draw all three.",
    promptUr:
        "Apne aas paas koi laal, koi hari aur koi neeli cheez dhoondo, phir teeno ki tasveer banao.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "co-06",
    titleEn: "Sunset Sky",
    titleUr: "Shaam Ka Aasmaan",
    group: "Colours",
    promptEn:
        "Blend orange, pink and purple across the sky to paint a sleepy sunset.",
    promptUr:
        "Aasmaan par narangi, gulabi aur jamni rang mila kar neend bhari shaam banao.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "pa-01",
    titleEn: "Dot Dot Dash",
    titleUr: "Nuqta Nuqta Lakeer",
    group: "Patterns",
    promptEn:
        "Repeat dot, dot, dash along the border until it goes all the way around.",
    promptUr:
        "Kinare par nuqta, nuqta, lakeer dohraye jao jab tak poora kinara mukammal na ho jaye.",
    character: "coco",
  ),
  DrawingSkill(
    id: "pa-02",
    titleEn: "Stripey Scarf",
    titleUr: "Dhari Daar Scarf",
    group: "Patterns",
    promptEn:
        "Colour the scarf with stripes that repeat: red, yellow, red, yellow.",
    promptUr: "Scarf ko dohrati dhariyon se rango: laal, peela, laal, peela.",
    character: "noor",
  ),
  DrawingSkill(
    id: "pa-03",
    titleEn: "Spotty Ladybird",
    titleUr: "Nuqton Wali Ladybird",
    group: "Patterns",
    promptEn:
        "Give the ladybird spots in a pattern: big, small, big, small on each wing.",
    promptUr:
        "Ladybird ko tarteeb se nuqtay do: har par par bara, chhota, bara, chhota.",
    character: "coco",
  ),
  DrawingSkill(
    id: "pa-04",
    titleEn: "Checker Blanket",
    titleUr: "Chaukor Kambal",
    group: "Patterns",
    promptEn:
        "Colour the blanket squares like a chessboard, one dark, one light, again and again.",
    promptUr:
        "Kambal ke chaukor khanon ko shatranj ki tarah rango, ek gehra, ek halka, baar baar.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "pa-05",
    titleEn: "Flower Chain",
    titleUr: "Phoolon Ki Zanjeer",
    group: "Patterns",
    promptEn:
        "Draw a chain of flowers that repeats: tulip, daisy, tulip, daisy, across the garden.",
    promptUr:
        "Bagh mein phoolon ki zanjeer banao jo dohrati jaye: gul-e-lala, gulbahar, gul-e-lala, gulbahar.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "pa-06",
    titleEn: "Waves and Zigzags",
    titleUr: "Lehrein aur Zigzag",
    group: "Patterns",
    promptEn:
        "Fill the sea with rows of waves, then rows of zigzags, taking turns.",
    promptUr:
        "Samandar ko lehron ki qataaron aur zigzag ki qataaron se baari baari bharo.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "na-01",
    titleEn: "My Favourite Tree",
    titleUr: "Mera Pasandeeda Darakht",
    group: "Nature",
    promptEn:
        "Draw a tree with a thick trunk, many branches, and fruit hanging down.",
    promptUr:
        "Ek darakht banao motay tanay, bohat si tehniyon aur lataktay phalon ke saath.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "na-02",
    titleEn: "Rain and Puddles",
    titleUr: "Baarish aur Pani Ke Gadhay",
    group: "Nature",
    promptEn:
        "Draw rain falling from a cloud and big puddles for splashing boots.",
    promptUr:
        "Badal se girti baarish banao aur booton ke chhapakne ke liye baray pani ke gadhay bhi.",
    character: "noor",
  ),
  DrawingSkill(
    id: "na-03",
    titleEn: "Mountain Morning",
    titleUr: "Pahar Ki Subah",
    group: "Nature",
    promptEn:
        "Draw tall mountains with snow on top and a small sun peeking between them.",
    promptUr:
        "Unchay pahar banao jinki chotiyon par barf ho aur darmiyan se chhota sooraj jhank raha ho.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "na-04",
    titleEn: "Garden of Five Flowers",
    titleUr: "Paanch Phoolon Ka Bagh",
    group: "Nature",
    promptEn:
        "Draw five different flowers, each with its own colour and shape.",
    promptUr:
        "Paanch mukhtalif phool banao, har ek ka apna rang aur apni shakal ho.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "na-05",
    titleEn: "River Journey",
    titleUr: "Darya Ka Safar",
    group: "Nature",
    promptEn:
        "Draw a river winding from the mountains, past trees, all the way to the sea.",
    promptUr:
        "Ek darya banao jo paharon se nikal kar darakhton ke paas se guzarta samandar tak jaye.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "na-06",
    titleEn: "Night Sky",
    titleUr: "Raat Ka Aasmaan",
    group: "Nature",
    promptEn:
        "Draw the moon, ten stars, and one shooting star with a long tail.",
    promptUr: "Chaand, das sitaray aur ek lambi dum wala tootta sitara banao.",
    character: "noor",
  ),
  DrawingSkill(
    id: "ap-01",
    titleEn: "Happy Cat Face",
    titleUr: "Khush Billi Ka Chehra",
    group: "Animals & People",
    promptEn: "Draw a cat face with triangle ears, whiskers, and a big smile.",
    promptUr:
        "Billi ka chehra banao tikonay kaanon, moonchhon aur bari muskurahat ke saath.",
    character: "noor",
  ),
  DrawingSkill(
    id: "ap-02",
    titleEn: "My Family",
    titleUr: "Mera Khandaan",
    group: "Animals & People",
    promptEn:
        "Draw the people in your family holding hands. Who is the tallest?",
    promptUr:
        "Apne khandaan ke logon ko haath pakray hue banao. Sab se lamba kaun hai?",
    character: "zimal",
  ),
  DrawingSkill(
    id: "ap-03",
    titleEn: "Bird on a Branch",
    titleUr: "Tehni Par Parinda",
    group: "Animals & People",
    promptEn:
        "Draw a round bird sitting on a branch with leaves and a tiny nest.",
    promptUr:
        "Ek gol parinda banao jo tehni par baitha ho, patton aur chhotay ghoslay ke saath.",
    character: "coco",
  ),
  DrawingSkill(
    id: "ap-04",
    titleEn: "Elephant Parade",
    titleUr: "Haathiyon Ki Parade",
    group: "Animals & People",
    promptEn: "Draw two elephants walking in a line, one big and one small.",
    promptUr:
        "Do haathi ek qataar mein chaltay hue banao, ek bara aur ek chhota.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "ap-05",
    titleEn: "Me and My Friend",
    titleUr: "Main Aur Mera Dost",
    group: "Animals & People",
    promptEn: "Draw yourself and your best friend playing your favourite game.",
    promptUr:
        "Apni aur apne sab se achay dost ki tasveer banao apna pasandeeda khel kheltay hue.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ap-06",
    titleEn: "Fish Friends",
    titleUr: "Machli Dost",
    group: "Animals & People",
    promptEn:
        "Draw three fish swimming together, each a different size and colour.",
    promptUr:
        "Teen machliyan saath tairti hui banao, har ek ka size aur rang mukhtalif ho.",
    character: "coco",
  ),
  DrawingSkill(
    id: "im-01",
    titleEn: "Castle in the Clouds",
    titleUr: "Badalon Mein Mehal",
    group: "Imagination",
    promptEn:
        "Draw a castle floating on clouds with flags and a rainbow bridge.",
    promptUr:
        "Badalon par tairta mehal banao jhandon aur qaus-e-qazah ke pul ke saath.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "im-02",
    titleEn: "Rocket to the Moon",
    titleUr: "Chaand Tak Rocket",
    group: "Imagination",
    promptEn:
        "Draw a rocket flying to the moon. Who is waving from the window?",
    promptUr:
        "Chaand ki taraf urta rocket banao. Khirki se kaun haath hila raha hai?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "im-03",
    titleEn: "Magic Garden",
    titleUr: "Jadooi Bagh",
    group: "Imagination",
    promptEn:
        "Draw flowers taller than houses and butterflies as big as birds.",
    promptUr: "Ghar se unchay phool aur parindon jitni bari titliyan banao.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "im-04",
    titleEn: "Underwater House",
    titleUr: "Pani Ke Neeche Ghar",
    group: "Imagination",
    promptEn: "Draw a house under the sea where fish look through the windows.",
    promptUr:
        "Samandar ke neeche ek ghar banao jahan machliyan khirkiyon se andar jhankti hon.",
    character: "coco",
  ),
  DrawingSkill(
    id: "im-05",
    titleEn: "Superhero Me",
    titleUr: "Super Hero Main",
    group: "Imagination",
    promptEn:
        "Draw yourself as a superhero with a cape. What is your super power?",
    promptUr:
        "Khud ko chadar wale super hero ki tarah banao. Tumhari super taaqat kya hai?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "im-06",
    titleEn: "Dragon Friend",
    titleUr: "Dragon Dost",
    group: "Imagination",
    promptEn: "Draw a friendly dragon who breathes bubbles instead of fire.",
    promptUr: "Ek dostana dragon banao jo aag ki bajaye bulbulay nikaalta ho.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "st-01",
    titleEn: "The Lost Balloon",
    titleUr: "Khoya Hua Ghubbara",
    group: "Storytelling",
    promptEn: "Draw a balloon flying away over the houses. Where will it land?",
    promptUr: "Gharoon ke upar urta ghubbara banao. Yeh kahan ja kar utrega?",
    character: "noor",
  ),
  DrawingSkill(
    id: "st-02",
    titleEn: "Bear Finds Honey",
    titleUr: "Bhalu Ko Shehed Mila",
    group: "Storytelling",
    promptEn:
        "Draw Bobo finding a honey pot under a tree. Show his happy face.",
    promptUr:
        "Bobo ko darakht ke neeche shehed ka bartan milta hua banao. Uska khush chehra dikhao.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "st-03",
    titleEn: "Coco Learns to Swim",
    titleUr: "Coco Tairna Seekhta Hai",
    group: "Storytelling",
    promptEn: "Draw Coco the parrot splashing in a pond with duck friends.",
    promptUr:
        "Coco totay ko batakh doston ke saath talaab mein chhapaktay hue banao.",
    character: "coco",
  ),
  DrawingSkill(
    id: "st-04",
    titleEn: "The Rainy Picnic",
    titleUr: "Baarish Wali Picnic",
    group: "Storytelling",
    promptEn: "Draw a picnic under a big umbrella while rain falls all around.",
    promptUr:
        "Baray chatay ke neeche picnic banao jabke chaaron taraf baarish ho rahi ho.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "st-05",
    titleEn: "Noor Plants a Seed",
    titleUr: "Noor Beej Boti Hai",
    group: "Storytelling",
    promptEn:
        "Draw Noor planting a tiny seed, then draw the flower it grows into.",
    promptUr:
        "Noor ko chhota sa beej botay hue banao, phir woh phool bhi banao jo us se ugta hai.",
    character: "noor",
  ),
  DrawingSkill(
    id: "st-06",
    titleEn: "Draw Your Day",
    titleUr: "Apna Din Banao",
    group: "Storytelling",
    promptEn:
        "Draw three pictures of your day: morning, afternoon and night, like a comic.",
    promptUr:
        "Apne din ki teen tasveerein banao: subah, dopahar aur raat, comic ki tarah.",
    character: "haroon",
  ),
];
