import 'dart:ui';

import 'vector_art.dart';

/// One thing that is wrong with an illustration, with the region it belongs
/// to. Validation results are printed verbatim by the test suite, so a broken
/// illustration says exactly how to fix it.
class VectorIssue {
  const VectorIssue(this.regionId, this.message);
  final String regionId;
  final String message;
  @override
  String toString() => '[$regionId] $message';
}

/// The outcome of a validation pass.
class VectorValidation {
  const VectorValidation(this.issues);
  final List<VectorIssue> issues;

  bool get ok => issues.isEmpty;
  List<String> get messages => issues.map((i) => i.toString()).toList();
}

final RegExp _kebab = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

/// Quality gate for vector artwork. This is what stops "hundreds of low
/// quality repetitive shapes" from ever reaching a child:
///
/// * ids are unique, stable and kebab-case;
/// * every colourable region is a **closed** path with a real fill;
/// * regions stay inside the viewBox and are large enough for a small finger;
/// * every colourable region can actually be reached by a tap (nothing is
///   completely buried under a later shape);
/// * outlines are one consistent, readable weight;
/// * the drawing is built from curves, in a sensible number of regions.
VectorValidation validateVectorArt(
  VectorArt art, {
  int minColourable = 8,
  int maxRegions = 80,
  double minRegionArea = 150,
  double minOutline = 2,
  double maxOutline = 10,
  double boundsTolerance = 1.5,
  double minCurvedShare = 0.6,
}) {
  final issues = <VectorIssue>[];
  final ids = <String>{};
  final viewBoxRect = Offset.zero & art.viewBox;

  for (final region in art.regions) {
    final id = region.id;
    if (!_kebab.hasMatch(id)) {
      issues.add(VectorIssue(id, 'id must be kebab-case (a-z, 0-9, dashes)'));
    }
    if (!ids.add(id)) {
      issues.add(VectorIssue(id, 'duplicate region id'));
    }
    if (region.bounds.isEmpty) {
      issues.add(VectorIssue(id, 'region has no geometry'));
      continue;
    }
    if (!viewBoxRect.inflate(boundsTolerance).contains(region.bounds.topLeft) ||
        !viewBoxRect
            .inflate(boundsTolerance)
            .contains(region.bounds.bottomRight)) {
      issues.add(VectorIssue(
        id,
        'region leaves the viewBox (${region.bounds})',
      ));
    }
    if (region.subpaths > 12) {
      issues.add(VectorIssue(
        id,
        'too many sub-paths (${region.subpaths}); one region should stay '
            'large and simple',
      ));
    }
    if (region.colourable) {
      if (!region.closed) {
        issues.add(VectorIssue(id, 'colourable region must be a closed path'));
      }
      if (region.area < minRegionArea) {
        issues.add(VectorIssue(
          id,
          'region is too small to colour (${region.area.toStringAsFixed(0)} '
              'sq units, need $minRegionArea)',
        ));
      }
    } else if (region.strokeWidth == 0 && region.defaultFill.a == 0) {
      issues.add(VectorIssue(
        id,
        'printed detail has neither a fill nor an outline — it would be '
            'invisible',
      ));
    }
    final stroke = region.strokeWidth;
    if (stroke > 0 && (stroke < minOutline || stroke > maxOutline)) {
      issues.add(VectorIssue(
        id,
        'outline ${stroke}pt is outside the readable $minOutline-$maxOutline '
            'range',
      ));
    }
  }

  final colourable = art.colourableRegions.toList();
  if (colourable.length < minColourable) {
    issues.add(VectorIssue(
      '-',
      'only ${colourable.length} colourable regions; a page needs at least '
          '$minColourable to be worth colouring',
    ));
  }
  if (art.regions.length > maxRegions) {
    issues.add(VectorIssue(
      '-',
      '${art.regions.length} regions is above the $maxRegions limit — the '
          'engine must stay readable, not repetitive',
    ));
  }

  // Every colourable region must be tappable somewhere: sample the interior
  // and require at least one point that hit-tests back to itself.
  for (final region in colourable) {
    var reachable = false;
    for (var iy = 1; iy <= 6 && !reachable; iy++) {
      for (var ix = 1; ix <= 6 && !reachable; ix++) {
        final p = Offset(
          region.bounds.left + region.bounds.width * ix / 7,
          region.bounds.top + region.bounds.height * iy / 7,
        );
        if (!region.contains(p)) continue;
        if (art.regionAt(p)?.id == region.id) reachable = true;
      }
    }
    if (!reachable) {
      issues.add(VectorIssue(
        region.id,
        'can never be tapped — it is fully covered by a later region',
      ));
    }
  }

  if (colourable.isNotEmpty) {
    final curved = colourable.where((r) => r.hasCurves).length;
    final share = curved / colourable.length;
    if (share < minCurvedShare) {
      issues.add(VectorIssue(
        '-',
        'only ${(share * 100).round()}% of regions use curves; children get '
            'smooth outlines, not polygons',
      ));
    }
  }

  return VectorValidation(issues);
}
