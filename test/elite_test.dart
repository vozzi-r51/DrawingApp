import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/catalog.dart';
import 'package:kids_drawing/characters.dart';
import 'package:kids_drawing/skills_data.dart';
import 'package:kids_drawing/stories_data.dart';

void main() {
  group('design catalog', () {
    test('10 categories, 100+ designs in every category', () {
      expect(kCategories.length, 10);
      for (final category in kCategories) {
        expect(
          designsForCategory(category.id).length,
          greaterThanOrEqualTo(100),
          reason: '${category.id} must have 100+ designs',
        );
      }
      expect(kDesigns.length, greaterThanOrEqualTo(1000));
    });

    test('design names are unique', () {
      final names = kDesigns.map((d) => d.nameEn).toSet();
      expect(names.length, kDesigns.length);
      for (final design in kDesigns) {
        expect(design.motif, isNotEmpty);
      }
    });

    test('search finds designs', () {
      expect(searchDesigns('fairy'), isNotEmpty);
      expect(searchDesigns('rocket'), isNotEmpty);
    });
  });

  test('exactly 50 skills', () {
    expect(kSkills.length, 50);
    expect(kSkills.map((s) => s.id).toSet().length, 50);
    for (final skill in kSkills) {
      expect(skill.promptEn, isNotEmpty);
    }
  });

  test('4 colouring stories with 5+ narrated pages each', () {
    expect(kStories.length, 4);
    for (final story in kStories) {
      expect(story.pages.length, greaterThanOrEqualTo(5));
      for (final page in story.pages) {
        expect(page.narrationEn, isNotEmpty);
      }
    }
  });

  test('five characters each with scripted dialogues', () {
    expect(kCharacters.length, 5);
    for (final character in kCharacters) {
      for (final key in [
        'greeting',
        'praise1',
        'praise2',
        'praise3',
        'encourage',
        'goodbye',
      ]) {
        expect(kDialogues[character.id]?[key], isNotNull,
            reason: '${character.id} missing $key');
      }
    }
  });

  test('English voice clips exist for every character', () {
    for (final character in kCharacters) {
      for (final key in [
        'greeting',
        'praise1',
        'praise2',
        'praise3',
        'encourage',
        'goodbye',
      ]) {
        expect(character.voiceClip(key),
            'audio/voices/${character.id}/$key.mp3');
      }
    }
    for (final id in ['noor', 'coco']) {
      for (final clip in kColourClipKeys.values) {
        expect(characterById(id).voiceClip(clip), 'audio/voices/$id/$clip.mp3');
      }
    }
  });
}
