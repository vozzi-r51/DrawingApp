import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/vector/vector_art.dart';
import 'package:kids_drawing/vector/vector_gallery.dart';

/// Tap points verified against the illustration: each one lands on the named
/// region and nowhere else. If the artwork is ever re-authored, these are the
/// tests that catch a region that moved.
const Map<String, Offset> _taps = {
  'sky': Offset(30, 30),
  'sun': Offset(60, 76),
  'cloud-left': Offset(185, 95),
  'cloud-right': Offset(265, 50),
  'hill-back': Offset(20, 280),
  'hill-front': Offset(40, 380),
  'shadow': Offset(198, 368),
  'flower-centre': Offset(58, 282),
  'flower-petals': Offset(58, 255),
  'flower-stem': Offset(58, 340),
  'flower-leaf': Offset(35, 335),
  'head': Offset(196, 150),
  'ear-left': Offset(70, 190),
  'ear-right': Offset(325, 175),
  'eye-left': Offset(160, 190),
  'cheek-left': Offset(146, 226),
  'trunk': Offset(196, 320),
  'tusk-left': Offset(160, 280),
  'elephant-body': Offset(120, 300),
  'leg-left': Offset(150, 350),
  'leg-right': Offset(250, 350),
  'tail': Offset(330, 315),
  'tail-tuft': Offset(333, 338),
  'balloon': Offset(338, 110),
};

void main() {
  final art = babyElephantArt;

  test('taps land on the region a child sees', () {
    for (final entry in _taps.entries) {
      final hit = art.regionAt(entry.value);
      expect(hit?.id, entry.key, reason: 'tap at ${entry.value}');
    }
  });

  test('every colourable region has its own stable id', () {
    final ids = art.regions.map((r) => r.id).toList();
    expect(ids.length, ids.toSet().length);
    expect(art.regionIds.length, 37);
  });

  test('printed details are locked: taps slide off them', () {
    // The pupil and the eye shine sit on top of the eye. A child tapping the
    // eye must colour the eye, never the printed pupil.
    expect(art.regionAt(const Offset(169, 180))?.id, 'eye-left');
    expect(art.regionAt(const Offset(223, 180))?.id, 'eye-right');
    expect(art.regionAt(const Offset(172, 175))?.id, 'eye-left');
    // Nothing on the page is a locked region that can be filled.
    expect(
      art.regions.where((r) => r.locked && r.colourable),
      isEmpty,
    );
  });

  test('every colourable region can be reached by a finger', () {
    for (final region in art.colourableRegions) {
      final point = art.visiblePointOf(region);
      expect(point, isNotNull, reason: '${region.id} is never visible');
      expect(art.regionAt(point!)?.id, region.id);
      expect(interiorPointOf(region), isNotNull, reason: region.id);
    }
  });

  test('regions never overlap by accident: each id maps to one area', () {
    // Two different taps inside the same region must resolve to that region.
    for (final id in const ['head', 'trunk', 'balloon', 'hill-front']) {
      final region = art.regions.firstWhere((r) => r.id == id);
      final a = art.visiblePointOf(region)!;
      final b = Offset(
        a.dx + region.bounds.width * 0.1,
        a.dy + region.bounds.height * 0.1,
      );
      expect(art.regionAt(a)?.id, id);
      if (region.contains(b)) expect(art.regionAt(b)?.id, id);
    }
  });

  test('a tap outside the paper fills nothing', () {
    expect(art.regionAt(const Offset(-30, -30)), isNull);
    expect(art.regionAt(const Offset(500, 500)), isNull);
  });

  test('all geometry stays inside the 400 x 400 viewBox', () {
    final page = Offset.zero & art.viewBox;
    for (final region in art.regions) {
      expect(page.inflate(2).contains(region.bounds.topLeft), isTrue,
          reason: region.id);
      expect(page.inflate(2).contains(region.bounds.bottomRight), isTrue,
          reason: region.id);
      expect(region.strokeWidth, inInclusiveRange(0, 10), reason: region.id);
    }
  });
}
