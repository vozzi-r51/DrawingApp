import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Phase 4 — release (items 18–21).
///
/// Everything here is a fact about the repository that can be checked without
/// a phone, a Mac or a Play Console account. These are the things that were
/// wrong as the app stood:
///
/// * `applicationId` was still Flutter's `com.kidsdrawing.kids_drawing` with
///   the generated `TODO: specify your own unique Application ID` above it — a
///   permanent, unchangeable identity on Play chosen by nobody.
/// * the release build was signed with the **debug** key, which Play refuses
///   and which lets anyone rebuild an update for the same package.
/// * the launcher icon was one flat vector: no adaptive icon, so Android 8+
///   put it inside a white pill and Android 13 themed icons have nothing to
///   use.
/// * nothing shrank the release binary, and no split APKs were produced.
/// * `ios/Runner` exists without an Xcode project, so the repo *looks* like an
///   iOS app while it cannot be built.
/// * there is no Play Families checklist and no signed artefact from CI.
String _read(String path) => File(path).readAsStringSync();

String _gradle() => _read('android/app/build.gradle.kts');

void main() {
  group('18. release identity and signing', () {
    test('the application id is ours, not the generated placeholder', () {
      final gradle = _gradle();
      expect(gradle.contains('TODO: Specify your own unique Application ID'),
          isFalse,
          reason: 'the generated TODO must not ship');
      final id = RegExp(r'applicationId\s*=\s*"([^"]+)"')
          .firstMatch(gradle)
          ?.group(1);
      expect(id, isNotNull);
      expect(id, 'com.vozzi.kidsdrawing',
          reason: 'the package name is permanent on Play');
      expect(id!.contains('kids_drawing'), isFalse,
          reason: 'an underscore in a store package reads as unfinished');
    });

    test('the release build is not signed with the debug key', () {
      final gradle = _gradle();
      expect(gradle.contains('signingConfig = signingConfigs.getByName("debug")'),
          isFalse,
          reason: 'Play rejects a debug-signed upload, and debug keys are shared');
      expect(gradle, contains('key.properties'),
          reason: 'the real key is supplied outside the repo');
      expect(gradle, contains('create("release")'));
      expect(File('android/.gitignore').readAsStringSync(),
          contains('key.properties'),
          reason: 'the keystore password never enters git');
    });

    test('the signing steps are written down for a human', () {
      final doc = File('docs/release-signing.md');
      expect(doc.existsSync(), isTrue);
      final text = doc.readAsStringSync();
      expect(text.toLowerCase(), contains('keytool'));
      expect(text.toLowerCase(), contains('key.properties'));
      expect(text.toLowerCase(), contains('play'));
    });
  });

  group('19. the launcher icon and the size of the release', () {
    test('an adaptive icon exists for every launcher', () {
      expect(
          File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml')
              .existsSync(),
          isTrue,
          reason: 'without it Android 8+ crops a flat square');
      expect(
          File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml')
              .existsSync(),
          isTrue);
      expect(
          File('android/app/src/main/res/drawable/ic_launcher_foreground.xml')
              .existsSync(),
          isTrue,
          reason: 'adaptive icons need a foreground layer inside the safe zone');
      // Below API 26 the manifest still needs something to draw.
      expect(
          File('android/app/src/main/res/mipmap-anydpi/ic_launcher.xml')
              .existsSync(),
          isTrue,
          reason: 'older launchers must not find a missing resource');

      final manifest = _read('android/app/src/main/AndroidManifest.xml');
      expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
      expect(manifest, contains('android:roundIcon="@mipmap/ic_launcher_round"'));
    });

    test('the release is shrunk and split by CPU', () {
      final gradle = _gradle();
      expect(gradle, contains('isMinifyEnabled = true'),
          reason: 'a children\'s app should not ship dead code');
      expect(gradle, contains('isShrinkResources = true'));
      expect(gradle, contains('proguard-rules.pro'));
      expect(gradle, contains('splits'));
      expect(gradle, contains('armeabi-v7a'));
      expect(gradle, contains('arm64-v8a'));
    });

    test('the keep rules cover the plugins that would break silently', () {
      final rules = File('android/app/proguard-rules.pro');
      expect(rules.existsSync(), isTrue);
      final text = rules.readAsStringSync();
      expect(text, contains('io.flutter'));
      expect(text, contains('audioplayers'));
      expect(text, contains('path_provider'));
    });
  });

  group('20. iOS is declared, not pretended', () {
    test('the README says Android-only and why', () {
      final readme = _read('README.md').toLowerCase();
      expect(readme, contains('android'));
      expect(readme, contains('ios'));
      expect(
        readme.contains('android-only') ||
            readme.contains('no ios build') ||
            readme.contains('ios is not built'),
        isTrue,
        reason: 'a half-present ios/ folder is worse than a stated decision',
      );
    });

    test('the ios folder explains what is missing', () {
      expect(File('ios/README.md').existsSync(), isTrue);
      final text = File('ios/README.md').readAsStringSync().toLowerCase();
      expect(text, contains('xcodeproj'));
      expect(text, contains('mac'));
    });
  });

  group('21. Play readiness and a signed artefact from CI', () {
    test('the Play Families checklist exists and is honest', () {
      final doc = File('docs/play-families.md');
      expect(doc.existsSync(), isTrue);
      final text = doc.readAsStringSync().toLowerCase();
      for (final topic in ['ads', 'data', 'permission', 'offline', 'rating']) {
        expect(text, contains(topic), reason: 'the checklist must cover $topic');
      }
    });

    test('CI builds a bundle and proves the signing path', () {
      final workflow = _read('.github/workflows/build-apk.yml');
      expect(workflow, contains('flutter build appbundle'),
          reason: 'Play wants an .aab, not an .apk');
      expect(workflow, contains('keytool'),
          reason: 'the signing path is exercised on every run');
      expect(workflow, contains('key.properties'));
      expect(workflow, contains('printcert'),
          reason: 'prove the artefact is not debug-signed');
    });

    test('the release notes describe this release, not the last one', () {
      final doc = File('docs/release-1.4.0.md');
      expect(doc.existsSync(), isTrue);
      final text = doc.readAsStringSync();
      expect(text, contains('1.4.0'));
    });

    test('pubspec and the release notes agree on the version', () {
      final pubspec = _read('pubspec.yaml');
      final version = RegExp(r'^version:\s*([0-9.]+)\+([0-9]+)',
              multiLine: true)
          .firstMatch(pubspec);
      expect(version, isNotNull, reason: 'version must be name+build');
      final name = version!.group(1)!;
      final build = int.parse(version.group(2)!);

      // The version itself is checked against the release notes rather than
      // pinned here: this test exists to stop *silent* drift (1.4.0 once
      // became 1.22.0), not to freeze the number across releases.
      expect(build, greaterThan(26),
          reason: 'Play refuses a versionCode that does not go up');
      final notes = File('docs/release-$name.md');
      expect(notes.existsSync(), isTrue,
          reason: 'every release ships notes named after its version');
      expect(notes.readAsStringSync(), contains(name));
    });
  });
}
