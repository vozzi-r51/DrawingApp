import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'app_state.dart';
import 'characters.dart';

/// Character voices + calm background music.
///
/// Each character has its own generated voice clips in Urdu
/// (human-like neural ur-PK voices, not robotic) and English.
/// Language setting decides: Urdu only, English only, or Both
/// (Urdu clip first, then the English clip). While a
/// clip plays, [speakingCharacter] holds that character's id so the UI
/// can lip-sync (talk mood + mouth pulse) in sync with playback state.
/// Music ducks under voices and loops quietly; parents control mute
/// and volume in settings.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _voice = AudioPlayer(playerId: 'voice');
  final AudioPlayer _music = AudioPlayer(playerId: 'music');

  /// Character id currently speaking, or null. Drives lip-sync.
  final ValueNotifier<String?> speakingCharacter = ValueNotifier(null);

  /// Last line shown/spoken, for speech bubbles.
  final ValueNotifier<({String character, String en, String ur})?> lastLine =
      ValueNotifier(null);

  bool _musicStarted = false;
  int _praiseCounter = 0;

  /// Remaining clips in a Both-mode sequence (Urdu, then English).
  final List<String> _pendingClips = [];
  String? _pendingCharacter;

  Future<void> init() async {
    await _voice.setReleaseMode(ReleaseMode.stop);
    await _music.setReleaseMode(ReleaseMode.loop);
    _voice.onPlayerComplete.listen((_) => _onClipComplete());
    _voice.onPlayerStateChanged.listen((state) {
      // 'stopped' also fires when we stop() before playing the next
      // clip; only treat it as done when no sequence is pending.
      if (state == PlayerState.stopped && _pendingClips.isEmpty) {
        _onVoiceDone();
      }
    });
  }

  void _onVoiceDone() {
    _pendingClips.clear();
    _pendingCharacter = null;
    if (speakingCharacter.value != null) {
      speakingCharacter.value = null;
      _restoreMusicVolume();
    }
  }

  /// A clip finished: play the next language clip if queued (Both
  /// mode), keeping lip-sync on the same character throughout.
  Future<void> _onClipComplete() async {
    if (_pendingClips.isNotEmpty && _pendingCharacter != null) {
      final next = _pendingClips.removeAt(0);
      await _playAsset(_pendingCharacter!, next);
    } else {
      _onVoiceDone();
    }
  }

  /// Clip paths for a key in the parent's language setting.
  List<String> _clipsFor(String characterId, String key) {
    final character = characterById(characterId);
    final settings = AppSettings.instance;
    return [
      if (settings.playUrduVoice) character.voiceClip(key, urdu: true),
      if (settings.playEnglishVoice) character.voiceClip(key),
    ];
  }

  Future<void> _duckMusic() async {
    if (_musicStarted) {
      await _music.setVolume(AppSettings.instance.musicVolume * 0.35);
    }
  }

  Future<void> _restoreMusicVolume() async {
    if (_musicStarted) {
      await _music.setVolume(AppSettings.instance.musicVolume);
    }
  }

  /// Play a character's scripted line by dialogue key, e.g. 'greeting'.
  /// Shows the bubble text even if voice is muted by parents.
  Future<void> speak(String characterId, String key) async {
    final line = dialogueFor(characterId, key);
    lastLine.value = (character: characterId, en: line.en, ur: line.ur);
    await _playSequence(characterId, _clipsFor(characterId, key));
  }

  /// Play an arbitrary bundled clip for a character with bubble text,
  /// e.g. story narration or a colour name.
  Future<void> speakClip(
    String characterId,
    String clipKey, {
    required String en,
    required String ur,
  }) async {
    lastLine.value = (character: characterId, en: en, ur: ur);
    await _playSequence(characterId, _clipsFor(characterId, clipKey));
  }

  Future<void> _playSequence(String characterId, List<String> paths) async {
    if (!AppSettings.instance.voiceOn || paths.isEmpty) return;
    _pendingClips
      ..clear()
      ..addAll(paths.skip(1));
    _pendingCharacter = characterId;
    await _playAsset(characterId, paths.first);
  }

  Future<void> _playAsset(String characterId, String assetPath) async {
    try {
      speakingCharacter.value = characterId;
      await _duckMusic();
      await _voice.stop();
      await _voice.play(AssetSource(assetPath));
    } catch (_) {
      // Missing clip or platform issue: bubble text still shows,
      // the app must never crash for a child.
      _onVoiceDone();
    }
  }

  /// Rotating praise from a character.
  Future<void> praise(String characterId) async {
    _praiseCounter++;
    await speak(characterId, 'praise${(_praiseCounter % 3) + 1}');
  }

  Future<void> startMusic() async {
    if (_musicStarted || !AppSettings.instance.musicOn) return;
    try {
      await _music.setVolume(AppSettings.instance.musicVolume);
      await _music.play(AssetSource('audio/music/calm_loop.mp3'));
      _musicStarted = true;
    } catch (_) {
      try {
        await _music.play(AssetSource('audio/music/calm_loop.wav'));
        _musicStarted = true;
      } catch (_) {
        _musicStarted = false;
      }
    }
  }

  Future<void> applyMusicSettings() async {
    if (!AppSettings.instance.musicOn) {
      await _music.pause();
      _musicStarted = false;
    } else if (_musicStarted) {
      await _music.setVolume(AppSettings.instance.musicVolume);
    } else {
      await startMusic();
    }
  }

  Future<void> stopVoice() async {
    _pendingClips.clear();
    _pendingCharacter = null;
    await _voice.stop();
    _onVoiceDone();
  }
}
