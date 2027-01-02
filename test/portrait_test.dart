import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// R2: the app is portrait. This is the exact regression that happened once
/// already — the manifest said landscape, the blueprint said landscape, and a
/// whole map was designed sideways — so it is now a test, not a promise.
void main() {
  test('the Android manifest locks the activity to portrait', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:screenOrientation="portrait"'));
    expect(manifest, isNot(contains('sensorLandscape')));
    expect(manifest, isNot(contains('landscapeLeft')));
    expect(manifest, isNot(contains('landscapeRight')));
  });

  test('the Dart side asks for portrait and never for landscape', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('DeviceOrientation.portraitUp'));
    expect(main, isNot(contains('landscape')));
  });

  test('no screen file mentions landscape', () {
    final offenders = <String>[];
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      if (file.readAsStringSync().toLowerCase().contains('landscape')) {
        offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty, reason: 'portrait only: $offenders');
  });
}
