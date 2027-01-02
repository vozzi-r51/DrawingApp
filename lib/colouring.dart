import 'package:flutter/material.dart';

import 'art_library.dart';
import 'designs_screen.dart';
import 'home.dart';
import 'l10n.dart';
import 'theme3d.dart';
import 'design/responsive.dart';

/// Quick Colour — the four simplest pages, for the littlest artists
/// (apple, fish, house, flower). Each one opens in the same canvas as the
/// big designs, so the bucket tool fills any region with one tap.
class ColouringScreen extends StatelessWidget {
  const ColouringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = kQuickPages;
    return Screen3D(
      accent: 'colour',
      child: Column(
        children: [
          const CharacterHeader(characterId: 'noor', feature: 'fill'),
          Expanded(
            child: GridView.builder(
              // Clears the nav bar (main.dart uses extendBody) plus a step.
              padding: insetsForSize(MediaQuery.sizeOf(context),
                  top: 8, bottom: navBarHeight(context) + Space.s4),
              gridDelegate: appGridDelegate(context,
                  maxCard: 176, aspect: 1.0, gutter: Space.s3),
              itemCount: pages.length,
              itemBuilder: (context, i) {
                final page = pages[i];
                return DepthCard(
                  padding: const EdgeInsets.all(10),
                  colors: const [
                    Color(0xFFF3FBF5),
                    Color(0xFFE6F6EA),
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
                              padding: const EdgeInsets.all(6),
                              child: Image.asset(
                                page.asset,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.medium,
                                errorBuilder: (_, __, ___) => Center(
                                  child: Text(page.emoji,
                                      style: const TextStyle(fontSize: 44)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${page.emoji} ${page.title(isUrdu)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: K3D.ink),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
