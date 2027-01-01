import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'colouring.dart';
import 'designs_screen.dart';
import 'drawing_canvas.dart';
import 'gallery_parent.dart';
import 'games.dart';
import 'home.dart';
import 'learning.dart';
import 'skills_screen.dart';
import 'stories_screen.dart';

/// Kids Drawing — elite upgrade.
///
/// Ages 3–7. Five animated friends with their own voices and
/// lip-sync, calm background music, 1200+ colouring designs in
/// 10 categories, 50 skills, colouring stories narrated page by
/// page, drawing/colouring games, learning, and a persistent
/// gallery. No ads, no chat, no external links in the child area,
/// no child data, scripted dialogues only, fully offline.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Startup must never crash the app on a real device. If on-device
  // storage or audio is missing/unavailable we simply continue with
  // safe defaults, so the child always sees the home screen.
  await _safeStartupStep(AppSettings.instance.load);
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
    return MaterialApp(
      title: 'Kids Drawing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFFF8A65),
        scaffoldBackgroundColor: const Color(0xFFFFF7EC),
        cardTheme: const CardThemeData(color: Colors.white),
      ),
      home: const AppShell(),
    );
  }
}

/// Home shell with bottom navigation; Stories, Skills, Learn and
/// Quick Colour open from Home. Parent settings sit behind the gate.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // Calm music starts quietly; first tap also unlocks web audio.
    AudioService.instance.startMusic();
  }

  void _openSection(String section) {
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
        _push('Stories', const StoriesScreen());
      case 'skills':
        _push('50 Skills', const SkillsScreen());
      case 'learn':
        _push('Learn', const LearningScreen());
      case 'colour':
        _push('Quick Colour', const ColouringScreen());
    }
  }

  void _push(String title, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SafeArea(child: screen),
        ),
      ),
    );
  }

  Future<void> _openParents() async {
    if (await showParentGate(context) && mounted) {
      _push('Parents', const ParentSettingsScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(onOpen: _openSection),
      const DrawScreen(),
      const DesignsScreen(),
      GamesScreen(
        onPraise: (character, lineEn) =>
            AudioService.instance.praise(character),
      ),
      const GalleryScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kids Drawing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.music_note),
            tooltip: 'Music on/off',
            onPressed: () async {
              final settings = AppSettings.instance;
              settings.musicOn = !settings.musicOn;
              await settings.save();
              await AudioService.instance.applyMusicSettings();
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: 'Parents',
            onPressed: _openParents,
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(index: _tab, children: screens),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.brush), label: 'Draw'),
          NavigationDestination(icon: Icon(Icons.palette), label: 'Designs'),
          NavigationDestination(
              icon: Icon(Icons.sports_esports), label: 'Games'),
          NavigationDestination(
              icon: Icon(Icons.photo_library), label: 'Gallery'),
        ],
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
