import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/islands.dart';
import 'package:kids_drawing/world_map_screen.dart';

/// Release facts that are easy to break silently.
///
/// CI proves the APK builds, is signed and asks for no internet permission.
/// These tests prove the things that live in *files* and would only be noticed
/// by a store reviewer, a parent, or a reviewer of the privacy policy:
///
///   1. one version number, written in two places that must agree;
///   2. a package name that cannot drift from the listing and the policy;
///   3. a manifest that asks for no permission at all;
///   4. an orientation the map and the manifest agree on;
///   5. no debug printing in the shipped code.
void main() {
  String read(String path) => File(path).readAsStringSync();

  String pubspecVersion() {
    final line = read('pubspec.yaml')
        .split('\n')
        .firstWhere((l) => l.startsWith('version:'));
    return line.split(':')[1].trim();
  }

  group('one version, in the places that must agree', () {
    test('pubspec is a lockstep name+code', () {
      final version = pubspecVersion();
      expect(RegExp(r'^\d+\.\d+\.\d+\+\d+$').hasMatch(version), isTrue,
          reason: 'version "$version" is not name+code');
    });

    test('the release notes carry the same version', () {
      final notes = read('docs/release-1.5.0.md');
      final version = pubspecVersion();
      final name = version.split('+')[0];
      final code = version.split('+')[1];
      expect(notes, contains('Release $name (+$code)'),
          reason: 'docs/release-1.5.0.md is not about $version');
    });

    test('Gradle reads the version from pubspec, never its own', () {
      final gradle = read('android/app/build.gradle.kts');
      expect(gradle, contains('versionCode = flutter.versionCode'));
      expect(gradle, contains('versionName = flutter.versionName'));
      expect(RegExp(r'versionCode\s*=\s*\d+').hasMatch(gradle), isFalse,
          reason: 'a hard-coded versionCode would drift from pubspec.yaml');
    });
  });

  group('the package and the promises about it', () {
    const packageId = 'com.vozzi.kidsdrawing';

    test('applicationId matches the store record and the policy', () {
      expect(read('android/app/build.gradle.kts'),
          contains('applicationId = "$packageId"'));
      expect(read('docs/store/listing.md'), contains(packageId),
          reason: 'the store record must name the real package');
      expect(read('docs/privacy-policy.md'), contains('Kids Drawing'),
          reason: 'a policy that never names the app is not about it');
    });

    test('the manifest asks for no permission at all', () {
      final manifest = read('android/app/src/main/AndroidManifest.xml');
      // The privacy policy promises the app has no internet permission. A
      // dependency can add one through a merged manifest, which CI checks on
      // the built APK; this is the source-level half of the same promise. If a
      // feature ever genuinely needs a permission, this test should be changed
      // deliberately, together with the policy.
      expect(manifest.contains('android.permission.INTERNET'), isFalse,
          reason: 'the policy says the app has no internet permission');
      expect(manifest.contains('<uses-permission'), isFalse,
          reason: 'the policy says the app collects nothing and asks for '
              'nothing; adding a permission needs a policy change first');
    });

    test('the app is landscape-only, and the map agrees', () {
      final manifest = read('android/app/src/main/AndroidManifest.xml');
      expect(manifest, contains('sensorLandscape'),
          reason: 'the manifest pins landscape; the design assumes it');
      expect(File('lib/main.dart').readAsStringSync(),
          contains('DeviceOrientation.landscapeLeft'));
      // The map is a board a child sees at once, not a column to scroll: a
      // portrait map inside a landscape app wastes the screen.
      expect(WorldMapScreen.designSize.width,
          greaterThan(WorldMapScreen.designSize.height),
          reason: 'the map is designed portrait but the app is landscape');
    });
  });

  group('release hygiene', () {
    test('no debug printing in shipped code', () {
      // One exception, deliberate: main.dart logs a stack when a startup step
      // fails, because that log is the only diagnostic a parent's phone will
      // ever produce. Everything else must be silent.
      const allowlisted = 'lib/main.dart';
      final offenders = <String>[];
      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        if (entity.path.endsWith(allowlisted)) continue;
        for (final line in entity.readAsLinesSync()) {
          final trimmed = line.trim();
          if (trimmed.startsWith('//')) continue;
          if (trimmed.contains('print(') || trimmed.contains('debugPrint(')) {
            final excerpt =
                trimmed.length > 60 ? trimmed.substring(0, 60) : trimmed;
            offenders.add('${entity.path}: $excerpt');
          }
        }
      }
      expect(offenders, isEmpty,
          reason: 'a release build should not print: $offenders');
    });

    test('the ship checklist still names its three blockers', () {
      final checklist = read('docs/ship-checklist.md');
      for (final blocker in [
        'device-checklist.md',
        'KEYSTORE_BASE64',
        'privacy-policy.md',
      ]) {
        expect(checklist, contains(blocker), reason: 'blocker $blocker is gone');
      }
      expect(checklist, contains('Blockers'));
    });

    test('the privacy policy is still a draft that says so', () {
      // Tripwire, not a bug: the policy is written but not hosted. When it is
      // published, this test should fail until the placeholder is removed - so
      // it cannot be forgotten, and cannot be silently left behind either.
      expect(read('docs/privacy-policy.md'), contains('HOSTING NOTE'),
          reason: 'if the policy is now hosted, delete this tripwire and the '
              'placeholder in the same commit');
    });

    test('the device checklist covers the islands and the generated pages', () {
      final checklist = read('docs/device-checklist.md');
      expect(checklist, contains('The world map'));
      expect(checklist, contains('The generated pages'));
    });

    test('every island is reachable content, not a promise', () {
      // A last sanity line for the release: seven islands, each with a path
      // worth walking.
      expect(kIslands, hasLength(7));
      for (final island in kIslands) {
        expect(island.path.length, greaterThanOrEqualTo(6),
            reason: '${island.id} is too thin to be a world');
        expect(island.nameUr, isNot(island.nameEn));
      }
    });
  });
}
