import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/vector/svg_parser.dart';
import 'package:kids_drawing/vector/svg_path.dart';
import 'package:kids_drawing/vector/vector_art.dart';
import 'package:kids_drawing/vector/vector_gallery.dart';
import 'package:kids_drawing/vector/vector_parts.dart';
import 'package:kids_drawing/vector/vector_validation.dart';

void main() {
  group('SVG path data', () {
    test('absolute and relative commands agree', () {
      final absolute = parseSvgPathData('M 10 10 L 30 10 L 30 30 Z');
      final relative = parseSvgPathData('m 10 10 l 20 0 l 0 20 z');
      expect(relative.closed, isTrue);
      expect(absolute.closed, isTrue);
      expect(absolute.path.getBounds(), relative.path.getBounds());
      expect(absolute.path.getBounds().width, 20);
      expect(absolute.path.getBounds().height, 20);
    });

    test('curves are real curves, not polygons', () {
      final curved = parseSvgPathData('M 0 0 C 10 -40 30 -40 40 0 Z');
      expect(curved.hasCurves, isTrue);
      // A straight line between the same end points would never go above 0.
      expect(curved.path.getBounds().top, lessThan(-10));
    });

    test('several sub-paths are counted (petals, eye shines)', () {
      final data = parseSvgPathData(
        'M 0 0 L 10 0 L 10 10 Z M 20 0 L 30 0 L 30 10 Z',
      );
      expect(data.subpaths, 2);
      expect(data.closed, isTrue);
    });

    test('arcs are rejected with a readable message', () {
      expect(
        () => parseSvgPathData('M 0 0 A 10 10 0 0 1 20 20'),
        throwsA(isA<SvgPathException>()),
      );
    });

    test('truncated path data is rejected', () {
      expect(
        () => parseSvgPathData('M 0 0 L 10'),
        throwsA(isA<SvgPathException>()),
      );
    });
  });

  group('SVG illustration parsing', () {
    test('ids are required, unique and stable', () {
      const svg = '<svg viewBox="0 0 10 10">'
          '<path id="a" d="M 0 0 L 5 0 L 5 5 Z" fill="#fff"/>'
          '</svg>';
      final parsed = parseSvg(svg);
      expect(parsed.regions.single.id, 'a');
      expect(parsed.width, 10);

      expect(
        () => parseSvg('<svg viewBox="0 0 10 10">'
            '<path d="M 0 0 L 5 0 L 5 5 Z" fill="#fff"/></svg>'),
        throwsA(isA<SvgParseException>()),
      );
      expect(
        () => parseSvg('<svg viewBox="0 0 10 10">'
            '<path id="a" d="M 0 0 Z" fill="#fff"/>'
            '<path id="a" d="M 1 1 Z" fill="#fff"/></svg>'),
        throwsA(isA<SvgParseException>()),
      );
    });

    test('images and external references are refused (offline only)', () {
      expect(
        () => parseSvg('<svg viewBox="0 0 10 10">'
            '<image href="http://example.com/cat.png"/></svg>'),
        throwsA(isA<SvgParseException>()),
      );
    });

    test('a bad colour fails instead of silently painting nothing', () {
      expect(
        () => parseSvg('<svg viewBox="0 0 10 10">'
            '<path id="a" d="M 0 0 L 5 0 L 5 5 Z" fill="chartrunken"/></svg>'),
        throwsA(isA<SvgParseException>()),
      );
    });

    test('hex colours are read in both directions', () {
      expect(parseSvgColour('#FF0000', where: 't'), const Color(0xFFFF0000));
      expect(parseSvgColour('#F00', where: 't'), const Color(0xFFFF0000));
      expect(parseSvgColour('none', where: 't'), isNull);
    });
  });

  group('the baby elephant prototype', () {
    test('parses into 37 regions, 30 of them independently colourable', () {
      final art = babyElephantArt;
      expect(art.id, 'baby-elephant');
      expect(art.viewBox, const Size(400, 400));
      expect(art.regions.length, 37);
      expect(art.colourableRegions.length, 30);

      final locked = art.regions.where((r) => r.locked).map((r) => r.id);
      expect(locked, containsAll(<String>[
        'pupil-left',
        'pupil-right',
        'eye-shine-left',
        'sun-rays',
        'toe-lines',
        'balloon-string',
      ]));
    });

    test('passes the full quality gate with no issues', () {
      final result = validateVectorArt(babyElephantArt);
      expect(result.issues, isEmpty, reason: result.messages.join('\n'));
    });

    test('every colourable region is a closed, tap-sized area', () {
      final viewBox = babyElephantArt.viewBox;
      for (final region in babyElephantArt.colourableRegions) {
        expect(region.closed, isTrue, reason: region.id);
        expect(region.area, greaterThan(150), reason: region.id);
        // The one flat region allowed is the full-page paper itself; every
        // drawn shape has to be a smooth curve, never a polygon.
        final isPaper = region.bounds.width >= viewBox.width - 1 &&
            region.bounds.height >= viewBox.height - 1;
        if (!isPaper) {
          expect(region.hasCurves, isTrue, reason: region.id);
        }
      }
    });

    test('the library exposes the prototype plus the animal pages', () {
      // The elephant prototype stays first; the generated animal library
      // follows it (see test/animal_library_test.dart for the pages).
      expect(kVectorArtLibrary.first.id, 'baby-elephant');
      expect(kVectorArtLibrary.length, 21);
      final ids = kVectorArtLibrary.map((a) => a.id).toList();
      expect(ids.toSet().length, ids.length, reason: 'page ids must be unique');
    });
  });

  group('reusable components and page templates', () {
    test('components assemble a valid, colourable page', () {
      // A worked example of the procedural path the next illustrations take:
      // a fruit page built only from the shared vector components.
      final page = VectorPageBuilder()
        ..add('paper', 'M 0 0 L 400 0 L 400 400 L 0 400 Z',
            fill: const Color(0xFFFFFFFF), strokeWidth: 0)
        ..add('apple-body',
            smoothClosedPath(const [
              Offset(200, 130),
              Offset(272, 170),
              Offset(286, 262),
              Offset(232, 320),
              Offset(200, 330),
              Offset(168, 320),
              Offset(114, 262),
              Offset(128, 170),
            ]),
            fill: const Color(0xFFFF6F91))
        ..add('apple-stem',
            capsulePath(const Offset(200, 130), const Offset(206, 92), 14),
            fill: const Color(0xFF7B5E3B))
        ..add('apple-leaf',
            leafPath(const Offset(206, 118), 74, 26, -35),
            fill: const Color(0xFF38B000))
        ..add('apple-shine',
            ellipsePath(const Offset(168, 190), 16, 26, rotationDeg: -20),
            fill: const Color(0xFFFFFFFF), locked: true, strokeWidth: 0);

      final art = VectorArt.fromSvg(
        id: 'apple',
        titleEn: 'Apple',
        titleUr: 'سیب',
        svg: page.build(),
      );

      expect(art.regions.length, 5);
      expect(art.colourableRegions.length, 4);
      final result = validateVectorArt(art, minColourable: 4);
      expect(result.issues, isEmpty, reason: result.messages.join('\n'));
      expect(art.regionAt(const Offset(200, 240))?.id, 'apple-body');
    });

    test('a component path is always one closed region', () {
      final blob = smoothClosedPath(const [
        Offset(0, 0),
        Offset(40, 10),
        Offset(30, 60),
        Offset(5, 40),
      ]);
      final data = parseSvgPathData(blob);
      expect(data.closed, isTrue);
      expect(data.subpaths, 1);
      expect(data.hasCurves, isTrue);
    });
  });
}
