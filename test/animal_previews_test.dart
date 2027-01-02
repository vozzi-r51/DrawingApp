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
    for (final recipe in kAnimalRecipes) {
      final svg = recipe.build();
      File('${dir.path}/${recipe.id}.svg').writeAsStringSync(svg);
      total += svg.length;
      // ignore: avoid_print
      print('${recipe.id}: ${svg.length} bytes');
    }
    File('${dir.path}/index.txt').writeAsStringSync(
      'pages: ${kAnimalRecipes.length}\nbytes: $total\n',
    );
    // ignore: avoid_print
    print('exported ${kAnimalRecipes.length} pages, $total bytes');
    expect(total, greaterThan(0));
  });
}
