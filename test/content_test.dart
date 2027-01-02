import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/characters.dart';
import 'package:kids_drawing/skills_data.dart';
import 'package:kids_drawing/stories_data.dart';

/// The inventory a child actually meets: 50 Art Lab skills, 4 colouring
/// stories, 5 friends with scripted lines, and the recorded clip each line
/// resolves to.
///
/// These moved here when the unused design catalogue was deleted; the rest of
/// that old test file guarded code no screen could reach.
void main() {
  test('exactly 50 skills, each with an English prompt', () {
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

  test('English voice clip paths follow the bundled layout', () {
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
    // Noor and Coco also name the twelve colours.
    for (final id in ['noor', 'coco']) {
      for (final clip in kColourClipKeys.values) {
        expect(characterById(id).voiceClip(clip), 'audio/voices/$id/$clip.mp3');
      }
    }
  });
}
