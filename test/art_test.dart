import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/art_library.dart';
import 'package:kids_drawing/stories_data.dart';

void main() {
  group('new artwork library', () {
    test('ten categories, each with at least one colouring page', () {
      expect(kArtCategories.length, 10);
      for (final category in kArtCategories) {
        expect(
          pagesForCategory(category.id),
          isNotEmpty,
          reason: '${category.id} needs at least one page',
        );
      }
    });

    test('pages are unique, bilingual and point at real asset paths', () {
      expect(kColouringPages.length, totalColouringPages);
      final ids = kColouringPages.map((p) => p.id).toSet();
      expect(ids.length, kColouringPages.length);
      for (final page in kColouringPages) {
        expect(page.asset, 'assets/art/pages/${page.id}.png');
        expect(page.titleEn.trim(), isNotEmpty);
        expect(page.titleUr.trim(), isNotEmpty);
        expect(page.title(false), page.titleEn);
        expect(page.title(true), page.titleUr);
        expect(
          kArtCategories.any((c) => c.id == page.categoryId),
          isTrue,
          reason: '${page.id} has an unknown category',
        );
      }
    });

    test('quick colour has four simple pages, library has twenty', () {
      expect(kColouringPages.length, 32);
      expect(kQuickPages.length, 4);
      expect(kQuickPages.every((p) => p.quick), isTrue);
      for (final page in kQuickPages) {
        expect(page.titleUr.trim(), isNotEmpty);
      }
    });

    test('every story page has line art', () {
      expect(kStoryPageAssets.length, kStories.length);
      for (final story in kStories) {
        for (var i = 0; i < story.pages.length; i++) {
          final asset = storyPageAsset(story.id, i);
          expect(asset, startsWith('assets/art/'));
          expect(asset, endsWith('.png'));
        }
      }
      expect(kStoryPageAssets['lost-star']!.length, 6);
    });

    test('search finds pages by English, Urdu and category', () {
      expect(searchPages('cat'), isNotEmpty);
      expect(searchPages('space'), isNotEmpty);
      expect(searchPages('بلی'), isNotEmpty);
      expect(searchPages(''), kColouringPages);
      expect(searchPages('zzzz'), isEmpty);
    });
  });
}
