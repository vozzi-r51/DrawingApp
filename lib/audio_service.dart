import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'app_state.dart';
import 'characters.dart';
import 'dialogues.dart';
import 'l10n.dart';

/// Character voices + calm background music.
///
/// Each character has its own generated English voice clips. While a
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
  final ValueNotifier<({String character, String en})?> lastLine =
      ValueNotifier(null);

  bool _musicStarted = false;
  int _praiseCounter = 0;

  Future<void> init() async {
    await _voice.setReleaseMode(ReleaseMode.stop);
    await _music.setReleaseMode(ReleaseMode.loop);
    _voice.onPlayerComplete.listen((_) => _onVoiceDone());
  }

  void _onVoiceDone() {
    if (speakingCharacter.value != null) {
      speakingCharacter.value = null;
      _restoreMusicVolume();
    }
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
    lastLine.value = (character: characterId, en: line.pick(isUrdu));
    await _playClip(characterId, key);
  }

  /// Speak one of a friend's 50 feature lines (drawing, colour, fill,
  /// games, stories, Art Lab, learning, praise…). The bubble text is
  /// always in the chosen language; a matching recorded clip plays
  /// underneath so the friend's own voice is still heard.
  int _lineRotation = 0;

  Future<void> say(String characterId, String category, {int? index}) async {
    final voice = kVoices[characterId] ?? kVoices['noor']!;
    final lines = voice.of(category);
    if (lines.isEmpty) return;
    final at = index ?? _lineRotation++;
    final line = lines[at % lines.length];
    lastLine.value = (character: characterId, en: line.pick(isUrdu));
    await _playClip(characterId, _clipFor(category));
  }

  /// Which recorded clip best matches a dialogue category.
  String _clipFor(String category) => switch (category) {
        'praise' || 'draw' || 'colour' || 'fill' || 'skills' => 'praise1',
        'games' || 'stories' => 'praise2',
        'learn' => 'praise3',
        'encourage' || 'mistake' => 'encourage',
        'goodbye' => 'goodbye',
        _ => 'greeting',
      };

  /// Play an arbitrary bundled clip for a character with bubble text,
  /// e.g. story narration or a colour name.
  Future<void> speakClip(
    String characterId,
    String clipKey, {
    required String en,
  }) async {
    lastLine.value = (character: characterId, en: en);
    await _playClip(characterId, clipKey);
  }

  Future<void> _playClip(String characterId, String clipKey) async {
    if (!AppSettings.instance.voiceOn) return;
    await _playAsset(
      characterId,
      characterById(characterId).voiceClip(clipKey),
    );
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
    await _voice.stop();
    _onVoiceDone();
  }
}
