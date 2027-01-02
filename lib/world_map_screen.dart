import 'package:flutter/material.dart';

import 'app_state.dart';
import 'island_art.dart';
import 'island_screen.dart';
import 'islands.dart';
import 'l10n.dart';
import 'theme3d.dart';

/// The world map: seven islands on a painted sea, each opening its own path.
///
/// This is the visual half of `docs/islands.md`. The art is deliberately
/// geometric — painted multi-layer backgrounds need an illustrator, and a
/// silhouette that reads at 48 dp is the part that has to be right first.
///
/// Two rules from the bible are enforced here rather than in a comment:
///   * a locked island says exactly how to open it, and opens nothing else;
///   * the Studio door is always open, on every screen of the map, even with
///     every island locked.
class WorldMapScreen extends StatelessWidget {
  const WorldMapScreen({super.key});

  /// The map's design size: a landscape board, because the app is held
  /// sideways (manifest `sensorLandscape`, blueprint §3). The layout test
  /// checks the island spacing at exactly this size, so two islands can never
  /// quietly land on top of each other.
  static const Size designSize = Size(800, 280);

  /// How big one island's button is (its tap target is never smaller).
  static const Size buttonSize = Size(108, 126);

  @override
  Widget build(BuildContext context) {
    final progress = ProgressStore.instance;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final open = openIslandCount(progress);
        return Scaffold(
          backgroundColor: K3D.cream,
          appBar: AppBar(
            backgroundColor: K3D.cream,
            elevation: 0,
            foregroundColor: K3D.ink,
            title: Text(
              t('map.title'),
              style: const TextStyle(fontWeight: FontWeight.w900, color: K3D.ink),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('map.subtitle'),
                        style: const TextStyle(
                            fontSize: 14, color: K3D.inkSoft),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tIn('map.openIslands',
                            {'a': open, 'b': kIslands.length}),
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: K3D.inkSoft),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      height: designSize.height,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          return Stack(
                            children: [
                              Positioned.fill(
                                child: RepaintBoundary(
                                  child: CustomPaint(
                                    painter: SeaPainter(),
                                    isComplex: true,
                                    willChange: false,
                                  ),
                                ),
                              ),
                              for (var i = 0; i < kIslands.length; i++)
                                Positioned(
                                  left: kIslands[i].spot.dx * width -
                                      buttonSize.width / 2,
                                  top: kIslands[i].spot.dy * designSize.height -
                                      buttonSize.height / 2,
                                  width: buttonSize.width,
                                  height: buttonSize.height,
                                  child: _IslandButton(
                                    island: kIslands[i],
                                    unlocked: islandUnlocked(i, progress),
                                    progress: progress,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
                _StudioDoor(onOpen: () => openIslandNode(context, kStudioDoor)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The one door that is always open, wherever the child is.
const IslandNode kStudioDoor = IslandNode.studio();

class _IslandButton extends StatelessWidget {
  const _IslandButton({
    required this.island,
    required this.unlocked,
    required this.progress,
  });

  final Island island;
  final bool unlocked;
  final ProgressStore progress;

  @override
  Widget build(BuildContext context) {
    final urdu = isUrdu;
    final done = island.doneCount(progress);
    return Semantics(
      button: true,
      label: island.name(urdu),
      child: GestureDetector(
        key: Key('island-${island.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!unlocked) {
            _explainLock(context);
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => IslandScreen(island: island),
            ),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 78,
              height: 78,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: unlocked ? Colors.white : const Color(0xFFEDEAE4),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: unlocked
                              ? island.accent.withValues(alpha: 0.55)
                              : const Color(0xFFCFC7BB),
                          width: 2.4,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: IslandLandmarkPainter(
                        landmark: island.landmark,
                        accent: island.accent,
                        muted: !unlocked,
                      ),
                    ),
                  ),
                  if (!unlocked)
                    const Center(
                      child: Icon(Icons.lock_rounded,
                          size: 22, color: Color(0xFF8A8073)),
                    )
                  else if (done > 0)
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: island.accent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          '${num3(done)}/${num3(island.length)}',
                          style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              island.name(urdu),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.05,
                fontWeight: FontWeight.w900,
                color: unlocked ? K3D.ink : K3D.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _explainLock(BuildContext context) {
    final before = kIslands[kIslands.indexOf(island) - 1];
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: K3D.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Row(
          children: [
            const Icon(Icons.lock_rounded, color: K3D.ink),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                island.name(isUrdu),
                style: const TextStyle(
                    fontWeight: FontWeight.w900, color: K3D.ink),
              ),
            ),
          ],
        ),
        content: Text(
          tIn('map.locked', {
            'n': kIslandUnlockSteps,
            'island': before.name(isUrdu),
          }),
          style: const TextStyle(fontSize: 15, color: K3D.inkSoft),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              t('common.done'),
              style: const TextStyle(
                  fontWeight: FontWeight.w900, color: Color(0xFFF2734F)),
            ),
          ),
        ],
      ),
    );
  }
}

/// The always-open studio door under the map.
class _StudioDoor extends StatelessWidget {
  const _StudioDoor({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          key: const Key('map-studio'),
          borderRadius: BorderRadius.circular(20),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Text('🎨', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t('island.studio'),
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: K3D.ink)),
                      Text(t('map.studioHint'),
                          style: const TextStyle(
                              fontSize: 11.5, color: K3D.inkSoft)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded,
                    color: Color(0xFFF2734F)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
