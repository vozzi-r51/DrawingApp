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
  });

  test('a stored choice survives a restart', () async {
    SharedPreferences.setMockInitialValues({'v2.lang': 'ur'});
    final store = SettingsStore.instance;
    await store.load();
    expect(store.language, 'ur');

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

  test('there is no sound setting at all (D3b)', () async {
    // Audio was removed with its assets; a switch that controls nothing would
    // be a lie in the parent area.
    SharedPreferences.setMockInitialValues({});
    await SettingsStore.instance.load();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('v2.sound'), isNull);
  });
}
