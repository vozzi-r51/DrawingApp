import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/app_state.dart';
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

    test('design names are unique with Urdu names', () {
      final names = kDesigns.map((d) => d.nameEn).toSet();
      expect(names.length, kDesigns.length);
      for (final design in kDesigns) {
        expect(design.nameUr, isNotEmpty);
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
      expect(skill.promptUr, isNotEmpty);
    }
  });

  test('3 colouring stories with 5+ narrated pages each', () {
    expect(kStories.length, 3);
    for (final story in kStories) {
      expect(story.pages.length, greaterThanOrEqualTo(5));
      for (final page in story.pages) {
        expect(page.narrationEn, isNotEmpty);
        expect(page.narrationUr, isNotEmpty);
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

  test('Urdu voice clips mirror English keys for every character', () {
    for (final character in kCharacters) {
      for (final key in [
        'greeting',
        'praise1',
        'praise2',
        'praise3',
        'encourage',
        'goodbye',
      ]) {
        expect(character.voiceClip(key, urdu: true),
            'audio/voices_ur/${character.id}/$key.mp3');
        expect(character.voiceClip(key),
            'audio/voices/${character.id}/$key.mp3');
      }
    }
    // Colour clips exist in Urdu for Noor and Coco.
    for (final id in ['noor', 'coco']) {
      for (final clip in kColourClipKeys.values) {
        expect(characterById(id).voiceClip(clip, urdu: true),
            'audio/voices_ur/$id/$clip.mp3');
      }
    }
  });

  test('language setting controls Urdu/English voice playback', () {
    final settings = AppSettings.instance;
    settings.language = 'Sirf Urdu';
    expect(settings.playUrduVoice, isTrue);
    expect(settings.playEnglishVoice, isFalse);
    settings.language = 'English only';
    expect(settings.playUrduVoice, isFalse);
    expect(settings.playEnglishVoice, isTrue);
    settings.language = 'Both (Urdu + English)';
    expect(settings.playUrduVoice, isTrue);
    expect(settings.playEnglishVoice, isTrue);
  });
}
