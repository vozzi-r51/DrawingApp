/// Urdu for the strings that live inside the activity screens.
///
/// The activity screens (games, Art Lab, learning) build most of their
/// text from English literals. Rather than rewrite every widget with a
/// key system, each screen passes its English string through [ui]:
/// in English mode nothing changes, in Urdu mode the dictionary below
/// supplies the Urdu line. Anything missing simply falls back to
/// English, so a new string can never break a screen.
///
/// Interpolated strings (for example "Yes! Red is number 1.") cannot be
/// looked up in a map, so those are written as `isUrdu ? … : …`
/// ternaries at the call site.
library;

import 'l10n.dart';

/// English → اردو for every fixed line in the activity screens.
const Map<String, String> kUrduUi = {
  // Shared chrome
  'Games': 'کھیل',
  // Canvas tools (announced by a screen reader) that had no Urdu label.
  // Device check (parent area)
  'Fonts': 'فونٹ',
  'Picture folder': 'تصویروں کا فولڈر',
  'Saved settings': 'محفوظ ترتیبات',
  'Sound': 'آواز',
  'Bucket fill': 'رنگ بھرنا',
  'Run again': 'دوبارہ چلاؤ',
  'All good on this device.': 'اس موبائل پر سب ٹھیک ہے۔',
  'Something above failed — that build is not ready.':
      'اوپر کوئی چیز ناکام ہوئی — یہ بلڈ تیار نہیں۔',
  'This checks the parts of a release build that fail '
          'silently: fonts, the picture folder, saved settings, '
          'sound and the bucket fill. Nothing is sent anywhere.':
      'یہ اُن چیزوں کی جانچ کرتا ہے جو خاموشی سے خراب ہو سکتی ہیں: فونٹ، تصویروں کا '
          'فولڈر، محفوظ ترتیبات، آواز اور رنگ بھرنا۔ کچھ بھی باہر نہیں جاتا۔',
  'First steps': 'پہلے قدم',
  'done': 'مکمل',
  'Stories': 'کہانیاں',
  'Stamp': 'مہر',
  'Eraser': 'مٹاؤ',
  // Library chrome that was still falling back to English.
  'Art Library': 'آرٹ لائبریری',
  'PNG': 'PNG',
  // Parent area (the headings come from L10n; these are its detail lines).
  'Everything stays on this device. No ads, no accounts, no internet.':
      'سب کچھ اسی موبائل میں رہتا ہے۔ کوئی اشتہار نہیں، کوئی اکاؤنٹ نہیں، انٹرنیٹ نہیں۔',
  'Each character has its own friendly voice':
      'ہر دوست کی اپنی پیاری آواز ہے',
  'A soft, calm tune': 'دھیمی اور پرسکون دھن',
  'Little Artist (3–4)': 'چھوٹا فنکار (۳–۴)',
  'Big Artist (5–7)': 'بڑا فنکار (۵–۷)',
  'Normal': 'عام',
  'Less': 'کم',
  'Off': 'بند',
  'No Urdu voice yet — the friends stay quiet in Urdu':
      'اردو آواز ابھی نہیں — اردو میں دوست خاموش رہتے ہیں',
  'Back': 'پیچھے',
  'Next': 'آگے',
  'Play again': 'دوبارہ کھیلو',
  'Play Again': 'دوبارہ کھیلو',
  'More Games': 'مزید کھیل',
  'Clear': 'مٹا دو',
  'Done!': 'ہو گیا!',
  'Done! ⭐': 'ہو گیا! ⭐',
  'Done! Give Me a Star': 'ہو گیا! ستارہ دو',
  'Well done! You earned a star ⭐': 'شاباش! تم نے ایک ستارہ کمایا ⭐',
  'Your stars': 'تمہارے ستارے',
  'Pick a game to play!': 'کوئی کھیل چنو!',
  'Pick a pick to play!': 'کوئی کھیل چنو!',

  // Game names
  'Colour by Number': 'نمبر سے رنگ بھرو',
  'Guess the Colour': 'رنگ پہچانو',
  'Shape Hunt': 'شکل ڈھونڈو',
  'Memory Match': 'یاد رکھنے کا کھیل',
  'Memory Colour Match': 'رنگ یاد رکھو',
  'Finish the Picture': 'تصویر مکمل کرو',
  'Bubble Pop': 'بلبل پھوڑو',
  'Odd One Out': 'الگ تصویر چنو',
  'Count and Tap': 'گنو اور دباؤ',
  'First Letter': 'پہلا حرف',
  'Pattern Path': 'نمونے کا راستہ',
  'Count the pictures and tap the number!': 'تصویریں گنو اور نمبر دباؤ!',
  'Which picture starts with that letter?':
      'کون سی تصویر اُس حرف سے شروع ہوتی ہے؟',
  'What comes next in the pattern?': 'نمونے میں آگے کیا آئے گا؟',

  // Game one-liners (menu subtitles + first message)
  'Tap the numbers, fill the house!': 'نمبر دباؤ، گھر بھرو!',
  'Pick a colour, then tap its number!': 'رنگ چنو، پھر اُس کا نمبر دباؤ!',
  'Find the red apple!': 'لال سیب ڈھونڈو!',
  'Find the blue fish!': 'نیلی مچھلی ڈھونڈو!',
  'Find the yellow banana!': 'پیلا کیلا ڈھونڈو!',
  'Find the green frog!': 'ہرا مینڈک ڈھونڈو!',
  'Find the orange carrot!': 'نارنجی گاجر ڈھونڈو!',
  'Find the purple grapes!': 'جامنی انگور ڈھونڈو!',
  'Find the pink flower!': 'گلابی پھول ڈھونڈو!',
  'Find 3 circles hiding here!': 'یہاں چھپے ۳ دائرے ڈھونڈو!',
  'Flip the cards, match the pairs!': 'کارڈ پلٹو، جوڑے ملاؤ!',
  'Tap a card to flip it. Find the matching pair!':
      'کارڈ پر ہاتھ لگاؤ اور جوڑا ڈھونڈو!',
  'The butterfly needs its other wing. Draw it!':
      'تتلی کو دوسرا پر چاہیے۔ اُسے بنا دو!',
  'Draw the butterfly\'s other wing!': 'تتلی کا دوسرا پر بناؤ!',
  'Draw a little first, then tap Done!':
      'پہلے تھوڑا سا بناؤ، پھر ہو گیا دباؤ!',
  'Draw on this side, next to the wing!':
      'اِس طرف بناؤ، پر کے ساتھ ساتھ!',
  'Pop all the bubbles of one colour!': 'ایک رنگ کے سارے بلبل پھوڑو!',
  'Find the picture that is different!': 'جو تصویر الگ ہے اُس پر ہاتھ لگاؤ!',
  'Look carefully. Three are the same, one is different!':
      'غور سے دیکھو۔ تین ایک جیسی ہیں، ایک الگ ہے!',

  // Kind hints
  'Not the same — good remembering! Try again.':
      'جوڑا نہیں بنا — یادداشت اچھی ہے! دوبارہ کوشش کرو۔',
  'Not this one. Try again!': 'یہ نہیں۔ دوبارہ کوشش کرو!',
  'Well done! You earned a star ⭐ ': 'شاباش! تم نے ایک ستارہ کمایا ⭐',

  // Finishing lines
  'All bubbles popped! 🎉': 'سارے بلبل پھوٹ گئے! 🎉',
  'You popped them all! Well done 🎉': 'تم نے سب پھوڑ دیے! شاباش 🎉',
  'You found them all! Brilliant 🎉': 'تم نے سب ڈھونڈ لیے! شاندار 🎉',
  'You found them all! Brilliant 🎉 ': 'تم نے سب ڈھونڈ لیے! شاندار 🎉',

  // Praise lines (voice stays English, the bubble is Urdu)
  'Wow, wonderful job!': 'واہ، کیا بات ہے!',
  'You did it, superstar!': 'تم نے کر دکھایا، سپر اسٹار!',
  'Amazing work, my friend!': 'بہت خوب، میرے دوست!',
  'Hooray, that is brilliant!': 'شاباش، یہ تو کمال ہے!',
  'Great job, keep smiling!': 'بہت اچھا، مسکراتے رہو!',

  // Colour-item names (Guess the Colour + Memory)
  'Red Apple': 'لال سیب',
  'Blue Fish': 'نیلی مچھلی',
  'Yellow Banana': 'پیلا کیلا',
  'Green Frog': 'ہرا مینڈک',
  'Orange Carrot': 'نارنجی گاجر',
  'Purple Grapes': 'جامنی انگور',
  'Pink Flower': 'گلابی پھول',

  // Learning
  'Letters': 'حروف',
  'Numbers': 'عدد',
  'A — Apple': 'A — سیب',
  'B — Ball': 'B — گیند',
  'C — Cat': 'C — بلی',
  'D — Dog': 'D — کتا',
  'E — Egg': 'E — انڈا',
  'F — Fish': 'F — مچھلی',
  'G — Grapes': 'G — انگور',
  'H — House': 'H — گھر',
  '1 — One': '۱ — ایک',
  '2 — Two': '۲ — دو',
  '3 — Three': '۳ — تین',
  '4 — Four': '۴ — چار',
  '5 — Five': '۵ — پانچ',
  '6 — Six': '۶ — چھ',
  '7 — Seven': '۷ — سات',
  '8 — Eight': '۸ — آٹھ',
  '9 — Nine': '۹ — نو',
  '10 — Ten': '۱۰ — دس',
  'Trace over the letter with your finger!':
      'اپنی انگلی سے حرف کے اوپر لکھو!',
  'Trace over the number with your finger!':
      'اپنی انگلی سے عدد کے اوپر لکھو!',

  // Stories
  'Listen to the Story!': 'کہانی سنو!',
  'Read the Story!': 'کہانی پڑھو!',
  'Could not keep this picture': 'یہ تصویر محفوظ نہیں ہو سکی',
  'Stay on this page and try Save once more?':
      'اسی صفحے پر رہو اور دوبارہ محفوظ کر کے دیکھو؟',
  'Stay': 'رکو',
  'Leave': 'چلے جاؤ',
  'Colour the page first…': 'پہلے صفحہ رنگو…',
  'Next Page': 'اگلا صفحہ',
  'Story Finished!': 'کہانی مکمل!',
  'Colour and Listen!': 'رنگ بھرو اور سنو!',

  // Art Lab (skills) group headings
  'Fine Motor': 'ہاتھ کی مہارت',
  'Lines & Shapes': 'لکیریں اور شکلیں',
  'Colours': 'رنگ',
  'Patterns': 'نمونے',
  'Nature': 'فطرت',
  'Animals & People': 'جانور اور لوگ',
  'Imagination': 'خیال',
  'Storytelling': 'کہانی',
  'Art Lab': 'آرٹ لیب',
  'Guide': 'رہنمائی',
  // Vector Art Engine screen
  'Fill': 'بھرو',
  'Brush': 'برش',
  'Rub out': 'مٹاؤ',
  'Move': 'ہلاؤ',
  'Undo': 'واپس',
  'Redo': 'آگے',
  'Save': 'محفوظ کرو',
  'Export': 'تصویر بناؤ',
  'Clear page': 'صفحہ صاف کرو',
  'Any colour you like': 'جو رنگ چاہو',
  'Hue': 'رنگت',
  'Light': 'روشنی',
  'Soft': 'نرمی',
  'Cancel': 'واپس',
  'Use this colour': 'یہی رنگ دو',
  'Colours used': 'رنگ بھرے حصے',
  'Colour it your way': 'اپنے انداز سے رنگ بھرو',
  'Your saved picture is back': 'تمہاری محفوظ تصویر واپس آ گئی',
  'Saved on this phone': 'اِس فون میں محفوظ ہو گیا',
  'Could not save — try again': 'محفوظ نہیں ہوا — پھر کوشش کرو',
  'Picture ready': 'تصویر تیار ہے',
  'Done': 'ٹھیک ہے',
  'New vector page': 'نیا ویکٹر صفحہ',
  'Crisp at any size — tap a shape to fill it': 'کسی بھی سائز پر صاف — حصے پر ہاتھ لگا کر رنگ بھرو',
  'Shapes': 'شکلیں',
};

/// Translates one fixed English line for the activity screens.
String ui(String en) => isUrdu ? (kUrduUi[en] ?? en) : en;
