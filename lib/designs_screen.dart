import 'package:flutter/material.dart';

import 'audio_service.dart';
import 'catalog.dart';
import 'drawing_canvas.dart';
import 'home.dart';

/// Browse 1200+ ready-made colouring designs: 10 categories with
/// 120+ designs each, searchable, with procedural outline thumbnails.
/// Interest categories (fairies/dressing, superheroes/machines…)
/// are choices for every child, never locked.
class DesignsScreen extends StatefulWidget {
  const DesignsScreen({super.key});

  @override
  State<DesignsScreen> createState() => _DesignsScreenState();
}

class _DesignsScreenState extends State<DesignsScreen> {
  String _categoryId = kCategories.first.id;
  String _query = '';

  List<ColouringDesign> get _visible => _query.trim().isEmpty
      ? designsForCategory(_categoryId)
      : searchDesigns(_query);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CharacterHeader(characterId: 'zimal'),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Design dhoondo… fairy, rocket, machli, ghar',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SizedBox(
          height: 58,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: kCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final category = kCategories[i];
              final count = designsForCategory(category.id).length;
              return ChoiceChip(
                avatar: Text(category.emoji),
                label: Text('${category.nameEn} · ${category.nameUr} ($count)'),
                selected: _categoryId == category.id && _query.isEmpty,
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
              ? const Center(
                  child: Text('Koi design nahi mila. Kuch aur likho!',
                      style: TextStyle(fontSize: 17)),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: _visible.length,
                  itemBuilder: (context, i) {
                    final design = _visible[i];
                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DesignColourScreen(design: design),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: DesignThumbnail(design: design),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                design.nameEn,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                              Text(
                                design.nameUr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Colour one ready-made design; save to gallery when done.
class DesignColourScreen extends StatelessWidget {
  const DesignColourScreen({super.key, required this.design});
  final ColouringDesign design;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${design.nameEn} — ${design.nameUr}')),
      body: SafeArea(
        child: Column(
          children: [
            const CharacterHeader(characterId: 'noor'),
            Expanded(
              child: DrawingCanvas(
                outlinePainter: DesignOutlinePainter(design: design),
                voiceCharacter: 'noor',
                onStrokeCount: (points, strokes) {
                  if (points == 300) {
                    AudioService.instance.praise('zimal');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
