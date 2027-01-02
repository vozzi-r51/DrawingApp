import 'package:flutter/material.dart';

import '../responsive.dart';
import '../tokens.dart';
import 'buttons.dart';

/// A paper sheet: 28 dp top corners, a 40×4 grabber, `e3`, one hero action
/// (design-system §5.2).
///
/// Slides in over 260 ms `easeOutCubic`. Height is capped so the sheet never
/// swallows a short landscape frame: 76 % of the height by default, 38 % when
/// it only has a title and one line.
class PaperSheet extends StatelessWidget {
  const PaperSheet({
    super.key,
    required this.title,
    this.body,
    this.child,
    this.action,
    this.leading,
    this.heightFactor = 0.76,
    this.accent,
  });

  final String title;
  final String? body;
  final Widget? child;
  final Widget? action;
  final Widget? leading;
  final double heightFactor;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final insets = EdgeInsets.only(
      left: edgeInset(breakpointFor(size)) + Space.s2,
      right: edgeInset(breakpointFor(size)) + Space.s2,
    );

    return ConstrainedBox(
      key: const ValueKey('paper-sheet'),
      constraints: BoxConstraints(
        maxHeight: size.height * heightFactor.clamp(0.2, 0.92),
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Palette.paper0,
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg)),
          boxShadow: Elevation.e3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Grabber — also the drag handle for `showModalBottomSheet`.
            Padding(
              padding: const EdgeInsets.only(top: Space.s3, bottom: Space.s2),
              child: Container(
                key: const ValueKey('sheet-grabber'),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Palette.paperEdge,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: insets.copyWith(top: Space.s2, bottom: Space.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: Space.s3),
                        ],
                        Expanded(
                          child: Text(
                            title,
                            style: TypeScale.title.copyWith(
                                color: accent ?? Palette.ink900),
                          ),
                        ),
                      ],
                    ),
                    if (body != null) ...[
                      const SizedBox(height: Space.s2),
                      Text(body!, style: TypeScale.body),
                    ],
                    if (child != null) ...[
                      const SizedBox(height: Space.s4),
                      child!,
                    ],
                    if (action != null) ...[
                      const SizedBox(height: Space.s5),
                      action!,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows a [PaperSheet] over the current screen.
///
/// [peeking] opens at 38 % height with a drag handle; tapping the backdrop or
/// dragging down closes it. Nothing here uses a dialog — children dismiss by
/// tapping the paper, not by hunting for an "X".
Future<T?> showPaperSheet<T>({
  required BuildContext context,
  required String title,
  String? body,
  Widget? child,
  Widget? leading,
  Widget? action,
  Color? accent,
  bool peeking = false,
  bool dismissible = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    backgroundColor: Colors.transparent,
    barrierColor: Palette.ink900.withValues(alpha: 0.45),
    // 260 ms easeOutCubic (design-system §5.2).
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 260),
      curve: MotionTokens.standardCurve,
      reverseDuration: MotionTokens.quick,
      reverseCurve: MotionTokens.quickCurve,
    ),
    builder: (_) => PaperSheet(
      title: title,
      body: body,
      leading: leading,
      accent: accent,
      heightFactor: peeking ? 0.38 : 0.76,
      action: action,
      child: child,
    ),
  );
}

/// The standard "are you sure?" paper: a sentence a child can read, one
/// affirmative action and one quiet way out.
Future<bool> confirmOnPaper({
  required BuildContext context,
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  Color? accent,
}) async {
  final result = await showPaperSheet<bool>(
    context: context,
    title: title,
    body: body,
    accent: accent,
    peeking: true,
    action: Row(
      children: [
        Expanded(
          child: AppButton(
            label: cancelLabel,
            variant: AppButtonVariant.ghost,
            expand: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
        const SizedBox(width: Space.s3),
        Expanded(
          child: AppButton(
            label: confirmLabel,
            accent: accent,
            expand: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}
