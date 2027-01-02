import 'package:flutter/widgets.dart';

import 'store/settings.dart';

/// Two languages for the whole app: English and Urdu.
///
/// Every visible string lives in [_strings] as one pair — English first, Urdu
/// second. Nothing else in the app holds a translated line, so a screen can
/// never quietly show English inside Urdu mode: the coverage test walks
/// [keys] and fails if a pair is missing or empty.
class L10n {
  L10n._();

  /// Every key the app can ask for.
  static Iterable<String> get keys => _strings.keys;

  /// The pair for [key]: `[English, اردو]`, or null when the key is unknown.
  static List<String>? pairFor(String key) => _strings[key];

  /// key: [English, اردو]
  static const Map<String, List<String>> _strings = {
    'app.title': ['Kids Drawing', 'بچوں کی ڈرائنگ'],

    // Shared chrome
    'common.back': ['Back', 'واپس'],
    'common.cancel': ['Cancel', 'منسوخ'],
    'common.delete': ['Delete', 'مٹا دیں'],
    'common.yes': ['Yes', 'ہاں'],
    'common.no': ['No', 'نہیں'],

    // Home
    'home.draw': ['Draw', 'ڈرائنگ'],
    'home.colour': ['Colour', 'رنگ بھرو'],
    'home.pictures': ['My Pictures', 'میری تصویریں'],
    'home.settings': ['For parents', 'والدین کے لیے'],

    // Draw
    'draw.title': ['Draw', 'ڈرائنگ'],
    'draw.leave': ['Leave the picture?', 'تصویر چھوڑ دیں؟'],
    'draw.keep': ['Keep drawing', 'ڈرائنگ کرتے رہیں'],
    'draw.leaveConfirm': ['Leave', 'چھوڑ دیں'],

    // Canvas tools
    'tool.brush': ['Brush', 'برش'],
    'tool.eraser': ['Eraser', 'ربر'],
    'tool.fill': ['Fill', 'بھر دیں'],
    'tool.undo': ['Undo', 'واپس'],
    'tool.save': ['Save', 'محفوظ کریں'],
    'tool.brushSize': ['Brush size {n}', 'برش کا سائز {n}'],
    'canvas.notSaved': [
      'Not saved yet — try the save button again!',
      'ابھی محفوظ نہیں ہوا — دوبارہ کوشش کریں!',
    ],

    // Colour
    'colour.title': ['Colour', 'رنگ بھرو'],

    // My Pictures
    'gallery.title': ['My Pictures', 'میری تصویریں'],
    'gallery.empty': ['No pictures yet', 'ابھی کوئی تصویر نہیں'],
    'gallery.emptyHint': [
      'Draw something and it will appear here',
      'کچھ بنائیں، یہاں نظر آئے گا',
    ],
    'gallery.deleteOne': ['Delete this picture?', 'یہ تصویر مٹا دیں؟'],
    'gallery.deleteAll': ['Delete all pictures', 'سب تصویریں مٹا دیں'],
    'gallery.deleteAllBody': [
      'Every saved picture will be removed from this phone. This cannot be undone.',
      'اس فون سے سب تصویریں مٹ جائیں گی۔ یہ واپس نہیں آئیں گی۔',
    ],
    'gallery.deleted': ['Picture deleted', 'تصویر مٹ گئی'],

    // Parent area
    'parent.title': ['For parents', 'والدین کے لیے'],
    'parent.gate': ['Grown-ups only', 'صرف بڑوں کے لیے'],
    'parent.gateHint': ['What is {a} + {b}?', '{a} + {b} کتنے ہیں؟'],
    'parent.gateWrong': ['Try that again', 'دوبارہ کوشش کریں'],
    'parent.language': ['Language', 'زبان'],
    'parent.sound': ['Sound', 'آواز'],
    'parent.soundOn': ['On', 'آن'],
    'parent.soundOff': ['Off', 'آف'],
    'parent.policy': ['Privacy policy', 'پرائیویسی پالیسی'],
    'parent.policyBody': [
      'This app works fully offline. It has no internet permission, no adverts, '
          'no analytics and no accounts. Pictures your child makes are saved only '
          'on this phone, inside the app, and are never uploaded. Deleting a '
          'picture or using "Delete all pictures" removes it from the phone. '
          'The app asks for no other permission. Contact: a parent or guardian '
          'can reach the developer through the app store listing.',
      'یہ ایپ مکمل طور پر آف لائن چلتی ہے۔ اس میں انٹرنیٹ کی اجازت نہیں، '
          'کوئی اشتہار نہیں، کوئی تجزیہ نہیں اور کوئی اکاؤنٹ نہیں۔ بچے کی '
          'بنائی ہوئی تصویریں صرف اسی فون میں، ایپ کے اندر محفوظ ہوتی ہیں اور '
          'کہیں نہیں بھیجی جاتیں۔ تصویر مٹانے یا "سب تصویریں مٹا دیں" سے وہ '
          'فون سے ہٹ جاتی ہے۔ ایپ کسی اور اجازت کی درخواست نہیں کرتی۔',
    ],
    'parent.version': ['Version', 'ورژن'],

    // Language names, shown in both languages (a parent must recognise their own)
    'lang.en': ['English', 'English'],
    'lang.ur': ['اردو', 'اردو'],
  };

  static String text(String key) {
    final pair = _strings[key];
    if (pair == null) return '';
    final value = isUrdu ? pair[1] : pair[0];
    return value.isEmpty ? pair[0] : value;
  }
}

/// Short alias used all over the UI: `t('home.draw')`.
String t(String key) => L10n.text(key);

/// A sentence with values in it: `tIn('tool.brushSize', {'n': 3})`.
///
/// Ints are written in the script of the chosen language (Urdu digits in
/// Urdu), strings are inserted as-is. An unknown key renders as an empty
/// string; missing keys are caught by the coverage test, not by a placeholder.
String tIn(String key, Map<String, Object> values) {
  var text = t(key);
  values.forEach((name, value) {
    final rendered = value is int ? num3(value) : '$value';
    text = text.replaceAll('{$name}', rendered);
  });
  return text;
}

/// True when the app is in Urdu: enables right-to-left layout.
bool get isUrdu => SettingsStore.instance.isUrdu;

TextDirection get appTextDirection =>
    isUrdu ? TextDirection.rtl : TextDirection.ltr;

/// A gentle numeric label in the chosen script (Urdu digits are familiar to
/// children reading Urdu).
String num3(int value) {
  if (!isUrdu) return '$value';
  const digits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  return value
      .toString()
      .split('')
      .map((d) => digits[int.parse(d)])
      .join();
}

/// Urdu names for the twelve colours (bubbles, labels, screen readers).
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
