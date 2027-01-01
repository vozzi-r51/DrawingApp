import 'dart:math';

import 'package:flutter/material.dart';

import 'avatar_animation.dart';
import 'colouring.dart';
import 'gallery_parent.dart';
import 'learning.dart';

/// Kids Drawing — Step 2: drawing canvas MVP core.
///
/// Ages 3–7. No ads, no chat, no external links, no child data, offline.
/// Voice: pre-recorded human clips will be wired in the voice step;
/// [VoiceLabels] holds the exact Urdu/English lines to record, so the
/// child area never uses robotic text-to-speech.
void main() => runApp(const KidsDrawingApp());

enum LanguageMode { both, urdu, english }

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
      ),
      home: const AppShell(),
    );
  }
}


/// Home shell: Draw, Colour, Learn, Gallery. Parent settings sit
/// behind the parent gate; nothing else leaves the child area.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  static const List<Widget> _screens = [
    DrawScreen(),
    ColouringScreen(),
    LearningScreen(),
    GalleryScreen(),
  ];

  Future<void> _openParents() async {
    if (await showParentGate(context) && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Parents')),
            body: const ParentSettingsScreen(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kids Drawing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: 'Parents',
            onPressed: _openParents,
          ),
        ],
      ),
      body: SafeArea(child: _screens[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.brush), label: 'Draw'),
          NavigationDestination(
              icon: Icon(Icons.palette), label: 'Colour'),
          NavigationDestination(icon: Icon(Icons.school), label: 'Learn'),
          NavigationDestination(
              icon: Icon(Icons.photo_library), label: 'Gallery'),
        ],
      ),
    );
  }
}

/// One colour a child can pick, named in English and Urdu.
class KidColour {
  const KidColour(this.colour, this.english, this.urdu);
  final Color colour;
  final String english;
  final String urdu;
}

const List<KidColour> kColours = [
  KidColour(Color(0xFFE53935), 'Red', 'Laal'),
  KidColour(Color(0xFFFB8C00), 'Orange', 'Narangi'),
  KidColour(Color(0xFFFDD835), 'Yellow', 'Peela'),
  KidColour(Color(0xFF43A047), 'Green', 'Hara'),
  KidColour(Color(0xFF1E88E5), 'Blue', 'Neela'),
  KidColour(Color(0xFF8E24AA), 'Purple', 'Jamni'),
  KidColour(Color(0xFFEC407A), 'Pink', 'Gulabi'),
  KidColour(Color(0xFF6D4C41), 'Brown', 'Bhoora'),
  KidColour(Color(0xFF212121), 'Black', 'Kala'),
  KidColour(Color(0xFF00ACC1), 'Sky Blue', 'Aasmani'),
  KidColour(Color(0xFF7CB342), 'Light Green', 'Halka Hara'),
  KidColour(Color(0xFFFF7043), 'Peach', 'Aaroo'),
];

const List<double> kBrushSizes = [6, 14, 26];

/// Exact lines for the human voice artist to record (Urdu + English).
/// Playback is added with the recorded clips; never robotic TTS.
class VoiceLabels {
  static String colourName(KidColour c, LanguageMode mode) {
    switch (mode) {
      case LanguageMode.urdu:
        return c.urdu;
      case LanguageMode.english:
        return c.english;
      case LanguageMode.both:
        return '${c.urdu} — ${c.english}';
    }
  }
}

/// Noor's scripted dialogue brain: written lines only, no open AI chat.
class NoorLines {
  static const List<String> greeting = [
    'Assalam-o-Alaikum! Main Noor hoon. Chalo, rang bharte hain!',
    'Hello dost! Aaj hum kya banayein?',
  ];
  static const List<String> firstStroke = [
    'Wah! Pehli line ban gayi. Shabash!',
    'Bohat khoob! Aaram se, rang tumhara dost hai.',
  ];
  static const List<String> praise = [
    'Shabash! Kitna pyara rang hai!',
    'Wah wah! Tum to bare artist ho!',
    'Bohat acha! Aise hi banate raho.',
  ];
  static const List<String> undo = [
    'Koi baat nahi, dobara try karte hain.',
  ];
  static const List<String> cleared = [
    'Naya safha! Ab kuch naya banate hain.',
  ];

  static String pick(List<String> lines, Random random) =>
      lines[random.nextInt(lines.length)];

  static String colourPicked(KidColour c, LanguageMode mode) {
    final name = VoiceLabels.colourName(c, mode);
    return 'Ye hai $name rang. Shabash!';
  }
}

/// One finger stroke: a list of points with one colour and brush size.
class Stroke {
  Stroke({required this.colour, required this.width});
  final Color colour;
  final double width;
  final List<Offset> points = [];
}

class DrawScreen extends StatefulWidget {
  const DrawScreen({super.key});

  @override
  State<DrawScreen> createState() => _DrawScreenState();
}

class _DrawScreenState extends State<DrawScreen> {
  final List<Stroke> _strokes = [];
  final Random _random = Random();

  KidColour _selected = kColours.first;
  double _brushSize = kBrushSizes[1];
  bool _eraser = false;
  bool _hasDrawn = false;
  LanguageMode _language = LanguageMode.both;
  String _noorSays = NoorLines.greeting.first;
  int _celebrateTick = 0;
  AvatarMood _mood = AvatarMood.wave;

  static const Color _paper = Colors.white;

  void _say(String line, {bool celebrate = false}) => setState(() {
        _noorSays = line;
        _mood = celebrate ? AvatarMood.celebrate : AvatarMood.talk;
        if (celebrate) _celebrateTick++;
      });

  void _pickColour(KidColour colour) {
    setState(() {
      _selected = colour;
      _eraser = false;
    });
    _say(NoorLines.colourPicked(colour, _language));
  }

  void _startStroke(Offset point) {
    final stroke = Stroke(
      colour: _eraser ? _paper : _selected.colour,
      width: _eraser ? _brushSize * 2 : _brushSize,
    )..points.add(point);
    setState(() => _strokes.add(stroke));
    if (!_hasDrawn) {
      _hasDrawn = true;
      _say(NoorLines.pick(NoorLines.firstStroke, _random), celebrate: true);
    }
  }

  void _extendStroke(Offset point) {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.last.points.add(point));
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.removeLast());
    _say(NoorLines.pick(NoorLines.undo, _random));
  }

  void _saveDrawing() {
    if (_strokes.isEmpty) {
      _say('Pehle kuch banao, phir save karte hain!');
      return;
    }
    savedDrawings.value = [
      ...savedDrawings.value,
      [
        for (final s in _strokes)
          SavedStroke(s.colour, s.width, List.of(s.points)),
      ],
    ];
    _say('Save ho gaya! Gallery mein dekh sakte ho. Shabash!',
        celebrate: true);
  }

  Future<void> _confirmClear() async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Naya safha? / New page?'),
        content: const Text('Saari drawing mit jayegi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Nahi / No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Haan / Yes'),
          ),
        ],
      ),
    );
    if (clear == true) {
      setState(() {
        _strokes.clear();
        _hasDrawn = false;
      });
      _say(NoorLines.pick(NoorLines.cleared, _random));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _topBar(),
        Expanded(child: _canvas()),
        _colourBar(),
        _toolBar(),
      ],
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          // Noor, the calm main guide (final approved design).
          AnimatedAvatar(
            assetPath: 'assets/avatars/individual/noor-final.png',
            mood: _mood,
            size: 64,
            celebrateTick: _celebrateTick,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFCCBC), width: 2),
              ),
              child: Text(
                _noorSays,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Parent language choice: Both / Urdu / English.
          SegmentedButton<LanguageMode>(
            segments: const [
              ButtonSegment(value: LanguageMode.both, label: Text('Both')),
              ButtonSegment(value: LanguageMode.urdu, label: Text('Urdu')),
              ButtonSegment(value: LanguageMode.english, label: Text('EN')),
            ],
            selected: {_language},
            onSelectionChanged: (s) => setState(() => _language = s.first),
            showSelectedIcon: false,
          ),
        ],
      ),
    );
  }

  Widget _canvas() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: GestureDetector(
          onPanStart: (d) => _startStroke(d.localPosition),
          onPanUpdate: (d) => _extendStroke(d.localPosition),
          child: CustomPaint(
            painter: _StrokePainter(_strokes),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  Widget _colourBar() {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: kColours.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final colour = kColours[i];
          final selected = !_eraser && colour == _selected;
          return Semantics(
            label: VoiceLabels.colourName(colour, _language),
            button: true,
            child: GestureDetector(
              onTap: () => _pickColour(colour),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: selected ? 64 : 56,
                height: selected ? 64 : 56,
                decoration: BoxDecoration(
                  color: colour.colour,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? Colors.black87 : Colors.white,
                    width: selected ? 4 : 2,
                  ),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4),
                  ],
                ),
                child: selected
                    ? const Icon(Icons.check, color: Colors.white, size: 30)
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _toolBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final size in kBrushSizes)
            _toolButton(
              selected: _brushSize == size && !_eraser,
              onTap: () => setState(() {
                _brushSize = size;
                _eraser = false;
              }),
              child: Container(
                width: size + 8,
                height: size + 8,
                decoration: BoxDecoration(
                  color: _selected.colour,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          _toolButton(
            selected: _eraser,
            onTap: () => setState(() => _eraser = true),
            child: const Icon(Icons.auto_fix_off, size: 30),
          ),
          _toolButton(
            selected: false,
            onTap: _undo,
            child: const Icon(Icons.undo, size: 30),
          ),
          _toolButton(
            selected: false,
            onTap: _saveDrawing,
            child: const Icon(Icons.save_alt, size: 30),
          ),
          _toolButton(
            selected: false,
            onTap: _confirmClear,
            child: const Icon(Icons.delete_outline, size: 30),
          ),
        ],
      ),
    );
  }

  Widget _toolButton({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFE0B2) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFFFF8A65) : const Color(0xFFFFCCBC),
            width: 3,
          ),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _StrokePainter extends CustomPainter {
  _StrokePainter(this.strokes);
  final List<Stroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white,
    );
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.colour
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          stroke.points.first,
          stroke.width / 2,
          Paint()..color = stroke.colour,
        );
        continue;
      }
      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StrokePainter oldDelegate) => true;
}
