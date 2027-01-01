import 'dialogues.dart';

/// The five avatar friends: identity, personality, scripted dialogues.
///
/// Voice clips are generated per character (own voice each) under
/// assets/audio/voices/<id>/. Every friend has **50 approved lines** in
/// English and Urdu, grouped by feature — see dialogues.dart.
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

  /// Urdu name in Urdu script, e.g. نور, زِمَل.
  final String nameUr;
  final String roleEn;
  final String roleUr;
  final String catchphraseEn;
  final String catchphraseUr;

  String name(bool urdu) => urdu ? nameUr : nameEn;
  String role(bool urdu) => urdu ? roleUr : roleEn;
  String catchphrase(bool urdu) => urdu ? catchphraseUr : catchphraseEn;

  String get imageAsset => 'assets/avatars/individual/$id-final.png';
  String get animationAsset => 'assets/avatars/animations/$id-animation.mp4';
  String voiceClip(String key) => 'audio/voices/$id/$key.mp3';

  /// Number of approved lines for this friend (shown in the parent area).
  int get dialogueCount => kVoices[id]?.total ?? 0;
}

const List<Character> kCharacters = [
  Character(
    id: 'noor',
    nameEn: 'Noor',
    nameUr: 'نور',
    roleEn: 'Calm guide — colours and focus',
    roleUr: 'پُرسکون ساتھی — رنگ اور توجہ',
    catchphraseEn: 'Slowly, colours are your friends.',
    catchphraseUr: 'آرام سے، رنگ تمہارے دوست ہیں۔',
  ),
  Character(
    id: 'coco',
    nameEn: 'Coco',
    nameUr: 'کوکو',
    roleEn: 'Words and colours friend',
    roleUr: 'الفاظ اور رنگوں کا دوست',
    catchphraseEn: 'Say it with me: Red!',
    catchphraseUr: 'میرے ساتھ کہو: لال!',
  ),
  Character(
    id: 'bobo',
    nameEn: 'Bobo',
    nameUr: 'بوبو',
    roleEn: 'Shapes and numbers bear',
    roleUr: 'شکلوں اور گنتی کا بھالو',
    catchphraseEn: "One, two, three… let's count together.",
    catchphraseUr: 'ایک، دو، تین… آؤ مل کر گنیں۔',
  ),
  Character(
    id: 'zimal',
    nameEn: 'Zimal',
    nameUr: 'زِمَل',
    roleEn: 'Confidence, feelings and manners',
    roleUr: 'اعتماد، جذبات اور اخلاق',
    catchphraseEn: "Come on, let's make it together!",
    catchphraseUr: 'آؤ، مل کر بناتے ہیں!',
  ),
  Character(
    id: 'haroon',
    nameEn: 'Haroon',
    nameUr: 'ہارون',
    roleEn: 'Curiosity and letters',
    roleUr: 'تجسس اور حروف',
    catchphraseEn: "Come on, let's try and see!",
    catchphraseUr: 'آؤ، کوشش کر کے دیکھتے ہیں!',
  ),
];

Character characterById(String id) =>
    kCharacters.firstWhere((c) => c.id == id, orElse: () => kCharacters.first);

/// Scripted dialogue bank. Every line a character can say, in English
/// and Urdu (voiced where a recorded clip exists; the bubble text is
/// always shown in the chosen language).
/// No open AI chat with children — only these approved lines.
class Dialogue {
  const Dialogue(this.en, [this.ur = '']);
  final String en;
  final String ur;

  /// Text in the chosen language (falls back to English).
  String text(bool urdu) => urdu && ur.isNotEmpty ? ur : en;
}

/// The six "core" lines per friend that the app uses most (greeting,
/// praise, encouragement, goodbye). Built from the 50-line bank so the
/// two can never drift apart.
final Map<String, Map<String, Dialogue>> kDialogues = {
  for (final entry in kVoices.entries)
    entry.key: {
      'greeting': Dialogue(
        entry.value.home.first.en,
        entry.value.home.first.ur,
      ),
      'praise1': Dialogue(
        entry.value.praise[0].en,
        entry.value.praise[0].ur,
      ),
      'praise2': Dialogue(
        entry.value.praise[1].en,
        entry.value.praise[1].ur,
      ),
      'praise3': Dialogue(
        entry.value.praise[2].en,
        entry.value.praise[2].ur,
      ),
      'encourage': Dialogue(
        entry.value.encourage.first.en,
        entry.value.encourage.first.ur,
      ),
      'goodbye': Dialogue(
        entry.value.goodbye.first.en,
        entry.value.goodbye.first.ur,
      ),
    },
};

Dialogue dialogueFor(String characterId, String key) =>
    kDialogues[characterId]?[key] ??
    kDialogues['noor']![key] ??
    const Dialogue('Well done!', 'شاباش!');

/// A feature-specific line in the chosen language.
String lineFor(String characterId, String category,
    {int index = 0, bool urdu = false}) {
  final voice = kVoices[characterId] ?? kVoices['noor']!;
  final lines = voice.of(category);
  if (lines.isEmpty) return dialogueFor(characterId, 'praise1').en;
  final line = lines[index % lines.length];
  return line.pick(urdu);
}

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

/// Urdu names for the twelve colours (used in bubbles and labels).
const Map<String, String> kColourUrdu = {
  'Red': 'لال',
  'Orange': 'نارنجی',
  'Yellow': 'پیلا',
  'Green': 'ہرا',
  'Blue': 'نیلا',
  'Purple': 'جامنی',
  'Pink': 'گلابی',
  'Brown': 'بھورا',
  'Black': 'کالا',
  'Sky Blue': 'آسمانی',
  'Light Green': 'ہلکا ہرا',
  'Peach': 'آڑو رنگ',
};
