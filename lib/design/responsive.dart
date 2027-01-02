import 'package:flutter/material.dart';

import 'tokens.dart';

export 'tokens.dart';

/// Landscape-first responsive rules (see `docs/design-system.md` §9.1).
///
/// The app is held sideways, so breakpoints are chosen on the **shortest
/// side**: a 1280×720 phone and a 1024×600 tablet then behave relative to
/// their height, which is what actually limits how much fits on screen.
///
/// Every rule here is a pure function of [Size] with a thin `BuildContext`
/// wrapper, so layout maths is unit-testable without mounting a widget tree.
enum Breakpoint {
  /// < 360 dp shortest side — small phone in landscape.
  compact,

  /// 360–599 dp — ordinary phone in landscape (640×360, 800×480 …).
  phone,

  /// 600–899 dp — small tablet (1024×600).
  tablet,

  /// ≥ 900 dp — large tablet (1280×800 and up).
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

/// Below this height a landscape frame is too short for the tall furniture
/// (labels under every nav icon, generous header blocks, 24 dp of padding).
const double kCompactHeightLimit = 420;

bool isCompactHeightForSize(Size size) => size.height < kCompactHeightLimit;

bool isCompactHeight(BuildContext context) =>
    isCompactHeightForSize(MediaQuery.sizeOf(context));

/// Bottom navigation height: 64 normally, 60 in a short frame.
double navBarHeightForSize(Size size) =>
    isCompactHeightForSize(size) ? 60 : 64;

double navBarHeight(BuildContext context) =>
    navBarHeightForSize(MediaQuery.sizeOf(context));

/// Touch targets: ≥ 48 dp absolute, ≥ 56 dp for anything tapped repeatedly
/// (children miss small targets, especially mid-gesture).
const double kMinTapTarget = 48;
const double kChildTapTarget = 56;

/// A screen-filling layout that never overflows a short landscape frame:
/// optional fixed [header], then either a flexing content area or a scroller.
class LandscapeColumn extends StatelessWidget {
  const LandscapeColumn({
    super.key,
    required this.children,
    this.header,
    this.padding,
    this.scrollable = false,
  });

  /// Fixed-height furniture above the content (character header, ribbon …).
  final Widget? header;

  /// Typically a single `Expanded` grid or list.
  final List<Widget> children;

  final EdgeInsetsGeometry? padding;

  /// When true the children scroll; the safe default for screens that are not
  /// just one grid.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final insets = padding ?? screenInsets(context);
    final body = scrollable
        ? ListView(padding: insets, children: children)
        : Padding(
            padding: insets,
            child: Column(children: children),
          );
    if (header == null) return body;
    return Column(
      children: [
        header!,
        Expanded(child: body),
      ],
    );
  }
}
