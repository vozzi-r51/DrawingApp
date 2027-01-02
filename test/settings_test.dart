import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/store/settings.dart';

/// R7 and D5: two settings, and the phone's own language on first launch.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('first launch with no stored choice opens in English', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore.instance;
    await store.load();
    expect(store.language, 'en');
    expect(store.isUrdu, isFalse);
    expect(store.soundOn, isTrue);
  });

  test('a stored choice survives a restart', () async {
    SharedPreferences.setMockInitialValues({'v2.lang': 'ur', 'v2.sound': false});
    final store = SettingsStore.instance;
    await store.load();
    expect(store.language, 'ur');
    expect(store.soundOn, isFalse);

    // Second "launch": a fresh load reads the same values back.
    await store.load();
    expect(store.isUrdu, isTrue);
  });

  test('changing the language writes it for the next launch', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore.instance;
    await store.load();
    var notified = 0;
    store.addListener(() => notified++);
    await store.setLanguage('ur');
    expect(store.language, 'ur');
    expect(notified, greaterThan(0), reason: 'the app must rebuild at once');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('v2.lang'), 'ur');
  });

  test('an unknown language code is ignored', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore.instance;
    await store.load();
    await store.setLanguage('fr');
    expect(store.language, 'en');
  });

  test('sound toggles and persists', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore.instance;
    await store.load();
    await store.setSoundOn(false);
    expect(store.soundOn, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('v2.sound'), isFalse);
  });
}
