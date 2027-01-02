import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/art_library.dart';
import 'package:kids_drawing/stories_data.dart';

void main() {
  group('new artwork library', () {
    test('eleven categories, each with at least one colouring page', () {
      expect(kArtCategories.length, 11);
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

    test('quick colour has four simple pages, the library has thirty-six',
        () {
      expect(kColouringPages.length, 36);
      expect(kQuickPages.length, 4);
      expect(kQuickPages.every((p) => p.quick), isTrue);
      for (final page in kQuickPages) {
        expect(page.titleUr.trim(), isNotEmpty);
      }
    });

    test('every page has 1024x1024 line art in ci-assets', () {
      // The build decodes ci-assets/art/pages/*.png.b64 into assets/, so a page
      // whose art was never committed - or was drawn at the wrong size - breaks
      // the build or ships a scaled blur. Check the header, not just the file.
      for (final page in kColouringPages) {
        final file = File('ci-assets/art/pages/${page.id}.png.b64');
        expect(file.existsSync(), isTrue,
            reason: '${page.id} has no art in ci-assets/art/pages');
        final bytes = base64Decode(file.readAsStringSync().trim());
        expect(bytes.sublist(0, 8), <int>[137, 80, 78, 71, 13, 10, 26, 10],
            reason: '${page.id} is not a PNG');
        final header = ByteData.sublistView(Uint8List.fromList(bytes));
        expect(header.getUint32(16), 1024, reason: '${page.id} width');
        expect(header.getUint32(20), 1024, reason: '${page.id} height');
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
