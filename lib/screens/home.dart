import 'package:flutter/material.dart';

import '../design/components/buttons.dart';
import '../design/tokens.dart';
import '../l10n.dart';
import '../store/pictures.dart';
import 'canvas_screen.dart';
import 'colour_categories.dart';
import 'gallery.dart';
import 'parent_sheet.dart';

/// Home: two enormous doors and the child's own pictures.
///
/// Nothing else lives here on purpose — no menu list, no progress bar, no
/// daily job, no locked tile (R1, R3, R4). One tap on DRAW reaches the canvas.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: Space.s2),
                const _Mascot(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        Space.s4, Space.s3, Space.s4, Space.s2),
                    child: Column(
                      children: [
                        Expanded(
                          child: _BigDoor(
                            label: t('home.draw'),
                            icon: Icons.edit_rounded,
                            accent: Palette.primary,
                            onTap: () => _open(context, const CanvasScreen(titleKey: 'draw.title')),
                          ),
                        ),
                        const SizedBox(height: Space.s4),
                        Expanded(
                          child: _BigDoor(
                            label: t('home.colour'),
                            icon: Icons.palette_rounded,
                            accent: Palette.grape,
                            onTap: () => _open(context, const ColourCategoriesScreen()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const _PicturesStrip(),
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              child: AppIconButton(
                key: const ValueKey('settings-button'),
                icon: Icons.settings_rounded,
                size: 52,
                semanticLabel: t('home.settings'),
                onPressed: () => openParentSheet(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}

/// The one mascot: a pixel pencil, waving. It is decoration with a friendly
/// face — it never blocks a tap and never speaks.
class _Mascot extends StatelessWidget {
  const _Mascot();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: Image.asset(
        'assets/mascot/pencil-wave.png',
        width: 104,
        height: 104,
        fit: BoxFit.contain,
        // Nearest-neighbour keeps pixel art crisp; smooth scaling would turn
        // deliberate squares into mush.
        filterQuality: FilterQuality.none,
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}

/// One of the two doors: a whole card, a big icon, one word.
class _BigDoor extends StatelessWidget {
  const _BigDoor({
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
    final text = Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Palette.paperWhite,
              fontWeight: FontWeight.w700,
            ) ??
        TypeScale.title;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: accent,
        borderRadius: Radii.rLg,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 64, color: Palette.paperWhite),
                const SizedBox(height: Space.s2),
                Text(label, style: text, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The newest five pictures, one tap from the gallery. Empty means an
/// invitation, never a blank strip.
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
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const GalleryScreen()),
            ),
            child: SizedBox(
              height: 92,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.s4),
                child: Row(
                  children: [
                    const Icon(Icons.photo_library_outlined,
                        size: 26, color: Palette.ink500),
                    const SizedBox(width: Space.s2),
                    if (latest.isEmpty)
                      Expanded(
                        child: Text(
                          t('home.pictures'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TypeScale.caption,
                        ),
                      )
                    else
                      Expanded(
                        child: SizedBox(
                          height: 64,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: latest.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: Space.s2),
                            itemBuilder: (context, i) => ClipRRect(
                              borderRadius: Radii.rSm,
                              child: Image.file(
                                latest[i].file,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 64,
                                  height: 64,
                                  color: Palette.paper2,
                                  child: const Icon(Icons.broken_image_outlined,
                                      color: Palette.ink300),
                                ),
                              ),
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
      },
    );
  }
}
