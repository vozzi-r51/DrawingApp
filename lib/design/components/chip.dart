import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../responsive.dart';
import '../tokens.dart';

/// A filter chip for the category rail (design-system §5.8): 48 dp tall, pill,
/// island-coloured, optional count; the selected chip gains an ink underline
/// rather than changing shape.
class PaperChip extends StatelessWidget {
  const PaperChip({
    super.key,
    required this.label,
    this.count,
    this.selected = false,
    this.accent,
    this.onTap,
    this.semanticLabel,
  });

  final String label;
  final int? count;
  final bool selected;
  final Color? accent;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tint = accent ?? Palette.primary;
    final fill = selected
        ? Color.lerp(tint, Palette.paper0, 0.74)!
        : Palette.paper0;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ??
          (count == null ? label : '$label, $count'),
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            key: const ValueKey('paper-chip'),
            height: kMinTapTarget,
            padding: const EdgeInsets.symmetric(horizontal: Space.s4),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: Radii.rPill,
              border: Border.all(
                color: selected ? Palette.ink700 : Palette.paperEdge,
                width: selected ? 2 : 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TypeScale.caption.copyWith(
                      color: Palette.ink900,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: Space.s2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: Color.lerp(tint, Palette.paper0, 0.4),
                      borderRadius: Radii.rSm,
                    ),
                    child: Text(
                      '$count',
                      style: TypeScale.micro.copyWith(color: Palette.ink900),
                    ),
                  ),
                ],
                if (selected) ...[
                  const SizedBox(width: Space.s2),
                  Container(
                    width: 10,
                    height: 3,
                    decoration: BoxDecoration(
                      color: Palette.ink700,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The language switch as a paper tag that flips in 220 ms
/// (design-system §5.15). Lives in the parent area and on the world-map corner.
class PaperTag extends StatelessWidget {
  const PaperTag({
    super.key,
    required this.label,
    required this.onTap,
    this.accent,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onTap;
  final Color? accent;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tint = accent ?? Palette.primary;
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            key: const ValueKey('paper-tag'),
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: Space.s3),
            decoration: BoxDecoration(
              color: Palette.paper0,
              borderRadius: BorderRadius.circular(Radii.sm),
              border: Border.all(color: Palette.ink700.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration:
                      BoxDecoration(color: tint, shape: BoxShape.circle),
                ),
                const SizedBox(width: Space.s2),
                _FlipLabel(text: label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 220 ms half-turn whenever the label changes — the "paper tag" flip.
class _FlipLabel extends StatelessWidget {
  const _FlipLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(text),
      tween: Tween<double>(begin: 0.5, end: 0),
      duration: MotionTokens.standard,
      curve: MotionTokens.standardCurve,
      builder: (context, turns, child) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(turns * math.pi),
        child: child,
      ),
      child: Text(
        text,
        style: TypeScale.caption.copyWith(color: Palette.ink900),
      ),
    );
  }
}
