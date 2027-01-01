/// Games for Kids Drawing (ages 3-7).
///
/// Five gentle games: Colour by Number, Guess the Colour, Shape Hunt,
/// Memory Colour Match and Finish the Picture (symmetry drawing).
///
/// Safety by design: no ads, no chat, no external links, no timers and
/// no punishing scores. Wrong taps only ever get a kind hint, and every
/// success gets scripted praise in English + Roman Urdu.
///
/// The parent app can pass [GamesScreen.onPraise] to play a character
/// voice line (with lip-sync) whenever a praise moment happens.
library;

import 'dart:math';

import 'package:flutter/material.dart';

/// Called on wins / praise moments with a character id
/// (`noor`, `coco`, `bobo`, `zimal` or `haroon`) and an English line.
typedef PraiseCallback = void Function(String character, String lineEn);

// ---------------------------------------------------------------------------
// Shared bits
// ---------------------------------------------------------------------------

/// (id, display name, emoji) for the five app characters.
const List<(String, String, String)> _characters = [
  ('noor', 'Noor', '🐰'),
  ('coco', 'Coco', '🦜'),
  ('bobo', 'Bobo', '🐻'),
  ('zimal', 'Zimal', '👧'),
  ('haroon', 'Haroon', '👦'),
];

/// Scripted praise lines: (English, Roman Urdu). Never anything else.
const List<(String, String)> _praiseLines = [
  ('Wow, wonderful job!', 'Wah, bohat khoob!'),
  ('You did it, superstar!', 'Tum ne kar dikhaya, superstar!'),
  ('Amazing work, my friend!', 'Zabardast kaam, mere dost!'),
  ('Hooray, that is brilliant!', 'Hurray, ye to kamaal hai!'),
  ('Great job, keep smiling!', 'Bohat acha, muskurate raho!'),
];

const Color _cream = Color(0xFFFFF8E7);
const Color _ink = Color(0xFF4A3728);

void _sendPraise(PraiseCallback? callback, int praiseIndex) {
  if (callback == null) return;
  final character = _characters[praiseIndex % _characters.length];
  final line = _praiseLines[praiseIndex % _praiseLines.length];
  callback(character.$1, line.$1);
}

/// Scaffold shared by every game: friendly title bar, replay + back.
class _GameScaffold extends StatelessWidget {
  const _GameScaffold({
    required this.titleEn,
    required this.titleUr,
    required this.onReplay,
    required this.child,
  });

  final String titleEn;
  final String titleUr;
  final VoidCallback onReplay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        elevation: 0,
        foregroundColor: _ink,
        leading: IconButton(
          iconSize: 32,
          tooltip: 'Back / Wapas',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          '$titleEn  •  $titleUr',
          style: const TextStyle(fontWeight: FontWeight.w800, color: _ink),
        ),
        actions: [
          IconButton(
            iconSize: 32,
            tooltip: 'Play again / Dobara khelo',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: onReplay,
          ),
        ],
      ),
      body: SafeArea(child: child),
    );
  }
}

/// Big instruction / hint card shown at the top of each game.
/// Pops gently (AnimatedScale) whenever the message changes.
class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.emoji,
    required this.textEn,
    required this.textUr,
  });

  final String emoji;
  final String textEn;
  final String textUr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: AnimatedScale(
        key: ValueKey('$textEn|$textUr'),
        scale: 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.elasticOut,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFFD54F), width: 3),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      textEn,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    Text(
                      textUr,
                      style: const TextStyle(fontSize: 18, color: _ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-screen celebration shown when a game is finished.
class _Celebration extends StatelessWidget {
  const _Celebration({
    required this.praiseIndex,
    required this.onReplay,
  });

  final int praiseIndex;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final character = _characters[praiseIndex % _characters.length];
    final line = _praiseLines[praiseIndex % _praiseLines.length];
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.35),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.5, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xFFFFD54F), width: 4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🎉 ⭐ 🎉', style: TextStyle(fontSize: 44)),
                const SizedBox(height: 8),
                Text(character.$3, style: const TextStyle(fontSize: 72)),
                Text(
                  '${character.$2} says:',
                  style: const TextStyle(fontSize: 18, color: _ink),
                ),
                Text(
                  line.$1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: _ink,
                  ),
                ),
                Text(
                  line.$2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, color: _ink),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton.icon(
                    onPressed: onReplay,
                    icon: const Icon(Icons.refresh_rounded, size: 28),
                    label: const Text(
                      'Play Again • Dobara Khelo',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF66BB6A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.grid_view_rounded, size: 28),
                    label: const Text(
                      'More Games • Aur Khel',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: _ink, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Menu
// ---------------------------------------------------------------------------

/// Menu of all games. Tapping a card opens that game.
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key, this.onPraise});

  /// Optional: called on wins / praise moments so the parent app can
  /// play the character's voice + lip-sync. Null-safe by default.
  final PraiseCallback? onPraise;

  @override
  Widget build(BuildContext context) {
    final games = <(String, String, String, String, Color, Widget)>[
      (
        '🎨',
        'Colour by Number',
        'Number se Rang Bharo',
        'Tap the numbers, fill the house!',
        const Color(0xFFEF5350),
        _ColourByNumberGame(onPraise: onPraise),
      ),
      (
        '🍎',
        'Guess the Colour',
        'Rang Pehchano',
        'Find the red apple!',
        const Color(0xFF42A5F5),
        _GuessColourGame(onPraise: onPraise),
      ),
      (
        '🔎',
        'Shape Hunt',
        'Shakal Dhoondo',
        'Find 3 circles hiding here!',
        const Color(0xFF66BB6A),
        _ShapeHuntGame(onPraise: onPraise),
      ),
      (
        '🃏',
        'Memory Colour Match',
        'Yaad se Jodi Banao',
        'Flip the cards, match the pairs!',
        const Color(0xFFAB47BC),
        _MemoryMatchGame(onPraise: onPraise),
      ),
      (
        '🦋',
        'Finish the Picture',
        'Tasveer Mukammal Karo',
        'Draw the butterfly\'s other wing!',
        const Color(0xFFFFA726),
        _FinishPictureGame(onPraise: onPraise),
      ),
    ];

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        elevation: 0,
        foregroundColor: _ink,
        title: const Text(
          'Games  •  Khel',
          style: TextStyle(fontWeight: FontWeight.w900, color: _ink),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _MessageCard(
              emoji: '🐰',
              textEn: 'Pick a game to play!',
              textUr: 'Khelne ke liye ek khel chuno!',
            ),
            for (final game in games) ...[
              _GameCard(
                emoji: game.$1,
                titleEn: game.$2,
                titleUr: game.$3,
                subtitle: game.$4,
                colour: game.$5,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => game.$6),
                ),
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.emoji,
    required this.titleEn,
    required this.titleUr,
    required this.subtitle,
    required this.colour,
    required this.onTap,
  });

  final String emoji;
  final String titleEn;
  final String titleUr;
  final String subtitle;
  final Color colour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colour,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 96),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 40)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleEn,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      titleUr,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.play_circle_fill_rounded,
                size: 48,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Colour by Number — fill a little house, number by number
// ---------------------------------------------------------------------------

class _ColourByNumberGame extends StatefulWidget {
  const _ColourByNumberGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_ColourByNumberGame> createState() => _ColourByNumberGameState();
}

class _ColourByNumberGameState extends State<_ColourByNumberGame> {
  /// House pattern, 7 wide x 6 tall. 0 = sky (already filled).
  /// 1 red roof, 2 yellow walls, 3 purple door, 4 green grass, 5 orange sun.
  static const List<List<int>> _pattern = [
    [5, 5, 0, 1, 0, 0, 0],
    [5, 0, 1, 1, 1, 0, 0],
    [0, 0, 1, 1, 1, 1, 0],
    [0, 0, 2, 2, 2, 0, 0],
    [0, 0, 2, 3, 2, 0, 0],
    [4, 4, 4, 4, 4, 4, 4],
  ];

  static const Map<int, (Color, String, String)> _palette = {
    1: (Color(0xFFEF5350), 'Red', 'Laal'),
    2: (Color(0xFFFFCA28), 'Yellow', 'Peela'),
    3: (Color(0xFFAB47BC), 'Purple', 'Jamni'),
    4: (Color(0xFF66BB6A), 'Green', 'Hara'),
    5: (Color(0xFFFFA726), 'Orange', 'Narangi'),
  };

  int _selected = 1;
  final Set<int> _filled = {};
  String _msgEn = 'Pick a colour, then tap its number!';
  String _msgUr = 'Ek rang chuno, phir uska number dabao!';
  bool _done = false;
  int _praiseIndex = 0;

  int get _total => _pattern.expand((row) => row).where((n) => n != 0).length;

  void _reset() => setState(() {
        _selected = 1;
        _filled.clear();
        _done = false;
        _msgEn = 'Pick a colour, then tap its number!';
        _msgUr = 'Ek rang chuno, phir uska number dabao!';
      });

  void _tapCell(int index, int number) {
    if (number == 0 || _filled.contains(index) || _done) return;
    if (number == _selected) {
      setState(() {
        _filled.add(index);
        final name = _palette[number]!;
        _msgEn = 'Yes! ${name.$2} is number $number. ⭐';
        _msgUr = 'Shabash! ${name.$3} number $number hai. ⭐';
        if (_filled.length == _total) {
          _done = true;
          _praiseIndex++;
        }
      });
      if (_done) _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      // Gentle hint only — never a punishment.
      final wanted = _palette[number]!;
      setState(() {
        _msgEn = 'Good try! This one is number $number (${wanted.$2}).';
        _msgUr = 'Achi koshish! Ye number $number (${wanted.$3}) hai.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final flat = _pattern.expand((row) => row).toList();
    return _GameScaffold(
      titleEn: 'Colour by Number',
      titleUr: 'Number se Rang',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(emoji: '🎨', textEn: _msgEn, textUr: _msgUr),
              Text(
                '⭐ ${_filled.length} / $_total',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: flat.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 4,
                        ),
                        itemBuilder: (context, index) {
                          final number = flat[index];
                          final isFilled = _filled.contains(index);
                          final colour = number == 0
                              ? const Color(0xFFBBDEFB)
                              : isFilled
                                  ? _palette[number]!.$1
                                  : Colors.white;
                          return GestureDetector(
                            onTap: () => _tapCell(index, number),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              decoration: BoxDecoration(
                                color: colour,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: number != 0 && !isFilled
                                  ? Text(
                                      '$number',
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: _ink,
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              // Numbered palette — big 64dp+ touch targets.
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    for (final entry in _palette.entries)
                      GestureDetector(
                        onTap: () => setState(() => _selected = entry.key),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedScale(
                              scale: _selected == entry.key ? 1.18 : 1,
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.elasticOut,
                              child: Container(
                                width: 68,
                                height: 68,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: entry.value.$1,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _selected == entry.key
                                        ? _ink
                                        : Colors.white,
                                    width: _selected == entry.key ? 4 : 3,
                                  ),
                                ),
                                child: Text(
                                  '${entry.key}',
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              entry.value.$3,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (_done) _Celebration(praiseIndex: _praiseIndex, onReplay: _reset),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Guess the Colour — "Find the red apple!"
// ---------------------------------------------------------------------------

class _ColourItem {
  const _ColourItem({
    required this.colour,
    required this.emoji,
    required this.promptEn,
    required this.promptUr,
    required this.nameEn,
    required this.nameUr,
  });

  final Color colour;
  final String emoji;
  final String promptEn;
  final String promptUr;
  final String nameEn;
  final String nameUr;
}

const List<_ColourItem> _colourItems = [
  _ColourItem(
    colour: Color(0xFFEF5350),
    emoji: '🍎',
    promptEn: 'Find the red apple!',
    promptUr: 'Laal saib dhoondo!',
    nameEn: 'Red Apple',
    nameUr: 'Laal Saib',
  ),
  _ColourItem(
    colour: Color(0xFF42A5F5),
    emoji: '🐟',
    promptEn: 'Find the blue fish!',
    promptUr: 'Neeli machli dhoondo!',
    nameEn: 'Blue Fish',
    nameUr: 'Neeli Machli',
  ),
  _ColourItem(
    colour: Color(0xFFFFCA28),
    emoji: '🍌',
    promptEn: 'Find the yellow banana!',
    promptUr: 'Peela kela dhoondo!',
    nameEn: 'Yellow Banana',
    nameUr: 'Peela Kela',
  ),
  _ColourItem(
    colour: Color(0xFF66BB6A),
    emoji: '🐸',
    promptEn: 'Find the green frog!',
    promptUr: 'Hara mendak dhoondo!',
    nameEn: 'Green Frog',
    nameUr: 'Hara Mendak',
  ),
  _ColourItem(
    colour: Color(0xFFFFA726),
    emoji: '🥕',
    promptEn: 'Find the orange carrot!',
    promptUr: 'Narangi gajar dhoondo!',
    nameEn: 'Orange Carrot',
    nameUr: 'Narangi Gajar',
  ),
  _ColourItem(
    colour: Color(0xFFAB47BC),
    emoji: '🍇',
    promptEn: 'Find the purple grapes!',
    promptUr: 'Jamni angoor dhoondo!',
    nameEn: 'Purple Grapes',
    nameUr: 'Jamni Angoor',
  ),
  _ColourItem(
    colour: Color(0xFFF48FB1),
    emoji: '🌸',
    promptEn: 'Find the pink flower!',
    promptUr: 'Gulabi phool dhoondo!',
    nameEn: 'Pink Flower',
    nameUr: 'Gulabi Phool',
  ),
];

class _GuessColourGame extends StatefulWidget {
  const _GuessColourGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_GuessColourGame> createState() => _GuessColourGameState();
}

class _GuessColourGameState extends State<_GuessColourGame> {
  static const int _rounds = 6;
  final Random _random = Random();

  late List<int> _order;
  int _round = 0;
  late _ColourItem _target;
  late List<_ColourItem> _options;
  final Set<_ColourItem> _triedWrong = {};
  _ColourItem? _correctPick;
  bool _locked = false;
  bool _done = false;
  int _stars = 0;
  int _praiseIndex = 1;
  String? _hintEn;
  String? _hintUr;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _order = List.generate(_colourItems.length, (i) => i)..shuffle(_random);
    _round = 0;
    _stars = 0;
    _done = false;
    _setupRound();
  }

  void _setupRound() {
    _target = _colourItems[_order[_round % _order.length]];
    final others = _colourItems.where((item) => item != _target).toList()
      ..shuffle(_random);
    _options = [_target, ...others.take(3)]..shuffle(_random);
    _triedWrong.clear();
    _correctPick = null;
    _locked = false;
    _hintEn = null;
    _hintUr = null;
  }

  void _reset() => setState(_startGame);

  void _tap(_ColourItem item) {
    if (_locked || _done) return;
    if (item == _target) {
      _praiseIndex++;
      setState(() {
        _locked = true;
        _correctPick = item;
        _stars++;
        _hintEn = 'Yes! That is the ${item.nameEn}! ⭐';
        _hintUr = 'Shabash! Ye ${item.nameUr} hai! ⭐';
      });
      _sendPraise(widget.onPraise, _praiseIndex);
      Future<void>.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          if (_round + 1 >= _rounds) {
            _done = true;
          } else {
            _round++;
            _setupRound();
          }
        });
      });
    } else {
      setState(() {
        _triedWrong.add(item);
        _hintEn = 'Good try! That is the ${item.nameEn}. Try again!';
        _hintUr = 'Achi koshish! Ye ${item.nameUr} hai. Dobara try karo!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final character = _characters[_praiseIndex % _characters.length];
    return _GameScaffold(
      titleEn: 'Guess the Colour',
      titleUr: 'Rang Pehchano',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(
                emoji: character.$3,
                textEn: _hintEn ?? '${character.$2} asks: ${_target.promptEn}',
                textUr: _hintUr ?? _target.promptUr,
              ),
              // Gentle progress dots — no timer, no score pressure.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _rounds; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Text(
                        i < _stars ? '⭐' : '☆',
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        for (final item in _options)
                          _GuessCard(
                            item: item,
                            isCorrect: _correctPick == item,
                            isDimmed: _triedWrong.contains(item),
                            onTap: () => _tap(item),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
          if (_done) _Celebration(praiseIndex: _praiseIndex, onReplay: _reset),
        ],
      ),
    );
  }
}

class _GuessCard extends StatelessWidget {
  const _GuessCard({
    required this.item,
    required this.isCorrect,
    required this.isDimmed,
    required this.onTap,
  });

  final _ColourItem item;
  final bool isCorrect;
  final bool isDimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isCorrect ? 1.08 : 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.elasticOut,
        child: AnimatedOpacity(
          opacity: isDimmed ? 0.4 : 1,
          duration: const Duration(milliseconds: 300),
          child: Container(
            decoration: BoxDecoration(
              color: item.colour.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isCorrect ? const Color(0xFF43A047) : item.colour,
                width: isCorrect ? 6 : 4,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isCorrect ? '⭐' : item.emoji,
                  style: const TextStyle(fontSize: 72),
                ),
                Text(
                  item.nameEn,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
                Text(
                  item.nameUr,
                  style: const TextStyle(fontSize: 17, color: _ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Shape Hunt — find 3 of one shape hiding among many
// ---------------------------------------------------------------------------

enum _ShapeKind { circle, square, triangle, star, heart }

extension on _ShapeKind {
  String get nameEn => switch (this) {
        _ShapeKind.circle => 'circles',
        _ShapeKind.square => 'squares',
        _ShapeKind.triangle => 'triangles',
        _ShapeKind.star => 'stars',
        _ShapeKind.heart => 'hearts',
      };

  String get oneEn => switch (this) {
        _ShapeKind.circle => 'circle',
        _ShapeKind.square => 'square',
        _ShapeKind.triangle => 'triangle',
        _ShapeKind.star => 'star',
        _ShapeKind.heart => 'heart',
      };

  String get nameUr => switch (this) {
        _ShapeKind.circle => 'gol',
        _ShapeKind.square => 'chakor',
        _ShapeKind.triangle => 'tikona',
        _ShapeKind.star => 'sitaare',
        _ShapeKind.heart => 'dil',
      };
}

class _ShapeWidget extends StatelessWidget {
  const _ShapeWidget(
      {required this.kind, required this.colour, this.size = 58});

  final _ShapeKind kind;
  final Color colour;
  final double size;

  @override
  Widget build(BuildContext context) {
    return switch (kind) {
      _ShapeKind.circle => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
        ),
      _ShapeKind.square => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: colour,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      _ShapeKind.triangle => CustomPaint(
          size: Size(size, size),
          painter: _TrianglePainter(colour),
        ),
      _ShapeKind.star =>
        Icon(Icons.star_rounded, size: size + 8, color: colour),
      _ShapeKind.heart =>
        Icon(Icons.favorite_rounded, size: size + 4, color: colour),
    };
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter(this.colour);
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 2)
      ..lineTo(size.width - 2, size.height - 2)
      ..lineTo(2, size.height - 2)
      ..close();
    canvas.drawPath(path, Paint()..color = colour);
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.colour != colour;
}

class _ShapeHuntGame extends StatefulWidget {
  const _ShapeHuntGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_ShapeHuntGame> createState() => _ShapeHuntGameState();
}

class _ShapeHuntGameState extends State<_ShapeHuntGame> {
  static const int _targetCount = 3;
  static const int _cellCount = 16;
  static const List<Color> _colours = [
    Color(0xFFEF5350),
    Color(0xFF42A5F5),
    Color(0xFFFFCA28),
    Color(0xFF66BB6A),
    Color(0xFFAB47BC),
    Color(0xFFFFA726),
    Color(0xFFF48FB1),
  ];

  final Random _random = Random();
  late _ShapeKind _target;
  late List<_ShapeKind> _cells;
  final Set<int> _found = {};
  bool _done = false;
  int _praiseIndex = 2;
  String? _hintEn;
  String? _hintUr;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    const huntable = [
      _ShapeKind.circle,
      _ShapeKind.square,
      _ShapeKind.triangle,
      _ShapeKind.star,
    ];
    _target = huntable[_random.nextInt(huntable.length)];
    final others = _ShapeKind.values.where((kind) => kind != _target).toList();
    _cells = [
      for (var i = 0; i < _targetCount; i++) _target,
      for (var i = 0; i < _cellCount - _targetCount; i++)
        others[_random.nextInt(others.length)],
    ]..shuffle(_random);
    _found.clear();
    _done = false;
    _hintEn = null;
    _hintUr = null;
  }

  void _reset() => setState(_startGame);

  void _tap(int index) {
    if (_done || _found.contains(index)) return;
    if (_cells[index] == _target) {
      _praiseIndex++;
      setState(() {
        _found.add(index);
        _hintEn =
            'Found one! ${_found.length} of $_targetCount ${_target.nameEn}! ⭐';
        _hintUr =
            'Mil gaya! $_targetCount mein se ${_found.length} ${_target.nameUr}! ⭐';
        if (_found.length == _targetCount) _done = true;
      });
      _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      final tapped = _cells[index];
      setState(() {
        _hintEn =
            'That is a ${tapped.oneEn}. Find a ${_target.oneEn}! You can do it!';
        _hintUr =
            'Ye ${tapped.nameUr} hai. ${_target.nameUr} dhoondo! Tum kar sakte ho!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _GameScaffold(
      titleEn: 'Shape Hunt',
      titleUr: 'Shakal Dhoondo',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(
                emoji: '🔎',
                textEn: _hintEn ??
                    'Find $_targetCount ${_target.nameEn} hiding here!',
                textUr: _hintUr ??
                    'Yahan chhupe $_targetCount ${_target.nameUr} dhoondo!',
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ShapeWidget(
                    kind: _target,
                    colour: const Color(0xFFEF5350),
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '⭐ ${_found.length} / $_targetCount',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _cells.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemBuilder: (context, index) {
                        final isFound = _found.contains(index);
                        return GestureDetector(
                          onTap: () => _tap(index),
                          child: AnimatedScale(
                            scale: isFound ? 1.12 : 1,
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.elasticOut,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isFound
                                      ? const Color(0xFF43A047)
                                      : const Color(0xFFFFE082),
                                  width: isFound ? 5 : 3,
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  _ShapeWidget(
                                    kind: _cells[index],
                                    colour: _colours[index % _colours.length],
                                  ),
                                  if (isFound)
                                    const Positioned(
                                      top: 2,
                                      right: 6,
                                      child: Text(
                                        '⭐',
                                        style: TextStyle(fontSize: 26),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
          if (_done) _Celebration(praiseIndex: _praiseIndex, onReplay: _reset),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Memory Colour Match — flip two cards, match 6 colour pairs
// ---------------------------------------------------------------------------

class _MemoryMatchGame extends StatefulWidget {
  const _MemoryMatchGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<_MemoryMatchGame> {
  static const int _pairCount = 6;
  final Random _random = Random();

  /// Item index for each card position (each item appears twice).
  late List<int> _cards;
  final Set<int> _faceUp = {}; // currently flipped, not yet matched
  final Set<int> _matched = {}; // positions already paired
  bool _locked = false;
  bool _done = false;
  int _praiseIndex = 3;
  String _msgEn = 'Tap a card to flip it. Find the matching pair!';
  String _msgUr = 'Card dabao aur uski jodi dhoondo!';

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _cards = [
      for (var i = 0; i < _pairCount; i++) ...[i, i]
    ]..shuffle(_random);
    _faceUp.clear();
    _matched.clear();
    _locked = false;
    _done = false;
    _msgEn = 'Tap a card to flip it. Find the matching pair!';
    _msgUr = 'Card dabao aur uski jodi dhoondo!';
  }

  void _reset() => setState(_startGame);

  void _tap(int position) {
    if (_locked ||
        _done ||
        _faceUp.contains(position) ||
        _matched.contains(position)) {
      return;
    }
    setState(() => _faceUp.add(position));
    if (_faceUp.length < 2) return;

    final first = _faceUp.first;
    final second = _faceUp.last;
    if (_cards[first] == _cards[second]) {
      final item = _colourItems[_cards[first]];
      _praiseIndex++;
      setState(() {
        _matched.addAll(_faceUp);
        _faceUp.clear();
        _msgEn = 'A match! ${item.nameEn}! ⭐';
        _msgUr = 'Jodi mil gayi! ${item.nameUr}! ⭐';
        if (_matched.length == _cards.length) _done = true;
      });
      _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      setState(() {
        _locked = true;
        _msgEn = 'Not the same — good remembering! Try again.';
        _msgUr = 'Ye ek jaise nahi — koi baat nahi, dobara try karo.';
      });
      Future<void>.delayed(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        setState(() {
          _faceUp.clear();
          _locked = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pairsFound = _matched.length ~/ 2;
    return _GameScaffold(
      titleEn: 'Memory Match',
      titleUr: 'Yaad se Jodi',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(emoji: '🃏', textEn: _msgEn, textUr: _msgUr),
              Text(
                '⭐ $pairsFound / $_pairCount pairs • jodiyan',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _cards.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.88,
                      ),
                      itemBuilder: (context, position) {
                        final item = _colourItems[_cards[position]];
                        final isUp = _faceUp.contains(position) ||
                            _matched.contains(position);
                        final isMatched = _matched.contains(position);
                        return GestureDetector(
                          onTap: () => _tap(position),
                          child: AnimatedScale(
                            scale: isMatched ? 1.06 : 1,
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.elasticOut,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              decoration: BoxDecoration(
                                color: isUp
                                    ? item.colour.withValues(alpha: 0.3)
                                    : const Color(0xFF7E57C2),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: isMatched
                                      ? const Color(0xFF43A047)
                                      : isUp
                                          ? item.colour
                                          : Colors.white,
                                  width: isMatched ? 5 : 3,
                                ),
                              ),
                              child: Center(
                                child: isUp
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            isMatched ? '⭐' : item.emoji,
                                            style:
                                                const TextStyle(fontSize: 52),
                                          ),
                                          Text(
                                            item.nameUr,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                              color: _ink,
                                            ),
                                          ),
                                        ],
                                      )
                                    : const Text(
                                        '❓',
                                        style: TextStyle(fontSize: 48),
                                      ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
          if (_done) _Celebration(praiseIndex: _praiseIndex, onReplay: _reset),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Finish the Picture — draw the butterfly's other wing (symmetry)
// ---------------------------------------------------------------------------

class _Stroke {
  _Stroke(this.colour, this.width);
  final Color colour;
  final double width;
  final List<Offset> points = [];
}

class _FinishPictureGame extends StatefulWidget {
  const _FinishPictureGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_FinishPictureGame> createState() => _FinishPictureGameState();
}

class _FinishPictureGameState extends State<_FinishPictureGame> {
  static const List<Color> _palette = [
    Color(0xFFEF5350),
    Color(0xFF42A5F5),
    Color(0xFFFFCA28),
    Color(0xFF66BB6A),
    Color(0xFFAB47BC),
    Color(0xFFFFA726),
    Color(0xFFF48FB1),
    Color(0xFF8D6E63),
  ];

  final List<_Stroke> _strokes = [];
  Color _colour = _palette.first;
  double _brushWidth = 8;
  bool _done = false;
  int _praiseIndex = 4;
  String _msgEn = 'The butterfly needs its other wing. Draw it!';
  String _msgUr = 'Titli ko doosra par chahiye. Banao!';

  void _reset() => setState(() {
        _strokes.clear();
        _done = false;
        _msgEn = 'The butterfly needs its other wing. Draw it!';
        _msgUr = 'Titli ko doosra par chahiye. Banao!';
      });

  void _addPoint(Offset point, Size size) {
    // Drawing happens on the right half only; clamp to that side.
    final clamped = Offset(
      point.dx.clamp(size.width / 2 + 4, size.width - 4),
      point.dy.clamp(4, size.height - 4),
    );
    setState(() => _strokes.last.points.add(clamped));
  }

  void _finish() {
    if (_strokes.every((stroke) => stroke.points.length < 2)) {
      setState(() {
        _msgEn = 'Draw a little first, then tap Done!';
        _msgUr = 'Pehle thoda sa banao, phir Done dabao!';
      });
      return;
    }
    _praiseIndex++;
    setState(() => _done = true);
    _sendPraise(widget.onPraise, _praiseIndex);
  }

  @override
  Widget build(BuildContext context) {
    return _GameScaffold(
      titleEn: 'Finish the Picture',
      titleUr: 'Tasveer Mukammal',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(emoji: '🦋', textEn: _msgEn, textUr: _msgUr),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final size = constraints.biggest;
                            return GestureDetector(
                              onPanStart: (details) {
                                if (details.localPosition.dx < size.width / 2) {
                                  setState(() {
                                    _msgEn =
                                        'Draw on this side, next to the wing!';
                                    _msgUr =
                                        'Is taraf banao, par ke saath wali taraf!';
                                  });
                                  return;
                                }
                                _strokes.add(_Stroke(_colour, _brushWidth));
                                _addPoint(details.localPosition, size);
                              },
                              onPanUpdate: (details) {
                                if (_strokes.isEmpty) return;
                                _addPoint(details.localPosition, size);
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: const Color(0xFFFFD54F),
                                    width: 4,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: CustomPaint(
                                    size: size,
                                    painter: _ButterflyPainter(_strokes),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Colour palette (64dp circles) + brush sizes.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final colour in _palette)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => setState(() => _colour = colour),
                          child: AnimatedScale(
                            scale: _colour == colour ? 1.15 : 1,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.elasticOut,
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: colour,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      _colour == colour ? _ink : Colors.white,
                                  width: _colour == colour ? 4 : 3,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    for (final width in [5.0, 9.0, 15.0])
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => setState(() => _brushWidth = width),
                          child: Container(
                            width: 64,
                            height: 64,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _brushWidth == width
                                    ? _ink
                                    : const Color(0xFFFFE082),
                                width: _brushWidth == width ? 4 : 3,
                              ),
                            ),
                            child: Container(
                              width: width + 6,
                              height: width + 6,
                              decoration: const BoxDecoration(
                                color: _ink,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 64,
                        child: OutlinedButton.icon(
                          onPressed: _reset,
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 28),
                          label: const Text(
                            'Clear • Saaf Karo',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _ink,
                            side: const BorderSide(color: _ink, width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: SizedBox(
                        height: 64,
                        child: ElevatedButton.icon(
                          onPressed: _finish,
                          icon:
                              const Icon(Icons.check_circle_rounded, size: 28),
                          label: const Text(
                            'Done! • Ho Gaya!',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF66BB6A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_done) _Celebration(praiseIndex: _praiseIndex, onReplay: _reset),
        ],
      ),
    );
  }
}

/// Draws the finished left half of a butterfly, a faint guide for the
/// right wing, the centre symmetry line and the child's own strokes.
class _ButterflyPainter extends CustomPainter {
  const _ButterflyPainter(this.strokes);
  final List<_Stroke> strokes;

  void _wing(
    Canvas canvas,
    Size size, {
    required bool left,
    required Paint paint,
    required bool spots,
  }) {
    final cx = size.width / 2;
    final dir = left ? -1.0 : 1.0;
    // Upper wing.
    canvas.save();
    canvas.translate(cx + dir * size.width * 0.22, size.height * 0.34);
    canvas.rotate(dir * -0.5);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: size.width * 0.42,
        height: size.height * 0.30,
      ),
      paint,
    );
    canvas.restore();
    // Lower wing.
    canvas.save();
    canvas.translate(cx + dir * size.width * 0.19, size.height * 0.64);
    canvas.rotate(dir * 0.45);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: size.width * 0.36,
        height: size.height * 0.26,
      ),
      paint,
    );
    canvas.restore();
    if (spots) {
      final spotPaint = Paint()..color = const Color(0xFFFFCA28);
      canvas.drawCircle(
        Offset(cx + dir * size.width * 0.26, size.height * 0.30),
        size.width * 0.055,
        spotPaint,
      );
      canvas.drawCircle(
        Offset(cx + dir * size.width * 0.20, size.height * 0.66),
        size.width * 0.045,
        Paint()..color = const Color(0xFF42A5F5),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // Faint guide outline for the wing the child will draw.
    _wing(
      canvas,
      size,
      left: false,
      spots: false,
      paint: Paint()
        ..color = const Color(0xFFAB47BC).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // Finished left wing (filled + outlined + spots).
    _wing(
      canvas,
      size,
      left: true,
      spots: false,
      paint: Paint()..color = const Color(0xFFF8BBD0),
    );
    _wing(
      canvas,
      size,
      left: true,
      spots: true,
      paint: Paint()
        ..color = const Color(0xFFAB47BC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // Dashed symmetry line down the middle.
    final dashPaint = Paint()
      ..color = const Color(0xFFBCAAA4)
      ..strokeWidth = 3;
    for (var y = 10.0; y < size.height - 10; y += 22) {
      canvas.drawLine(Offset(cx, y), Offset(cx, y + 12), dashPaint);
    }

    // Antennae: solid on the left, faint guide on the right.
    final antennaPaint = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final headCentre = Offset(cx, size.height * 0.20);
    canvas.drawLine(
      headCentre,
      Offset(cx - size.width * 0.14, size.height * 0.06),
      antennaPaint,
    );
    canvas.drawCircle(
      Offset(cx - size.width * 0.14, size.height * 0.06),
      7,
      Paint()..color = const Color(0xFFEF5350),
    );
    canvas.drawLine(
      headCentre,
      Offset(cx + size.width * 0.14, size.height * 0.06),
      Paint()
        ..color = _ink.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // Body and smiling head.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, size.height * 0.52),
        width: size.width * 0.11,
        height: size.height * 0.52,
      ),
      Paint()..color = const Color(0xFF8D6E63),
    );
    canvas.drawCircle(headCentre, size.width * 0.075,
        Paint()..color = const Color(0xFF8D6E63));
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(cx - size.width * 0.028, size.height * 0.19),
      4.5,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(cx + size.width * 0.028, size.height * 0.19),
      4.5,
      eyePaint,
    );

    // The child's strokes on the right half.
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          stroke.points.first,
          stroke.width / 2,
          Paint()..color = stroke.colour,
        );
        continue;
      }
      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_ButterflyPainter old) => true;
}
