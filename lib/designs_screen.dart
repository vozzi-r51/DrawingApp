import 'package:flutter/material.dart';

import 'art_library.dart';
import 'drawing_canvas.dart';
import 'home.dart';
import 'l10n.dart';
import 'theme3d.dart';

/// Browse the new artwork: real, hand-drawn colouring pages with thick
/// outlines and large fill-friendly regions. Tap one to open it in the
/// canvas and use the bucket tool to fill any region.
class DesignsScreen extends StatefulWidget {
  const DesignsScreen({super.key});

  @override
  State<DesignsScreen> createState() => _DesignsScreenState();
}

class _DesignsScreenState extends State<DesignsScreen> {
  String _categoryId = kArtCategories.first.id;
  String _query = '';

  List<ColouringPage> get _visible => _query.trim().isEmpty
      ? pagesForCategory(_categoryId)
      : searchPages(_query);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CharacterHeader(characterId: 'zimal', feature: 'colour'),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            decoration: InputDecoration(
              hintText: t('designs.search'),
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SizedBox(
          height: 60,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: kArtCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final category = kArtCategories[i];
              final selected = _categoryId == category.id && _query.isEmpty;
              return ChoiceChip(
                avatar: Text(category.emoji),
                label: Text(
                  '${category.name(isUrdu)} '
                  '(${num3(pagesForCategory(category.id).length)})',
                ),
                selected: selected,
                onSelected: (_) => setState(() {
                  _categoryId = category.id;
                  _query = '';
                }),
              );
            },
          ),
        ),
        Expanded(
          child: _visible.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(t('designs.empty'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 17, color: K3D.inkSoft)),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: _visible.length,
                  itemBuilder: (context, i) =>
                      _PageCard(page: _visible[i]),
                ),
        ),
      ],
    );
  }
}

class _PageCard extends StatelessWidget {
  const _PageCard({required this.page});

  final ColouringPage page;

  @override
  Widget build(BuildContext context) {
    final category = artCategoryById(page.categoryId);
    final colors = K3D.colorsFor(category.id);
    return DepthCard(
      padding: const EdgeInsets.all(8),
      colors: [
        Color.lerp(Colors.white, colors.first, 0.10)!,
        Color.lerp(Colors.white, colors.last, 0.16)!,
      ],
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PageColouringScreen(page: page),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Image.asset(
                    page.asset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(page.emoji,
                          style: const TextStyle(fontSize: 40)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${page.emoji} ${page.title(isUrdu)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 13.5, fontWeight: FontWeight.w900, color: K3D.ink),
          ),
        ],
      ),
    );
  }
}

/// One colouring page opened in the canvas: bucket fill any region,
/// draw, stamp and save to the gallery.
class PageColouringScreen extends StatelessWidget {
  const PageColouringScreen({super.key, required this.page});

  final ColouringPage page;

  @override
  Widget build(BuildContext context) {
    final category = artCategoryById(page.categoryId);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(page.title(isUrdu))),
      body: Screen3D(
        accent: category.id,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: kToolbarHeight + 8),
            child: DrawingCanvas(
              backgroundAsset: page.asset,
              voiceCharacter: 'zimal',
              showStamps: false,
              saveLabel: t('common.save'),
            ),
          ),
        ),
      ),
    );
  }
}
