import 'package:flutter/material.dart';

/// The app-wide "soft 3D" look: warm cream depth, rounded corners,
/// layered gradients and pressable cards that really look pressed.
///
/// Everything here is drawn with Flutter primitives (gradients, soft
/// double shadows, highlights) — no image assets, so it stays fast on
/// low-end phones and works fully offline.
class K3D {
  K3D._();

  // ---- Palette (warm, child friendly) ----------------------------------
  static const Color cream = Color(0xFFFFF6E9);
  static const Color creamDeep = Color(0xFFF6E3C7);
  static const Color ink = Color(0xFF4A3728);
  static const Color inkSoft = Color(0xFF7A6350);
  static const Color peach = Color(0xFFFF9E7A);
  static const Color mango = Color(0xFFFFC24B);
  static const Color mint = Color(0xFF7FD8A2);
  static const Color sky = Color(0xFF7FC4F5);
  static const Color grape = Color(0xFFB79CF0);
  static const Color rose = Color(0xFFF79AB8);

  /// Background gradient used behind every screen.
  static const List<Color> bgGradient = [
    Color(0xFFFFFBF2),
    Color(0xFFFFEFD8),
    Color(0xFFFDE7D6),
  ];

  /// Per-section accent colours, so each activity has its own identity.
  static const Map<String, List<Color>> section = {
    'draw': [Color(0xFFFF9E7A), Color(0xFFFF7BA8)],
    'designs': [Color(0xFF7FC4F5), Color(0xFFB79CF0)],
    'games': [Color(0xFFFFC24B), Color(0xFFFF9E7A)],
    'stories': [Color(0xFFB79CF0), Color(0xFF7FC4F5)],
    'skills': [Color(0xFF7FD8A2), Color(0xFF7FC4F5)],
    'learn': [Color(0xFFFFC24B), Color(0xFF7FD8A2)],
    'gallery': [Color(0xFFF79AB8), Color(0xFFB79CF0)],
    'colour': [Color(0xFF7FD8A2), Color(0xFFFFC24B)],
    'islands': [Color(0xFF7FD8A2), Color(0xFF3E8E5A)],
  };

  static List<Color> colorsFor(String id) =>
      section[id] ?? const [Color(0xFFFFC24B), Color(0xFFFF9E7A)];

  /// Soft outer shadow + inner light edge = "3D" without heavy blur.
  static List<BoxShadow> depth({double blur = 16, double y = 8}) => [
        BoxShadow(
          color: const Color(0xFF8A6A4B).withValues(alpha: 0.22),
          blurRadius: blur,
          offset: Offset(0, y),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.85),
          blurRadius: 6,
          offset: const Offset(-2, -2),
        ),
      ];

  static BorderRadius get radius => BorderRadius.circular(26);

  /// Extra leading for Nastaliq. Not a type-scale change: the font sizes are
  /// identical in both languages, only the line boxes grow.
  static const double _urduLeading = 1.6;

  /// One type scale for both languages, with the font family named on every
  /// style so a theme merge can never quietly drop it.
  static TextTheme _textTheme(String family, double? leading) => TextTheme(
        headlineMedium: TextStyle(
          fontFamily: family,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          color: ink,
          height: leading,
        ),
        titleLarge: TextStyle(
          fontFamily: family,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: ink,
          height: leading,
        ),
        titleMedium: TextStyle(
          fontFamily: family,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: ink,
          height: leading,
        ),
        bodyMedium: TextStyle(
            fontFamily: family, fontSize: 15, color: inkSoft, height: leading),
        bodyLarge: TextStyle(
            fontFamily: family, fontSize: 17, color: ink, height: leading),
      );

  /// The fonts we ship. Asked for by name so a device without them cannot
  /// quietly substitute something else (Android has no Nastaliq by default).
  static const String fontEnglish = 'Fredoka';
  static const String fontUrdu = 'NotoNastaliqUrdu';

  /// The app theme.
  ///
  /// [urdu] switches to the bundled Nastaliq face and gives it the extra
  /// leading it needs: Nastaliq hangs far below the baseline, so a Latin line
  /// height slices the tails off letters. The type scale itself never changes.
  static ThemeData theme({bool urdu = false}) {
    final base = ColorScheme.fromSeed(
      seedColor: peach,
      primary: const Color(0xFFF2734F),
      secondary: grape,
      surface: cream,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: base,
      scaffoldBackgroundColor: cream,
      fontFamily: urdu ? fontUrdu : fontEnglish,
      fontFamilyFallback: const [
        // Urdu friendly fonts available on the device; graceful fallback.
        'Noto Nastaliq Urdu',
        'Noto Naskh Arabic',
        'Roboto',
      ],
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      textTheme:
          _textTheme(urdu ? fontUrdu : fontEnglish, urdu ? _urduLeading : null),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: ink,
        titleTextStyle: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w900,
          color: ink,
          height: urdu ? _urduLeading : null,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: peach.withValues(alpha: 0.25),
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: ink),
        ),
      ),
    );
  }
}

/// Full-screen 3D background: warm gradient plus two soft glows.
class Screen3D extends StatelessWidget {
  const Screen3D({super.key, required this.child, this.accent});

  final Widget child;
  final String? accent;

  @override
  Widget build(BuildContext context) {
    final glow = accent == null ? K3D.mango : K3D.colorsFor(accent!).first;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: K3D.bgGradient,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: -50,
            child: _Glow(color: glow.withValues(alpha: 0.28), size: 240),
          ),
          Positioned(
            bottom: -90,
            left: -60,
            child: _Glow(color: K3D.grape.withValues(alpha: 0.20), size: 260),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// A raised, rounded card with a light top edge and a soft shadow.
class DepthCard extends StatelessWidget {
  const DepthCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.colors,
    this.onTap,
    this.locked = false,
    this.radius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final List<Color>? colors;
  final VoidCallback? onTap;
  final bool locked;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius ?? 26);
    final fill = colors ??
        const [Colors.white, Color(0xFFFFFBF3)];
    return Opacity(
      opacity: locked ? 0.55 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: fill,
          ),
          boxShadow: K3D.depth(),
          border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.5),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: r,
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// A chunky 3D button: presses down when tapped (a child sees the
/// button physically move, which makes tap feedback obvious).
class Button3D extends StatefulWidget {
  const Button3D({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.colors,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final List<Color>? colors;
  final bool expand;

  @override
  State<Button3D> createState() => _Button3DState();
}

class _Button3DState extends State<Button3D> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.colors ?? const [K3D.peach, Color(0xFFFF7BA8)];
    final pressed = _down && widget.onPressed != null;
    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 110),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
      transform: Matrix4.translationValues(0, pressed ? 4 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: c,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
        boxShadow: pressed
            ? const []
            : [
                BoxShadow(
                  color: c.last.withValues(alpha: 0.45),
                  blurRadius: 0,
                  offset: const Offset(0, 5),
                ),
                BoxShadow(
                  color: c.last.withValues(alpha: 0.30),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, color: Colors.white, size: 22),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              widget.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onPressed?.call();
      },
      child: child,
    );
  }
}

/// Small round badge used for lock icons and star counts.
class Badge3D extends StatelessWidget {
  const Badge3D({super.key, required this.child, this.color});
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? K3D.mango;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: 0.45),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Big emoji in a soft 3D circle — used for menu tiles.
class Icon3D extends StatelessWidget {
  const Icon3D({super.key, required this.emoji, this.size = 54, this.colors});
  final String emoji;
  final double size;
  final List<Color>? colors;

  @override
  Widget build(BuildContext context) {
    final c = colors ?? const [Color(0xFFFFE3B0), Color(0xFFFFD08A)];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: c,
        ),
        boxShadow: K3D.depth(blur: 10, y: 5),
        border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 2),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}

/// The shared 1-2-3 progress bar (games' levels and Art Lab's steps).
/// Done dots turn mint with a tick, the current one is a wide amber pill,
/// the ones still to come stay white. Tapping is deliberately disabled —
/// steps are earned, never chosen.
class ThreeStepBar extends StatelessWidget {
  const ThreeStepBar({
    super.key,
    required this.current,
    this.count = 3,
  });

  /// 1-based number of the step the child is on.
  final int current;

  /// How many dots to draw.
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 1; i <= count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: i == current ? 34 : 22,
              height: 22,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i < current
                    ? K3D.mint
                    : i == current
                        ? K3D.mango
                        : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: K3D.depth(blur: 8, y: 3),
              ),
              child: Text(
                i < current ? '✓' : '$i',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: i == current ? Colors.white : K3D.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
