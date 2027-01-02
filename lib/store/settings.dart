import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The whole settings surface of the app: two switches and nothing else.
///
/// Language and sound are the only preferences a parent can change (R7). There
/// is no age mode, no music volume, no child profile, no streak — those were
/// part of the old product and are gone.
///
/// The first launch picks the phone's own language: an Urdu phone opens in
/// Urdu, anything else in English (owner decision D5). After that the choice
/// belongs to the parent and survives restarts.
class SettingsStore extends ChangeNotifier {
  SettingsStore._();

  static final SettingsStore instance = SettingsStore._();

  static const String _langKey = 'v2.lang';
  static const String _soundKey = 'v2.sound';

  /// 'en' or 'ur'.
  String language = 'en';

  bool soundOn = true;

  bool get isUrdu => language == 'ur';

  /// True once [load] has run, so a test can tell "not loaded" from "English".
  bool get loaded => _loaded;
  bool _loaded = false;

  Future<void> load() async {
    String? storedLang;
    bool? storedSound;
    try {
      final prefs = await SharedPreferences.getInstance();
      storedLang = prefs.getString(_langKey);
      storedSound = prefs.getBool(_soundKey);
    } catch (_) {
      // A phone that refuses preferences must still open: defaults below.
    }
    language = storedLang ?? _deviceLanguage();
    soundOn = storedSound ?? true;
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

  Future<void> setSoundOn(bool value) async {
    if (soundOn == value) return;
    soundOn = value;
    notifyListeners();
    await _write((prefs) => prefs.setBool(_soundKey, value));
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
  void resetForTest({String language = 'en', bool soundOn = true}) {
    this.language = language;
    this.soundOn = soundOn;
    _loaded = true;
  }
}
