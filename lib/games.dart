/// Games for Kids Drawing (ages 3-7).
///
/// Five gentle games: Colour by Number, Guess the Colour, Shape Hunt,
/// Memory Colour Match and Finish the Picture (symmetry drawing).
///
/// Safety by design: no ads, no chat, no external links, no timers and
/// no punishing scores. Wrong taps only ever get a kind hint, and every
/// success gets scripted praise in English.
///
/// The parent app can pass [GamesScreen.onPraise] to play a character
/// voice line (with lip-sync) whenever a praise moment happens.
library;

import 'dart:math';

import 'package:flutter/material.dart';

import 'audio_service.dart';
import 'avatar_animation.dart';
import 'characters.dart';
import 'l10n.dart';
import 'theme3d.dart';
import 'ui_strings.dart';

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

/// Scripted praise lines in English. Never anything else.
const List<String> _praiseLines = [
  'Wow, wonderful job!',
  'You did it, superstar!',
  'Amazing work, my friend!',
  'Hooray, that is brilliant!',
  'Great job, keep smiling!',
];

const Color _cream = Color(0xFFFFF8E7);
const Color _ink = Color(0xFF4A3728);

/// Urdu name for a palette colour ('Red' → 'لال').
String _colourUr(String en) => kColourUrdu[en] ?? en;

/// Every game with rounds has three gentle levels: a few more choices,
/// a round or two more, and exactly the same forgiving rules. Nothing is
/// ever lost by stopping at level one.
const int kGameLevels = 3;

/// The level a game moves to after a finished round: never past
/// [kGameLevels], so a child always has somewhere to come back to.
int gameLevelAfterWin(int level) =>
    level >= kGameLevels ? kGameLevels : level + 1;

String _levelUpLine(int level) => isUrdu
    ? 'لیول ${num3(level)}! اب ذرا مشکل 🎉'
    : 'Level $level! A little harder 🎉';

String get _allLevelsLine => isUrdu
    ? 'تینوں لیول مکمل! شاندار 🎉'
    : 'All three levels done! Brilliant 🎉';

void _sendPraise(PraiseCallback? callback, int praiseIndex) {
  if (callback == null) return;
  final character = _characters[praiseIndex % _characters.length];
  final line = _praiseLines[praiseIndex % _praiseLines.length];
  callback(character.$1, line);
}

/// Scaffold shared by every game: friendly title bar, replay + back.
/// The five friends, tappable, so the characters are part of the games too.
class _FriendsBanner extends StatelessWidget {
  const _FriendsBanner();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: AudioService.instance.speakingCharacter,
      builder: (context, speaking, _) => SizedBox(
        height: 96,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          itemCount: kCharacters.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, i) {
            final character = kCharacters[i];
            final active = speaking == character.id;
            return GestureDetector(
              onTap: () => AudioService.instance.say(character.id, 'games'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedAvatar(
                    assetPath: character.imageAsset,
                    size: 64,
                    speaking: active,
                    mood: active ? AvatarMood.talk : AvatarMood.idle,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    character.name(isUrdu),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800, color: _ink),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A single friend who reacts inside every game, with a games line.
class _FriendStrip extends StatelessWidget {
  const _FriendStrip({required this.friendId});
  final String friendId;

  @override
  Widget build(BuildContext context) {
    final character = characterById(friendId);
    return ValueListenableBuilder<String?>(
      valueListenable: AudioService.instance.speakingCharacter,
      builder: (context, speaking, _) {
        final active = speaking == character.id;
        return GestureDetector(
          onTap: () => AudioService.instance.say(character.id, 'games'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
            child: Row(
              children: [
                AnimatedAvatar(
                  assetPath: character.imageAsset,
                  size: 50,
                  speaking: active,
                  mood: active ? AvatarMood.talk : AvatarMood.idle,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${character.name(isUrdu)}: '
                    '${active ? lineFor(character.id, 'games', urdu: isUrdu) : character.catchphrase(isUrdu)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _ink),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GameScaffold extends StatelessWidget {
  const _GameScaffold({
    required this.titleEn,
    required this.onReplay,
    required this.child,
    this.friendId = 'zimal',
    this.accent = 'games',
    this.level = 0,
    this.celebration,
  });

  final String titleEn;
  final VoidCallback onReplay;
  final Widget child;

  /// Which friend reacts inside this game.
  final String friendId;

  /// 3D accent palette for this game's backdrop.
  final String accent;

  /// Current level (1-based), or 0 when this game has no levels.
  final int level;

  /// Shown over the board when the child finishes the last level: the friend
  /// celebrating, Play Again and More Games.
  final Widget? celebration;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _ink,
        leading: IconButton(
          iconSize: 32,
          tooltip: ui('Back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          ui(titleEn),
          style: const TextStyle(fontWeight: FontWeight.w800, color: _ink),
        ),
        actions: [
          IconButton(
            iconSize: 32,
            tooltip: ui('Play again'),
            icon: const Icon(Icons.refresh_rounded),
            onPressed: onReplay,
          ),
        ],
      ),
      body: Screen3D(
        accent: accent,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: kToolbarHeight + 4),
            child: Column(
              children: [
                _FriendStrip(friendId: friendId),
                if (level > 0) _LevelBar(level: level),
                Expanded(
                  child: Stack(
                    children: [
                      child,
                      if (celebration != null) celebration!,
                    ],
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

/// Three dots under the friend: done, current, still to come. Tapping is
/// deliberately disabled — levels are earned, never chosen.
class _LevelBar extends StatelessWidget {
  const _LevelBar({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 1; i <= kGameLevels; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: i == level ? 34 : 22,
              height: 22,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i < level
                    ? K3D.mint
                    : i == level
                        ? K3D.mango
                        : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: K3D.depth(blur: 8, y: 3),
              ),
              child: Text(
                i < level ? '✓' : '$i',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: i == level ? Colors.white : K3D.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Big instruction / hint card shown at the top of each game.
/// Pops gently (AnimatedScale) whenever the message changes.
class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.emoji,
    required this.textEn,
  });

  final String emoji;
  final String textEn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: AnimatedScale(
        key: ValueKey(textEn),
        scale: 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.elasticOut,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Color(0xFFFFF3DC)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: K3D.depth(blur: 14, y: 6),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ui(textEn),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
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
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Color(0xFFFFF1D6)],
              ),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: K3D.depth(blur: 28, y: 14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🎉 ⭐ 🎉', style: TextStyle(fontSize: 44)),
                const SizedBox(height: 8),
                Text(character.$3, style: const TextStyle(fontSize: 72)),
                Text(
                  isUrdu
                      ? '${character.$2} کہتے ہیں:'
                      : '${character.$2} says:',
                  style: const TextStyle(fontSize: 18, color: _ink),
                ),
                Text(
                  ui(line),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton.icon(
                    onPressed: onReplay,
                    icon: const Icon(Icons.refresh_rounded, size: 28),
                    label: Text(
                      ui('Play Again'),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800),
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
                    label: Text(
                      ui('More Games'),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800),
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
    final games = <(String, String, String, Color, Widget)>[
      (
        '🎨',
        'Colour by Number',
        'Tap the numbers, fill the house!',
        const Color(0xFFEF5350),
        _ColourByNumberGame(onPraise: onPraise),
      ),
      (
        '🍎',
        'Guess the Colour',
        'Find the red apple!',
        const Color(0xFF42A5F5),
        _GuessColourGame(onPraise: onPraise),
      ),
      (
        '🔎',
        'Shape Hunt',
        'Find 3 circles hiding here!',
        const Color(0xFF66BB6A),
        _ShapeHuntGame(onPraise: onPraise),
      ),
      (
        '🃏',
        'Memory Colour Match',
        'Flip the cards, match the pairs!',
        const Color(0xFFAB47BC),
        _MemoryMatchGame(onPraise: onPraise),
      ),
      (
        '🦋',
        'Finish the Picture',
        'Draw the butterfly\'s other wing!',
        const Color(0xFFFFA726),
        _FinishPictureGame(onPraise: onPraise),
      ),
      (
        '🔢',
        'Count and Tap',
        'Count the pictures and tap the number!',
        const Color(0xFF3E8E5A),
        _CountTapGame(onPraise: onPraise),
      ),
      (
        '🔤',
        'First Letter',
        'Which picture starts with that letter?',
        const Color(0xFFEF5350),
        _FirstLetterGame(onPraise: onPraise),
      ),
      (
        '🧩',
        'Pattern Path',
        'What comes next in the pattern?',
        const Color(0xFF7E57C2),
        _PatternPathGame(onPraise: onPraise),
      ),
      (
        '🫧',
        'Bubble Pop',
        'Pop all the bubbles of one colour!',
        const Color(0xFF29B6F6),
        _BubblePopGame(onPraise: onPraise),
      ),
      (
        '👀',
        'Odd One Out',
        'Find the picture that is different!',
        const Color(0xFF8D6E63),
        _OddOneOutGame(onPraise: onPraise),
      ),
    ];

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        elevation: 0,
        foregroundColor: _ink,
        title: Text(
          ui('Games'),
          style: const TextStyle(fontWeight: FontWeight.w900, color: _ink),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _FriendsBanner(),
            const SizedBox(height: 10),
            const _MessageCard(
              emoji: '🐰',
              textEn: 'Pick a game to play!',
            ),
            for (final game in games) ...[
              _GameCard(
                emoji: game.$1,
                titleEn: game.$2,
                subtitle: game.$3,
                colour: game.$4,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => game.$5),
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
    required this.subtitle,
    required this.colour,
    required this.onTap,
  });

  final String emoji;
  final String titleEn;
  final String subtitle;
  final Color colour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(colour, Colors.white, 0.32)!, colour],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 2),
        boxShadow: K3D.depth(blur: 18, y: 9),
      ),
      child: Material(
        color: Colors.transparent,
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
                      ui(titleEn),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      ui(subtitle),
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

  static const Map<int, (Color, String)> _palette = {
    1: (Color(0xFFEF5350), 'Red'),
    2: (Color(0xFFFFCA28), 'Yellow'),
    3: (Color(0xFFAB47BC), 'Purple'),
    4: (Color(0xFF66BB6A), 'Green'),
    5: (Color(0xFFFFA726), 'Orange'),
  };

  int _selected = 1;
  final Set<int> _filled = {};
  String _msgEn = 'Pick a colour, then tap its number!';
  bool _done = false;
  int _praiseIndex = 0;
  int _level = 1;

  /// Level one asks for two colours, level two for four, level three for
  /// all five. The rest of the picture is already coloured for the child.
  int get _maxNumber => switch (_level) {
        1 => 2,
        2 => 4,
        _ => 5,
      };

  bool _isAllowed(int number) => number != 0 && number <= _maxNumber;

  int get _total => _pattern.expand((row) => row).where(_isAllowed).length;

  void _reset() => setState(() {
        _level = 1;
        _selected = 1;
        _filled.clear();
        _done = false;
        _msgEn = 'Pick a colour, then tap its number!';
      });

  void _tapCell(int index, int number) {
    if (!_isAllowed(number) || _filled.contains(index) || _done) return;
    if (number == _selected) {
      setState(() {
        _filled.add(index);
        final name = _palette[number]!;
        _msgEn = isUrdu
            ? 'شاباش! ${_colourUr(name.$2)} کا نمبر $number ہے۔ ⭐'
            : 'Yes! ${name.$2} is number $number. ⭐';
        if (_filled.length == _total) {
          _praiseIndex++;
          _level++;
          if (_level > kGameLevels) {
            _level = kGameLevels;
            _done = true;
          } else {
            _filled.clear();
            _selected = 1;
            _msgEn = _levelUpLine(_level);
          }
        }
      });
      if (_done) _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      // Gentle hint only — never a punishment.
      final wanted = _palette[number]!;
      setState(() {
        _msgEn = isUrdu
            ? 'کوشش اچھی! اِس کا نمبر $number ہے (${_colourUr(wanted.$2)})۔'
            : 'Good try! This one is number $number (${wanted.$2}).';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final flat = _pattern.expand((row) => row).toList();
    return _GameScaffold(
      titleEn: 'Colour by Number',
      accent: 'colour',
      level: _level,
      friendId: 'noor',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(emoji: '🎨', textEn: _msgEn),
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
                          // Numbers the current level does not ask for are
                          // shown already coloured, so the job stays small.
                          final colour = number == 0
                              ? const Color(0xFFBBDEFB)
                              : (isFilled || !_isAllowed(number))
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
                              child: _isAllowed(number) && !isFilled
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
                    for (final entry in _palette.entries
                        .where((e) => e.key <= _maxNumber))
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
                              isUrdu
                                  ? _colourUr(entry.value.$2)
                                  : entry.value.$2,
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
    required this.nameEn,
    required this.promptUr,
    required this.nameUr,
  });

  final Color colour;
  final String emoji;
  final String promptEn;
  final String nameEn;
  final String promptUr;
  final String nameUr;
}

const List<_ColourItem> _colourItems = [
  _ColourItem(
    colour: Color(0xFFEF5350),
    emoji: '🍎',
    promptEn: 'Find the red apple!',
    nameEn: 'Red Apple',
    promptUr: 'لال سیب ڈھونڈو!',
    nameUr: 'لال سیب',
  ),
  _ColourItem(
    colour: Color(0xFF42A5F5),
    emoji: '🐟',
    promptEn: 'Find the blue fish!',
    nameEn: 'Blue Fish',
    promptUr: 'نیلی مچھلی ڈھونڈو!',
    nameUr: 'نیلی مچھلی',
  ),
  _ColourItem(
    colour: Color(0xFFFFCA28),
    emoji: '🍌',
    promptEn: 'Find the yellow banana!',
    nameEn: 'Yellow Banana',
    promptUr: 'پیلا کیلا ڈھونڈو!',
    nameUr: 'پیلا کیلا',
  ),
  _ColourItem(
    colour: Color(0xFF66BB6A),
    emoji: '🐸',
    promptEn: 'Find the green frog!',
    nameEn: 'Green Frog',
    promptUr: 'ہرا مینڈک ڈھونڈو!',
    nameUr: 'ہرا مینڈک',
  ),
  _ColourItem(
    colour: Color(0xFFFFA726),
    emoji: '🥕',
    promptEn: 'Find the orange carrot!',
    nameEn: 'Orange Carrot',
    promptUr: 'نارنجی گاجر ڈھونڈو!',
    nameUr: 'نارنجی گاجر',
  ),
  _ColourItem(
    colour: Color(0xFFAB47BC),
    emoji: '🍇',
    promptEn: 'Find the purple grapes!',
    nameEn: 'Purple Grapes',
    promptUr: 'جامنی انگور ڈھونڈو!',
    nameUr: 'جامنی انگور',
  ),
  _ColourItem(
    colour: Color(0xFFF48FB1),
    emoji: '🌸',
    promptEn: 'Find the pink flower!',
    nameEn: 'Pink Flower',
    promptUr: 'گلابی پھول ڈھونڈو!',
    nameUr: 'گلابی پھول',
  ),
];

class _GuessColourGame extends StatefulWidget {
  const _GuessColourGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_GuessColourGame> createState() => _GuessColourGameState();
}

class _GuessColourGameState extends State<_GuessColourGame> {
  int _level = 1;
  int get _roundLimit => 2 + _level;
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

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _order = List.generate(_colourItems.length, (i) => i)..shuffle(_random);
    _level = 1;
    _round = 0;
    _stars = 0;
    _done = false;
    _setupRound();
  }

  void _setupRound() {
    _target = _colourItems[_order[_round % _order.length]];
    final others = _colourItems.where((item) => item != _target).toList()
      ..shuffle(_random);
    _options = [_target, ...others.take(2 + _level)]..shuffle(_random);
    _triedWrong.clear();
    _correctPick = null;
    _locked = false;
    _hintEn = null;
  }

  void _reset() => setState(() {
        _level = 1;
        _startGame();
      });

  void _tap(_ColourItem item) {
    if (_locked || _done) return;
    if (item == _target) {
      _praiseIndex++;
      setState(() {
        _locked = true;
        _correctPick = item;
        _stars++;
        _hintEn = isUrdu
            ? 'شاباش! یہ ${item.nameUr} ہے! ⭐'
            : 'Yes! That is the ${item.nameEn}! ⭐';
      });
      _sendPraise(widget.onPraise, _praiseIndex);
      Future<void>.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          if (_round + 1 >= _roundLimit) {
            _round = 0;
            _level++;
            if (_level > kGameLevels) {
              _level = kGameLevels;
              _done = true;
              _hintEn = _allLevelsLine;
            } else {
              _stars = 0;
              _setupRound();
              _hintEn = _levelUpLine(_level);
            }
          } else {
            _round++;
            _setupRound();
          }
        });
      });
    } else {
      setState(() {
        _triedWrong.add(item);
        _hintEn = isUrdu
            ? 'کوشش اچھی! یہ ${item.nameUr} ہے۔ دوبارہ کوشش کرو!'
            : 'Good try! That is the ${item.nameEn}. Try again!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final character = _characters[_praiseIndex % _characters.length];
    return _GameScaffold(
      titleEn: 'Guess the Colour',
      accent: 'designs',
      level: _level,
      friendId: 'coco',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(
                emoji: character.$3,
                textEn: _hintEn ??
                    (isUrdu
                        ? '${character.$2} پوچھتے ہیں: ${_target.promptUr}'
                        : '${character.$2} asks: ${_target.promptEn}'),
              ),
              // Gentle progress dots — no timer, no score pressure.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _roundLimit; i++)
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
                  isUrdu ? item.nameUr : item.nameEn,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _ink,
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
}

extension on _ShapeKind {
  String get nameUr => switch (this) {
        _ShapeKind.circle => 'دائرے',
        _ShapeKind.square => 'چوکور',
        _ShapeKind.triangle => 'تکون',
        _ShapeKind.star => 'ستارے',
        _ShapeKind.heart => 'دل',
      };

  String get oneUr => switch (this) {
        _ShapeKind.circle => 'دائرہ',
        _ShapeKind.square => 'چوکور',
        _ShapeKind.triangle => 'تکون',
        _ShapeKind.star => 'ستارہ',
        _ShapeKind.heart => 'دل',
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
  int _level = 1;

  /// Level one hides two shapes, level three hides four.
  int get _targetCount => 1 + _level;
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
  }

  void _reset() => setState(() {
        _level = 1;
        _startGame();
      });

  void _tap(int index) {
    if (_done || _found.contains(index)) return;
    if (_cells[index] == _target) {
      _praiseIndex++;
      setState(() {
        _found.add(index);
        _hintEn = isUrdu
            ? 'ایک مل گیا! ${_found.length} / $_targetCount ${_target.nameUr}! ⭐'
            : 'Found one! ${_found.length} of $_targetCount ${_target.nameEn}! ⭐';
        if (_found.length == _targetCount) {
          _level++;
          if (_level > kGameLevels) {
            _level = kGameLevels;
            _done = true;
            _hintEn = _allLevelsLine;
          } else {
            _startGame();
            _hintEn = _levelUpLine(_level);
          }
        }
      });
      _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      final tapped = _cells[index];
      setState(() {
        _hintEn = isUrdu
            ? 'یہ ${tapped.oneUr} ہے۔ ${_target.oneUr} ڈھونڈو! تم کر سکتے ہو!'
            : 'That is a ${tapped.oneEn}. Find a ${_target.oneEn}! You can do it!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _GameScaffold(
      titleEn: 'Shape Hunt',
      accent: 'skills',
      level: _level,
      friendId: 'bobo',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(
                emoji: '🔎',
                textEn: _hintEn ??
                    (isUrdu
                        ? 'یہاں چھپے $_targetCount ${_target.nameUr} ڈھونڈو!'
                        : 'Find $_targetCount ${_target.nameEn} hiding here!'),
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
  int _level = 1;

  /// Three pairs at level one, five at level three.
  int get _pairCount => 2 + _level;
  final Random _random = Random();

  /// Item index for each card position (each item appears twice).
  late List<int> _cards;
  final Set<int> _faceUp = {}; // currently flipped, not yet matched
  final Set<int> _matched = {}; // positions already paired
  bool _locked = false;
  bool _done = false;
  int _praiseIndex = 3;
  String _msgEn = 'Tap a card to flip it. Find the matching pair!';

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
  }

  void _reset() => setState(() {
        _level = 1;
        _startGame();
      });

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
        _msgEn = isUrdu
            ? 'جوڑا مل گیا! ${item.nameUr}! ⭐'
            : 'A match! ${item.nameEn}! ⭐';
        if (_matched.length == _cards.length) {
          _level++;
          if (_level > kGameLevels) {
            _level = kGameLevels;
            _done = true;
            _msgEn = _allLevelsLine;
          } else {
            _startGame();
            _msgEn = _levelUpLine(_level);
          }
        }
      });
      _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      setState(() {
        _locked = true;
        _msgEn = 'Not the same — good remembering! Try again.';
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
      accent: 'games',
      level: _level,
      friendId: 'zimal',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(emoji: '🃏', textEn: _msgEn),
              Text(
                '⭐ $pairsFound / $_pairCount pairs',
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
                                            isUrdu
                                                ? item.nameUr
                                                : item.nameEn,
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
  int _level = 1;
  String _msgEn = 'The butterfly needs its other wing. Draw it!';

  /// How visible the faint guide wing is: full, half, then gone.
  double get _guide => switch (_level) {
        1 => 1,
        2 => 0.45,
        _ => 0,
      };

  void _reset() => setState(() {
        _strokes.clear();
        _level = 1;
        _done = false;
        _msgEn = 'The butterfly needs its other wing. Draw it!';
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
    final drawn = _strokes.where((stroke) => stroke.points.length >= 2).length;
    if (drawn < _level) {
      setState(() {
        _msgEn = isUrdu
            ? 'ایک اور لکیر بناؤ، پہر ہو گیا دباؤ!'
            : 'Draw a little more, then tap Done!';
      });
      return;
    }
    _praiseIndex++;
    if (_level < kGameLevels) {
      setState(() {
        _level++;
        _strokes.clear();
        _msgEn = _levelUpLine(_level);
      });
    } else {
      setState(() => _done = true);
    }
    _sendPraise(widget.onPraise, _praiseIndex);
  }

  @override
  Widget build(BuildContext context) {
    return _GameScaffold(
      titleEn: 'Finish the Picture',
      accent: 'draw',
      level: _level,
      friendId: 'haroon',
      onReplay: _reset,
      child: Stack(
        children: [
          Column(
            children: [
              _MessageCard(emoji: '🦋', textEn: _msgEn),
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
                                    painter: _ButterflyPainter(
                                      _strokes,
                                      guide: _guide,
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
                          label: Text(
                            ui('Clear'),
                            style: const TextStyle(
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
                          label: Text(
                            ui('Done!'),
                            style: const TextStyle(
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
  const _ButterflyPainter(this.strokes, {this.guide = 1});

  final List<_Stroke> strokes;

  /// 1 = clear guide on the wing to copy, 0 = nothing to copy.
  final double guide;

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

    // Faint guide outline for the wing the child will draw. It fades as
    // the levels go up, so older children copy less and invent more.
    if (guide > 0) {
      _wing(
        canvas,
        size,
        left: false,
        spots: false,
        paint: Paint()
          ..color = const Color(0xFFAB47BC).withValues(alpha: 0.22 * guide)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }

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


// ---------------------------------------------------------------------------
// Bubble Pop — tap every bubble of the colour the friend asks for.
// No timer, no losing; a wrong tap only gets a kind hint.
// ---------------------------------------------------------------------------
class _BubblePopGame extends StatefulWidget {
  const _BubblePopGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_BubblePopGame> createState() => _BubblePopGameState();
}

class _BubblePopGameState extends State<_BubblePopGame> {
  /// (colour, English name, Urdu name)
  static const List<(Color, String, String)> _bubbleColours = [
    (Color(0xFFEF5350), 'red', 'لال'),
    (Color(0xFF42A5F5), 'blue', 'نیلا'),
    (Color(0xFFFFCA28), 'yellow', 'پیلا'),
    (Color(0xFF66BB6A), 'green', 'ہرا'),
    (Color(0xFFAB47BC), 'purple', 'جامنی'),
  ];
  int _level = 1;

  /// More bubbles and more to find at each level.
  int get _targetBubbles => 1 + _level;
  int get _bubbleCount => 6 + _level * 3;

  final Random _random = Random();
  late int _targetIndex;
  late List<int> _bubbles;
  final Set<int> _popped = {};
  bool _done = false;
  int _praiseIndex = 4;
  String? _hint;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _targetIndex = _random.nextInt(_bubbleColours.length);
    _bubbles = [
      for (var i = 0; i < _targetBubbles; i++) _targetIndex,
      for (var i = _targetBubbles; i < _bubbleCount; i++)
        (_targetIndex + 1 + _random.nextInt(_bubbleColours.length - 1)) %
            _bubbleColours.length,
    ]..shuffle(_random);
    _popped.clear();
    _done = false;
    _hint = null;
  }

  /// Play Again replays the level just finished. Levels are earned, never
  /// taken away, so replaying does not send the child back to the start.
  void _reset() => setState(_start);

  void _tap(int index) {
    if (_done || _popped.contains(index)) return;
    if (_bubbles[index] == _targetIndex) {
      _praiseIndex++;
      setState(() {
        _popped.add(index);
        final target = _bubbleColours[_targetIndex];
        final left = _bubbles.where((c) => c == _targetIndex).length -
            _popped.where((i) => _bubbles[i] == _targetIndex).length;
        _hint = isUrdu
            ? 'شاباش! ${target.$3} بلبل مل گیا ⭐'
            : 'Found one ${target.$2} bubble! Keep going ⭐';
        if (left == 0) {
          _level++;
          if (_level > kGameLevels) {
            _level = kGameLevels;
            _done = true;
            _hint = isUrdu
                ? 'سب بلبل مل گئے! بہت خوب 🎉'
                : 'You popped them all! Well done 🎉';
          } else {
            _start();
            _hint = _levelUpLine(_level);
          }
        }
      });
      _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      final target = _bubbleColours[_targetIndex];
      setState(() {
        _hint = isUrdu
            ? 'یہ نہیں۔ ${target.$3} رنگ والا بلبل ڈھونڈو!'
            : 'Not this one. Look for a ${target.$2} bubble!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = _bubbleColours[_targetIndex];
    return _GameScaffold(
      titleEn: 'Bubble Pop',
      accent: 'stories',
      level: _level,
      friendId: 'coco',
      onReplay: _reset,
      celebration: _done
          ? _Celebration(praiseIndex: _praiseIndex, onReplay: _reset)
          : null,
      child: Column(
        children: [
          _MessageCard(
            emoji: '🫧',
            textEn: _done
                ? 'All bubbles popped! 🎉'
                : (_hint ??
                    (isUrdu
                        ? 'تمام ${target.$3} بلبل پر ہاتھ لگاؤ!'
                        : 'Pop every ${target.$2} bubble!')),
          ),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              children: [
                for (var i = 0; i < _bubbles.length; i++)
                  GestureDetector(
                    onTap: () => _tap(i),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _popped.contains(i) ? 0.18 : 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _bubbleColours[_bubbles[i]].$1,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: _popped.contains(i)
                            ? const Text('⭐', style: TextStyle(fontSize: 24))
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Odd One Out — three pictures are the same, one is different.
// ---------------------------------------------------------------------------
class _OddOneOutGame extends StatefulWidget {
  const _OddOneOutGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_OddOneOutGame> createState() => _OddOneOutGameState();
}

class _OddOneOutGameState extends State<_OddOneOutGame> {
  static const List<String> _pictures = [
    '🍎', '🍌', '🍇', '🍓', '🚗', '🐟', '🌞', '⭐', '🦋', '🌸', '🐸', '🎈',
  ];
  int _level = 1;
  int get _roundLimit => 2 + _level;

  final Random _random = Random();
  late String _common;
  late String _odd;
  late int _oddIndex;
  int _round = 0;
  bool _done = false;
  int _praiseIndex = 1;
  String? _hint;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _nextRound() {
    final pool = [..._pictures]..shuffle(_random);
    _common = pool.first;
    _odd = pool[1];
    _oddIndex = _random.nextInt(4);
  }

  void _start() {
    _nextRound();
    _round = 0;
    _done = false;
    _hint = null;
  }

  /// Play Again replays the level just finished. Levels are earned, never
  /// taken away, so replaying does not send the child back to the start.
  void _reset() => setState(_start);

  void _tap(int index) {
    if (_done) return;
    if (index == _oddIndex) {
      _praiseIndex++;
      setState(() {
        _round++;
        if (_round >= _roundLimit) {
          _round = 0;
          _level++;
          if (_level > kGameLevels) {
            _done = true;
            _hint = _allLevelsLine;
            _sendPraise(widget.onPraise, _praiseIndex);
          } else {
            _nextRound();
            _hint = _levelUpLine(_level);
          }
        } else {
          _nextRound();
          _hint = isUrdu
              ? 'صحیح! اب ${_round + 1} / $_roundLimit'
              : 'Correct! Now ${_round + 1} of $_roundLimit';
        }
      });
      _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      setState(() {
        _hint = isUrdu
            ? 'غور سے دیکھو۔ تین ایک جیسے ہیں، ایک مختلف!'
            : 'Look carefully. Three are the same, one is different!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _GameScaffold(
      titleEn: 'Odd One Out',
      accent: 'gallery',
      level: _level,
      friendId: 'noor',
      onReplay: _reset,
      celebration: _done
          ? _Celebration(praiseIndex: _praiseIndex, onReplay: _reset)
          : null,
      child: Column(
        children: [
          _MessageCard(
            emoji: '👀',
            textEn: _done
                ? 'All ${_roundLimit} rounds done! 🎉'
                : (_hint ??
                    (isUrdu
                        ? 'جو تصویر مختلف ہے اُس پر ہاتھ لگاؤ!'
                        : 'Find the picture that is different!')),
          ),
          Expanded(
            child: Center(
              child: Wrap(
                spacing: 14,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++)
                    GestureDetector(
                      onTap: () => _tap(i),
                      child: Container(
                        width: 118,
                        height: 118,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: const Color(0xFFFFCCBC), width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          i == _oddIndex ? _odd : _common,
                          style: const TextStyle(fontSize: 50),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Count and Tap — count the pictures, then tap that number.
// ---------------------------------------------------------------------------
class _CountTapGame extends StatefulWidget {
  const _CountTapGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_CountTapGame> createState() => _CountTapGameState();
}

class _CountTapGameState extends State<_CountTapGame> {
  /// (emoji, English plural, اردو plural)
  static const List<(String, String, String)> _pictures = [
    ('🍎', 'apples', 'سیب'),
    ('🍌', 'bananas', 'کیلے'),
    ('🎈', 'balloons', 'غبارے'),
    ('⭐', 'stars', 'ستارے'),
    ('🐟', 'fish', 'مچھلیاں'),
    ('🌸', 'flowers', 'پھول'),
    ('🚗', 'cars', 'گاڑیاں'),
    ('🦋', 'butterflies', 'تتلیاں'),
  ];
  int _level = 1;
  int get _roundLimit => 2 + _level;

  final Random _random = Random();
  late (String, String, String) _picture;
  late int _count;
  late List<int> _choices;
  int _round = 0;
  bool _done = false;
  int _praiseIndex = 2;
  String? _hint;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _nextRound() {
    _picture = _pictures[_random.nextInt(_pictures.length)];
    _count = 1 + _random.nextInt(2 + _level);
    final options = <int>{_count};
    while (options.length < 3) {
      options.add(1 + _random.nextInt(5));
    }
    _choices = options.toList()..shuffle(_random);
  }

  void _start() {
    _nextRound();
    _round = 0;
    _done = false;
    _hint = null;
  }

  /// Play Again replays the level just finished. Levels are earned, never
  /// taken away, so replaying does not send the child back to the start.
  void _reset() => setState(_start);

  void _tap(int value) {
    if (_done) return;
    if (value == _count) {
      _praiseIndex++;
      setState(() {
        _round++;
        if (_round >= _roundLimit) {
          _round = 0;
          _level++;
          if (_level > kGameLevels) {
            _done = true;
            _hint = _allLevelsLine;
            _sendPraise(widget.onPraise, _praiseIndex);
          } else {
            _nextRound();
            _hint = _levelUpLine(_level);
          }
        } else {
          _nextRound();
          _hint = isUrdu
              ? 'صحیح! اب ${_round + 1} / $_roundLimit'
              : 'Correct! Now ${_round + 1} of $_roundLimit';
        }
      });
      _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      setState(() {
        _hint = isUrdu
            ? 'دوبارہ گنو، آہستہ آہستہ۔ تم کر سکتے ہو!'
            : 'Count again, slowly. You can do it!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _GameScaffold(
      titleEn: 'Count and Tap',
      accent: 'learn',
      level: _level,
      friendId: 'bobo',
      onReplay: _reset,
      celebration: _done
          ? _Celebration(praiseIndex: _praiseIndex, onReplay: _reset)
          : null,
      child: Column(
        children: [
          _MessageCard(
            emoji: '🔢',
            textEn: _done
                ? 'All ${_roundLimit} rounds counted! 🎉'
                : (_hint ??
                    (isUrdu
                        ? 'کتنے ${_picture.$3} ہیں؟ نمبر دباؤ!'
                        : 'How many ${_picture.$2}? Tap the number!')),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < _count; i++)
                      Container(
                        width: 74,
                        height: 74,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFFFFE0B2), width: 3),
                        ),
                        child: Text(_picture.$1,
                            style: const TextStyle(fontSize: 40)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final value in _choices)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: GestureDetector(
                      onTap: () => _tap(value),
                      child: Container(
                        width: 84,
                        height: 84,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF7FD8A2), Color(0xFF34A66E)],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: K3D.depth(blur: 12, y: 6),
                        ),
                        child: Text(
                          '$value',
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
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
    );
  }
}

// ---------------------------------------------------------------------------
// First Letter — which picture starts with the letter the friend says?
// ---------------------------------------------------------------------------
class _WordItem {
  const _WordItem(this.emoji, this.wordEn, this.wordUr, this.letter);
  final String emoji;
  final String wordEn;
  final String wordUr;
  final String letter;
}

class _FirstLetterGame extends StatefulWidget {
  const _FirstLetterGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_FirstLetterGame> createState() => _FirstLetterGameState();
}

class _FirstLetterGameState extends State<_FirstLetterGame> {
  /// One word per letter, so a round always has an unambiguous answer.
  static const List<_WordItem> _words = [
    _WordItem('🍎', 'Apple', 'سیب', 'A'),
    _WordItem('⚽', 'Ball', 'گیند', 'B'),
    _WordItem('🐱', 'Cat', 'بلی', 'C'),
    _WordItem('🐶', 'Dog', 'کتا', 'D'),
    _WordItem('🥚', 'Egg', 'انڈا', 'E'),
    _WordItem('🐟', 'Fish', 'مچھلی', 'F'),
    _WordItem('🍇', 'Grapes', 'انگور', 'G'),
    _WordItem('🏠', 'House', 'گھر', 'H'),
    _WordItem('🌙', 'Moon', 'چاند', 'M'),
    _WordItem('🐰', 'Rabbit', 'خرگوش', 'R'),
    _WordItem('🌞', 'Sun', 'سورج', 'S'),
    _WordItem('🌳', 'Tree', 'درخت', 'T'),
  ];
  int _level = 1;
  int get _roundLimit => 2 + _level;

  final Random _random = Random();
  late _WordItem _target;
  late List<_WordItem> _choices;
  int _round = 0;
  bool _done = false;
  int _praiseIndex = 3;
  String? _hint;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _nextRound() {
    final pool = [..._words]..shuffle(_random);
    _target = pool.first;
    // Two more pictures with different starting letters.
    final others = pool
        .skip(1)
        .where((w) => w.letter != _target.letter)
        .take(1 + _level)
        .toList();
    _choices = [_target, ...others]..shuffle(_random);
  }

  void _start() {
    _nextRound();
    _round = 0;
    _done = false;
    _hint = null;
  }

  /// Play Again replays the level just finished. Levels are earned, never
  /// taken away, so replaying does not send the child back to the start.
  void _reset() => setState(_start);

  void _tap(_WordItem item) {
    if (_done) return;
    if (item.letter == _target.letter) {
      _praiseIndex++;
      setState(() {
        _round++;
        if (_round >= _roundLimit) {
          _round = 0;
          _level++;
          if (_level > kGameLevels) {
            _done = true;
            _hint = _allLevelsLine;
            _sendPraise(widget.onPraise, _praiseIndex);
          } else {
            _nextRound();
            _hint = _levelUpLine(_level);
          }
        } else {
          _nextRound();
          _hint = isUrdu
              ? 'شاباش! اب ${_round + 1} / $_roundLimit'
              : 'Well done! Now ${_round + 1} of $_roundLimit';
        }
      });
      _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      setState(() {
        _hint = isUrdu
            ? 'یہ ${item.wordUr} ہے۔ ${_target.letter} سے شروع ہونے والی چیز ڈھونڈو!'
            : 'That is ${item.wordEn}. Look for one that starts with '
                '${_target.letter}!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _GameScaffold(
      titleEn: 'First Letter',
      accent: 'draw',
      level: _level,
      friendId: 'coco',
      onReplay: _reset,
      celebration: _done
          ? _Celebration(praiseIndex: _praiseIndex, onReplay: _reset)
          : null,
      child: Column(
        children: [
          _MessageCard(
            emoji: '🔤',
            textEn: _done
                ? 'All ${_roundLimit} rounds done! 🎉'
                : (_hint ??
                    (isUrdu
                        ? 'کون سی چیز ’${_target.letter}‘ سے شروع ہوتی ہے؟'
                        : 'Which one starts with "${_target.letter}"?')),
          ),
          Expanded(
            child: Center(
              child: Wrap(
                spacing: 14,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  for (final item in _choices)
                    GestureDetector(
                      onTap: () => _tap(item),
                      child: Container(
                        width: 132,
                        height: 132,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                              color: const Color(0xFFFFE0B2), width: 3),
                          boxShadow: K3D.depth(blur: 12, y: 6),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(item.emoji,
                                style: const TextStyle(fontSize: 52)),
                            const SizedBox(height: 4),
                            Text(
                              isUrdu ? item.wordUr : item.wordEn,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pattern Path — what comes next in the pattern?
// ---------------------------------------------------------------------------
class _PatternPathGame extends StatefulWidget {
  const _PatternPathGame({this.onPraise});
  final PraiseCallback? onPraise;

  @override
  State<_PatternPathGame> createState() => _PatternPathGameState();
}

class _PatternPathGameState extends State<_PatternPathGame> {
  static const List<String> _pool = [
    '🔴', '🔵', '🟡', '🟢', '🟣', '⭐', '🌸', '🍀',
  ];
  int _level = 1;
  int get _roundLimit => 2 + _level;

  final Random _random = Random();
  late List<String> _shown;
  late String _answer;
  late List<String> _choices;
  int _round = 0;
  bool _done = false;
  int _praiseIndex = 4;
  String? _hint;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _nextRound() {
    final shuffled = [..._pool]..shuffle(_random);
    // Pattern length 2, 3 or 4, repeated at least three times.
    final unitLength = 1 + _level;
    final unit = shuffled.take(unitLength).toList();
    final sequence = [
      for (var i = 0; i < 7; i++) unit[i % unitLength],
    ];
    _answer = sequence.last;
    _shown = sequence.sublist(0, sequence.length - 1);
    final options = <String>{_answer};
    for (final emoji in shuffled) {
      if (options.length >= 3) break;
      options.add(emoji);
    }
    _choices = options.toList()..shuffle(_random);
  }

  void _start() {
    _nextRound();
    _round = 0;
    _done = false;
    _hint = null;
  }

  /// Play Again replays the level just finished. Levels are earned, never
  /// taken away, so replaying does not send the child back to the start.
  void _reset() => setState(_start);

  void _tap(String emoji) {
    if (_done) return;
    if (emoji == _answer) {
      _praiseIndex++;
      setState(() {
        _round++;
        if (_round >= _roundLimit) {
          _round = 0;
          _level++;
          if (_level > kGameLevels) {
            _done = true;
            _hint = _allLevelsLine;
            _sendPraise(widget.onPraise, _praiseIndex);
          } else {
            _nextRound();
            _hint = _levelUpLine(_level);
          }
        } else {
          _nextRound();
          _hint = isUrdu
              ? 'صحیح! اب ${_round + 1} / $_roundLimit'
              : 'Correct! Now ${_round + 1} of $_roundLimit';
        }
      });
      _sendPraise(widget.onPraise, _praiseIndex);
    } else {
      setState(() {
        _hint =
            isUrdu ? 'نمونہ دوبارہ دیکھو۔ یہ بار بار آتا ہے!' : 'Look at the pattern again. It repeats!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _GameScaffold(
      titleEn: 'Pattern Path',
      accent: 'designs',
      level: _level,
      friendId: 'zimal',
      onReplay: _reset,
      celebration: _done
          ? _Celebration(praiseIndex: _praiseIndex, onReplay: _reset)
          : null,
      child: Column(
        children: [
          _MessageCard(
            emoji: '🧩',
            textEn: _done
                ? 'All ${_roundLimit} patterns done! 🎉'
                : (_hint ??
                    (isUrdu ? 'آگے کیا آئے گا؟' : 'What comes next?')),
          ),
          Expanded(
            child: Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final emoji in _shown)
                    Container(
                      width: 66,
                      height: 66,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: const Color(0xFFE1D5F7), width: 3),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 34)),
                    ),
                  Container(
                    width: 66,
                    height: 66,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3DC),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: K3D.mango, width: 3),
                    ),
                    child: const Text('❓',
                        style: TextStyle(fontSize: 30)),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final emoji in _choices)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: GestureDetector(
                      onTap: () => _tap(emoji),
                      child: Container(
                        width: 84,
                        height: 84,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: K3D.depth(blur: 12, y: 6),
                        ),
                        child:
                            Text(emoji, style: const TextStyle(fontSize: 44)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
