import 'package:flutter/material.dart';

/// Design tokens — the single source of truth for the app's visual language.
///
/// These are **additive**: `theme3d.dart` still drives every screen that has not
/// been migrated yet, and it uses the *same* hexadecimal values, so moving a
/// screen onto tokens changes no pixel. Screens migrate here phase by phase
/// (see `docs/ui-ux-blueprint.md` §11).
///
/// Rules enforced by tests in `test/design_system_test.dart`:
/// * body text keeps ≥ 4.5:1 contrast on paper,
/// * every island has exactly one accent,
/// * the radius family is 12 / 20 / 28 / pill — no other values.
class Palette {
  const Palette._();

  // Paper neutrals ---------------------------------------------------------
  static const Color paper0 = Color(0xFFFFFBF3); // canvas / sheet surface
  static const Color paper1 = Color(0xFFFFF6E9); // app background (K3D.cream)
  static const Color paper2 = Color(0xFFF6E3C7); // sunken areas (K3D.creamDeep)
  static const Color paperEdge = Color(0xFFE8D3B4); // 1.5 dp cut edge

  // Ink --------------------------------------------------------------------
  static const Color ink900 = Color(0xFF3A2B20); // headings
  static const Color ink700 = Color(0xFF4A3728); // body strong (K3D.ink)
  static const Color ink500 = Color(0xFF7A6350); // secondary (K3D.inkSoft)
  static const Color ink300 = Color(0xFFA8968A); // disabled / hints

  // Actions ----------------------------------------------------------------
  static const Color peach = Color(0xFFFF9E7A);
  static const Color peachDeep = Color(0xFFE85F3C); // white text allowed
  static const Color mango = Color(0xFFFFC24B); // stars, rewards
  static const Color mint = Color(0xFF7FD8A2); // success, completed
  static const Color sky = Color(0xFF7FC4F5); // information, colouring
  static const Color grape = Color(0xFFB79CF0); // stories
  static const Color rose = Color(0xFFF79AB8); // gallery

  // Semantic ---------------------------------------------------------------
  static const Color error = Color(0xFFC4452F); // parent area / save failure
  static const Color locked = ink300;
  static const Color paperWhite = Color(0xFFFFFFFF); // colouring pages

  // Action roles -----------------------------------------------------------
  // Measured contrast (WCAG 2.1) so screens cannot guess:
  //   ink900 on peach      6.7:1  → default label on a light fill
  //   ink900 on peachDeep  4.0:1  → large/bold labels only
  //   white  on peachDeep  3.4:1  → large labels only (≥ 19 dp bold)
  //   white  on peach      2.0:1  → never text, tint/shape only
  static const Color primary = peachDeep;
  static const Color primaryLight = peach;
  static const Color onPrimary = paperWhite; // large labels only
  static const Color onPrimaryLight = ink900; // default button label

  /// The smallest bold label that may sit on [primary] with white text.
  static const double largeLabelMinSize = 19;

  // Islands ----------------------------------------------------------------

  /// The seven island accents. One accent per world, never two on one screen.
  static const Map<String, Color> islandAccent = {
    'colour-kingdom': Color(0xFFE85F3C),
    'animal-forest': Color(0xFF3E8E5A),
    'nature-garden': Color(0xFF7FB069),
    'shape-island': Color(0xFF4A7BC8),
    'space-galaxy': Color(0xFF5B4B8A),
    'storybook-land': Color(0xFFB7793F),
    'inventors-lab': Color(0xFF3F8C8C),
  };

  static const Map<String, Color> islandTint = {
    'colour-kingdom': Color(0xFFFFE3D6),
    'animal-forest': Color(0xFFDDF0E2),
    'nature-garden': Color(0xFFE6F2DC),
    'shape-island': Color(0xFFDEE9FA),
    'space-galaxy': Color(0xFFE4DFF5),
    'storybook-land': Color(0xFFF6E7D3),
    'inventors-lab': Color(0xFFD8EFEF),
  };

  /// Legacy section keys still passed by unmigrated screens
  /// (`K3D.section` in `theme3d.dart`) mapped onto the island that owns them.
  /// Studios and utilities (`draw`, `games`, `gallery`, `skills`) are not
  /// islands, so they intentionally fall through to [peachDeep].
  static const Map<String, String> islandAlias = {
    'colour': 'colour-kingdom',
    'animals': 'animal-forest',
    'nature': 'nature-garden',
    'shapes': 'shape-island',
    'space': 'space-galaxy',
    'stories': 'storybook-land',
    'storybook': 'storybook-land',
    'inventors': 'inventors-lab',
  };

  static Color accentFor(String id) =>
      islandAccent[id] ??
      islandAccent[islandAlias[id] ?? ''] ??
      peachDeep;

  static Color tintOf(String id) =>
      islandTint[id] ?? islandTint[islandAlias[id] ?? ''] ?? paper0;

  static Color tintFor(String id) => tintOf(id);
}

/// Spacing scale — 4-based, six steps. No other values are allowed.
class Space {
  const Space._();
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 24;
  static const double s6 = 32;
  static const double s7 = 48;
}

/// Corner family — 12 / 20 / 28 / pill.
class Radii {
  const Radii._();
  static const double sm = 12;
  static const double md = 20;
  static const double lg = 28;
  static const double pill = 999;

  /// Studio canvas corner: 24 with a 2 dp paper edge (design-system §4.3).
  static const double canvas = 24;

  static BorderRadius get rSm => BorderRadius.circular(sm);
  static BorderRadius get rMd => BorderRadius.circular(md);
  static BorderRadius get rLg => BorderRadius.circular(lg);
  static BorderRadius get rPill => BorderRadius.circular(pill);
}

/// Elevation family — one light source (upper-left), warm shadow only.
///
/// e0 flat · e1 resting · e2 raised · e3 floating.
class Elevation {
  const Elevation._();

  static const List<BoxShadow> e0 = <BoxShadow>[];

  static List<BoxShadow> e1 = [
    BoxShadow(
      color: const Color(0xFF5A3E28).withValues(alpha: 0.14),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.white.withValues(alpha: 0.80),
      blurRadius: 1,
      offset: const Offset(0, -1),
    ),
  ];

  static List<BoxShadow> e2 = [
    BoxShadow(
      color: const Color(0xFF5A3E28).withValues(alpha: 0.18),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: Colors.white.withValues(alpha: 0.85),
      blurRadius: 2,
      offset: const Offset(0, -1),
    ),
  ];

  static List<BoxShadow> e3 = [
    BoxShadow(
      color: const Color(0xFF5A3E28).withValues(alpha: 0.22),
      blurRadius: 36,
      offset: const Offset(0, 16),
    ),
    BoxShadow(
      color: Colors.white.withValues(alpha: 0.85),
      blurRadius: 2,
      offset: const Offset(0, -1),
    ),
  ];
}

/// Type scale — six steps (see `docs/design-system.md` §3.2).
///
/// Urdu (Nastaliq) needs a taller line and a slightly larger optical size:
/// use [TypeScale.forLanguage] rather than the raw styles in new screens.
class TypeScale {
  const TypeScale._();

  static const TextStyle display = TextStyle(
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: Palette.ink900,
  );

  static const TextStyle title = TextStyle(
    fontSize: 26,
    height: 32 / 26,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    color: Palette.ink900,
  );

  static const TextStyle heading = TextStyle(
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w700,
    color: Palette.ink700,
  );

  static const TextStyle body = TextStyle(
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w500,
    color: Palette.ink700,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: Palette.ink500,
  );

  static const TextStyle micro = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    color: Palette.ink500,
  );

  /// Supported system text-scale range (design-system §3.2). `main.dart`
  /// clamps to exactly this window.
  static const double minScale = 0.9;
  static const double maxScale = 1.5;

  /// Urdu variant of a Latin style: Nastaliq needs ~1.55× the line height and
  /// +2 px optical size, and must never be letter-spaced.
  static TextStyle forLanguage(TextStyle style, {required bool urdu}) {
    if (!urdu) return style;
    final size = (style.fontSize ?? 17) + 2;
    return style.copyWith(
      fontSize: size,
      height: ((style.fontSize ?? 17) * (style.height ?? 1.4) * 1.55) / size,
      letterSpacing: 0,
    );
  }
}

/// Motion tokens — durations and curves, one family.
class MotionTokens {
  const MotionTokens._();

  static const Duration tap = Duration(milliseconds: 90);
  static const Duration quick = Duration(milliseconds: 140);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration emphasis = Duration(milliseconds: 320);
  static const Duration camera = Duration(milliseconds: 620);
  static const Duration cameraEnter = Duration(milliseconds: 720);
  static const Duration reveal = Duration(milliseconds: 900);

  static const Curve tapCurve = Curves.easeOut;
  static const Curve quickCurve = Curves.easeOut;
  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasisCurve = Curves.easeInOutCubic;
  static const Curve cameraCurve = Curves.easeInOutQuart;
  static const Curve revealCurve = Curves.easeOutCubic;
}
