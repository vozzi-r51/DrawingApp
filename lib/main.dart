import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'art_files.dart';
import 'audio_service.dart';
import 'characters.dart';
import 'colouring.dart';
import 'design/responsive.dart';
import 'designs_screen.dart';
import 'drawing_canvas.dart';
import 'gallery_parent.dart';
import 'games.dart';
import 'home.dart';
import 'l10n.dart';
import 'learning.dart';
import 'onboarding.dart';
import 'profile.dart';
import 'skills_screen.dart';
import 'stories_screen.dart';
import 'theme3d.dart';

/// Kids Drawing — 3D edition.
///
/// Ages 3–7. Five animated friends with their own voices, 50 approved
/// lines each in Urdu and English, a soft-3D theme, an offline child
/// profile, and an adventure path where each finished step unlocks the
/// next activity. No ads, no chat, no external links in the child area,
/// no child data, fully offline.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Landscape-first (blueprint §3, design-system §9.1): the whole app is
  // designed for 16:9 and wider, so the device is held sideways. The Android
  // manifest pins the same orientation; this covers the rest of the surface.
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  // Startup must never crash the app on a real device. If on-device
  // storage or audio is missing/unavailable we simply continue with
  // safe defaults, so the child always sees the home screen.
  await _safeStartupStep(AppSettings.instance.load);
  await _safeStartupStep(PlayerStore.instance.load);
  await _safeStartupStep(() async {
    ProgressStore.instance.artFiles = await ArtworkFiles.open();
  });
  await _safeStartupStep(ProgressStore.instance.load);
  await _safeStartupStep(AudioService.instance.init);
  runApp(const KidsDrawingApp());
}

Future<void> _safeStartupStep(Future<void> Function() step) async {
  try {
    await step();
  } catch (error, stack) {
    debugPrint('Startup step skipped: $error\n$stack');
  }
}

class KidsDrawingApp extends StatelessWidget {
  const KidsDrawingApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the whole app when the language (or the profile) changes,
    // so every screen switches language and direction instantly.
    return AnimatedBuilder(
      animation: Listenable.merge([AppSettings.instance, PlayerStore.instance]),
      builder: (context, _) {
        return MaterialApp(
          title: t('app.title'),
          debugShowCheckedModeBanner: false,
          theme: K3D.theme(urdu: isUrdu),
          builder: (context, child) => Directionality(
            textDirection: appTextDirection,
            child: MediaQuery.withClampedTextScaling(
              minScaleFactor: TypeScale.minScale,
              maxScaleFactor: TypeScale.maxScale,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
          home: PlayerStore.instance.onboarded
              ? const AppShell()
              : const OnboardingScreen(),
        );
      },
    );
  }
}

/// Home shell with the bottom navigation. Stories, Art Lab, Learn and
/// Quick Colour open from Home. Parent settings sit behind the gate.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  int _seenUnlocks = 0;

  static const List<String> _tabSections = [
    'home',
    'draw',
    'designs',
    'games',
    'gallery',
  ];

  @override
  void initState() {
    super.initState();
    // Calm music starts quietly; first tap also unlocks web audio.
    AudioService.instance.startMusic();
    PlayerStore.instance.addListener(_onProgressChanged);
    _seenUnlocks = PlayerStore.instance.unlockedSections().length;
  }

  @override
  void dispose() {
    PlayerStore.instance.removeListener(_onProgressChanged);
    super.dispose();
  }

  /// Friendly "you unlocked something new" message.
  void _onProgressChanged() {
    final open = PlayerStore.instance.unlockedSections().length;
    if (open > _seenUnlocks && mounted) {
      _seenUnlocks = open;
      final next = PlayerStore.instance.nextStep;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: K3D.ink,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          content: Text(
            next == null
                ? t('home.grown')
                : '${t('home.grown')} ${next.emoji} ${next.title(isUrdu)}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
    }
  }

  void _openSection(String section) {
    final store = PlayerStore.instance;
    if (!store.isUnlocked(section)) {
      _showLockedHint(section);
      return;
    }
    switch (section) {
      case 'draw':
        setState(() => _tab = 1);
      case 'designs':
        setState(() => _tab = 2);
      case 'games':
        setState(() => _tab = 3);
      case 'gallery':
        setState(() => _tab = 4);
      case 'stories':
        _push(t('stories.title'), const StoriesScreen());
      case 'skills':
        _push(t('skills.title'), const SkillsScreen());
      case 'learn':
        _push(t('learn.title'), const LearningScreen());
      case 'colour':
        _push(t('colour.title'), const ColouringScreen());
    }
  }

  void _showLockedHint(String section) {
    final step = kAdventure.where((s) => s.section == section);
    final needs = step.isEmpty ? t('home.lockedHint') : step.first.title(isUrdu);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: K3D.cream,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Row(
          children: [
            const Icon(Icons.lock_rounded, color: K3D.ink),
            const SizedBox(width: 8),
            Text(t('common.locked'),
                style:
                    const TextStyle(fontWeight: FontWeight.w900, color: K3D.ink)),
          ],
        ),
        content: Text('$needs',
            style: const TextStyle(fontSize: 16, color: K3D.inkSoft)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('common.done'),
                style: const TextStyle(
                    fontWeight: FontWeight.w900, color: Color(0xFFF2734F))),
          ),
        ],
      ),
    );
  }

  void _push(String title, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(title: Text(title)),
          body: Screen3D(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: kToolbarHeight + 8),
                child: screen,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openParents() async {
    if (await showParentGate(context) && mounted) {
      _push(t('parents.title'), const ParentSettingsScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(onOpen: _openSection),
      const DrawScreen(),
      const DesignsScreen(),
      GamesScreen(
        onPraise: (character, lineEn) {
          PlayerStore.instance.complete('game1');
          AudioService.instance.praise(character);
          // A finished game level is a finished "play a game" job.
          ProgressStore.instance.completeDailyForEvent(anyGame: true);
        },
      ),
      const GalleryScreen(),
    ];
    return Scaffold(
      extendBody: true,
      body: Screen3D(
        accent: _tabSections[_tab] == 'home' ? null : _tabSections[_tab],
        child: SafeArea(
          bottom: false,
          child: IndexedStack(index: _tab, children: screens),
        ),
      ),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎨', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Flexible(child: Text(t('app.title'), overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              AppSettings.instance.musicOn
                  ? Icons.music_note_rounded
                  : Icons.music_off_rounded,
              color: K3D.ink,
            ),
            tooltip: t('appbar.music'),
            onPressed: () async {
              final settings = AppSettings.instance;
              settings.musicOn = !settings.musicOn;
              await settings.save();
              await AudioService.instance.applyMusicSettings();
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline_rounded, color: K3D.ink),
            tooltip: t('appbar.parents'),
            onPressed: _openParents,
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: K3D.depth(blur: 20, y: -4),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          // A short landscape frame cannot spare 80 dp of its 360 dp height
          // for labels under five icons (design-system §9.1): labels show only
          // for the selected destination, and the bar is 60 dp tall.
          height: navBarHeight(context),
          labelBehavior: isCompactHeight(context)
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
          selectedIndex: _tab,
          onDestinationSelected: (i) {
            final section = _tabSections[i];
            if (section != 'home' && !PlayerStore.instance.isUnlocked(section)) {
              _showLockedHint(section);
              return;
            }
            setState(() => _tab = i);
          },
          destinations: [
            NavigationDestination(
                icon: const Icon(Icons.home_rounded), label: t('nav.home')),
            NavigationDestination(
                icon: const Icon(Icons.brush_rounded), label: t('nav.draw')),
            NavigationDestination(
                icon: const Icon(Icons.palette_rounded),
                label: t('nav.designs')),
            NavigationDestination(
                icon: const Icon(Icons.sports_esports_rounded),
                label: t('nav.games')),
            NavigationDestination(
                icon: const Icon(Icons.photo_library_rounded),
                label: t('nav.gallery')),
          ],
        ),
      ),
    );
  }
}

/// Free drawing with Noor guiding, naming colours aloud.
class DrawScreen extends StatelessWidget {
  const DrawScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        CharacterHeader(characterId: 'noor'),
        Expanded(child: DrawingCanvas(voiceCharacter: 'noor')),
      ],
    );
  }
}

/// One colour a child can pick, with its English name.
class KidColour {
  const KidColour(this.colour, this.english);
  final Color colour;
  final String english;

  /// Name in the chosen language (Urdu names for the same twelve colours).
  String get name => isUrdu ? (kColourUrdu[english] ?? english) : english;
}

const List<KidColour> kColours = [
  KidColour(Color(0xFFE53935), 'Red'),
  KidColour(Color(0xFFFB8C00), 'Orange'),
  KidColour(Color(0xFFFDD835), 'Yellow'),
  KidColour(Color(0xFF43A047), 'Green'),
  KidColour(Color(0xFF1E88E5), 'Blue'),
  KidColour(Color(0xFF8E24AA), 'Purple'),
  KidColour(Color(0xFFEC407A), 'Pink'),
  KidColour(Color(0xFF6D4C41), 'Brown'),
  KidColour(Color(0xFF212121), 'Black'),
  KidColour(Color(0xFF00ACC1), 'Sky Blue'),
  KidColour(Color(0xFF7CB342), 'Light Green'),
  KidColour(Color(0xFFFF7043), 'Peach'),
];

const List<double> kBrushSizes = [6, 14, 26];
