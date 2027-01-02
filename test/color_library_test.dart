import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/data/pages.dart';

/// D1(a): six named doors plus "More", and not one page lost.
void main() {
  test('there are seven doors: six named and one honest extra', () {
    expect(kArtCategories.length, 7);
    final ids = kArtCategories.map((c) => c.id).toList();
    expect(ids, [
      'animals',
      'birds',
      'sea',
      'machines',
      'space',
      'patterns',
      'more',
    ]);
  });

  test('all forty pages are still here', () {
    expect(kColouringPages.length, 40);
    expect(totalColouringPages, 40);
  });

  test('every page belongs to a door that exists', () {
    final doors = kArtCategories.map((c) => c.id).toSet();
    for (final page in kColouringPages) {
      expect(doors, contains(page.categoryId), reason: page.id);
    }
  });

  test('no door is empty', () {
    for (final category in kArtCategories) {
      expect(pagesFor(category.id), isNotEmpty, reason: category.id);
    }
  });

  test('every page has an Urdu title as well as an English one', () {
    final urdu = RegExp(r'[\u0600-\u06FF]');
    for (final page in kColouringPages) {
      expect(page.titleEn.trim(), isNotEmpty, reason: page.id);
      expect(urdu.hasMatch(page.titleUr), isTrue, reason: page.id);
    }
  });

  test('each door shows a real cover page from its own door', () {
    for (final category in kArtCategories) {
      final cover = pageById(category.coverPageId);
      expect(cover, isNotNull, reason: category.id);
      expect(cover!.categoryId, category.id, reason: category.id);
    }
  });

  test('no page is a duplicate', () {
    final ids = kColouringPages.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('the four pattern pages are all in Patterns', () {
    expect(pagesFor('patterns').length, 4);
  });
}
