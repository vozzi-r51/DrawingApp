import 'dart:io';

import 'package:flutter/material.dart';

import '../design/components/states.dart';
import '../design/tokens.dart';
import '../l10n.dart';
import '../store/pictures.dart';
import 'canvas_screen.dart';

/// My Pictures: the child's own work, front and centre.
///
/// Empty is a friendly invitation (there is nothing to be sad about), a broken
/// file shows a placeholder instead of a crash, and deleting always asks.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PicturesStore.instance;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 64,
              child: Row(
                children: [
                  IconButton(
                    iconSize: 28,
                    tooltip: t('common.back'),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Palette.ink700),
                  ),
                  Expanded(
                    child: Text(
                      t('gallery.title'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
            ),
            Expanded(
              child: AnimatedBuilder(
                animation: store,
                builder: (context, _) {
                  final pictures = store.pictures;
                  if (pictures.isEmpty) {
                    return EmptyState(
                      message: t('gallery.empty'),
                      actionLabel: t('home.draw'),
                      onAction: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const CanvasScreen(titleKey: 'draw.title'),
                        ),
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(Space.s3),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1,
                      crossAxisSpacing: Space.s3,
                      mainAxisSpacing: Space.s3,
                    ),
                    itemCount: pictures.length,
                    itemBuilder: (context, i) {
                      final picture = pictures[i];
                      return Material(
                        key: const ValueKey('picture-tile'),
                        color: Colors.white,
                        borderRadius: Radii.rMd,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PictureViewScreen(
                                pictureId: picture.id,
                                file: picture.file,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: _Thumb(file: picture.file),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One thumbnail, tolerant of a file that went missing between the listing and
/// the paint.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.file});

  final File file;

  @override
  Widget build(BuildContext context) {
    return Image.file(
      file,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const DecoratedBox(
        decoration: BoxDecoration(color: Palette.paper2),
        child: Center(
          child: Icon(Icons.broken_image_outlined,
              size: 32, color: Palette.ink300),
        ),
      ),
    );
  }
}

/// One picture, full width, with the only destructive action in the app.
class PictureViewScreen extends StatelessWidget {
  const PictureViewScreen({
    super.key,
    required this.pictureId,
    required this.file,
  });

  final String pictureId;
  final File file;

  Future<void> _delete(BuildContext context) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('gallery.deleteOne')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t('common.delete')),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await PicturesStore.instance.delete(pictureId);
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 64,
              child: Row(
                children: [
                  IconButton(
                    iconSize: 28,
                    tooltip: t('common.back'),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Palette.ink700),
                  ),
                  const Spacer(),
                  IconButton(
                    iconSize: 28,
                    tooltip: t('common.delete'),
                    onPressed: () => _delete(context),
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Palette.error),
                  ),
                  const SizedBox(width: Space.s2),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(Space.s3),
                child: InteractiveViewer(
                  maxScale: 3,
                  child: Center(child: _Thumb(file: file)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
