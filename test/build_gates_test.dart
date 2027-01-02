import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/app_info.dart';

/// The gates that keep the release honest, all of them reading the real files
/// the build uses rather than a copy of them.
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();

  test('the version a parent reads is the version we ship', () {
    expect(pubspec, contains('version: $kAppVersion'));
  });

  test('font and asset lists only name things that exist after decoding', () {
    // Stories, avatars and audio are gone from the product, so no asset entry,
    // no decode step and no dependency may still point at them.
    expect(pubspec, isNot(contains('assets/audio')));
    expect(pubspec, isNot(contains('assets/avatars')));
    expect(pubspec, isNot(contains('assets/art/stories')));
    expect(pubspec, contains('assets/art/pages/'));
    expect(pubspec, contains('assets/mascot/'));
    expect(Directory('ci-assets/art/pages').existsSync(), isTrue);
    expect(Directory('ci-assets/mascot').existsSync(), isTrue);
    expect(Directory('ci-assets/audio').existsSync(), isFalse);
    expect(Directory('ci-assets/avatars').existsSync(), isFalse);
  });

  test('no audio package is left in the app (D3b)', () {
    expect(pubspec, isNot(contains('audioplayers')));
  });

  test('the release manifest asks for no permission at all', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, isNot(contains('uses-permission')));
    expect(manifest, isNot(contains('INTERNET')));
  });

  test('the mascot ships as two poses, as PNG, decoded from base64 in git', () {
    for (final pose in ['pencil-wave', 'pencil-happy']) {
      final asset = File('ci-assets/mascot/$pose.png.b64');
      expect(asset.existsSync(), isTrue, reason: pose);
      final bytes = base64Decode(asset.readAsStringSync());
      // PNG magic: 89 50 4E 47
      expect(bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47], reason: pose);
      expect(bytes.length, greaterThan(500), reason: pose);
    }
  });

  test('the launcher has a real raster icon at every density', () {
    // Without these, an API<26 launcher can render a blank icon: the adaptive
    // vector is only understood from Android 8 onwards.
    for (final density in [
      'mdpi',
      'hdpi',
      'xhdpi',
      'xxhdpi',
      'xxxhdpi',
    ]) {
      final icon = File('android/app/src/main/res/mipmap-$density/ic_launcher.png');
      expect(icon.existsSync(), isTrue, reason: density);
      expect(icon.lengthSync(), greaterThan(200), reason: density);
    }
    expect(
      File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml')
          .existsSync(),
      isTrue,
    );
  });

  test('the splash is branded, not the Flutter template', () {
    final splash =
        File('android/app/src/main/res/drawable/launch_background.xml')
            .readAsStringSync();
    expect(splash, contains('@color/splash_background'));
    expect(splash, contains('splash_pencil'));
  });

  test('nothing in lib/ uses an emoji as an icon', () {
    final emoji = RegExp(
      r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]',
      unicode: true,
    );
    final offenders = <String>[];
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      final text = file.readAsStringSync();
      if (emoji.hasMatch(text)) offenders.add(file.path);
    }
    expect(offenders, isEmpty, reason: 'emoji icons in: $offenders');
  });

  test('no stray debug printing outside startup', () {
    final offenders = <String>[];
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      if (file.path.endsWith('main.dart')) continue;
      if (RegExp(r'\bprint\(').hasMatch(file.readAsStringSync())) {
        offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty, reason: 'print() in: $offenders');
  });
}
