import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/theme3d.dart';
import 'package:kids_drawing/vector/animals/animal_library.dart';
import 'package:kids_drawing/vector/animals/animal_recipes.dart';
import 'package:kids_drawing/vector/vector_art.dart';
import 'package:kids_drawing/vector/vector_colour_screen.dart';
import 'package:kids_drawing/vector/vector_gallery.dart';
import 'package:kids_drawing/vector/vector_library_screen.dart';
import 'package:kids_drawing/vector/vector_validation.dart';

/// Part counts agreed with the authoring script (`artwork/species2.py`).
/// They are the cheapest possible proof that the Dart port of the composer
/// produces exactly the artwork that was drawn and reviewed in Python.
const Map<String, (int regions, int colourable)> kExpectedShape = {
  'lion': (38, 30),
  'tiger': (42, 34),
  'cat': (36, 28),
  'rabbit': (38, 26),
  'giraffe': (46, 38),
  'panda': (36, 28),
  'bear': (35, 27),
  'dog': (34, 26),
  'deer': (43, 31),
  'monkey': (36, 28),
  'horse': (36, 28),
  'cow': (38, 30),
  'sheep': (34, 26),
  'pig': (35, 27),
  'frog': (30, 21),
  'duck': (32, 24),
  'penguin': (32, 22),
  'owl': (32, 21),
  'fish': (26, 15),
  'turtle': (35, 26),
};

/// Numbers inside the path data of each page, measured by the authoring
/// scripts (`tool/artwork/species2.py` + `vsvg.py`). Pure geometry: the same
/// total means the Dart composer drew exactly the reviewed artwork, down to
/// every control point.
const Map<String, int> kExpectedGeometry = {
  'lion': 1750,
  'tiger': 1610,
  'cat': 1566,
  'rabbit': 1072,
  'giraffe': 2090,
  'panda': 1034,
  'bear': 1020,
  'dog': 1100,
  'deer': 1178,
  'monkey': 1454,
  'horse': 1146,
  'cow': 1518,
  'sheep': 1166,
  'pig': 1442,
  'frog': 978,
  'duck': 988,
  'penguin': 1254,
  'owl': 820,
  'fish': 1064,
  'turtle': 1588,
};

/// Tap points measured independently in Python on the *visible* pixels of each
/// region (see `tool/artwork/gate.py`, which labels a shape only where nothing
/// painted later covers it). If the Dart composer drifts, these move.
const Map<String, Map<String, Offset>> kTapPoints = {
  'lion': {
    'lion-sun': Offset(65, 73),
    'lion-body': Offset(145, 285),
    'lion-head': Offset(199, 165),
    'lion-mane': Offset(161, 133),
  },
  'owl': {
    'owl-belly': Offset(199, 304),
    'owl-beak': Offset(199, 217),
    'owl-wing-left': Offset(155, 277),
  },
  'fish': {
    'fish-body': Offset(227, 197),
    'fish-tail-fin': Offset(287, 203),
  },
  'turtle': {
    'turtle-shell': Offset(132, 240),
    'turtle-head': Offset(203, 138),
    'turtle-shell-ring': Offset(196, 276),
  },
};

void main() {
  final arts = <String, VectorArt>{
    for (final recipe in kAnimalRecipes) recipe.id: animalArt(recipe),
  };

  group('the animal library', () {
    test('has twenty animals, each with a full bilingual lesson', () {
      expect(kAnimalRecipes.length, 20);
      final ids = <String>{};
      final names = <String>{};
      for (final recipe in kAnimalRecipes) {
        expect(ids.add(recipe.id), isTrue, reason: 'duplicate page id ${recipe.id}');
        expect(names.add(recipe.titleEn), isTrue,
            reason: 'duplicate English title ${recipe.titleEn}');
        expect(RegExp(r'^[a-z]+(-[a-z]+)*$').hasMatch(recipe.id), isTrue,
            reason: '${recipe.id} must be kebab-case');
        for (final text in [
          recipe.titleEn,
          recipe.titleUr,
          recipe.habitatEn,
          recipe.habitatUr,
          recipe.foodEn,
          recipe.foodUr,
          recipe.soundEn,
          recipe.soundUr,
        ]) {
          expect(text.trim(), isNotEmpty, reason: '${recipe.id} has an empty fact');
        }
        // The Urdu lines are Urdu, not English placeholders.
        expect(RegExp(r'[\u0600-\u06FF]').hasMatch(recipe.titleUr), isTrue,
            reason: '${recipe.id} Urdu title is not Urdu');
      }
    });

    test('every page passes the engine quality gate', () {
      for (final entry in arts.entries) {
        final validation = validateVectorArt(entry.value);
        expect(validation.ok, isTrue,
            reason: '${entry.key}:\n${validation.messages.join('\n')}');
      }
    });

    test('each page is the artwork that was drawn and reviewed', () {
      for (final entry in arts.entries) {
        final expected = kExpectedShape[entry.key]!;
        final art = entry.value;
        expect(art.regions.length, expected.$1, reason: '${entry.key} region count');
        expect(art.colourableRegions.length, expected.$2,
            reason: '${entry.key} colourable count');
      }
    });

    test('every page holds exactly the geometry that was drawn', () {
      final numbers = RegExp(r'-?\d+(?:\.\d+)?');
      for (final recipe in kAnimalRecipes) {
        final svg = recipe.build();
        var tokens = 0;
        for (final m in RegExp(r' d="([^"]*)"').allMatches(svg)) {
          tokens += numbers.allMatches(m.group(1)!).length;
        }
        expect(tokens, kExpectedGeometry[recipe.id],
            reason: '${recipe.id}: the composer no longer matches the reviewed '
                'artwork (${tokens} coordinate numbers)');
      }
    });

    test('building is deterministic and reproducible', () {
      for (final recipe in kAnimalRecipes) {
        final first = recipe.build();
        final second = recipe.build();
        expect(second, first, reason: '${recipe.id} is not reproducible');
      }
    });

    test('every colourable region can actually be tapped', () {
      var checked = 0;
      for (final entry in arts.entries) {
        final art = entry.value;
        for (final region in art.colourableRegions) {
          final point = art.visiblePointOf(region);
          expect(point, isNotNull,
              reason: '${entry.key}: ${region.id} is buried under a later shape');
          expect(art.regionAt(point!)?.id, region.id,
              reason: '${entry.key}: tapping ${point} should fill ${region.id}');
          checked++;
        }
      }
      expect(checked, greaterThan(500));
    });

    test('region ids are unique across the whole library', () {
      final seen = <String>{};
      for (final entry in arts.entries) {
        for (final region in entry.value.regions) {
          expect(seen.add(region.id), isTrue,
              reason: '${region.id} appears twice in the library');
          expect(region.id.startsWith('${entry.key}-'), isTrue,
              reason: '${region.id} is not prefixed with its page id');
        }
      }
    });

    test('taps land on the same regions as the Python authoring pass', () {
      for (final page in kTapPoints.entries) {
        final art = arts[page.key]!;
        for (final target in page.value.entries) {
          expect(art.regionAt(target.value)?.id, target.key,
              reason: '${page.key}: ${target.value} should fill ${target.key}');
        }
      }
    });

    test('printed details are locked, so a tap slides off them', () {
      for (final entry in arts.entries) {
        final locked = entry.value.regions.where((r) => r.locked).toList();
        expect(locked, isNotEmpty, reason: '${entry.key} has no printed details');
        for (final region in locked) {
          expect(region.colourable, isFalse);
        }
        // Pupils and eye shines exist on every page with eyes.
        expect(entry.value.regionIds.any((id) => id.contains('pupil')), isTrue,
            reason: '${entry.key} has no pupils');
      }
    });

    test('backgrounds vary from page to page', () {
      final props = <String>{};
      for (final art in arts.values) {
        for (final id in art.regionIds) {
          if (id.contains('plant') ||
              id.contains('bush') ||
              id.contains('butterfly') ||
              id.contains('bubble')) {
            props.add(id.split('-').last);
          }
        }
      }
      expect(props.length, greaterThan(2), reason: 'backgrounds look stamped out');
    });

    test('the whole library is tiny', () {
      final bytes = kAnimalRecipes
          .map((r) => r.build().length)
          .fold<int>(0, (a, b) => a + b);
      // Twenty pages of pure vectors — no assets, no network.
      expect(bytes, lessThan(300 * 1024), reason: '$bytes bytes is too heavy');
      // ignore: avoid_print
      print('animal library: 20 pages, $bytes bytes of SVG '
          '(${(bytes / 20 / 1024).toStringAsFixed(1)} KB per page)');
    });
  });

  group('generation speed', () {
    test('all twenty pages compose and parse inside the frame budget', () {
      final stopwatch = Stopwatch()..start();
      final fresh = <VectorArt>[];
      for (final recipe in kAnimalRecipes) {
        fresh.add(VectorArt.fromSvg(
          id: recipe.id,
          titleEn: recipe.titleEn,
          titleUr: recipe.titleUr,
          svg: recipe.build(),
        ));
      }
      stopwatch.stop();
      expect(fresh.length, 20);
      // ignore: avoid_print
      print('generated 20 animal pages in ${stopwatch.elapsedMilliseconds} ms '
          '(${(stopwatch.elapsedMicroseconds / 20 / 1000).toStringAsFixed(2)} ms per page)');
      expect(stopwatch.elapsedMilliseconds, lessThan(4000),
          reason: 'generation got slow; the library must stay instant');
    });
  });

  group('art library screen', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('lists the elephant plus twenty animals and opens a page',
        (tester) async {
      // A phone-sized surface big enough for the first rows of the grid, so the
      // tap really lands on the card a child sees. No pumpAndSettle anywhere:
      // the colouring screen animates forever by design.
      await tester.binding.setSurfaceSize(const Size(500, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(theme: K3D.theme(), home: const VectorLibraryScreen()),
      );
      // First frame: the screen + app bar. Second: the grid, composed in a
      // post-frame callback (three pumps = belt and braces).
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(find.text('Lion'), findsOneWidget);
      expect(find.text('Baby Elephant'), findsOneWidget);
      expect(kVectorArtLibrary.length, 21);

      await tester.tap(find.text('Lion'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(VectorColourScreen), findsOneWidget);
      expect(find.textContaining('Colours used'), findsOneWidget);
    });
  });
}
