import 'package:flutter/material.dart';

import '../responsive.dart';
import '../tokens.dart';

/// WCAG 2.1 contrast between two opaque colours.
double contrastBetween(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// The label colour that is actually readable on [fill].
///
/// The palette is warm and light, so "white on brand" is often wrong: white on
/// `peach.deep` is 3.4:1, legal for large bold labels only. A fill that cannot
/// carry white text gets `ink.900` instead (design-system §2.1).
Color labelOn(Color fill) {
  if (contrastBetween(fill, Palette.paperWhite) >= 4.5) return Palette.paperWhite;
  return Palette.ink900;
}

/// Whether [on] over [fill] is only safe at large label sizes.
bool needsLargeLabelOnly(Color on, Color fill) =>
    contrastBetween(on, fill) < 4.5;

/// The best of the two label colours for [fill].
Color bestLabelOn(Color fill) {
  final white = contrastBetween(fill, Palette.paperWhite);
  final ink = contrastBetween(fill, Palette.ink900);
  return white >= ink ? Palette.paperWhite : Palette.ink900;
}

/// A fill that can carry a readable label at body size.
///
/// Island accents are chosen for personality, not contrast: `peach.deep`
/// (#E85F3C) tops out at 4.0:1 against either label colour. Rather than ship a
/// button a child cannot read, the fill is stepped 8 % at a time toward
/// `ink.900` until a label clears 4.5:1. Accents that already pass are returned
/// untouched, so most buttons keep their exact island hue.
Color textSafeFill(Color accent) {
  if (!needsLargeLabelOnly(bestLabelOn(accent), accent)) return accent;
  var candidate = accent;
  for (var i = 0; i < 10; i++) {
    candidate = Color.lerp(candidate, Palette.ink900, 0.08)!;
    if (!needsLargeLabelOnly(bestLabelOn(candidate), candidate)) {
      return candidate;
    }
  }
  return Palette.ink900;
}

enum AppButtonSize {
  /// 64 dp face — the single hero action on a screen.
  hero,

  /// 56 dp face — ordinary actions.
  primary,

  /// 48 dp face — secondary actions.
  standard,
}

extension AppButtonSizeSpec on AppButtonSize {
  /// Face height, excluding the 3 dp thickness edge.
  double get height => switch (this) {
        AppButtonSize.hero => 64,
        AppButtonSize.primary => 56,
        AppButtonSize.standard => 48,
      };

  double get horizontalPadding => switch (this) {
        AppButtonSize.hero => Space.s6,
        AppButtonSize.primary => Space.s5,
        AppButtonSize.standard => 20,
      };

  TextStyle get textStyle => switch (this) {
        AppButtonSize.hero => TypeScale.heading,
        AppButtonSize.primary =>
          TypeScale.body.copyWith(fontWeight: FontWeight.w700),
        AppButtonSize.standard => TypeScale.body,
      };

  /// Face + 3 dp edge: the whole thing still clears the 48 dp tap floor.
  double get totalHeight => height + 3;
}

enum AppButtonVariant {
  /// Accent fill with an automatically readable label.
  filled,

  /// Soft accent tint with an ink label — the default inside grids.
  tonal,

  /// Paper fill with an accent outline.
  outline,

  /// No fill and no shadow: tertiary, inline actions.
  ghost,
}

/// The app's only button (design-system §5.1).
///
/// A pill with a 1.5 dp ink outline, a warm `e2` shadow and a crisp 3 dp
/// "thickness" edge underneath. Pressing translates the face down 2 dp, drops
/// the shadow to `e1` and shortens the edge — the button physically squashes
/// rather than glowing.
///
/// States: rest · pressed · [loading] (three paper dots, inert) · [locked]
/// (padlock, calls [onLocked] and never [onPressed]) · disabled (45 %, no
/// shadow, no outline).
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.size = AppButtonSize.primary,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.accent,
    this.loading = false,
    this.locked = false,
    this.onLocked,
    this.expand = false,
    this.semanticLabel,
    this.trailing,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonSize size;
  final AppButtonVariant variant;
  final IconData? icon;
  final Color? accent;
  final bool loading;
  final bool locked;

  /// Called instead of [onPressed] when [locked] — it explains, it is never a
  /// dialog and never a dead tap.
  final VoidCallback? onLocked;

  /// Stretch to the available width (sheets, empty states).
  final bool expand;

  final String? semanticLabel;
  final Widget? trailing;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _disabled =>
      widget.onPressed == null && !widget.locked && !widget.loading;

  bool get _inert => widget.loading || widget.locked || widget.onPressed == null;

  void _down(TapDownDetails _) {
    if (_inert) return;
    setState(() => _pressed = true);
  }

  void _cancel() {
    if (!_pressed) return;
    setState(() => _pressed = false);
  }

  void _activate() {
    if (_pressed) setState(() => _pressed = false);
    if (widget.loading) return;
    if (widget.locked) {
      widget.onLocked?.call();
      return;
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent ?? Palette.primary;
    final colours = _colours(accent);

    Widget body;
    if (widget.loading) {
      body = const Center(
        widthFactor: 1,
        child: PaperDots(count: 3, dot: 7, colour: Palette.ink700),
      );
    } else {
      final glyph = widget.locked ? Icons.lock_rounded : widget.icon;
      final pieces = <Widget>[
        if (glyph != null) ...[
          Icon(glyph,
              size: (widget.size.textStyle.fontSize ?? 17) + 5,
              color: colours.label),
          const SizedBox(width: Space.s2),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: widget.size.textStyle.copyWith(color: colours.label),
          ),
        ),
        if (widget.trailing != null) ...[
          const SizedBox(width: Space.s2),
          widget.trailing!,
        ],
      ];
      // One flex row only: nesting a min-size Row inside another Row passes
      // unbounded width down to the Flexible and trips "children have non-zero
      // flex but incoming width constraints are unbounded".
      //
      // The row is *not* reversed for RTL — a Row already lays its first child
      // out on the right in RTL, so reversing here would put the icon back on
      // the left (design-system §5.1: icon leads in LTR, follows in RTL).
      body = Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: pieces,
      );
    }

    final face = AnimatedContainer(
      key: const ValueKey('app-button-face'),
      duration: MotionTokens.tap,
      curve: MotionTokens.tapCurve,
      height: widget.size.height,
      width: widget.expand ? double.infinity : null,
      padding: EdgeInsets.symmetric(horizontal: widget.size.horizontalPadding),
      transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
      decoration: BoxDecoration(
        color: colours.fill,
        borderRadius: Radii.rPill,
        border: colours.outline == null
            ? null
            : Border.all(color: colours.outline!, width: 1.5),
        boxShadow: _disabled || _pressed
            ? Elevation.e0
            : [
                ...Elevation.e2,
                if (colours.edge != null)
                  BoxShadow(
                    color: colours.edge!,
                    offset: Offset(0, _pressed ? 1 : 3),
                    blurRadius: 0,
                  ),
              ],
      ),
      child: body,
    );

    final content = Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: face,
    );

    final interactive = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _down,
      onTapUp: (_) => _activate(),
      onTapCancel: _cancel,
      child: MouseRegion(
        cursor: _inert ? SystemMouseCursors.basic : SystemMouseCursors.click,
        child: _disabled ? Opacity(opacity: 0.45, child: content) : content,
      ),
    );

    return Semantics(
      button: true,
      enabled: !_inert,
      label: widget.semanticLabel ?? widget.label,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kMinTapTarget),
          child: interactive,
        ),
      ),
    );
  }

  _ButtonColours _colours(Color accent) {
    switch (widget.variant) {
      case AppButtonVariant.filled:
        final fill = textSafeFill(accent);
        return _ButtonColours(
          fill: fill,
          label: _disabled ? Palette.ink300 : bestLabelOn(fill),
          edge: _disabled ? null : Color.lerp(fill, Palette.ink900, 0.30),
          outline: _disabled ? null : Palette.ink700,
        );
      case AppButtonVariant.tonal:
        return _ButtonColours(
          fill: Color.lerp(accent, Palette.paper0, 0.86)!,
          label: _disabled ? Palette.ink300 : Palette.ink900,
          edge: _disabled ? null : Color.lerp(accent, Palette.paper0, 0.45),
          outline:
              _disabled ? null : Palette.ink700.withValues(alpha: 0.35),
        );
      case AppButtonVariant.outline:
        return _ButtonColours(
          fill: Palette.paper0,
          label: _disabled ? Palette.ink300 : Palette.ink900,
          edge: _disabled ? null : Palette.paperEdge,
          outline: _disabled ? null : accent,
        );
      case AppButtonVariant.ghost:
        return _ButtonColours(
          fill: Colors.transparent,
          label: _disabled ? Palette.ink300 : accent,
        );
    }
  }
}

class _ButtonColours {
  const _ButtonColours({
    required this.fill,
    required this.label,
    this.edge,
    this.outline,
  });

  final Color fill;
  final Color label;
  final Color? edge;
  final Color? outline;
}

/// Three paper dots that bounce in sequence — the app's only loading mark.
/// Never a spinner ring (design-system §5.1, §5.13).
class PaperDots extends StatefulWidget {
  const PaperDots({
    super.key,
    this.count = 3,
    this.dot = 8,
    this.colour = Palette.ink700,
  });

  final int count;
  final double dot;
  final Color colour;

  @override
  State<PaperDots> createState() => _PaperDotsState();
}

class _PaperDotsState extends State<PaperDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'loading',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            key: const ValueKey('paper-dots'),
            children: List.generate(widget.count, (i) {
              final phase = (_controller.value + i / widget.count) % 1;
              final lift = (phase < 0.5 ? phase : 1 - phase) * 2;
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: widget.dot / 2),
                child: Transform.translate(
                  offset: Offset(0, -lift),
                  child: Container(
                    width: widget.dot,
                    height: widget.dot,
                    decoration: BoxDecoration(
                      color: widget.colour,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// 48 / 56 dp icon button. [selected] gives the tinted fill + ink outline used
/// by studio toolbars. Use 56 ([kChildTapTarget]) wherever a child taps
/// repeatedly.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = kMinTapTarget,
    this.selected = false,
    this.accent,
    this.semanticLabel,
    this.locked = false,
    this.onLocked,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final bool selected;
  final Color? accent;
  final String? semanticLabel;
  final bool locked;
  final VoidCallback? onLocked;

  @override
  Widget build(BuildContext context) {
    final tint = accent ?? Palette.primary;
    final disabled = onPressed == null && !locked;
    final fill =
        selected ? Color.lerp(tint, Palette.paper0, 0.82)! : Palette.paper0;
    final colour =
        disabled ? Palette.ink300 : (selected ? Palette.ink900 : Palette.ink700);

    return Semantics(
      button: true,
      enabled: !disabled,
      selected: selected,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: locked ? onLocked : onPressed,
        child: Container(
          key: const ValueKey('app-icon-button'),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: disabled ? Palette.paper2 : fill,
            borderRadius: BorderRadius.circular(Radii.sm),
            border: Border.all(
              color: selected ? Palette.ink700 : Palette.paperEdge,
              width: selected ? 2 : 1.5,
            ),
            boxShadow: disabled || selected ? Elevation.e0 : Elevation.e1,
          ),
          child: Icon(
            locked ? Icons.lock_rounded : icon,
            size: size * 0.5,
            color: colour,
          ),
        ),
      ),
    );
  }
}

/// 56 dp studio tool button: 28 dp glyph, selected = tinted fill + ink
/// outline, disabled = 40 % (design-system §5.10).
class ToolButton extends StatelessWidget {
  const ToolButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.selected = false,
    this.accent,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool selected;
  final Color? accent;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tint = accent ?? Palette.primary;
    final enabled = onPressed != null;
    final body = Container(
      key: const ValueKey('tool-button'),
      width: kChildTapTarget,
      height: kChildTapTarget,
      decoration: BoxDecoration(
        color:
            selected ? Color.lerp(tint, Palette.paper0, 0.78) : Palette.paper0,
        borderRadius: BorderRadius.circular(Radii.sm + 2),
        border: Border.all(
          color: selected ? Palette.ink700 : Palette.paperEdge,
          width: selected ? 2 : 1.5,
        ),
        boxShadow: selected ? Elevation.e0 : Elevation.e1,
      ),
      child: Icon(icon,
          size: 28, color: selected ? Palette.ink900 : Palette.ink700),
    );

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: enabled ? body : Opacity(opacity: 0.4, child: body),
      ),
    );
  }
}
