import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'badges.dart';
import 'badges_screen.dart';
import 'avatar_animation.dart';
import 'characters.dart';
import 'daily.dart';
import 'designs_screen.dart';
import 'islands.dart';
import 'world_map_screen.dart';
import 'l10n.dart';
import 'profile.dart';
import 'theme3d.dart';
import 'design/responsive.dart';

/// Home: the child's name, all five animated friends, today's adventure
/// step, the star count and the big 3D menu into every activity.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpen});

  /// Opens a section by id: draw, designs, games, stories, skills,
  /// learn, gallery, colour.
  final void Function(String section) onOpen;

  @override
  Widget build(BuildContext context) {
    final profile = PlayerStore.instance.profile;
    final childName = profile.name.trim();
    return AnimatedBuilder(
      animation: PlayerStore.instance,
      builder: (context, _) {
        final size = MediaQuery.sizeOf(context);
        return ListView(
          // Bottom padding clears the floating nav bar instead of a fixed
          // 120 dp, which ate a third of a 360 dp-tall landscape frame.
          padding: insetsForSize(size,
              top: 10, bottom: navBarHeightForSize(size) + Space.s6),
          children: [
            DepthCard(
              colors: const [Color(0xFFFFF1DC), Color(0xFFFFE2C4)],
              child: Row(
                children: [
                  const Icon3D(emoji: '🌟', size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          childName.isEmpty
                              ? t('home.hello')
                              : '${t('home.hello')}, $childName!',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: K3D.ink),
                        ),
                        const SizedBox(height: 2),
                        Text(t('home.tapFriend'),
                            style: const TextStyle(
                                fontSize: 14, color: K3D.inkSoft)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _FriendsRow(),
            const SizedBox(height: 10),
            const _SpeechBubble(),
            const SizedBox(height: 16),
            _DailyCard(onOpen: onOpen),
            const SizedBox(height: 16),
            _AdventureCard(onOpen: onOpen),
            const SizedBox(height: 16),
            const _WorldMapCard(),
            const SizedBox(height: 16),
            GridView(
              gridDelegate: appGridDelegate(context,
                  maxCard: 200, aspect: 1.08, gutter: Space.s3),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _MenuTile(
                    section: 'draw',
                    emoji: '🎨',
                    titleKey: 'menu.draw',
                    subKey: 'menu.drawSub',
                    onOpen: onOpen),
                _MenuTile(
                    section: 'colour',
                    emoji: '🖌️',
                    titleKey: 'menu.colour',
                    subKey: 'menu.colourSub',
                    onOpen: onOpen),
                _MenuTile(
                    section: 'designs',
                    emoji: '🖼️',
                    titleKey: 'menu.designs',
                    subKey: 'menu.designsSub',
                    onOpen: onOpen),
                _MenuTile(
                    section: 'stories',
                    emoji: '📖',
                    titleKey: 'menu.stories',
                    subKey: 'menu.storiesSub',
                    onOpen: onOpen),
                _MenuTile(
                    section: 'games',
                    emoji: '🎮',
                    titleKey: 'menu.games',
                    subKey: 'menu.gamesSub',
                    onOpen: onOpen),
                _MenuTile(
                    section: 'skills',
                    emoji: '⭐',
                    titleKey: 'menu.skills',
                    subKey: 'menu.skillsSub',
                    onOpen: onOpen),
                _MenuTile(
                    section: 'learn',
                    emoji: '🔤',
                    titleKey: 'menu.learn',
                    subKey: 'menu.learnSub',
                    onOpen: onOpen),
                _MenuTile(
                    section: 'gallery',
                    emoji: '💾',
                    titleKey: 'menu.gallery',
                    subKey: 'menu.gallerySub',
                    onOpen: onOpen),
              ],
            ),
            const SizedBox(height: 14),
            AnimatedBuilder(
              animation: ProgressStore.instance,
              builder: (context, _) => DepthCard(
                child: Row(
                  children: [
                    const Icon3D(emoji: '⭐', size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${t('home.stars')}: ${num3(ProgressStore.instance.totalStars)}',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: K3D.ink),
                          ),
                          Text(t('home.starsSub'),
                              style: const TextStyle(
                                  fontSize: 14, color: K3D.inkSoft)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            _BadgeStrip(),
          ],
        );
      },
    );
  }
}

/// The five friends, big and tappable, with lip-sync while talking.
class _FriendsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: AudioService.instance.speakingCharacter,
      builder: (context, speaking, _) {
        return SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            itemCount: kCharacters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, i) {
              final character = kCharacters[i];
              final isSpeaking = speaking == character.id;
              return GestureDetector(
                onTap: () => AudioService.instance.say(character.id, 'home'),
                child: SizedBox(
                  width: 78,
                  child: Column(
                    children: [
                      AnimatedAvatar(
                        assetPath: character.imageAsset,
                        size: 78,
                        speaking: isSpeaking,
                        mood: isSpeaking ? AvatarMood.talk : AvatarMood.idle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        character.name(isUrdu),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: K3D.ink),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AudioService.instance.lastLine,
      builder: (context, line, _) {
        if (line == null) return const SizedBox.shrink();
        final character = characterById(line.character);
        return DepthCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          colors: const [Colors.white, Color(0xFFFFF7EC)],
          child: Row(
            children: [
              Text(character.name(isUrdu),
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, color: Color(0xFFF2734F))),
              const SizedBox(width: 8),
              Expanded(
                child: Text(line.en,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: K3D.ink)),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Today's unlocked adventure step + progress along the path.
class _AdventureCard extends StatelessWidget {
  const _AdventureCard({required this.onOpen});
  final void Function(String section) onOpen;

  @override
  Widget build(BuildContext context) {
    final store = PlayerStore.instance;
    final next = store.nextStep;
    return DepthCard(
      colors: const [Color(0xFFEAF7FF), Color(0xFFDDEEFF)],
      onTap: next == null ? null : () => onOpen(next.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(next?.emoji ?? '🏆', style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('home.today'),
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: K3D.inkSoft)),
                    Text(
                      next == null
                          ? (isUrdu ? 'سب مہمیں مکمل!' : 'All adventures done!')
                          : next.title(isUrdu),
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: K3D.ink),
                    ),
                  ],
                ),
              ),
              if (next != null)
                const Icon(Icons.play_circle_fill_rounded,
                    color: Color(0xFF3E8ED0), size: 34),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: store.pathProgress,
              minHeight: 10,
              backgroundColor: Colors.white,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF64B5F6)),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${num3(store.finishedSteps)} / ${num3(store.totalSteps)}',
            style: const TextStyle(fontSize: 13, color: K3D.inkSoft),
          ),
        ],
      ),
    );
  }
}

/// The door to the seven islands. It is never locked and never gated behind a
/// step: a child who wants a different world can always see what is waiting.
class _WorldMapCard extends StatelessWidget {
  const _WorldMapCard();

  @override
  Widget build(BuildContext context) {
    final progress = ProgressStore.instance;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final open = openIslandCount(progress);
        return DepthCard(
          colors: const [Color(0xFFF3FFF4), Color(0xFFE6FBEC)],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WorldMapScreen()),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 54,
                height: 54,
                child: Stack(
                  children: [
                    for (var i = 0; i < kIslands.length; i++)
                      Positioned(
                        left: (kIslands[i].spot.dx - 0.18) * 54,
                        top: (kIslands[i].spot.dy - 0.18) * 54,
                        child: Container(
                          width: 13,
                          height: 13,
                          decoration: BoxDecoration(
                            color: islandUnlocked(i, progress)
                                ? kIslands[i].accent
                                : const Color(0xFFD8D2C8),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('home.map'),
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: K3D.ink)),
                    Text(t('home.mapSub'),
                        style: const TextStyle(
                            fontSize: 12.5, color: K3D.inkSoft)),
                    const SizedBox(height: 4),
                    Text(
                      tIn('map.openIslands',
                          {'a': open, 'b': kIslands.length}),
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF3E8E5A)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.explore_rounded,
                  color: Color(0xFF3E8E5A), size: 30),
            ],
          ),
        );
      },
    );
  }
}

/// One big 3D menu tile. Locked tiles show a padlock and a soft hint.
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.section,
    required this.emoji,
    required this.titleKey,
    required this.subKey,
    required this.onOpen,
  });

  final String section;
  final String emoji;
  final String titleKey;
  final String subKey;
  final void Function(String section) onOpen;

  @override
  Widget build(BuildContext context) {
    final locked = !PlayerStore.instance.isUnlocked(section);
    final colors = K3D.colorsFor(section);
    return DepthCard(
      locked: locked,
      onTap: () => onOpen(section),
      padding: const EdgeInsets.all(12),
      colors: [
        Color.lerp(Colors.white, colors.first, 0.10)!,
        Color.lerp(Colors.white, colors.last, 0.18)!,
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon3D(
                emoji: locked ? '🔒' : emoji,
                size: 46,
                colors: [colors.first, colors.last],
              ),
              const Spacer(),
              if (!locked)
                const Icon(Icons.chevron_right_rounded, color: K3D.inkSoft),
            ],
          ),
          const Spacer(),
          Text(t(titleKey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w900, color: K3D.ink)),
          const SizedBox(height: 2),
          Text(
            locked ? t('home.lockedHint') : t(subKey),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, color: K3D.inkSoft),
          ),
        ],
      ),
    );
  }
}

/// The friend header used at the top of every activity screen.

/// "Today's job" — one small activity, chosen by the date, straight from
/// the home screen. Offline, no timer, no penalty for missing a day.
class _DailyCard extends StatelessWidget {
  const _DailyCard({required this.onOpen});

  final void Function(String section) onOpen;

  void _open(BuildContext context, DailyTask task) {
    // Opening the job is not finishing it: the streak is only kept when the
    // activity itself is completed (ProgressStore.completeDailyForEvent).
    final page = task.page;
    if (page != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PageColouringScreen(page: page),
        ),
      );
      return;
    }
    onOpen(task.section);
  }

  @override
  Widget build(BuildContext context) {
    final task = todaysTask;
    return AnimatedBuilder(
      animation: ProgressStore.instance,
      builder: (context, _) {
        final done = ProgressStore.instance.dailyDoneToday;
        final streak = ProgressStore.instance.dailyStreak;
        return DepthCard(
          colors: done
              ? const [Color(0xFFEAFBF0), Color(0xFFD7F3E3)]
              : const [Color(0xFFFFF7E2), Color(0xFFFFE9C2)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(task.emoji, style: const TextStyle(fontSize: 34)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUrdu ? 'آج کا کام' : "Today's job",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: K3D.inkSoft,
                          ),
                        ),
                        Text(
                          task.title(isUrdu),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: K3D.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (streak > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '🔥 ${num3(streak)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: K3D.ink,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                task.hint(isUrdu),
                style: const TextStyle(fontSize: 13.5, color: K3D.inkSoft),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 54,
                child: Button3D(
                  label: done
                      ? (isUrdu ? 'آج ہو گیا! ✓' : 'Done today! ✓')
                      : (isUrdu ? 'شروع کرو' : "Let's do it"),
                  icon: done ? Icons.check_rounded : Icons.play_arrow_rounded,
                  colors: done
                      ? const [K3D.mint, Color(0xFF3FAE72)]
                      : const [K3D.mango, Color(0xFFF09A2E)],
                  onPressed: () => _open(context, task),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}


/// A small shelf of the newest reward badges, with a tap into the full
/// shelf. Locked badges show gentle progress, never a red cross.
class _BadgeStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProgressStore.instance,
      builder: (context, _) {
        final earned = kBadges.where(badgeUnlocked).toList();
        final next = badgesInProgress();
        final showcase = [
          ...earned.reversed.take(4),
          ...next.take(2),
        ];
        return GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const BadgeShelfScreen()),
          ),
          child: DepthCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon3D(emoji: '🏆', size: 42),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isUrdu
                            ? 'انعام: ${num3(earned.length)} / ${num3(kBadges.length)}'
                            : 'Rewards: ${earned.length} of ${kBadges.length}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: K3D.ink,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: K3D.inkSoft,
                      size: 26,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final badge in showcase)
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: badgeUnlocked(badge)
                                ? K3D.mint
                                : K3D.creamDeep,
                            width: 2.5,
                          ),
                        ),
                        child: Opacity(
                          opacity: badgeUnlocked(badge) ? 1 : 0.4,
                          child: Text(badge.emoji,
                              style: const TextStyle(fontSize: 22)),
                        ),
                      ),
                    if (showcase.isEmpty)
                      Text(
                        isUrdu
                            ? 'پہلا انعام جیتنے کے لیے ایک قدم مکمل کرو!'
                            : 'Finish one step to win your first badge!',
                        style: const TextStyle(
                            fontSize: 13, color: K3D.inkSoft),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CharacterHeader extends StatelessWidget {
  const CharacterHeader({
    super.key,
    required this.characterId,
    this.feature = 'home',
  });

  final String characterId;

  /// Which feature's approved lines this friend speaks on tap
  /// (draw, colour, fill, games, stories, skills, learn, home…).
  final String feature;

  @override
  Widget build(BuildContext context) {
    final character = characterById(characterId);
    return ValueListenableBuilder<String?>(
      valueListenable: AudioService.instance.speakingCharacter,
      builder: (context, speaking, _) {
        return ValueListenableBuilder(
          valueListenable: AudioService.instance.lastLine,
          builder: (context, line, _) {
            final showLine = line != null && line.character == characterId;
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => AudioService.instance.say(characterId, feature),
                    child: AnimatedAvatar(
                      assetPath: character.imageAsset,
                      size: 62,
                      mood: speaking == characterId
                          ? AvatarMood.talk
                          : AvatarMood.idle,
                      speaking: speaking == characterId,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Colors.white, Color(0xFFFFF3E3)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFFFFCCBC), width: 2),
                        boxShadow: K3D.depth(blur: 8, y: 4),
                      ),
                      child: Text(
                        showLine
                            ? line.en
                            : character.catchphrase(isUrdu),
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: K3D.ink),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
