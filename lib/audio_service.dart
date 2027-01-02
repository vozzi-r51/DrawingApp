import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app_state.dart';
import 'characters.dart';
import 'dialogues.dart';
import 'l10n.dart';
import 'voice_policy.dart';

/// Character voices + calm background music.
///
/// Each character has its own generated English voice clips. While a
/// clip plays, [speakingCharacter] holds that character's id so the UI
/// can lip-sync (talk mood + mouth pulse) in sync with playback state.
/// Music ducks under voices and loops quietly; parents control mute
/// and volume in settings.
class AudioService with WidgetsBindingObserver {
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

  /// True while the app is in the background and the players are paused.
  /// Public so the behaviour can be checked without a speaker.
  bool pausedForBackground = false;

  Future<void> init() async {
    try {
      await _voice.setReleaseMode(ReleaseMode.stop);
      await _music.setReleaseMode(ReleaseMode.loop);
      _voice.onPlayerComplete.listen((_) => _onVoiceDone());
    } catch (_) {
      // No audio plugin (a test, or a device that refuses): stay silent but
      // keep the lifecycle observer attached.
    }
    // A child who puts the phone down must not leave a friend talking, and a
    // paused app must not keep the music (and the battery) running.
    attachLifecycle();
  }

  bool _observing = false;

  /// Starts listening for app lifecycle changes. Separate from [init] so it
  /// can be used without touching the audio plugin (tests, or a device whose
  /// audio is unavailable).
  void attachLifecycle() {
    if (_observing) return;
    _observing = true;
    WidgetsBinding.instance.addObserver(this);
  }

  /// Called by the lifecycle observer, and directly by tests.
  Future<void> handleLifecycle(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        if (pausedForBackground) return;
        pausedForBackground = true;
        await _safely(_voice.pause);
        await _safely(_music.pause);
      case AppLifecycleState.resumed:
        if (!pausedForBackground) return;
        pausedForBackground = false;
        if (!_musicStarted) return;
        await _safely(_music.resume);
        await _safely(_restoreMusicVolume);
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Runs one player action without letting a missing or mute platform hold
  /// the lifecycle callback open, and without leaking a late error.
  Future<void> _safely(Future<void> Function() action, {int ms = 400}) {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    action().then((_) => finish(), onError: (_) => finish());
    return done.future.timeout(Duration(milliseconds: ms), onTimeout: finish);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    handleLifecycle(state);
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
    lastLine.value = (character: characterId, en: line.text(isUrdu));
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

  /// Counted for tests and for the parent report: how many clips the app
  /// actually asked for. Counted before the player is touched, so the number
  /// is the decision, not the platform's luck.
  int clipsRequested = 0;

  Future<void> _playClip(String characterId, String clipKey) async {
    if (!voiceClipAllowed(
        isUrdu: isUrdu, voiceOn: AppSettings.instance.voiceOn)) {
      return;
    }
    clipsRequested++;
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
