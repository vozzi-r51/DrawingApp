import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'badges.dart';
import 'badges_screen.dart';
import 'avatar_animation.dart';
import 'characters.dart';
import 'daily.dart';
import 'designs_screen.dart';
import 'island_screen.dart';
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
            _TodayCard(onOpen: onOpen),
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
                const _IslandsTile(),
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
/// The one journey card on home.
///
/// This used to be two cards — "Today's adventure" with the 12-step path, and
/// "Explore the islands" with the seven-world map — which meant a child met two
/// progress bars and two vocabularies for the same app. There is now one card:
/// the next thing to do, the world it belongs to, and that world's progress. When
/// a step's world is still locked (stories before Storybook Land opens) or the
/// step belongs to no island at all (drawing, the gallery), the card falls back
/// to opening the activity itself, exactly as before.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.onOpen});

  /// Opens a bottom-nav section — the fallback when no island owns this step.
  final void Function(String section) onOpen;

  @override
  Widget build(BuildContext context) {
    final store = PlayerStore.instance;
    final progress = ProgressStore.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([store, progress]),
      builder: (context, _) {
        final next = store.nextStep;
        final island = next == null ? null : islandForSection(next.section);
        // Non-null only when this step really is inside a world the child can
        // already enter. Every use below is nullable-safe: no `!`, no guess.
        final openIsland = island != null &&
                islandUnlocked(kIslands.indexOf(island), progress)
            ? island
            : null;
        final world = openIsland == null ? null : openIsland.name(isUrdu);

        void open() {
          if (next == null) return;
          final target = openIsland;
          if (target == null) {
            onOpen(next.section);
          } else {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => IslandScreen(island: target)),
            );
          }
        }

        return DepthCard(
          colors: const [Color(0xFFEAF7FF), Color(0xFFDDEEFF)],
          onTap: next == null ? null : open,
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
                              ? t('home.allDone')
                              : next.title(isUrdu),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: K3D.ink),
                        ),
                        if (world != null)
                          Text(
                            tIn('home.inWorld', {'island': world}),
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: openIsland?.accent ?? K3D.inkSoft),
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
              // One bar. When the step lives in a world it is that world's
              // progress; otherwise it is the old path progress, because the
              // step really is one of those twelve.
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: openIsland == null
                      ? store.pathProgress
                      : openIsland.doneCount(progress) / openIsland.length,
                  minHeight: 10,
                  backgroundColor: Colors.white,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      openIsland?.accent ?? const Color(0xFF64B5F6)),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                openIsland == null
                    ? '${num3(store.finishedSteps)} / ${num3(store.totalSteps)}'
                    : tIn('island.progress', {
                        'a': openIsland.doneCount(progress),
                        'b': openIsland.length,
                      }),
                style: const TextStyle(fontSize: 13, color: K3D.inkSoft),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The way into the map now that it is no longer a card of its own.
class _IslandsTile extends StatelessWidget {
  const _IslandsTile();

  @override
  Widget build(BuildContext context) {
    final progress = ProgressStore.instance;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final open = openIslandCount(progress);
        return _MenuTile(
          section: 'islands',
          emoji: '🗺️',
          titleKey: 'menu.islands',
          subKey: 'menu.islandsSub',
          subText: tIn('map.openIslands', {'a': open, 'b': kIslands.length}),
          onOpen: (_) => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WorldMapScreen()),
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
    this.subText,
  });

  final String section;
  final String emoji;
  final String titleKey;
  final String subKey;

  /// A subtitle computed at build time (islands open, for instance). When set
  /// it wins over the static [subKey].
  final String? subText;
  final void Function(String section) onOpen;

  @override
  Widget build(BuildContext context) {
    // The map is not an activity: a child can always look at the world, even
    // before anything is unlocked (the doors inside stay as they are).
    final locked =
        section != 'islands' && !PlayerStore.instance.isUnlocked(section);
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
            locked ? t('home.lockedHint') : (subText ?? t(subKey)),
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
