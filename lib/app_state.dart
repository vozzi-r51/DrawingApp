import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'art_files.dart';
import 'art_library.dart';
import 'daily.dart';
import 'profile.dart';
import 'stories_data.dart';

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

/// One finished picture in the gallery.
///
/// It is the **flattened PNG of exactly what the child saw** — the page, the
/// bucket fills, the brush strokes and the stamps — because a saved picture
/// that differs from the screen is a lost picture. Older builds stored raw
/// strokes instead; those entries are still read from [ProgressStore.gallery]
/// and drawn by `GalleryPainter`, so nothing a child already made is lost.
class Artwork {
  const Artwork({
    required this.id,
    required this.png,
    this.createdAt = 0,
  });

  /// Sortable id, also the key the bytes are stored under.
  final String id;

  /// PNG bytes of the flattened picture.
  final Uint8List png;

  /// Milliseconds since the epoch, for the gallery order.
  final int createdAt;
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

  /// Where picture files live. Set once at startup by [main] from
  /// [ArtworkFiles.open]; null means "no folder available", and pictures are
  /// kept in preferences exactly as older builds did.
  ArtworkFiles? artFiles;

  /// Saved pictures, newest first. Each new save is one flattened PNG, kept
  /// as a file under [artFiles] so the gallery never has to fit inside one
  /// preferences block.
  final List<Artwork> artworks = [];

  /// Pictures saved by older builds as raw strokes (read-only, kept so a
  /// child never loses the art they already made).
  final List<List<Map<String, dynamic>>> gallery = [];

  /// How many pictures the child has saved, however they were stored.
  int get drawingsCount => artworks.length + gallery.length;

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

  /// Finishes today's job, but only when the activity it names is really
  /// finished.
  ///
  /// Opening a job used to be enough, which meant the streak could be earned by
  /// tapping a card once. Every completion point in the app calls this with
  /// what the child just did; anything that does not match today's job is
  /// ignored.
  Future<void> completeDailyForEvent({
    String? pageId,
    String? skillId,
    String? storyId,
    bool drawing = false,
    bool anyGame = false,
    DateTime? day,
  }) async {
    final task = dailyTaskFor(day ?? DateTime.now());
    final matches = switch (task.kind) {
      'page' => pageId != null && task.pageId == pageId,
      'skill' => skillId != null && task.skillId == skillId,
      'story' => storyId != null && task.storyId == storyId,
      'game' => anyGame,
      'draw' => drawing,
      _ => false,
    };
    if (!matches) return;
    await completeDaily(day);
  }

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
    // Loading twice (or after a migration) must never show a picture twice.
    artworks.clear();
    gallery.clear();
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
    // Flattened pictures: an index of ids, and the bytes either in a file
    // (today) or in a preference key (older builds — migrated on sight).
    final artIndex = _prefs!.getString('kid.art.index');
    if (artIndex != null) {
      try {
        for (final entry in jsonDecode(artIndex) as List<dynamic>) {
          final map = entry as Map<String, dynamic>;
          final id = map['id'] as String?;
          if (id == null) continue;
          final createdAt = (map['t'] as num?)?.toInt() ?? 0;

          final onDisk = await artFiles?.read(id);
          if (onDisk != null) {
            artworks.add(
                Artwork(id: id, png: onDisk, createdAt: createdAt));
            continue;
          }

          // Older build: the picture is still base64 inside preferences.
          final legacy = _prefs!.getString('kid.art.$id');
          if (legacy == null) continue; // picture removed, index stale
          final bytes = base64Decode(legacy);
          artworks.add(Artwork(id: id, png: bytes, createdAt: createdAt));
          // Move it to a file and drop the preference copy. Only when the file
          // really landed: otherwise the picture stays exactly where it was.
          final moved = await artFiles?.write(id, bytes) ?? false;
          if (moved) await _prefs!.remove('kid.art.$id');
        }
        artworks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } catch (_) {
        // Ignore damaged artwork data; the rest of the progress survives.
      }
    }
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

  /// Points the gallery at a specific folder. Test-only.
  @visibleForTesting
  void useArtworkFilesForTest(ArtworkFiles? files) => artFiles = files;

  /// Clears everything this store remembers. Test-only: the real app never
  /// wipes a child's progress.
  @visibleForTesting
  void resetForTest() {
    skillStars.clear();
    pageSteps.clear();
    storyPage.clear();
    artworks.clear();
    gallery.clear();
    dailyDate = null;
    dailyStreak = 0;
    notifyListeners();
  }

  int starsFor(String skillId) => skillStars[skillId] ?? 0;

  Future<void> awardStar(String skillId) async {
    final current = starsFor(skillId);
    if (current < 3) skillStars[skillId] = current + 1;
    await _persist();
    await PlayerStore.instance.complete('skill1');
    await completeDailyForEvent(skillId: skillId);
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
    // The job is the finished page, not the first brush stroke on it.
    if (stepsForPage(pageId) >= kGuidedColourSteps.length) {
      await completeDailyForEvent(pageId: pageId);
    }
  }

  /// Colouring pages the child has taken all the way through the guide.
  int get pagesGuided =>
      pageSteps.values.where((s) => s >= kGuidedColourSteps.length).length;

  int unlockedPage(String storyId) => storyPage[storyId] ?? 0;

  /// Pages of one story the child has actually read, clamped to the story's
  /// own length so a damaged or older value can never read as "more than the
  /// whole story".
  int storyPagesRead(String storyId) {
    for (final story in kStories) {
      if (story.id != storyId) continue;
      final unlocked = unlockedPage(storyId);
      if (unlocked < 0) return 0;
      return unlocked > story.pages.length ? story.pages.length : unlocked;
    }
    return 0;
  }

  /// Story pages read across the whole library — what the parent report and
  /// the story badges show.
  ///
  /// The old formula added one page per story, so a child who had read nothing
  /// reported four pages read, and a finished story could report more pages
  /// than it has.
  int get totalStoryPagesRead =>
      kStories.fold<int>(0, (sum, story) => sum + storyPagesRead(story.id));

  /// Whether one story has been read to the end.
  bool storyFinished(String storyId) {
    for (final story in kStories) {
      if (story.id != storyId) continue;
      return storyPagesRead(storyId) >= story.pages.length;
    }
    return false;
  }

  Future<void> unlockPage(String storyId, int page) async {
    if (page > unlockedPage(storyId)) storyPage[storyId] = page;
    await _persist();
    await PlayerStore.instance.complete('story1');
    // One finished page is a finished "read a story" job, as the card promises.
    if (page >= 1) await completeDailyForEvent(storyId: storyId);
  }

  /// Saves one finished picture. [png] must be the flattened canvas, so what
  /// the gallery shows is exactly what the child saw.
  ///
  /// Returns the stored artwork, or null when the bytes could not be written.
  Future<Artwork?> saveArtwork(Uint8List png) async {
    if (png.isEmpty) return null;
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    final now = DateTime.now();
    final id = now.microsecondsSinceEpoch.toString();
    // A file is the real home for a picture. Preferences are only used when
    // there is no writable folder at all, so no save is ever thrown away.
    final toFile = await artFiles?.write(id, png) ?? false;
    final written =
        toFile ? true : await prefs.setString('kid.art.$id', base64Encode(png));
    if (!written) return null;
    final artwork = Artwork(
      id: id,
      png: png,
      createdAt: now.millisecondsSinceEpoch,
    );
    artworks.insert(0, artwork);
    await _persistArtIndex();
    // Saving art finishes both the "first drawing" and "gallery" steps.
    await PlayerStore.instance.complete('draw1');
    await PlayerStore.instance.complete('gallery1');
    // A saved picture is a finished drawing job.
    await completeDailyForEvent(drawing: true);
    notifyListeners();
    return artwork;
  }

  Future<void> deleteArtwork(int index) async {
    if (index < 0 || index >= artworks.length) return;
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    final removed = artworks.removeAt(index);
    await artFiles?.delete(removed.id);
    await prefs.remove('kid.art.${removed.id}');
    await _persistArtIndex();
    notifyListeners();
  }

  /// Deletes a picture saved by an older build (raw strokes).
  Future<void> deleteDrawing(int index) async {
    if (index >= 0 && index < gallery.length) gallery.removeAt(index);
    await _persist();
  }

  Future<void> _persistArtIndex() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setString(
      'kid.art.index',
      jsonEncode([
        for (final art in artworks) {'id': art.id, 't': art.createdAt},
      ]),
    );
  }
}
