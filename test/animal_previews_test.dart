import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/vector/animals/animal_recipes.dart';

/// Exports every generated animal page as SVG so CI can attach them to the run
/// for a human to look at. Off by default: nothing is written unless
/// `DUMP_VECTOR_PREVIEWS=1`, so a normal test run stays read-only.
void main() {
  test('animal pages export as SVG previews', () {
    if (Platform.environment['DUMP_VECTOR_PREVIEWS'] != '1') return;
    final dir = Directory('build/vector-previews')..createSync(recursive: true);
    var total = 0;
    // A format-insensitive fingerprint of the geometry: how many regions and
    // how many numbers each page is built from. CI publishes the totals as a
    // run annotation, so the Dart composer can be checked against the reviewed
    // Python artwork without downloading anything.
    final numbers = RegExp(r'-?\d+(?:\.\d+)?');
    final digits = <String>[];
    for (final recipe in kAnimalRecipes) {
      final svg = recipe.build();
      File('${dir.path}/${recipe.id}.svg').writeAsStringSync(svg);
      total += svg.length;
      final paths = RegExp(r'<path ').allMatches(svg).length;
      final tokens = numbers.allMatches(svg).length;
      digits.add('${recipe.id}:$paths:$tokens');
      if (Platform.environment['PARITY_DETAIL'] == '1') {
        final per = <String>[];
        for (final m in RegExp(r'<path id="([^"]*)"[^>]*>').allMatches(svg)) {
          per.add('${m.group(1)}=${numbers.allMatches(m.group(0)!).length}');
        }
        File('${dir.path}/${recipe.id}.tokens.txt').writeAsStringSync(per.join(';'));
      }
    }
    // ignore: avoid_print
    print('PARITY_ALL ${digits.join(' ')}');
    File('${dir.path}/index.txt').writeAsStringSync(
      'pages: ${kAnimalRecipes.length}\nbytes: $total\n',
    );
    // ignore: avoid_print
    print('exported ${kAnimalRecipes.length} pages, $total bytes');
    expect(total, greaterThan(0));
  });
}
