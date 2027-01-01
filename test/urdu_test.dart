import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/skills_data.dart';
import 'package:kids_drawing/stories_data.dart';
import 'package:kids_drawing/ui_strings.dart';

/// Urdu is a first-class language: every child-facing line inside the
/// activity screens has an Urdu version. These tests keep it that way
/// when new skills, stories or games are added.
void main() {
  group('Urdu coverage', () {
    test('every Art Lab skill has an Urdu title and prompt', () {
      expect(kSkills.length, 50);
      for (final skill in kSkills) {
        expect(skill.titleUr?.trim().isNotEmpty, isTrue, reason: skill.id);
        expect(skill.promptUr?.trim().isNotEmpty, isTrue, reason: skill.id);
        expect(skill.title(false), skill.titleEn);
        expect(skill.title(true), skill.titleUr);
        expect(skill.prompt(false), skill.promptEn);
        expect(skill.prompt(true), skill.promptUr);
      }
    });

    test('all 18 story pages are told in Urdu as well as English', () {
      var pages = 0;
      for (final story in kStories) {
        expect(story.titleUr?.trim().isNotEmpty, isTrue, reason: story.id);
        expect(story.title(true), story.titleUr);
        for (final page in story.pages) {
          pages++;
          expect(page.narrationUr?.trim().isNotEmpty, isTrue,
              reason: page.titleEn);
          expect(page.narration(false), page.narrationEn);
          expect(page.narration(true), page.narrationUr);
        }
      }
      expect(pages, 18);
    });

    test('every game and activity line has an Urdu string', () {
      const keys = [
        'Games',
        'Back',
        'Play again',
        'Play Again',
        'More Games',
        'Clear',
        'Done!',
        'Done! ⭐',
        'Done! Give Me a Star',
        'Well done! You earned a star ⭐',
        'Pick a game to play!',
        'Colour by Number',
        'Guess the Colour',
        'Shape Hunt',
        'Memory Match',
        'Memory Colour Match',
        'Finish the Picture',
        'Bubble Pop',
        'Count and Tap',
        'First Letter',
        'Pattern Path',
        'Odd One Out',
        'Letters',
        'Numbers',
        'Next',
        'Listen to the Story!',
        'Colour the page first…',
        'Next Page',
        'Story Finished!',
        'Fine Motor',
        'Lines & Shapes',
        'Colours',
        'Patterns',
        'Nature',
        'Animals & People',
        'Imagination',
        'Storytelling',
      ];
      for (final key in keys) {
        expect(kUrduUi[key], isNotNull, reason: 'missing Urdu for "$key"');
      }
    });

    test('the dictionary has no empty entries', () {
      expect(kUrduUi.length, greaterThan(90));
      kUrduUi.forEach((en, ur) {
        expect(en.trim(), isNotEmpty);
        expect(ur.trim(), isNotEmpty, reason: 'empty Urdu for "$en"');
      });
    });

    test('ui() follows the parent-chosen language', () {
      final settings = AppSettings.instance;
      final before = settings.language;
      addTearDown(() => settings.language = before);

      settings.language = 'en';
      expect(ui('Games'), 'Games');
      expect(ui('not a key'), 'not a key');

      settings.language = 'ur';
      expect(ui('Games'), 'کھیل');
      expect(ui('Bubble Pop'), 'بلبل پھوڑو');
      // Unknown strings fall back to English instead of breaking a screen.
      expect(ui('not a key'), 'not a key');
    });
  });
}
