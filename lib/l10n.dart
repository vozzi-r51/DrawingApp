import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// Two languages for the whole app: English and Urdu.
///
/// Every visible string that is translated lives in [_strings]; the
/// first value is English, the second is Urdu. [t] reads the language
/// the parent (or onboarding) chose, so switching language rebuilds
/// the app in one place (MaterialApp is wrapped in an AnimatedBuilder
/// on AppSettings, see main.dart).
class L10n {
  L10n._();

  /// Every key the app can ask for. Used by the coverage test, so a screen can
  /// never quietly fall back to English in Urdu mode.
  static Iterable<String> get keys => _strings.keys;

  /// The pair for [key]: `[English, اردو]`, or null when the key is unknown.
  static List<String>? pairFor(String key) => _strings[key];

  /// key: [English, اردو]
  static const Map<String, List<String>> _strings = {
    // App shell
    'app.title': ['Kids Drawing', 'بچوں کی ڈرائنگ'],
    'nav.home': ['Home', 'گھر'],
    'nav.draw': ['Draw', 'ڈرائنگ'],
    'nav.designs': ['Designs', 'تصویریں'],
    'nav.games': ['Games', 'کھیل'],
    'nav.gallery': ['Gallery', 'گیلری'],
    'appbar.music': ['Music on/off', 'موسیقی آن/آف'],
    'appbar.parents': ['Parents', 'والدین'],
    'common.locked': ['Locked', 'بند ہے'],
    'common.unlocked': ['Open', 'کھلا ہے'],
    'common.next': ['Next', 'آگے'],
    'common.back': ['Back', 'پیچھے'],
    'common.start': ['Start', 'شروع کریں'],
    'common.save': ['Save', 'محفوظ کریں'],
    'canvas.notSaved': [
      'Not saved yet — try the save button again!',
      'ابھی محفوظ نہیں ہوا — دوبارہ محفوظ کریں!',
    ],
    'common.done': ['Done', 'ہو گیا'],

    // Onboarding
    'onb.welcome': ['Hello, little artist!', 'سلام، چھوٹے فنکار!'],
    'onb.welcomeSub': [
      'Let\'s meet your five friends. Everything stays on this device.',
      'آئیں اپنے پانچ دوستوں سے ملیں۔ سب کچھ اسی موبائل میں رہتا ہے۔'
    ],
    'onb.name': ['What is your name?', 'تمہارا نام کیا ہے؟'],
    'onb.nameHint': ['Type your name', 'اپنا نام لکھو'],
    'onb.age': ['How old are you?', 'تم کتنے سال کے ہو؟'],
    'onb.ageSub': [
      'Little Artist 3–4 or Big Artist 5–7',
      'چھوٹا فنکار ۳–۴ یا بڑا فنکار ۵–۷'
    ],
    'onb.friend': ['Pick your best friend', 'اپنا بہترین دوست چنو'],
    'onb.language': ['Choose language', 'زبان چنیں'],
    'onb.ready': ['All set!', 'سب تیار ہے!'],
    'onb.readySub': [
      'Tap a friend to hear their voice and start drawing.',
      'دوست پر ہاتھ لگاؤ، اُس کی آواز سنو اور ڈرائنگ شروع کرو۔'
    ],

    // Home
    'home.hello': ['Hello', 'سلام'],
    'home.tapFriend': ['Tap a friend to hear their voice!', 'دوست پر ہاتھ لگاؤ اور اُس کی آواز سنو!'],
    'home.stars': ['Your stars', 'تمہارے ستارے'],
    'home.starsSub': ['Finish activities and collect stars!', 'کام مکمل کرو اور ستارے جمع کرو!'],
    'home.today': ['Today\'s adventure', 'آج کی مہم'],
    'home.lockedHint': ['Finish the step before it', 'پہلے والا کام مکمل کرو'],
    'home.grown': ['You unlocked something new!', 'تم نے کچھ نیا کھول لیا!'],

    // Menu cards
    'menu.draw': ['Draw', 'ڈرائنگ'],
    'menu.drawSub': ['Make a drawing', 'اپنی تصویر بناؤ'],
    'menu.designs': ['Colouring', 'رنگ بھرو'],
    'menu.designsSub': [
      'New hand-drawn pages',
      'نئی بنائی ہوئی تصویریں رنگ بھریں'
    ],
    'menu.games': ['Games', 'کھیل'],
    'menu.gamesSub': ['Fun and friendly games', 'مزے دار دوستانہ کھیل'],
    'menu.stories': ['Stories', 'کہانیاں'],
    'menu.storiesSub': ['Colour and hear a story', 'رنگ بھرو اور کہانی سنو'],
    'menu.skills': ['Art Lab', 'آرٹ لیب'],
    'menu.skillsSub': ['50 skills, win stars', '۵۰ ہنر، ستارے جیتو'],
    'menu.learn': ['Learn', 'سیکھو'],
    'menu.learnSub': ['Letters and numbers', 'حروف اور گنتی'],
    'menu.gallery': ['My Gallery', 'میری گیلری'],
    'menu.gallerySub': ['Saved artwork', 'محفوظ تصویریں'],
    'menu.colour': ['Quick Colour', 'جلدی رنگ'],
    'menu.colourSub': ['Apple, fish, house, flower', 'سیب، مچھلی، گھر، پھول'],

    // Sections
    'draw.hint': ['Draw with your finger', 'اپنی اُنگلی سے بناؤ'],
    'designs.search': ['Search designs… fairy, rocket, fish', 'تصویر ڈھونڈو… پری، راکٹ، مچھلی'],
    'designs.empty': ['No designs found. Try something else!', 'کچھ نہیں ملا۔ کچھ اور ڈھونڈو!'],
    'gallery.empty': [
      'Your gallery is empty.\nMake a drawing and tap Save!',
      'گیلری خالی ہے۔\nڈرائنگ بنا کر محفوظ کریں!'
    ],
    'skills.title': ['Art Lab', 'آرٹ لیب'],
    'stories.title': ['Stories', 'کہانیاں'],
    'learn.title': ['Learn', 'سیکھو'],
    'colour.title': ['Quick Colour', 'جلدی رنگ'],

    // Parents
    'parents.title': ['Parents', 'والدین'],
    'parents.language': ['App language', 'ایپ کی زبان'],
    'parents.voice': ['Character voices', 'کرداروں کی آواز'],
    'parents.music': ['Background music', 'پس منظر موسیقی'],
    'parents.volume': ['Music volume', 'موسیقی کی آواز'],
    'parents.ageMode': ['Age mode', 'عمر کا انداز'],
    'parents.talk': ['How much they talk', 'کتنی بات کریں'],
    'parents.profile': ['Child profile (stays on device)', 'بچے کی پروفائل (اسی موبائل میں)'],
    'parents.reset': ['Reset progress', 'پیش رفت صاف کریں'],
    'parents.deviceCheck': ['Check this device', 'اس موبائل کو جانچو'],
    // The report: sentences with numbers in them. `{n}` is filled by tIn()
    // and turned into Urdu digits, so a parent reading Urdu never meets a
    // Latin numeral or an English noun.
    'parents.report.title': [
      'What {name} has finished',
      '{name} نے کیا کیا'
    ],
    'parents.report.someChild': ['your child', 'آپ کا بچہ'],
    'parents.report.stars': ['{n} stars', '{n} ستارے'],
    'parents.report.drawings': ['{n} drawings saved', '{n} تصویریں محفوظ'],
    'parents.report.steps': [
      '{a} of {b} first steps',
      '{b} میں سے {a} پہلے قدم'
    ],
    'parents.report.storyPages': [
      '{a} of {b} story pages',
      '{b} میں سے {a} کہانی کے صفحے'
    ],
    'parents.report.skills': ['{n} Art Lab skills tried', '{n} آرٹ لیب مہارتیں آزمائی'],
    'parents.report.mastered': [
      '{n} with 3 stars',
      '{n} تین ستاروں کے ساتھ'
    ],
    'parents.report.guided': [
      '{n} guided pages finished',
      '{n} رہنمائی والے صفحے مکمل'
    ],
    'parents.report.pages': ['{a} / {b} pages', '{a} / {b} صفحے'],
    'parents.report.empty': [
      'Nothing yet — open the app together and finish one first step. Every '
          'step is gentle, with no timer and no losing.',
      'ابھی کچھ نہیں — ساتھ بیٹھ کر ایک پہلا قدم مکمل کریں۔ ہر قدم نرم ہے، نہ کوئی '
          'وقت، نہ ہار۔'
    ],
    // The world map (docs/islands.md).
    'map.title': ['The Seven Islands', 'سات ٹاپو'],
    'map.subtitle': ['Pick a world to explore', 'کوئی دنیا چنو'],
    'map.openIslands': ['{a} of {b} islands open', '{b} میں سے {a} ٹاپو کھلے'],
    'map.locked': [
      'Finish {n} steps on {island} and this island opens.',
      '{island} پر {n} قدم مکمل کریں تو یہ ٹاپو کھل جائے گا۔'
    ],
    'map.studioHint': [
      'Draw anything, any time — never locked',
      'جب چاہو کچھ بھی بناؤ — یہ کبھی بند نہیں'
    ],
    'island.path': ['The path', 'راہ'],
    'island.more': ['More to do here', 'یہاں مزید'],
    'island.next': ['Next on the path', 'راہ کا اگلا قدم'],
    'island.progress': ['{a} of {b} done', '{b} میں سے {a} مکمل'],
    'island.games': ['Games shelf', 'کھیلوں کی الماری'],
    'island.studio': ['Studio', 'اسٹوڈیو'],
    'island.colourPages': ['Colour pages', 'رنگ بھرنے کے صفحے'],
    'island.animalLibrary': ['Animal library', 'جانوروں کی لائبریری'],
    'island.everyFriend': ['Every friend tells a story here', 'یہاں ہر دوست کہانی سناتا ہے'],
    'home.inWorld': ['in {island}', '{island} میں'],
    'home.allDone': ['All done — pick anything!', 'سب مکمل — جو چاہو کرو!'],
    'menu.islands': ['The islands', 'ٹاپو'],
    'menu.islandsSub': [
      'Seven little worlds, each with its own path',
      'سات چھوٹی دنیائیں، ہر ایک کی اپنی راہ'
    ],
    'parents.report.privacy': [
      'Everything here is stored on this device only. Progress unlocks the '
          'next activity gently, and nothing is ever sent anywhere.',
      'یہ سب صرف اسی موبائل میں محفوظ ہے۔ پیش رفت اگلی سرگرمی نرمی سے کھولتی ہے، '
          'اور کچھ بھی باہر نہیں جاتا۔'
    ],
    'parents.checkDevice': [
      'Run the release check',
      'ریلیز کی جانچ چلاؤ'
    ],
    'parents.checkDeviceSub': [
      'Fonts, pictures, sound and filling, on this phone',
      'فونٹ، تصویریں، آواز اور رنگ بھرنا، اسی موبائل پر'
    ],
    'parents.english': ['English', 'English'],
    'parents.urdu': ['Urdu', 'اردو'],
  };

  static List<String> _pair(String key) =>
      _strings[key] ?? const <String>['', ''];

  /// Translated string for [key] in the currently chosen language.
  static String text(String key) {
    final pair = _pair(key);
    final urdu = AppSettings.instance.language == 'ur';
    final value = urdu ? pair[1] : pair[0];
    return value.isEmpty ? pair[0] : value;
  }
}

/// Short alias used all over the UI: `t('menu.draw')`.
String t(String key) => L10n.text(key);

/// A sentence with numbers in it: `tIn('parents.report.steps', {'a': 3, 'b': 8})`.
///
/// Ints are written in the script of the chosen language (Urdu digits in
/// Urdu), strings are inserted as-is, so a child's own name is never mangled.
/// An unknown key behaves like [t] and renders as an empty string; missing
/// keys are caught by the coverage tests, not by a placeholder in the UI.
String tIn(String key, Map<String, Object> values) {
  var text = t(key);
  values.forEach((name, value) {
    final rendered = value is int ? num3(value) : '$value';
    text = text.replaceAll('{$name}', rendered);
  });
  return text;
}

/// True when the app is in Urdu: enables right-to-left layout.
bool get isUrdu => AppSettings.instance.language == 'ur';

TextDirection get appTextDirection =>
    isUrdu ? TextDirection.rtl : TextDirection.ltr;

/// A gentle numeric label in the chosen script (Urdu digits are
/// familiar to children reading Urdu).
String num3(int value) {
  if (!isUrdu) return '$value';
  const digits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  return value
      .toString()
      .split('')
      .map((d) => digits[int.parse(d)])
      .join();
}
