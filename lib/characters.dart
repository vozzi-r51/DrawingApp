/// The five avatar friends: identity, personality, scripted dialogues.
///
/// Voice clips are generated per character (own voice each) in BOTH
/// languages: English under assets/audio/voices/<id>/ and human-like
/// neural Urdu (ur-PK Uzma/Asad, distinct pitch/rate per character,
/// not robotic) under assets/audio/voices_ur/<id>/, mirroring the
/// same keys. See docs/urdu-voice-clips.md.
class Character {
  const Character({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.roleEn,
    required this.roleUr,
    required this.catchphraseEn,
    required this.catchphraseUr,
  });

  final String id;
  final String nameEn;
  final String nameUr;
  final String roleEn;
  final String roleUr;
  final String catchphraseEn;
  final String catchphraseUr;

  String get imageAsset => 'assets/avatars/individual/$id-final.png';
  String get animationAsset => 'assets/avatars/animations/$id-animation.mp4';
  String voiceClip(String key, {bool urdu = false}) =>
      'audio/${urdu ? 'voices_ur' : 'voices'}/$id/$key.mp3';
}

const List<Character> kCharacters = [
  Character(
    id: 'noor',
    nameEn: 'Noor',
    nameUr: 'Noor',
    roleEn: 'Calm guide — colours and focus',
    roleUr: 'Sukoon wali dost — rang aur tawajjo',
    catchphraseEn: 'Slowly, colours are your friends.',
    catchphraseUr: 'Aaram se, rang tumhara dost hai.',
  ),
  Character(
    id: 'coco',
    nameEn: 'Coco',
    nameUr: 'Coco',
    roleEn: 'Language friend — Urdu and English words',
    roleUr: 'Zuban wala dost — Urdu aur English alfaaz',
    catchphraseEn: 'Say it with me: Red — Laal!',
    catchphraseUr: 'Mere saath bolo: Laal — Red!',
  ),
  Character(
    id: 'bobo',
    nameEn: 'Bobo',
    nameUr: 'Bobo',
    roleEn: 'Shapes and numbers bear',
    roleUr: 'Shapes aur numbers wala bhalu',
    catchphraseEn: "One, two, three… let's count together.",
    catchphraseUr: 'Ek, do, teen… hum saath gin-te hain.',
  ),
  Character(
    id: 'zimal',
    nameEn: 'Zimal',
    nameUr: 'Zimal (زِمَل)',
    roleEn: 'Confidence, feelings and manners',
    roleUr: 'Khud-aitmadi, jazbaat aur tehzeeb',
    catchphraseEn: "Come on, let's make it together!",
    catchphraseUr: 'Chalo, mil kar banate hain!',
  ),
  Character(
    id: 'haroon',
    nameEn: 'Haroon',
    nameUr: 'Haroon',
    roleEn: 'Curiosity, letters and haroof',
    roleUr: 'Tajassus, letters aur haroof',
    catchphraseEn: "Come on, let's try and see!",
    catchphraseUr: 'Chalo, try karke dekhte hain!',
  ),
];

Character characterById(String id) =>
    kCharacters.firstWhere((c) => c.id == id, orElse: () => kCharacters.first);

/// Scripted dialogue bank. Every line a character can say, in English
/// (voiced) and Roman Urdu (voiced in Urdu neural voice; bubble text).
/// No open AI chat with children — only these approved lines.
class Dialogue {
  const Dialogue(this.en, this.ur);
  final String en;
  final String ur;
}

const Map<String, Map<String, Dialogue>> kDialogues = {
  'noor': {
    'greeting': Dialogue(
      "Hello! I am Noor. Let's add some colours together!",
      'Assalam-o-Alaikum! Main Noor hoon. Chalo, rang bharte hain!',
    ),
    'praise1': Dialogue(
      'Wow! Your first line. Well done, little artist!',
      'Wah! Pehli line ban gayi. Shabash!',
    ),
    'praise2': Dialogue(
      'Beautiful! Slowly, colours are your friends.',
      'Bohat khoob! Aaram se, rang tumhara dost hai.',
    ),
    'praise3': Dialogue(
      'Shabash! You finished it. I am so proud of you!',
      'Shabash! Tum ne mukammal kar liya. Mujhe tum par fakhar hai!',
    ),
    'encourage': Dialogue(
      "It's okay. Mistakes help us learn. Try again, gently.",
      'Koi baat nahi. Galti se seekhte hain. Aaram se dobara try karo.',
    ),
    'goodbye': Dialogue(
      'Rest your eyes, drink some water, and show your artwork to your parents!',
      'Aankhon ko aaram dein, paani piyein, aur apni drawing ammi abu ko dikhayein!',
    ),
  },
  'coco': {
    'greeting': Dialogue(
      'Hello hello! I am Coco! Say it with me: Red, Laal!',
      'Main Coco! Mere saath bolo: Laal — Red!',
    ),
    'praise1': Dialogue(
      'Great speaking! You said it so well!',
      'Bohat khoob bola! Shabash!',
    ),
    'praise2': Dialogue(
      'Wow wow! What a colourful picture!',
      'Wah wah! Kitni rangeen tasveer hai!',
    ),
    'praise3': Dialogue(
      'You are a colour superstar!',
      'Tum to rangon ke superstar ho!',
    ),
    'encourage': Dialogue(
      'Try again, my friend. Coco believes in you!',
      'Dobara try karo dost. Coco ko tum par bharosa hai!',
    ),
    'goodbye': Dialogue(
      'Bye bye! Rest your eyes and come back soon!',
      'Allah Hafiz! Aankhon ko aaram do aur jald wapas aao!',
    ),
  },
  'bobo': {
    'greeting': Dialogue(
      "Hello! I am Bobo. One, two, three, let's count together!",
      'Main Bobo! Ek, do, teen… hum saath gin-te hain.',
    ),
    'praise1': Dialogue(
      'You counted right! Well done!',
      'Tum ne sahi gina! Shabash!',
    ),
    'praise2': Dialogue(
      'Big hug for my clever artist!',
      'Mere hoshiyar artist ke liye bari si jhappi!',
    ),
    'praise3': Dialogue(
      'Shapes, numbers, colours — you can do it all!',
      'Shapes, numbers, rang — tum sab kar sakte ho!',
    ),
    'encourage': Dialogue(
      'Slowly, slowly. Bobo is right here with you.',
      'Aaram aaram se. Bobo tumhare saath hai.',
    ),
    'goodbye': Dialogue(
      'Time for a little rest. Show your drawing to your family!',
      'Thora aaram kar lo. Apni drawing ghar walon ko dikhao!',
    ),
  },
  'zimal': {
    'greeting': Dialogue(
      "Hello! I am Zimal. Come on, let's make it together!",
      'Main Zimal! Chalo, mil kar banate hain!',
    ),
    'praise1': Dialogue(
      'That is so pretty! You have a kind and clever heart.',
      'Kitna pyara hai! Tumhara dil bhi pyara aur dimagh bhi tez hai.',
    ),
    'praise2': Dialogue(
      'Thank you for sharing your colours with me!',
      'Apne rang mere saath baantne ka shukriya!',
    ),
    'praise3': Dialogue(
      'You did it! Please take a bow, superstar!',
      'Tum ne kar dikhaya! Superstar, jhuk kar salaam karo!',
    ),
    'encourage': Dialogue(
      "It's okay to feel stuck. Ask for help, then try again.",
      'Ruk jana theek hai. Madad mango, phir dobara try karo.',
    ),
    'goodbye': Dialogue(
      'Please rest your eyes. I will wait here for you.',
      'Meharbani karke aankhon ko aaram do. Main yahin intezaar karungi.',
    ),
  },
  'haroon': {
    'greeting': Dialogue(
      "Hello! I am Haroon. Come on, let's try and see!",
      'Main Haroon! Chalo, try karke dekhte hain!',
    ),
    'praise1': Dialogue(
      'Wow! You found it yourself!',
      'Wah! Tum ne khud dhoond liya!',
    ),
    'praise2': Dialogue(
      'Brilliant idea! What shall we discover next?',
      'Zabardast khayal! Ab aage kya dhoondein?',
    ),
    'praise3': Dialogue(
      'Mission complete, Captain Artist!',
      'Mission mukammal, Captain Artist!',
    ),
    'encourage': Dialogue(
      'Every explorer tries again. You can do it!',
      'Har khoji dobara try karta hai. Tum kar sakte ho!',
    ),
    'goodbye': Dialogue(
      'Rest time, explorer. Show your discovery to your parents!',
      'Aaram ka waqt, khoji. Apni khoj ammi abu ko dikhao!',
    ),
  },
};

Dialogue dialogueFor(String characterId, String key) =>
    kDialogues[characterId]?[key] ??
    kDialogues['noor']![key] ??
    const Dialogue('Well done!', 'Shabash!');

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
