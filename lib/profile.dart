import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The child's own profile — stored **only on this device**, never sent
/// anywhere. No account, no email, no photo, no location.
class ChildProfile {
  ChildProfile({this.name = '', this.age = 5, this.avatarId = 'noor'});

  String name;
  int age;

  /// The friend the child picked as their best friend.
  String avatarId;

  bool get isYoung => age <= 4;
}

/// One step of the adventure path. Steps unlock one after another, so
/// the app opens up as the child plays: finish the previous step and
/// the next activity becomes available.
class AdventureStep {
  const AdventureStep({
    required this.id,
    required this.section,
    required this.titleEn,
    required this.titleUr,
    required this.emoji,
  });

  final String id;

  /// Section id used by HomeScreen/AppShell ('draw', 'designs', …).
  final String section;
  final String titleEn;
  final String titleUr;
  final String emoji;

  String title(bool urdu) => urdu ? titleUr : titleEn;
}

/// Sections that are never gated, whatever the child has finished.
///
/// The gallery is the child's own work: locking it hides their drawings behind
/// an adventure step, which reads as "the app lost my pictures". The path can
/// still *suggest* saving art (step `gallery1`) without owning the door.
const Set<String> kAlwaysOpenSections = {'gallery'};

/// The adventure path, in order. The first step is always open.
const List<AdventureStep> kAdventure = [
  AdventureStep(
    id: 'draw1',
    section: 'draw',
    titleEn: 'Make your first drawing',
    titleUr: 'اپنی پہلی ڈرائنگ بنائیں',
    emoji: '✏️',
  ),
  AdventureStep(
    id: 'colour1',
    section: 'colour',
    titleEn: 'Fill a quick colour page',
    titleUr: 'ایک صفحہ رنگ بھریں',
    emoji: '🖌️',
  ),
  AdventureStep(
    id: 'designs1',
    section: 'designs',
    titleEn: 'Colour a design',
    titleUr: 'ایک تصویر رنگ بھریں',
    emoji: '🎨',
  ),
  AdventureStep(
    id: 'story1',
    section: 'stories',
    titleEn: 'Hear a story',
    titleUr: 'ایک کہانی سنیں',
    emoji: '📖',
  ),
  AdventureStep(
    id: 'game1',
    section: 'games',
    titleEn: 'Play a friendly game',
    titleUr: 'ایک کھیل کھیلیں',
    emoji: '🎮',
  ),
  AdventureStep(
    id: 'skill1',
    section: 'skills',
    titleEn: 'Win your first star',
    titleUr: 'پہلا ستارہ جیتیں',
    emoji: '⭐',
  ),
  AdventureStep(
    id: 'learn1',
    section: 'learn',
    titleEn: 'Trace a letter',
    titleUr: 'ایک حرف لکھیں',
    emoji: '🔤',
  ),
  AdventureStep(
    id: 'gallery1',
    section: 'gallery',
    titleEn: 'Save art in your gallery',
    titleUr: 'اپنا فن گیلری میں محفوظ کریں',
    emoji: '💾',
  ),
];

/// Child profile + adventure progress, persisted on the device.
class PlayerStore extends ChangeNotifier {
  PlayerStore._();
  static final PlayerStore instance = PlayerStore._();

  ChildProfile profile = ChildProfile();
  bool onboarded = false;

  /// Ids of finished adventure steps.
  final Set<String> completed = {};

  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final prefs = _prefs!;
    profile = ChildProfile(
      name: prefs.getString('kid.name') ?? '',
      age: prefs.getInt('kid.age') ?? 5,
      avatarId: prefs.getString('kid.avatar') ?? 'noor',
    );
    onboarded = prefs.getBool('kid.onboarded') ?? false;
    final done = prefs.getString('kid.steps');
    if (done != null) {
      try {
        for (final id in jsonDecode(done) as List<dynamic>) {
          completed.add(id as String);
        }
      } catch (_) {
        // Damaged progress: start the path again, keep the profile.
      }
    }
    notifyListeners();
  }

  Future<void> saveProfile() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setString('kid.name', profile.name);
    await prefs.setInt('kid.age', profile.age);
    await prefs.setString('kid.avatar', profile.avatarId);
    await prefs.setBool('kid.onboarded', onboarded);
    notifyListeners();
  }

  Future<void> _persistSteps() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setString('kid.steps', jsonEncode(completed.toList()));
    notifyListeners();
  }

  /// Marks an adventure step as finished.
  ///
  /// Returns the step that just became available (or null). The caller
  /// can show a friendly "you unlocked…" message.
  Future<AdventureStep?> complete(String stepId) async {
    if (!kAdventure.any((s) => s.id == stepId)) return null;
    if (completed.contains(stepId)) return null;
    final before = unlockedSections();
    completed.add(stepId);
    await _persistSteps();
    final after = unlockedSections();
    final newly = after.difference(before);
    if (newly.isEmpty) return null;
    return kAdventure.firstWhere((s) => s.section == newly.first);
  }

  bool isDone(String stepId) => completed.contains(stepId);

  /// Sections the child can open right now.
  Set<String> unlockedSections() {
    final open = <String>{...kAlwaysOpenSections};
    for (var i = 0; i < kAdventure.length; i++) {
      final step = kAdventure[i];
      final previousDone = i == 0 ||
          kAdventure.take(i).every((s) => completed.contains(s.id));
      if (previousDone) open.add(step.section);
    }
    return open;
  }

  bool isUnlocked(String section) {
    if (kAlwaysOpenSections.contains(section)) return true;
    if (!kAdventure.any((s) => s.section == section)) return true;
    return unlockedSections().contains(section);
  }

  /// The first step that is not finished yet — "today's adventure".
  AdventureStep? get nextStep {
    for (final step in kAdventure) {
      if (!completed.contains(step.id)) return step;
    }
    return null;
  }

  int get finishedSteps => completed.length;
  int get totalSteps => kAdventure.length;
  double get pathProgress => totalSteps == 0 ? 0 : finishedSteps / totalSteps;

  Future<void> resetPath() async {
    completed.clear();
    await _persistSteps();
  }
}
