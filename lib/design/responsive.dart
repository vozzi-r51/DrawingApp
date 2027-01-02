import 'package:flutter/material.dart';

import 'tokens.dart';

export 'tokens.dart';

/// Portrait responsive rules.
///
/// The app is held upright (R2), so the width is what decides how many cards
/// fit across a phone: 360 dp gives two, a small tablet gives three.
///
/// Every rule here is a pure function of [Size] with a thin `BuildContext`
/// wrapper, so layout maths is unit-testable without mounting a widget tree.
enum Breakpoint {
  /// < 360 dp wide — a small phone.
  compact,

  /// 360–599 dp wide — an ordinary phone (360×740, 400×800 …).
  phone,

  /// 600–899 dp — a small tablet held upright.
  tablet,

  /// ≥ 900 dp — a large tablet upright.
  large,
}

Breakpoint breakpointFor(Size size) {
  final shortest = size.shortestSide;
  if (shortest < 360) return Breakpoint.compact;
  if (shortest < 600) return Breakpoint.phone;
  if (shortest < 900) return Breakpoint.tablet;
  return Breakpoint.large;
}

/// Minimum width a grid card may have before another column is dropped.
double minCardWidth(Breakpoint breakpoint) => switch (breakpoint) {
      Breakpoint.compact => 120,
      Breakpoint.phone => 148,
      Breakpoint.tablet => 172,
      Breakpoint.large => 190,
    };

/// Screen edge inset per breakpoint: 12 / 16 / 24 / 32.
double edgeInset(Breakpoint breakpoint) => switch (breakpoint) {
      Breakpoint.compact => Space.s3,
      Breakpoint.phone => Space.s4,
      Breakpoint.tablet => Space.s5,
      Breakpoint.large => Space.s6,
    };

EdgeInsets insetsForSize(Size size, {double top = 0, double bottom = Space.s4}) {
  final edge = edgeInset(breakpointFor(size));
  return EdgeInsets.fromLTRB(edge, top, edge, bottom);
}

EdgeInsets screenInsets(BuildContext context, {double top = 0}) =>
    insetsForSize(MediaQuery.sizeOf(context), top: top);

/// How many card columns fit in [width].
///
/// Never fewer than 2 — a single column reads as a list, which is exactly the
/// "worksheet" feel the redesign is moving away from — and never more than 6.
int contentColumns(
  double width, {
  required double minCard,
  double gutter = Space.s3,
}) {
  if (!width.isFinite || width <= 0) return 2;
  final columns = ((width + gutter) / (minCard + gutter)).floor();
  return columns.clamp(2, 6);
}

/// The delegate every content grid uses, so a card never stretches into a slab
/// on a wide screen (the "fixed 2 columns everywhere" problem).
///
/// [maxCard] is the widest a card may get; Flutter then fits as many columns as
/// the frame allows. [minCard] tracks the device class so a phone does not end
/// up with 148 dp cards it cannot show.
SliverGridDelegate gridDelegateForSize(
  Size size, {
  required double maxCard,
  double aspect = 1,
  double gutter = Space.s3,
}) {
  final floor = minCardWidth(breakpointFor(size));
  return SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: maxCard < floor ? floor : maxCard,
    mainAxisSpacing: gutter,
    crossAxisSpacing: gutter,
    childAspectRatio: aspect,
  );
}

SliverGridDelegate appGridDelegate(
  BuildContext context, {
  required double maxCard,
  double aspect = 1,
  double gutter = Space.s3,
}) =>
    gridDelegateForSize(
      MediaQuery.sizeOf(context),
      maxCard: maxCard,
      aspect: aspect,
      gutter: gutter,
    );

/// Touch targets: ≥ 48 dp absolute, ≥ 56 dp for anything tapped repeatedly
/// (children miss small targets, especially mid-gesture). The primary doors on
/// Home are far bigger still — they are the whole card.
const double kMinTapTarget = 48;
const double kChildTapTarget = 56;
