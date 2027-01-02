import 'package:flutter/material.dart';

import '../tokens.dart';
import 'buttons.dart';

/// The three list-screen states every screen must be able to show
/// (design-system §5.13). One illustration, one readable sentence and one
/// action — never technical text, never an empty grey panel.

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.art,
    this.actionLabel,
    this.onAction,
    this.accent,
  });

  /// One friendly sentence, already in the child's language.
  final String message;

  /// Character peeking in — an illustration, not an icon font glyph.
  final Widget? art;

  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return _StateBody(
      key: const ValueKey('empty-state'),
      art: art,
      message: message,
      accent: accent,
      actions: [
        if (actionLabel != null)
          AppButton(
            label: actionLabel!,
            accent: accent,
            onPressed: onAction,
          ),
      ],
    );
  }
}

/// The app's loading state: the character breathing plus three paper dots.
/// There is no spinner ring anywhere in the app (design-system §5.13).
class LoadingState extends StatelessWidget {
  const LoadingState({
    super.key,
    this.message,
    this.art,
    this.colour = Palette.ink700,
  });

  final String? message;
  final Widget? art;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('loading-state'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (art != null) ...[art!, const SizedBox(height: Space.s3)],
          PaperDots(colour: colour),
          if (message != null) ...[
            const SizedBox(height: Space.s3),
            Text(message!, style: TypeScale.caption, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}

/// A "lost page" state: what happened in a child's words, plus two ways out.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.art,
    this.retryLabel,
    this.backLabel,
    this.onRetry,
    this.onBack,
    this.accent,
  });

  final String message;
  final Widget? art;
  final String? retryLabel;
  final String? backLabel;
  final VoidCallback? onRetry;
  final VoidCallback? onBack;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return _StateBody(
      key: const ValueKey('error-state'),
      art: art,
      message: message,
      accent: accent,
      actions: [
        if (retryLabel != null)
          AppButton(
            label: retryLabel!,
            accent: accent,
            onPressed: onRetry,
          ),
        if (backLabel != null)
          AppButton(
            label: backLabel!,
            variant: AppButtonVariant.ghost,
            onPressed: onBack,
          ),
      ],
    );
  }
}

class _StateBody extends StatelessWidget {
  const _StateBody({
    super.key,
    required this.message,
    required this.actions,
    this.art,
    this.accent,
  });

  final String message;
  final List<Widget> actions;
  final Widget? art;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    // Scrolls inside a short landscape frame instead of overflowing.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(Space.s5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (art != null) ...[
                    art!,
                    const SizedBox(height: Space.s4),
                  ],
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TypeScale.body.copyWith(color: Palette.ink700),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: Space.s5),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: Space.s3,
                      runSpacing: Space.s2,
                      children: actions,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
