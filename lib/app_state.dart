import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'art_library.dart';
import 'profile.dart';

/// On-device settings and progress. Nothing leaves the device:
/// no accounts, no child data, no network.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  bool voiceOn = true;
  bool musicOn = true;
  double musicVolume = 0.25;
  String ageMode = 'Big Artist (5–7)';
  String talkAmount = 'Normal';

  /// 'en' or 'ur'. Chosen in onboarding and in the parent area.
  String language = 'en';

  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    voiceOn = _prefs!.getBool('voiceOn') ?? true;
    musicOn = _prefs!.getBool('musicOn') ?? true;
    // Tolerant read: an older build may have stored the volume as an
    // int, which would otherwise throw when read as a double.
    final rawVolume = _prefs!.get('musicVolume');
    musicVolume = rawVolume is num
        ? rawVolume.toDouble().clamp(0.0, 1.0).toDouble()
        : 0.25;
    ageMode = _prefs!.getString('ageMode') ?? ageMode;
    if (!ageMode.startsWith('Little') && !ageMode.startsWith('Big')) {
      // Older saved value: keep the same age band, English label.
      ageMode =
          ageMode.contains('(3') ? 'Little Artist (3–4)' : 'Big Artist (5–7)';
    }
    language = _prefs!.getString('language') ?? 'en';
    if (language != 'en' && language != 'ur') language = 'en';
    talkAmount = _prefs!.getString('talkAmount') ?? talkAmount;
    if (!const ['Normal', 'Less', 'Off'].contains(talkAmount)) {
      talkAmount = voiceOn ? 'Normal' : 'Off';
    }
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setBool('voiceOn', voiceOn);
    await prefs.setBool('musicOn', musicOn);
    await prefs.setDouble('musicVolume', musicVolume);
    await prefs.setString('ageMode', ageMode);
    await prefs.setString('talkAmount', talkAmount);
    await prefs.setString('language', language);
    notifyListeners();
  }

  bool get isYoungMode => ageMode.startsWith('Little');
}

/// Stars per skill, story progress and saved gallery artwork,
/// persisted locally as JSON.
class ProgressStore extends ChangeNotifier {
  ProgressStore._();
  static final ProgressStore instance = ProgressStore._();

  final Map<String, int> skillStars = {};

  /// Guided colouring: how many of the three steps each colouring page has
  /// finished (0-3). Kept apart from [skillStars] so the Art Lab star
  /// counts and the parent report stay honest.
  final Map<String, int> pageSteps = {};

  final Map<String, int> storyPage = {}; // storyId -> unlocked page index
  final List<List<Map<String, dynamic>>> gallery = [];

  /// Daily job tracking: the last day the child finished it, and how many
  /// days in a row (a gentle streak, never a punishment for missing one).
  String? dailyDate;
  int dailyStreak = 0;

  static String dayKey([DateTime? when]) {
    final d = when ?? DateTime.now();
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }

  bool get dailyDoneToday => dailyDate == dayKey();

  /// Marks today's job done: +1 to the streak when yesterday was done,
  /// otherwise the streak starts again at 1.
  Future<void> completeDaily([DateTime? when]) async {
    final now = when ?? DateTime.now();
    final today = dayKey(now);
    if (dailyDate == today) return;
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    dailyStreak = dailyDate == yesterday ? dailyStreak + 1 : 1;
    dailyDate = today;
    await _persist();
  }

  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    // Each block is read defensively: one damaged entry must never
    // stop the app from opening or wipe the other saved progress.
    final stars = _prefs!.getString('skillStars');
    if (stars != null) {
      try {
        (jsonDecode(stars) as Map<String, dynamic>)
            .forEach((k, v) => skillStars[k] = (v as num).toInt());
      } catch (_) {
        // Ignore damaged star data; keep the rest.
      }
    }
    final guided = _prefs!.getString('pageSteps');
    if (guided != null) {
      try {
        (jsonDecode(guided) as Map<String, dynamic>)
            .forEach((k, v) => pageSteps[k] = (v as num).toInt());
      } catch (_) {
        // Ignore damaged guided-step data; keep the rest.
      }
    }
    final stories = _prefs!.getString('storyPage');
    if (stories != null) {
      try {
        (jsonDecode(stories) as Map<String, dynamic>)
            .forEach((k, v) => storyPage[k] = (v as num).toInt());
      } catch (_) {
        // Ignore damaged story data; keep the rest.
      }
    }
    dailyDate = _prefs!.getString('dailyDate');
    dailyStreak = _prefs!.getInt('dailyStreak') ?? 0;
    final saved = _prefs!.getString('gallery');
    if (saved != null) {
      try {
        for (final drawing in jsonDecode(saved) as List<dynamic>) {
          gallery.add([
            for (final s in drawing as List<dynamic>)
              (s as Map<String, dynamic>),
          ]);
        }
      } catch (_) {
        // Ignore damaged saved artwork; keep the rest.
      }
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setString('skillStars', jsonEncode(skillStars));
    await prefs.setString('storyPage', jsonEncode(storyPage));
    await prefs.setString('pageSteps', jsonEncode(pageSteps));
    await prefs.setString('gallery', jsonEncode(gallery));
    if (dailyDate != null) await prefs.setString('dailyDate', dailyDate!);
    await prefs.setInt('dailyStreak', dailyStreak);
    notifyListeners();
  }

  int starsFor(String skillId) => skillStars[skillId] ?? 0;

  Future<void> awardStar(String skillId) async {
    final current = starsFor(skillId);
    if (current < 3) skillStars[skillId] = current + 1;
    await _persist();
    await PlayerStore.instance.complete('skill1');
  }

  int get totalStars => skillStars.values.fold(0, (a, b) => a + b);

  /// Guided steps finished on one colouring page (0-3).
  int stepsForPage(String pageId) => pageSteps[pageId] ?? 0;

  /// Records one finished guided step on a page; a page never goes past
  /// its three steps. Nothing is ever taken away.
  Future<void> awardPageStep(String pageId) async {
    final current = stepsForPage(pageId);
    if (current < kGuidedColourSteps.length) pageSteps[pageId] = current + 1;
    await _persist();
    await PlayerStore.instance.complete('designs1');
  }

  /// Colouring pages the child has taken all the way through the guide.
  int get pagesGuided =>
      pageSteps.values.where((s) => s >= kGuidedColourSteps.length).length;

  int unlockedPage(String storyId) => storyPage[storyId] ?? 0;

  Future<void> unlockPage(String storyId, int page) async {
    if (page > unlockedPage(storyId)) storyPage[storyId] = page;
    await _persist();
    await PlayerStore.instance.complete('story1');
  }

  /// A drawing is a list of strokes; each stroke is
  /// {c: colourValue, w: width, p: [x1,y1,x2,y2,...]}.
  Future<void> saveDrawing(List<Map<String, dynamic>> strokes) async {
    gallery.add(strokes);
    await _persist();
    // Saving art finishes both the "first drawing" and "gallery" steps.
    await PlayerStore.instance.complete('draw1');
    await PlayerStore.instance.complete('gallery1');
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
