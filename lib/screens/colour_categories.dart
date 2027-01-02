import 'package:flutter/material.dart';

import '../data/pages.dart';
import '../design/tokens.dart';
import '../l10n.dart';
import 'colour_pages.dart';

/// Level 1 of Colour: the doors. Six named categories plus "More" (D1a), each
/// shown with one of its own pages instead of a generic icon.
class ColourCategoriesScreen extends StatelessWidget {
  const ColourCategoriesScreen({super.key});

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
                  const _BackButton(),
                  Expanded(
                    child: Text(
                      t('colour.title'),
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
                  // Portrait phone: two doors across, as tall as they are wide.
                  childAspectRatio: 0.92,
                  crossAxisSpacing: Space.s3,
                  mainAxisSpacing: Space.s3,
                ),
                itemCount: kArtCategories.length,
                itemBuilder: (context, i) =>
                    _CategoryCard(category: kArtCategories[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      iconSize: 28,
      tooltip: t('common.back'),
      onPressed: () => Navigator.of(context).maybePop(),
      icon: const Icon(Icons.arrow_back_rounded, color: Palette.ink700),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final ArtCategory category;

  @override
  Widget build(BuildContext context) {
    final cover = pageById(category.coverPageId);
    return Semantics(
      button: true,
      label: category.name(isUrdu),
      child: Material(
        key: ValueKey('door-${category.id}'),
        color: Palette.paper0,
        borderRadius: Radii.rMd,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ColourPagesScreen(category: category),
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: Colors.white,
                  child: cover == null
                      ? const SizedBox.shrink()
                      : Image.asset(
                          cover.asset,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                ),
              ),
              Container(
                height: 46,
                width: double.infinity,
                color: category.accent,
                alignment: Alignment.center,
                child: Text(
                  category.name(isUrdu),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Palette.paperWhite),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
