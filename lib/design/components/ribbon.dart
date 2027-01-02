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
