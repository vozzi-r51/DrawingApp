import 'package:flutter/material.dart';

import '../tokens.dart';

/// Tile heights (design-system §5.3).
enum AppTileSize {
  /// 96 dp — category rails.
  sm,

  /// 120 dp — content grids.
  md,

  /// 160 dp — hero tiles.
  lg,
}

extension AppTileSizeSpec on AppTileSize {
  double get height => switch (this) {
        AppTileSize.sm => 96,
        AppTileSize.md => 120,
        AppTileSize.lg => 160,
      };

  double get artSize => switch (this) {
        AppTileSize.sm => 44,
        AppTileSize.md => 56,
        AppTileSize.lg => 72,
      };

  TextStyle get titleStyle => switch (this) {
        AppTileSize.sm => TypeScale.caption.copyWith(color: Palette.ink700),
        AppTileSize.md => TypeScale.heading,
        AppTileSize.lg => TypeScale.title,
      };
}

/// The replacement for `DepthCard` as a *tappable* tile: art, title, subtitle,
/// affordance (design-system §5.3).
///
/// States: rest (`e1`) · pressed (scale .982, 90 ms) · [selected] (3 dp accent
/// outline) · [locked] (55 %, padlock, calls [onLocked]) · [loading] (paper
/// shimmer). It is never a naked grey box: every state keeps a paper surface,
/// an outline and a label.
class AppTile extends StatefulWidget {
  const AppTile({
    super.key,
    required this.title,
    this.subtitle,
    this.art,
    this.size = AppTileSize.md,
    this.accent,
    this.selected = false,
    this.locked = false,
    this.loading = false,
    this.onTap,
    this.onLocked,
    this.trailing,
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;

  /// 44–72 dp artwork slot (vector illustration, avatar crop, thumbnail …).
  final Widget? art;

  final AppTileSize size;
  final Color? accent;
  final bool selected;
  final bool locked;
  final bool loading;
  final VoidCallback? onTap;

  /// Called instead of [onTap] when locked, so the tile explains itself.
  final VoidCallback? onLocked;

  final Widget? trailing;
  final String? semanticLabel;

  @override
  State<AppTile> createState() => _AppTileState();
}

class _AppTileState extends State<AppTile> {
  bool _pressed = false;

  bool get _interactive =>
      !widget.locked && !widget.loading && widget.onTap != null;

  void _setPressed(bool value) {
    if (!_interactive || _pressed == value) return;
    setState(() => _pressed = value);
  }

  void _activate() {
    _setPressed(false);
    if (widget.loading) return;
    if (widget.locked) {
      widget.onLocked?.call();
      return;
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent ?? Palette.primary;
    final spec = widget.size;

    final content = Row(
      children: [
        if (widget.art != null) ...[
          SizedBox(
            width: spec.artSize,
            height: spec.artSize,
            child: widget.art,
          ),
          const SizedBox(width: Space.s3),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: spec.titleStyle,
              ),
              if (widget.subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  widget.subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.caption,
                ),
              ],
            ],
          ),
        ),
        if (widget.trailing != null) ...[
          const SizedBox(width: Space.s2),
          widget.trailing!,
        ] else if (widget.locked)
          const Icon(Icons.lock_rounded, size: 20, color: Palette.ink500)
        else
          const Icon(Icons.chevron_right_rounded,
              size: 24, color: Palette.ink500),
      ],
    );

    Widget surface = AnimatedContainer(
      key: const ValueKey('app-tile-surface'),
      duration: MotionTokens.tap,
      curve: MotionTokens.tapCurve,
      height: spec.height,
      padding: const EdgeInsets.symmetric(
          horizontal: Space.s3, vertical: Space.s2),
      decoration: BoxDecoration(
        color: Palette.paper0,
        borderRadius: Radii.rMd,
        border: Border.all(
          color: widget.selected ? accent : Palette.paperEdge,
          width: widget.selected ? 3 : 1.5,
        ),
        boxShadow: widget.selected ? Elevation.e0 : Elevation.e1,
      ),
      child: widget.loading
          ? const _PaperShimmer()
          : (widget.locked
              ? Opacity(opacity: 0.55, child: content)
              : content),
    );

    surface = AnimatedScale(
      scale: _pressed ? 0.982 : 1,
      duration: MotionTokens.tap,
      curve: MotionTokens.tapCurve,
      child: surface,
    );

    return Semantics(
      button: true,
      enabled: _interactive || widget.locked,
      selected: widget.selected,
      label: widget.semanticLabel ??
          (widget.subtitle == null
              ? widget.title
              : '${widget.title}. ${widget.subtitle}'),
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _activate(),
          onTapCancel: () => _setPressed(false),
          child: surface,
        ),
      ),
    );
  }
}

/// A soft paper-coloured sweep — the tile's loading state, never a spinner.
class _PaperShimmer extends StatefulWidget {
  const _PaperShimmer();

  @override
  State<_PaperShimmer> createState() => _PaperShimmerState();
}

class _PaperShimmerState extends State<_PaperShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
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
          builder: (context, _) => DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: Radii.rSm,
              gradient: LinearGradient(
                begin: Alignment(-1 + 2 * _controller.value - 0.6, 0),
                end: Alignment(-1 + 2 * _controller.value + 0.6, 0),
                colors: const [
                  Palette.paper1,
                  Palette.paperEdge,
                  Palette.paper1,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
