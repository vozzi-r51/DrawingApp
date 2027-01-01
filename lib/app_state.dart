import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// On-device settings and progress. Nothing leaves the device:
/// no accounts, no child data, no network.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  bool voiceOn = true;
  bool musicOn = true;
  double musicVolume = 0.25;
  String language = 'Both (Urdu + English)';
  String ageMode = 'Baray Artist (5–7)';
  String talkAmount = 'Normal';

  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    voiceOn = _prefs!.getBool('voiceOn') ?? true;
    musicOn = _prefs!.getBool('musicOn') ?? true;
    musicVolume = _prefs!.getDouble('musicVolume') ?? 0.25;
    language = _prefs!.getString('language') ?? language;
    ageMode = _prefs!.getString('ageMode') ?? ageMode;
    talkAmount = _prefs!.getString('talkAmount') ?? talkAmount;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setBool('voiceOn', voiceOn);
    await prefs.setBool('musicOn', musicOn);
    await prefs.setDouble('musicVolume', musicVolume);
    await prefs.setString('language', language);
    await prefs.setString('ageMode', ageMode);
    await prefs.setString('talkAmount', talkAmount);
    notifyListeners();
  }

  bool get isYoungMode => ageMode.startsWith('Chhotay');

  /// Voice language from the parent language setting:
  /// 'Sirf Urdu' -> Urdu clips only, 'English only' -> English only,
  /// 'Both (Urdu + English)' -> Urdu clip first, then English.
  bool get playUrduVoice => language != 'English only';
  bool get playEnglishVoice => language != 'Sirf Urdu';
}

/// Stars per skill, story progress and saved gallery artwork,
/// persisted locally as JSON.
class ProgressStore extends ChangeNotifier {
  ProgressStore._();
  static final ProgressStore instance = ProgressStore._();

  final Map<String, int> skillStars = {};
  final Map<String, int> storyPage = {}; // storyId -> unlocked page index
  final List<List<Map<String, dynamic>>> gallery = [];

  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final stars = _prefs!.getString('skillStars');
    if (stars != null) {
      (jsonDecode(stars) as Map<String, dynamic>)
          .forEach((k, v) => skillStars[k] = (v as num).toInt());
    }
    final stories = _prefs!.getString('storyPage');
    if (stories != null) {
      (jsonDecode(stories) as Map<String, dynamic>)
          .forEach((k, v) => storyPage[k] = (v as num).toInt());
    }
    final saved = _prefs!.getString('gallery');
    if (saved != null) {
      for (final drawing in jsonDecode(saved) as List<dynamic>) {
        gallery.add([
          for (final s in drawing as List<dynamic>) (s as Map<String, dynamic>),
        ]);
      }
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setString('skillStars', jsonEncode(skillStars));
    await prefs.setString('storyPage', jsonEncode(storyPage));
    await prefs.setString('gallery', jsonEncode(gallery));
    notifyListeners();
  }

  int starsFor(String skillId) => skillStars[skillId] ?? 0;

  Future<void> awardStar(String skillId) async {
    final current = starsFor(skillId);
    if (current < 3) skillStars[skillId] = current + 1;
    await _persist();
  }

  int get totalStars => skillStars.values.fold(0, (a, b) => a + b);

  int unlockedPage(String storyId) => storyPage[storyId] ?? 0;

  Future<void> unlockPage(String storyId, int page) async {
    if (page > unlockedPage(storyId)) storyPage[storyId] = page;
    await _persist();
  }

  /// A drawing is a list of strokes; each stroke is
  /// {c: colourValue, w: width, p: [x1,y1,x2,y2,...]}.
  Future<void> saveDrawing(List<Map<String, dynamic>> strokes) async {
    gallery.add(strokes);
    await _persist();
  }

  Future<void> deleteDrawing(int index) async {
    if (index >= 0 && index < gallery.length) gallery.removeAt(index);
    await _persist();
  }
}

/// Serialise canvas strokes for the gallery.
List<Map<String, dynamic>> strokesToJson(
  List<({Color colour, double width, List<Offset> points})> strokes,
) =>
    [
      for (final s in strokes)
        {
          'c': s.colour.toARGB32(),
          'w': s.width,
          'p': [
            for (final p in s.points) ...[p.dx, p.dy]
          ],
        },
    ];
