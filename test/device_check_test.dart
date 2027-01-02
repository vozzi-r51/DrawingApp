import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/device_check_screen.dart';
import 'package:kids_drawing/diagnostics.dart';

/// The device check exists because the release build's riskiest behaviour —
/// R8 stripping a plugin, fonts missing from the bundle, a folder that cannot
/// be written — fails silently and only on a phone. These tests prove the
/// *check* is honest: it reports what happened, it never hangs, and one broken
/// probe does not hide the others.
/// Every font present: a healthy build.
Future<ByteData> _allFonts(String key) async => ByteData(4096);

/// The exact failure this check exists for: a font the theme asks for is not
/// inside the package.
Future<ByteData> _missingNastaliq(String key) async {
  if (key.contains('NotoNastaliqUrdu')) {
    throw StateError('$key is not in the bundle');
  }
  return ByteData(4096);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('the check reports what really happened', () {
    test('a healthy device gets five ticks', () async {
      final results = await DeviceCheck(
        loadAsset: _allFonts,
        storage: () async => true,
        audio: () async {},
        preferences: () async => true,
      ).run();

      expect(results.length, 5);
      expect(results.map((r) => r.name),
          ['Fonts', 'Picture folder', 'Saved settings', 'Sound',
           'Bucket fill']);
      for (final result in results) {
        expect(result.status, ProbeStatus.ok, reason: '$result');
      }
    });

    test('a font missing from the bundle is a failure, named', () async {
      final results = await DeviceCheck(
        loadAsset: _missingNastaliq,
        storage: () async => true,
        audio: () async {},
        preferences: () async => true,
      ).run();

      final fonts = results.first;
      expect(fonts.status, ProbeStatus.failed,
          reason: 'asking for a font we did not ship must not look fine');
      expect(fonts.detail, contains('NotoNastaliqUrdu'));
    });

    test('one broken plugin does not hide the others', () async {
      final results = await DeviceCheck(
        loadAsset: _allFonts,
        storage: () async => true,
        audio: () async => throw StateError('no audio plugin'),
        preferences: () async => true,
      ).run();

      final audio = results.firstWhere((r) => r.name == 'Sound');
      expect(audio.status, ProbeStatus.failed);
      expect(audio.detail, contains('no audio plugin'));
      expect(results.where((r) => r.passed).length, 4);
    });

    test('a probe that never answers is a failure, not a spinner', () async {
      final results = await DeviceCheck(
        loadAsset: _allFonts,
        storage: () => Completer<bool>().future, // never completes
        audio: () async {},
        preferences: () async => true,
        timeout: const Duration(milliseconds: 80),
      ).run();

      final storage = results.firstWhere((r) => r.name == 'Picture folder');
      expect(storage.status, ProbeStatus.failed);
      expect(storage.detail.toLowerCase(), contains('no answer'));
    });

    test('a folder that cannot be written is a failure', () async {
      final results = await DeviceCheck(
        loadAsset: _allFonts,
        storage: () async => false,
        audio: () async {},
        preferences: () async => true,
      ).run();

      expect(results.firstWhere((r) => r.name == 'Picture folder').status,
          ProbeStatus.failed);
    });

    test('the bucket fill really runs on a background isolate', () async {
      final results = await DeviceCheck(
        loadAsset: _allFonts,
        storage: () async => true,
        audio: () async {},
        preferences: () async => true,
      ).run();

      final fill = results.firstWhere((r) => r.name == 'Bucket fill');
      expect(fill.status, ProbeStatus.ok, reason: '$fill');
      expect(fill.detail, contains('8×8'));
    });
  });

  group('the parent can read the result', () {
    testWidgets('the screen lists every probe and a verdict', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final check = DeviceCheck(
        loadAsset: _missingNastaliq,
        storage: () async => true,
        audio: () async {},
        preferences: () async => true,
        // A widget test cannot spawn an isolate, so the fill is faked here;
        // the plain test above runs the real one.
        fill: () async => '8×8 filled on a background isolate',
      );
      await tester.pumpWidget(MaterialApp(home: DeviceCheckScreen(check: check)));
      await tester.pumpAndSettle();

      expect(find.text('Fonts'), findsOneWidget);
      expect(find.text('Bucket fill'), findsOneWidget);
      // One probe fails on purpose (the missing Nastaliq file).
      expect(find.textContaining('not ready'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(4));
      expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    });
  });
}
