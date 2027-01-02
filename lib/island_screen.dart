import 'package:flutter/material.dart';

import 'app_state.dart';
import 'art_library.dart';
import 'characters.dart';
import 'designs_screen.dart';
import 'drawing_canvas.dart';
import 'games.dart';
import 'islands.dart';
import 'l10n.dart';
import 'skills_data.dart';
import 'skills_screen.dart';
import 'stories_data.dart';
import 'stories_screen.dart';
import 'theme3d.dart';
import 'vector/vector_library_screen.dart';
import 'island_art.dart';

/// One island: its path, its doors, and the way to everything inside it.
///
/// Nothing inside an open island is locked (bible §9.3): the path is a gentle
/// order, not a gate. A child who wants the fifth step first can take it — the
/// "next" mark only says where the story goes, never where the child may go.
class IslandScreen extends StatelessWidget {
  const IslandScreen({super.key, required this.island});

  final Island island;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressStore.instance;
    final urdu = isUrdu;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final done = island.doneCount(progress);
        final next = island.nextNode(progress);
        Character? guide;
        for (final character in kCharacters) {
          if (character.id == island.guide) guide = character;
        }
        return Scaffold(
          backgroundColor: K3D.cream,
          appBar: AppBar(
            backgroundColor: K3D.cream,
            elevation: 0,
            foregroundColor: K3D.ink,
            title: Text(
              island.name(urdu),
              style: const TextStyle(
                  fontWeight: FontWeight.w900, color: K3D.ink),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                _Header(
                  island: island,
                  done: done,
                  guideName: guide?.name(urdu) ?? t('island.everyFriend'),
                  guideRole: guide?.role(urdu) ?? '',
                ),
                if (next != null) ...[
                  const SizedBox(height: 14),
                  _NextCard(island: island, node: next),
                ],
                const SizedBox(height: 18),
                _SectionTitle(text: t('island.path')),
                const SizedBox(height: 8),
                for (var i = 0; i < island.path.length; i++)
                  _NodeTile(
                    island: island,
                    node: island.path[i],
                    number: i + 1,
                    done: island.path[i].isDone(progress),
                    isNext: identical(island.path[i], next),
                  ),
                const SizedBox(height: 18),
                _SectionTitle(text: t('island.more')),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final door in island.doors)
                      _DoorTile(island: island, node: door),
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

class _Header extends StatelessWidget {
  const _Header({
    required this.island,
    required this.done,
    required this.guideName,
    required this.guideRole,
  });

  final Island island;
  final int done;
  final String guideName;
  final String guideRole;

  @override
  Widget build(BuildContext context) {
    final urdu = isUrdu;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: island.accent.withValues(alpha: 0.35), width: 1.6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            height: 92,
            child: CustomPaint(
              painter: IslandLandmarkPainter(
                landmark: island.landmark,
                accent: island.accent,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  island.name(urdu),
                  style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: K3D.ink),
                ),
                Text(
                  island.tagline(urdu),
                  style: const TextStyle(fontSize: 13, color: K3D.inkSoft),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person_rounded,
                        size: 15, color: K3D.inkSoft),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        guideRole.isEmpty
                            ? guideName
                            : '$guideName · $guideRole',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: K3D.inkSoft),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: island.length == 0 ? 0 : done / island.length,
                    minHeight: 9,
                    backgroundColor: const Color(0xFFF1EAE0),
                    valueColor: AlwaysStoppedAnimation<Color>(island.accent),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tIn('island.progress',
                      {'a': done, 'b': island.length}),
                  style: const TextStyle(fontSize: 11.5, color: K3D.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard({required this.island, required this.node});
  final Island island;
  final IslandNode node;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: island.accent.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openIslandNode(context, node),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Text(node.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('island.next'),
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: island.accent)),
                    Text(
                      nodeTitle(node, isUrdu),
                      style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          color: K3D.ink),
                    ),
                  ],
                ),
              ),
              Icon(Icons.play_circle_fill_rounded,
                  color: island.accent, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _NodeTile extends StatelessWidget {
  const _NodeTile({
    required this.island,
    required this.node,
    required this.number,
    required this.done,
    required this.isNext,
  });

  final Island island;
  final IslandNode node;
  final int number;
  final bool done;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => openIslandNode(context, node),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isNext
                    ? island.accent
                    : const Color(0xFFF0E7DB),
                width: isNext ? 2 : 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? island.accent
                        : island.accent.withValues(alpha: 0.14),
                  ),
                  child: done
                      ? const Icon(Icons.check_rounded,
                          size: 18, color: Colors.white)
                      : Text(
                          num3(number),
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: island.accent),
                        ),
                ),
                const SizedBox(width: 10),
                Text(node.emoji, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    nodeTitle(node, isUrdu),
                    style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: K3D.ink),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: K3D.inkSoft, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DoorTile extends StatelessWidget {
  const _DoorTile({required this.island, required this.node});
  final Island island;
  final IslandNode node;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => openIslandNode(context, node),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFF0E7DB), width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(node.emoji, style: const TextStyle(fontSize: 17)),
              const SizedBox(width: 8),
              Text(
                node.labelKey == null ? '' : t(node.labelKey!),
                style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: K3D.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.w900, color: K3D.ink),
    );
  }
}

/// The title of a path node, taken from the registry so a rename never leaves
/// a stale label on the map.
String nodeTitle(IslandNode node, bool urdu) {
  switch (node.kind) {
    case NodeKind.page:
      for (final page in kColouringPages) {
        if (page.id == node.contentId) return page.title(urdu);
      }
      return node.contentId;
    case NodeKind.skill:
      for (final skill in kSkills) {
        if (skill.id == node.contentId) return skill.title(urdu);
      }
      return node.contentId;
    case NodeKind.story:
      for (final story in kStories) {
        if (story.id == node.contentId) return story.title(urdu);
      }
      return node.contentId;
    default:
      return node.labelKey == null ? '' : t(node.labelKey!);
  }
}

/// Opens whatever a node points at.
void openIslandNode(BuildContext context, IslandNode node) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => screenFor(node)),
  );
}

/// The screen behind a node. Kept separate from [openIslandNode] so a test can
/// check the mapping without pushing a route.
Widget screenFor(IslandNode node) {
  switch (node.kind) {
    case NodeKind.page:
      return PageColouringScreen(
        page: kColouringPages.firstWhere((p) => p.id == node.contentId),
      );
    case NodeKind.skill:
      return SkillActivityScreen(
        skill: kSkills.firstWhere((s) => s.id == node.contentId),
      );
    case NodeKind.story:
      return StoryReaderScreen(
        story: kStories.firstWhere((s) => s.id == node.contentId),
      );
    case NodeKind.games:
      return const GamesScreen();
    case NodeKind.colourShelf:
      return const DesignsScreen();
    case NodeKind.animalLibrary:
      return const VectorLibraryScreen();
    case NodeKind.studio:
      return const FreeDrawScreen();
  }
}

/// The free drawing studio, reachable from every island and from the map.
class FreeDrawScreen extends StatelessWidget {
  const FreeDrawScreen({super.key, this.character = 'noor'});

  final String character;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: K3D.cream,
      appBar: AppBar(
        backgroundColor: K3D.cream,
        elevation: 0,
        foregroundColor: K3D.ink,
        title: Text(
          t('island.studio'),
          style: const TextStyle(fontWeight: FontWeight.w900, color: K3D.ink),
        ),
      ),
      body: SafeArea(
        child: DrawingCanvas(voiceCharacter: character),
      ),
    );
  }
}
