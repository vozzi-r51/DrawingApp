import 'package:flutter/material.dart';

import '../tokens.dart';

/// The app's badge for facts and counts — stars, streak, language, page count
/// (design-system §5.6). 32 dp tall, pill, paper fill, ink text, optional
/// leading glyph and accent dot. Never interactive.
class PaperRibbon extends StatelessWidget {
  const PaperRibbon({
    super.key,
    required this.text,
    this.icon,
    this.accent,
    this.semanticLabel,
  });

  final String text;
  final IconData? icon;
  final Color? accent;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tint = accent ?? Palette.primary;
    return Semantics(
      label: semanticLabel ?? text,
      child: ExcludeSemantics(
        child: Container(
          key: const ValueKey('paper-ribbon'),
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: Space.s3),
          decoration: BoxDecoration(
            color: Palette.paper0,
            borderRadius: Radii.rPill,
            border: Border.all(color: Palette.paperEdge, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: Palette.ink700),
                const SizedBox(width: Space.s1 + 2),
              ] else ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                ),
                const SizedBox(width: Space.s1 + 2),
              ],
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.micro.copyWith(color: Palette.ink700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A thin progress track for activities: 6 dp, 2 dp ink outline, filled in the
/// island accent (design-system §5.12). Used instead of a spinner whenever the
/// duration is known.
class ProgressRibbon extends StatelessWidget {
  const ProgressRibbon({
    super.key,
    required this.value,
    this.accent,
    this.height = 6,
  });

  /// 0 … 1, clamped.
  final double value;
  final Color? accent;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final tint = accent ?? Palette.primary;
    return Semantics(
      label: 'progress',
      value: '${(v * 100).round()}%',
      child: ExcludeSemantics(
        child: Container(
          key: const ValueKey('progress-ribbon'),
          height: height,
          decoration: BoxDecoration(
            color: Palette.paper2,
            borderRadius: Radii.rPill,
            border: Border.all(color: Palette.ink700, width: 2),
          ),
          child: ClipRRect(
            borderRadius: Radii.rPill,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: Radii.rPill,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
