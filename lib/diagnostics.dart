import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'art_files.dart';
import 'canvas_fill.dart';

/// Checking the things only a real device can answer.
///
/// The release build does four risky things that no unit test can prove:
/// it strips classes with R8, it shrinks resources, it ships fonts as assets,
/// and it loads native plugins. A stripped plugin does not fail the build — it
/// fails on a child's phone when the music or a saved picture is missing. This
/// runs the same paths and says, in one screen, whether they work here.
///
/// Nothing leaves the device: no network call, no crash upload, no analytics.
enum ProbeStatus { ok, failed, skipped }

class ProbeResult {
  const ProbeResult(this.name, this.status, this.detail);

  /// Short English name, translated at the call site (`ui(name)`).
  final String name;
  final ProbeStatus status;

  /// What happened, in plain words. Never a stack trace.
  final String detail;

  bool get passed => status == ProbeStatus.ok;

  @override
  String toString() => '$name: ${status.name} ($detail)';
}

/// Loads one bundled asset. Injectable so tests need no real bundle.
typedef AssetLoader = Future<ByteData> Function(String key);

/// Writes, reads back and deletes a small file.
typedef StorageProbe = Future<bool> Function();

/// Touches the audio plugin without making a sound.
typedef AudioProbe = Future<void> Function();

/// Reads back a preference it just wrote.
typedef PreferencesProbe = Future<bool> Function();

/// Runs the bucket fill's background scan. A widget test cannot spawn an
/// isolate, so this is a seam like the others.
typedef FillProbe = Future<String> Function();

/// The four font files the release promises.
const List<String> kFontAssets = <String>[
  'assets/fonts/Fredoka-Regular.ttf',
  'assets/fonts/Fredoka-SemiBold.ttf',
  'assets/fonts/Fredoka-Bold.ttf',
  'assets/fonts/NotoNastaliqUrdu.ttf',
];

class DeviceCheck {
  DeviceCheck({
    AssetLoader? loadAsset,
    StorageProbe? storage,
    AudioProbe? audio,
    PreferencesProbe? preferences,
    FillProbe? fill,
    this.timeout = const Duration(seconds: 3),
  })  : _loadAsset = loadAsset ?? rootBundle.load,
        _storage = storage ?? _checkArtFolder,
        _audio = audio ?? _checkAudioPlayer,
        _preferences = preferences ?? _checkPreferences,
        _fill = fill ?? _fillEngine;

  final AssetLoader _loadAsset;
  final StorageProbe _storage;
  final AudioProbe _audio;
  final PreferencesProbe _preferences;
  final FillProbe _fill;

  /// Every probe is bounded: a plugin that never answers must not leave a
  /// parent staring at a spinner.
  final Duration timeout;

  Future<List<ProbeResult>> run() async {
    return <ProbeResult>[
      await _probe('Fonts', _fonts),
      await _probe(
          'Picture folder',
          () async => await _storage()
              ? 'wrote, read back and deleted a picture'
              : throw StateError('the folder refused a write')),
      await _probe(
          'Saved settings',
          () async => await _preferences()
              ? 'wrote and read back a setting'
              : throw StateError('a setting did not read back')),
      await _probe('Sound', () async {
        await _audio();
        return 'player created and volume set (silently)';
      }),
      await _probe('Bucket fill', _fill),
    ];
  }

  /// Runs one probe, converting a throw or a hang into a plain failure.
  Future<ProbeResult> _probe(
      String name, Future<String> Function() probe) async {
    try {
      final detail = await probe().timeout(timeout);
      return ProbeResult(name, ProbeStatus.ok, detail);
    } on TimeoutException {
      return ProbeResult(name, ProbeStatus.failed,
          'no answer after ${timeout.inSeconds}s — the build stripped something it needed');
    } catch (error) {
      return ProbeResult(name, ProbeStatus.failed, _plain(error));
    }
  }

  /// Errors are shown without a stack trace, so the screen stays readable.
  String _plain(Object error) {
    final text = error.toString();
    return text.length > 120 ? '${text.substring(0, 120)}…' : text;
  }

  Future<String> _fonts() async {
    var loaded = 0;
    for (final asset in kFontAssets) {
      final bytes = await _loadAsset(asset);
      if (bytes.lengthInBytes < 1000) {
        throw StateError('$asset is only ${bytes.lengthInBytes} bytes');
      }
      loaded++;
    }
    return '$loaded font files inside the app';
  }

  /// The same write/read/delete cycle a saved picture uses.
  static Future<bool> _checkArtFolder() async {
    final files = await ArtworkFiles.open();
    if (files == null) return false;
    final bytes = Uint8List.fromList(<int>[1, 2, 3, 4]);
    final wrote = await files.write('diagnostic', bytes);
    if (!wrote) return false;
    final back = await files.read('diagnostic');
    await files.delete('diagnostic');
    return back != null && back.length == 4;
  }

  /// Creating a player and setting its volume is the path R8 would break; the
  /// volume is set to silence so a check never makes a noise.
  static Future<void> _checkAudioPlayer() async {
    final player = AudioPlayer(playerId: 'diagnostic');
    try {
      await player.setVolume(0);
    } finally {
      await player.dispose();
    }
  }

  static Future<bool> _checkPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    const key = 'kid.diagnostic';
    final wrote = await prefs.setString(key, 'ok');
    final back = prefs.getString(key);
    await prefs.remove(key);
    return wrote && back == 'ok';
  }

  /// The bucket fill runs its scan on a background isolate; if isolate creation
  /// were unavailable the tool would silently stop filling.
  static Future<String> _fillEngine() async {
    final size = 8;
    final pixels = Uint8List(size * size * 4);
    for (var i = 0; i < pixels.length; i += 4) {
      pixels[i] = 255;
      pixels[i + 1] = 255;
      pixels[i + 2] = 255;
      pixels[i + 3] = 255;
    }
    final filled = await floodFillOffThread(
      pixels,
      width: size,
      height: size,
      seedX: 4,
      seedY: 4,
      r: 232,
      g: 95,
      b: 60,
    );
    final at = (4 * size + 4) * 4;
    if (filled[at] != 232 || filled[at + 1] != 95) {
      throw StateError('the filled pixel is ${filled[at]},${filled[at + 1]}');
    }
    return '$size×$size filled on a background isolate';
  }
}
