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
  });

  final String id;
  final String titleEn;

  /// Skill group, e.g. 'Fine Motor', 'Colours', 'Storytelling'.
  final String group;

  final String promptEn;

  /// Who leads the activity: noor, coco, bobo, zimal or haroon.
  final String character;
}

const List<DrawingSkill> kSkills = [
  DrawingSkill(
    id: "fm-01",
    titleEn: "Finger Dots",
    group: "Fine Motor",
    promptEn:
        "Dip your finger in paint and make ten dots in a row, then join them with a wiggly line.",
    character: "noor",
  ),
  DrawingSkill(
    id: "fm-02",
    titleEn: "Trace the River",
    group: "Fine Motor",
    promptEn:
        "Slowly trace the wavy river line with your crayon, staying inside the banks.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "fm-03",
    titleEn: "Pinch and Stick Stars",
    group: "Fine Motor",
    promptEn:
        "Pinch each paper star between two fingers and stick it anywhere in the night sky.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "fm-04",
    titleEn: "Big Circles, Small Circles",
    group: "Fine Motor",
    promptEn:
        "Draw three big circles and three tiny circles. Can you put a tiny one inside a big one?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "fm-05",
    titleEn: "Cut Along the Path",
    group: "Fine Motor",
    promptEn:
        "With safe scissors, snip along the dotted path to help the rabbit reach the carrot.",
    character: "noor",
  ),
  DrawingSkill(
    id: "fm-06",
    titleEn: "Dot to Dot Fish",
    group: "Fine Motor",
    promptEn: "Join the dots from 1 to 10 and see which sea friend appears.",
    character: "coco",
  ),
  DrawingSkill(
    id: "fm-07",
    titleEn: "Scribble Clouds",
    group: "Fine Motor",
    promptEn:
        "Fill each cloud with soft round scribbles, round and round like cotton candy.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "ls-01",
    titleEn: "Straight and Wiggly",
    group: "Lines & Shapes",
    promptEn:
        "Draw two straight lines like a road, then two wiggly lines like a snake.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ls-02",
    titleEn: "Shape House",
    group: "Lines & Shapes",
    promptEn:
        "Build a house from a square, a triangle roof, and a circle window.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "ls-03",
    titleEn: "Zigzag Mountains",
    group: "Lines & Shapes",
    promptEn:
        "Make zigzag lines across the page to grow a whole mountain range.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ls-04",
    titleEn: "Circle Sun, Triangle Tree",
    group: "Lines & Shapes",
    promptEn:
        "Draw a circle sun with triangle rays and a triangle tree beside it.",
    character: "noor",
  ),
  DrawingSkill(
    id: "ls-05",
    titleEn: "Rectangle Train",
    group: "Lines & Shapes",
    promptEn:
        "Link four rectangles together to make a train, then add circle wheels.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ls-06",
    titleEn: "Spiral Snail",
    group: "Lines & Shapes",
    promptEn:
        "Draw a spiral that goes round and round, then give it a snail head and smile.",
    character: "coco",
  ),
  DrawingSkill(
    id: "ls-07",
    titleEn: "Shape Robot",
    group: "Lines & Shapes",
    promptEn:
        "Make a robot using only squares, rectangles and circles. How many shapes did you use?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "co-01",
    titleEn: "Rainbow Order",
    group: "Colours",
    promptEn:
        "Colour the rainbow stripes one by one. Say each colour name out loud as you go.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "co-02",
    titleEn: "Warm Sun, Cool Sea",
    group: "Colours",
    promptEn:
        "Colour the sun with warm reds and yellows, and the sea with cool blues and greens.",
    character: "coco",
  ),
  DrawingSkill(
    id: "co-03",
    titleEn: "Mix a New Colour",
    group: "Colours",
    promptEn:
        "Mix blue and yellow paint together. What new colour did you discover? Paint a leaf with it.",
    character: "noor",
  ),
  DrawingSkill(
    id: "co-04",
    titleEn: "One Colour World",
    group: "Colours",
    promptEn:
        "Choose your favourite colour and draw a whole picture using only its light and dark shades.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "co-05",
    titleEn: "Colour Hunt",
    group: "Colours",
    promptEn:
        "Find something red, something green and something blue around you, then draw all three.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "co-06",
    titleEn: "Sunset Sky",
    group: "Colours",
    promptEn:
        "Blend orange, pink and purple across the sky to paint a sleepy sunset.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "pa-01",
    titleEn: "Dot Dot Dash",
    group: "Patterns",
    promptEn:
        "Repeat dot, dot, dash along the border until it goes all the way around.",
    character: "coco",
  ),
  DrawingSkill(
    id: "pa-02",
    titleEn: "Stripey Scarf",
    group: "Patterns",
    promptEn:
        "Colour the scarf with stripes that repeat: red, yellow, red, yellow.",
    character: "noor",
  ),
  DrawingSkill(
    id: "pa-03",
    titleEn: "Spotty Ladybird",
    group: "Patterns",
    promptEn:
        "Give the ladybird spots in a pattern: big, small, big, small on each wing.",
    character: "coco",
  ),
  DrawingSkill(
    id: "pa-04",
    titleEn: "Checker Blanket",
    group: "Patterns",
    promptEn:
        "Colour the blanket squares like a chessboard, one dark, one light, again and again.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "pa-05",
    titleEn: "Flower Chain",
    group: "Patterns",
    promptEn:
        "Draw a chain of flowers that repeats: tulip, daisy, tulip, daisy, across the garden.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "pa-06",
    titleEn: "Waves and Zigzags",
    group: "Patterns",
    promptEn:
        "Fill the sea with rows of waves, then rows of zigzags, taking turns.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "na-01",
    titleEn: "My Favourite Tree",
    group: "Nature",
    promptEn:
        "Draw a tree with a thick trunk, many branches, and fruit hanging down.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "na-02",
    titleEn: "Rain and Puddles",
    group: "Nature",
    promptEn:
        "Draw rain falling from a cloud and big puddles for splashing boots.",
    character: "noor",
  ),
  DrawingSkill(
    id: "na-03",
    titleEn: "Mountain Morning",
    group: "Nature",
    promptEn:
        "Draw tall mountains with snow on top and a small sun peeking between them.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "na-04",
    titleEn: "Garden of Five Flowers",
    group: "Nature",
    promptEn:
        "Draw five different flowers, each with its own colour and shape.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "na-05",
    titleEn: "River Journey",
    group: "Nature",
    promptEn:
        "Draw a river winding from the mountains, past trees, all the way to the sea.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "na-06",
    titleEn: "Night Sky",
    group: "Nature",
    promptEn:
        "Draw the moon, ten stars, and one shooting star with a long tail.",
    character: "noor",
  ),
  DrawingSkill(
    id: "ap-01",
    titleEn: "Happy Cat Face",
    group: "Animals & People",
    promptEn: "Draw a cat face with triangle ears, whiskers, and a big smile.",
    character: "noor",
  ),
  DrawingSkill(
    id: "ap-02",
    titleEn: "My Family",
    group: "Animals & People",
    promptEn:
        "Draw the people in your family holding hands. Who is the tallest?",
    character: "zimal",
  ),
  DrawingSkill(
    id: "ap-03",
    titleEn: "Bird on a Branch",
    group: "Animals & People",
    promptEn:
        "Draw a round bird sitting on a branch with leaves and a tiny nest.",
    character: "coco",
  ),
  DrawingSkill(
    id: "ap-04",
    titleEn: "Elephant Parade",
    group: "Animals & People",
    promptEn: "Draw two elephants walking in a line, one big and one small.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "ap-05",
    titleEn: "Me and My Friend",
    group: "Animals & People",
    promptEn: "Draw yourself and your best friend playing your favourite game.",
    character: "haroon",
  ),
  DrawingSkill(
    id: "ap-06",
    titleEn: "Fish Friends",
    group: "Animals & People",
    promptEn:
        "Draw three fish swimming together, each a different size and colour.",
    character: "coco",
  ),
  DrawingSkill(
    id: "im-01",
    titleEn: "Castle in the Clouds",
    group: "Imagination",
    promptEn:
        "Draw a castle floating on clouds with flags and a rainbow bridge.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "im-02",
    titleEn: "Rocket to the Moon",
    group: "Imagination",
    promptEn:
        "Draw a rocket flying to the moon. Who is waving from the window?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "im-03",
    titleEn: "Magic Garden",
    group: "Imagination",
    promptEn:
        "Draw flowers taller than houses and butterflies as big as birds.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "im-04",
    titleEn: "Underwater House",
    group: "Imagination",
    promptEn: "Draw a house under the sea where fish look through the windows.",
    character: "coco",
  ),
  DrawingSkill(
    id: "im-05",
    titleEn: "Superhero Me",
    group: "Imagination",
    promptEn:
        "Draw yourself as a superhero with a cape. What is your super power?",
    character: "haroon",
  ),
  DrawingSkill(
    id: "im-06",
    titleEn: "Dragon Friend",
    group: "Imagination",
    promptEn: "Draw a friendly dragon who breathes bubbles instead of fire.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "st-01",
    titleEn: "The Lost Balloon",
    group: "Storytelling",
    promptEn: "Draw a balloon flying away over the houses. Where will it land?",
    character: "noor",
  ),
  DrawingSkill(
    id: "st-02",
    titleEn: "Bear Finds Honey",
    group: "Storytelling",
    promptEn:
        "Draw Bobo finding a honey pot under a tree. Show his happy face.",
    character: "bobo",
  ),
  DrawingSkill(
    id: "st-03",
    titleEn: "Coco Learns to Swim",
    group: "Storytelling",
    promptEn: "Draw Coco the parrot splashing in a pond with duck friends.",
    character: "coco",
  ),
  DrawingSkill(
    id: "st-04",
    titleEn: "The Rainy Picnic",
    group: "Storytelling",
    promptEn: "Draw a picnic under a big umbrella while rain falls all around.",
    character: "zimal",
  ),
  DrawingSkill(
    id: "st-05",
    titleEn: "Noor Plants a Seed",
    group: "Storytelling",
    promptEn:
        "Draw Noor planting a tiny seed, then draw the flower it grows into.",
    character: "noor",
  ),
  DrawingSkill(
    id: "st-06",
    titleEn: "Draw Your Day",
    group: "Storytelling",
    promptEn:
        "Draw three pictures of your day: morning, afternoon and night, like a comic.",
    character: "haroon",
  ),
];
