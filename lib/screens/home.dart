import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../l10n.dart';
import '../store/pictures.dart';
import 'canvas_screen.dart';
import 'colour_categories.dart';
import 'gallery.dart';
import 'parent_sheet.dart';

/// Home: two enormous doors and the child's own pictures.
///
/// Nothing else lives here on purpose — no menu list, no progress bar, no daily
/// job, no locked tile (R1, R3, R4). One tap on DRAW reaches the canvas.
///
/// **The vertical budget is the whole design problem on this screen.** With a
/// 240 dp mascot block, two fixed 240 dp doors and a 92 dp strip, the column
/// needs 868 dp and a 360×740 phone has 668 after the system bars. So the doors
/// **flex** 1:1 and the mascot and strip give up a little height on short
/// screens. Measured with that rule:
///
/// | screen (usable height) | mascot | strip | each door |
/// | --- | --- | --- | --- |
/// | 360×740, no insets | 96 | 88 | 256 |
/// | 360×740, 72 dp bars | 72 | 72 | 240 |
/// | 360×640, 72 dp bars | 72 | 72 | 190 |
/// | 360×600, 72 dp bars | 72 | 72 | 170 |
///
/// 240 dp is therefore what a door *is* on a real 360×740 phone — arrived at,
/// not hard-coded, so the same screen cannot overflow a shorter one. See
/// `test/home_layout_test.dart`, which walks four sizes and a 1.3 text scale.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned.fill(child: _HomeBody()),
            Positioned(
              top: 4,
              right: 4,
              child: _SettingsButton(onTap: () => openParentSheet(context)),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Below 700 dp of usable height the mascot and the strip shrink first:
        // they are decoration and a convenience, the doors are the product.
        final compact = constraints.maxHeight < 700;
        final mascotSize = compact ? 72.0 : 96.0;
        final stripHeight = compact ? 72.0 : 88.0;

        return Padding(
          padding: const EdgeInsets.only(bottom: Space.s2),
          child: Column(
            children: [
              const SizedBox(height: Space.s2),
              SizedBox(
                height: mascotSize,
                child: _WavingMascot(size: mascotSize),
              ),
              const SizedBox(height: Space.s3),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.s4),
                  child: Column(
                    children: [
                      Expanded(
                        child: _DoorCard(
                          key: const ValueKey('door-draw'),
                          label: t('home.draw'),
                          icon: Icons.edit_rounded,
                          accent: Palette.primary,
                          onTap: () => _open(
                            context,
                            const CanvasScreen(titleKey: 'draw.title'),
                          ),
                        ),
                      ),
                      const SizedBox(height: Space.s4),
                      Expanded(
                        child: _DoorCard(
                          key: const ValueKey('door-colour'),
                          label: t('home.colour'),
                          icon: Icons.palette_rounded,
                          accent: Palette.grape,
                          onTap: () => _open(
                            context,
                            const ColourCategoriesScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: stripHeight,
                child: const _PicturesStrip(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}

/// The one mascot: a pixel pencil that waves.
///
/// A single [AnimationController] driving a [Transform] — no layout work, no
/// repaints of the bitmap, wrapped in a [RepaintBoundary] so the rest of the
/// screen is never redrawn by it. Two seconds per wave, ±3.2°, and it stops
/// dead when the phone asks for reduced motion (Android's "Remove animations"),
/// because a child who cannot tolerate movement should still get the pencil.
class _WavingMascot extends StatefulWidget {
  const _WavingMascot({required this.size});

  final double size;

  @override
  State<_WavingMascot> createState() => _WavingMascotState();
}

class _WavingMascotState extends State<_WavingMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      if (_wave.isAnimating) _wave.stop();
      _wave.value = 0;
    } else if (!_wave.isAnimating) {
      _wave.repeat();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final picture = RepaintBoundary(
      child: Image.asset(
        'assets/mascot/pencil-wave.png',
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        // Nearest-neighbour keeps pixel art crisp; smooth scaling would turn
        // deliberate squares into mush.
        filterQuality: FilterQuality.none,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stack) =>
            SizedBox(width: widget.size, height: widget.size),
      ),
    );

    return AnimatedBuilder(
      animation: _wave,
      builder: (context, child) {
        final phase = math.sin(_wave.value * 2 * math.pi);
        return Transform.rotate(
          key: const ValueKey('mascot-rotation'),
          angle: phase * 0.055, // ±3.2° — a wave, not a wobble
          child: Transform.scale(scale: 1 + phase.abs() * 0.015, child: child),
        );
      },
      child: picture,
    );
  }
}

/// One of the two doors: the whole card, a big icon, one word.
///
/// The icon scales with the card so the same widget survives a 170 dp door on a
/// small phone and a 256 dp door on a tall one without ever overflowing.
class _DoorCard extends StatelessWidget {
  const _DoorCard({
    super.key,
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Palette.paperWhite,
          fontWeight: FontWeight.w700,
        );

    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: accent,
        borderRadius: Radii.rLg,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final iconSize =
                  (constraints.maxHeight * 0.30).clamp(28.0, 72.0).toDouble();
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: iconSize, color: Palette.paperWhite),
                    const SizedBox(height: Space.s2),
                    Text(
                      label,
                      style: style,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The newest five pictures, one tap from the gallery.
///
/// A row of equal-width thumbnails, not a scroller: five pictures fit inside
/// 360 dp, and a horizontal scroll inside a strip is a gesture a small child
/// cannot discover. Empty means an invitation, never a blank strip.
class _PicturesStrip extends StatelessWidget {
  const _PicturesStrip();

  @override
  Widget build(BuildContext context) {
    final store = PicturesStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final latest = store.pictures.take(5).toList();
        return Semantics(
          button: true,
          label: t('home.pictures'),
          child: InkWell(
            key: const ValueKey('pictures-strip'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const GalleryScreen()),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.s4),
              child: Row(
                children: [
                  const Icon(
                    Icons.photo_library_outlined,
                    size: 26,
                    color: Palette.ink500,
                  ),
                  const SizedBox(width: Space.s2),
                  Expanded(
                    child: latest.isEmpty
                        ? Text(
                            t('home.pictures'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TypeScale.caption,
                          )
                        : Row(
                            children: [
                              for (final picture in latest)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        right: Space.s2),
                                    child: ClipRRect(
                                      borderRadius: Radii.rSm,
                                      child: Image.file(
                                        picture.file,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stack) =>
                                            const ColoredBox(
                                          color: Palette.paper2,
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            size: 22,
                                            color: Palette.ink300,
                                          ),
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
            ),
          ),
        );
      },
    );
  }
}

/// The parent door: a 44 dp gear inside a 48 dp target.
///
/// Deliberately the one small control on Home and deliberately not a child's
/// target — every child-facing target on this screen is ≥ 72 dp. See
/// `docs/design-system.md` §5.
class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: t('home.settings'),
      child: Tooltip(
        message: t('home.settings'),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Material(
            color: Palette.paper0,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('settings-button'),
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: const Center(
                child: Icon(
                  Icons.settings_rounded,
                  size: 44,
                  color: Palette.ink700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
