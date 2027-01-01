/// The five avatar friends: identity, personality, scripted dialogues.
///
/// Voice clips are generated per character (own voice each) in
/// English under assets/audio/voices/<id>/.
class Character {
  const Character({
    required this.id,
    required this.nameEn,
    required this.roleEn,
    required this.catchphraseEn,
  });

  final String id;
  final String nameEn;
  final String roleEn;
  final String catchphraseEn;

  String get imageAsset => 'assets/avatars/individual/$id-final.png';
  String get animationAsset => 'assets/avatars/animations/$id-animation.mp4';
  String voiceClip(String key) => 'audio/voices/$id/$key.mp3';
}

const List<Character> kCharacters = [
  Character(
    id: 'noor',
    nameEn: 'Noor',
    roleEn: 'Calm guide — colours and focus',
    catchphraseEn: 'Slowly, colours are your friends.',
  ),
  Character(
    id: 'coco',
    nameEn: 'Coco',
    roleEn: 'Words and colours friend',
    catchphraseEn: 'Say it with me: Red!',
  ),
  Character(
    id: 'bobo',
    nameEn: 'Bobo',
    roleEn: 'Shapes and numbers bear',
    catchphraseEn: "One, two, three… let's count together.",
  ),
  Character(
    id: 'zimal',
    nameEn: 'Zimal',
    roleEn: 'Confidence, feelings and manners',
    catchphraseEn: "Come on, let's make it together!",
  ),
  Character(
    id: 'haroon',
    nameEn: 'Haroon',
    roleEn: 'Curiosity and letters',
    catchphraseEn: "Come on, let's try and see!",
  ),
];

Character characterById(String id) =>
    kCharacters.firstWhere((c) => c.id == id, orElse: () => kCharacters.first);

/// Scripted dialogue bank. Every line a character can say, in English
/// (voiced; also shown as bubble text).
/// No open AI chat with children — only these approved lines.
class Dialogue {
  const Dialogue(this.en);
  final String en;
}

const Map<String, Map<String, Dialogue>> kDialogues = {
  'noor': {
    'greeting': Dialogue(
      "Hello! I am Noor. Let's add some colours together!",
    ),
    'praise1': Dialogue(
      'Wow! Your first line. Well done, little artist!',
    ),
    'praise2': Dialogue(
      'Beautiful! Slowly, colours are your friends.',
    ),
    'praise3': Dialogue(
      'Well done! You finished it. I am so proud of you!',
    ),
    'encourage': Dialogue(
      "It's okay. Mistakes help us learn. Try again, gently.",
    ),
    'goodbye': Dialogue(
      'Rest your eyes, drink some water, and show your artwork to your parents!',
    ),
  },
  'coco': {
    'greeting': Dialogue(
      'Hello hello! I am Coco! Say it with me: Red!',
    ),
    'praise1': Dialogue(
      'Great speaking! You said it so well!',
    ),
    'praise2': Dialogue(
      'Wow wow! What a colourful picture!',
    ),
    'praise3': Dialogue(
      'You are a colour superstar!',
    ),
    'encourage': Dialogue(
      'Try again, my friend. Coco believes in you!',
    ),
    'goodbye': Dialogue(
      'Bye bye! Rest your eyes and come back soon!',
    ),
  },
  'bobo': {
    'greeting': Dialogue(
      "Hello! I am Bobo. One, two, three, let's count together!",
    ),
    'praise1': Dialogue(
      'You counted right! Well done!',
    ),
    'praise2': Dialogue(
      'Big hug for my clever artist!',
    ),
    'praise3': Dialogue(
      'Shapes, numbers, colours — you can do it all!',
    ),
    'encourage': Dialogue(
      'Slowly, slowly. Bobo is right here with you.',
    ),
    'goodbye': Dialogue(
      'Time for a little rest. Show your drawing to your family!',
    ),
  },
  'zimal': {
    'greeting': Dialogue(
      "Hello! I am Zimal. Come on, let's make it together!",
    ),
    'praise1': Dialogue(
      'That is so pretty! You have a kind and clever heart.',
    ),
    'praise2': Dialogue(
      'Thank you for sharing your colours with me!',
    ),
    'praise3': Dialogue(
      'You did it! Please take a bow, superstar!',
    ),
    'encourage': Dialogue(
      "It's okay to feel stuck. Ask for help, then try again.",
    ),
    'goodbye': Dialogue(
      'Please rest your eyes. I will wait here for you.',
    ),
  },
  'haroon': {
    'greeting': Dialogue(
      "Hello! I am Haroon. Come on, let's try and see!",
    ),
    'praise1': Dialogue(
      'Wow! You found it yourself!',
    ),
    'praise2': Dialogue(
      'Brilliant idea! What shall we discover next?',
    ),
    'praise3': Dialogue(
      'Mission complete, Captain Artist!',
    ),
    'encourage': Dialogue(
      'Every explorer tries again. You can do it!',
    ),
    'goodbye': Dialogue(
      'Rest time, explorer. Show your discovery to your parents!',
    ),
  },
};

Dialogue dialogueFor(String characterId, String key) =>
    kDialogues[characterId]?[key] ??
    kDialogues['noor']![key] ??
    const Dialogue('Well done!');

/// Colour name clip keys shared by Noor and Coco.
const Map<String, String> kColourClipKeys = {
  'Red': 'colour_red',
  'Orange': 'colour_orange',
  'Yellow': 'colour_yellow',
  'Green': 'colour_green',
  'Blue': 'colour_blue',
  'Purple': 'colour_purple',
  'Pink': 'colour_pink',
  'Brown': 'colour_brown',
  'Black': 'colour_black',
  'Sky Blue': 'colour_sky',
  'Light Green': 'colour_lightgreen',
  'Peach': 'colour_peach',
};
