import 'package:flutter/material.dart';

import '../data/pages.dart';
import '../design/tokens.dart';
import '../l10n.dart';
import 'canvas_screen.dart';

/// Level 2 of Colour: every page behind a door, all of them open.
class ColourPagesScreen extends StatelessWidget {
  const ColourPagesScreen({super.key, required this.category});

  final ArtCategory category;

  @override
  Widget build(BuildContext context) {
    final pages = pagesFor(category.id);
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
                      category.name(isUrdu),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(Space.s3),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1,
                  crossAxisSpacing: Space.s3,
                  mainAxisSpacing: Space.s3,
                ),
                itemCount: pages.length,
                itemBuilder: (context, i) {
                  final page = pages[i];
                  return Semantics(
                    button: true,
                    label: page.title(isUrdu),
                    child: Material(
                      key: const ValueKey('page-tile'),
                      color: Colors.white,
                      borderRadius: Radii.rMd,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CanvasScreen(
                              titleKey: 'colour.title',
                              page: page,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(Space.s2),
                          child: Image.asset(
                            page.asset,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.medium,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.image_outlined,
                                  size: 40, color: Palette.ink300),
                            ),
                          ),
                        ),
                      ),
                    ),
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
