import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The whole settings surface of the app: one choice and nothing else.
///
/// Language is the only preference a parent can change (R7). There is no age
/// mode, no music volume, no voice, no child profile, no streak — those were
/// part of the old product and are gone.
///
/// There is deliberately **no sound switch**: D3(b) removed the audio entirely
/// (11 MB of clips, five voice packs, the music loop and the audioplayers
/// dependency). A switch that controls nothing is a lie to a parent, so the
/// switch went with the sound.
///
/// The first launch picks the phone's own language: an Urdu phone opens in
/// Urdu, anything else in English (owner decision D5). After that the choice
/// belongs to the parent and survives restarts.
class SettingsStore extends ChangeNotifier {
  SettingsStore._();

  static final SettingsStore instance = SettingsStore._();

  static const String _langKey = 'v2.lang';

  /// 'en' or 'ur'.
  String language = 'en';

  bool get isUrdu => language == 'ur';

  /// True once [load] has run, so a test can tell "not loaded" from "English".
  bool get loaded => _loaded;
  bool _loaded = false;

  Future<void> load() async {
    String? storedLang;
    try {
      final prefs = await SharedPreferences.getInstance();
      storedLang = prefs.getString(_langKey);
    } catch (_) {
      // A phone that refuses preferences must still open: defaults below.
    }
    language = storedLang ?? _deviceLanguage();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    if (value != 'en' && value != 'ur') return;
    if (language == value) return;
    language = value;
    notifyListeners();
    await _write((prefs) => prefs.setString(_langKey, value));
  }

  /// The phone's first language, limited to the two the app speaks.
  String _deviceLanguage() {
    try {
      final locale = WidgetsBinding.instance.platformDispatcher.locale;
      return locale.languageCode.toLowerCase() == 'ur' ? 'ur' : 'en';
    } catch (_) {
      return 'en';
    }
  }

  Future<void> _write(Future<void> Function(SharedPreferences) change) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await change(prefs);
    } catch (_) {
      // The choice still applies for this session; nothing is lost on screen.
    }
  }

  @visibleForTesting
  void resetForTest({String language = 'en'}) {
    this.language = language;
    _loaded = true;
  }
}
