import 'package:flutter/material.dart';

import '../l10n.dart';
import '../theme3d.dart';
import 'animals/animal_recipes.dart';
import 'vector_art.dart';
import 'vector_colour_screen.dart';
import 'vector_gallery.dart';
import 'vector_painter.dart';

/// The Art Library: every vector page in one place.
///
/// One hand-drawn prototype (the baby elephant) plus twenty generated animals,
/// each with its own name, habitat, food and sound. Tapping a page opens the
/// interactive colouring screen; the artwork is shared, so opening a page twice
/// costs nothing.
class VectorLibraryScreen extends StatefulWidget {
  const VectorLibraryScreen({super.key});

  @override
  State<VectorLibraryScreen> createState() => _VectorLibraryScreenState();
}

class _VectorLibraryScreenState extends State<VectorLibraryScreen> {
  List<({VectorArt art, AnimalRecipe? recipe})>? _entries;

  @override
  void initState() {
    super.initState();
    // Compose after the first frame so the screen (and the app bar) appears
    // instantly; the grid takes a few dozen milliseconds to build twenty-one
    // pages the first time and nothing at all afterwards.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _entries = kVectorLibraryEntries);
    });
  }

  void _open(VectorArt art) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => VectorColourScreen(art: art)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return Scaffold(
      appBar: AppBar(
        title: Text(isUrdu ? 'آرٹ لائبریری' : 'Art Library'),
        centerTitle: true,
      ),
      body: entries == null
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _LibraryHeader(count: entries.length)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 28),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.74,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entry = entries[index];
                        return _LibraryCard(
                          art: entry.art,
                          recipe: entry.recipe,
                          onTap: () => _open(entry.art),
                        );
                      },
                      childCount: entries.length,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _LibraryHeader extends StatelessWidget {
  const _LibraryHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: DepthCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        colors: const [Color(0xFFFFFFFF), Color(0xFFFFF3D6)],
        child: Row(
          children: [
            const Text('🎨', style: TextStyle(fontSize: 30)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu ? '$count رنگ بھرنے کے صفحے' : '$count pages to colour',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isUrdu
                        ? 'ہر صفحہ الگ الگ حصوں میں — کسی بھی حصے کو چھو کر رنگ بھرو'
                        : 'Every page is drawn in parts — tap any part to fill it',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryCard extends StatelessWidget {
  const _LibraryCard({required this.art, required this.recipe, required this.onTap});

  final VectorArt art;
  final AnimalRecipe? recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final facts = recipe;
    final subtitle = facts == null
        ? (isUrdu ? 'ہاتھ سے بنایا گیا' : 'Hand-drawn prototype')
        : isUrdu
            ? '${facts.habitatUr} · ${facts.foodUr} · ${facts.soundUr}'
            : '${facts.habitatEn} · ${facts.foodEn} · ${facts.soundEn}';
    return DepthCard(
      padding: const EdgeInsets.all(8),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: ColoredBox(
                color: const Color(0xFFF7FAFF),
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: VectorArtPainter(
                      art: art,
                      fills: const <String, Color>{},
                      strokes: const [],
                      revision: 0,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            art.title(isUrdu),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// A short, honest label for the engine, used on the Designs screen.
String vectorLibrarySummary() {
  final animals = kAnimalRecipes.length;
  return isUrdu
      ? '$animals جانور · ہر حصہ الگ رنگ'
      : '$animals animals · every part its own colour';
}
