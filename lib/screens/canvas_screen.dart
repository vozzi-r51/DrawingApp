import 'package:flutter/material.dart';

import '../canvas/drawing_canvas.dart';
import '../data/pages.dart';
import '../design/components/buttons.dart';
import '../l10n.dart';

/// The drawing surface, used by both doors: blank for Draw, with a page under
/// it for Colour. One screen, one engine (R3).
///
/// Leaving after doing something asks first, so a small finger cannot wipe out
/// a picture by brushing the back arrow.
class CanvasScreen extends StatefulWidget {
  const CanvasScreen({super.key, required this.titleKey, this.page});

  /// Localization key for the title bar ("draw.title" or "colour.title").
  final String titleKey;

  /// The colouring page, or null for a blank canvas.
  final ColouringPage? page;

  @override
  State<CanvasScreen> createState() => _CanvasScreenState();
}

class _CanvasScreenState extends State<CanvasScreen> {
  int _points = 0;

  Future<void> _leave() async {
    if (_points > 0) {
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t('draw.leave')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(t('draw.keep')),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(t('draw.leaveConfirm')),
            ),
          ],
        ),
      );
      if (leave != true) return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 64,
              child: Row(
                children: [
                  AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    size: 52,
                    semanticLabel: t('common.back'),
                    onPressed: _leave,
                  ),
                  Expanded(
                    child: Text(
                      t(widget.titleKey),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
            ),
            Expanded(
              child: DrawingCanvas(
                backgroundAsset: widget.page?.asset,
                onStrokeCount: (points, _) {
                  if (points != _points) setState(() => _points = points);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
