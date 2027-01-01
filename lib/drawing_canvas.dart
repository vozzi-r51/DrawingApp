import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'characters.dart';
import 'main.dart' show KidColour, kColours, kBrushSizes;
import 'l10n.dart';
import 'profile.dart';

/// Smooth shared drawing/colouring canvas used by Draw, Designs,
/// Stories and Skills. RepaintBoundary + point thinning keep it fast
/// on low-end phones; strokes are simplified as they are drawn.
class CanvasStroke {
  CanvasStroke(this.colour, this.width, {this.stamp});
  final Color colour;
  final double width;
  final String? stamp;
  final List<Offset> points = [];
}

const List<(String, String)> kCanvasStamps = [
  ('⭐', 'Star'),
  ('❤️', 'Heart'),
  ('🌸', 'Flower'),
  ('☀️', 'Sun'),
  ('🦋', 'Butterfly'),
  ('🌈', 'Rainbow'),
];

class DrawingCanvas extends StatefulWidget {
  const DrawingCanvas({
    super.key,
    this.outlinePainter,
    this.voiceCharacter = 'noor',
    this.onStrokeCount,
    this.showStamps = true,
    this.saveLabel = 'Save',
  });

  /// Optional colouring outline drawn above the child's strokes.
  final CustomPainter? outlinePainter;

  /// Character who names colours aloud (noor/coco have colour clips).
  final String voiceCharacter;

  /// Called with total drawn points — used for story coverage checks.
  final void Function(int totalPoints, int strokeCount)? onStrokeCount;

  final bool showStamps;
  final String saveLabel;

  @override
  State<DrawingCanvas> createState() => DrawingCanvasState();
}

class DrawingCanvasState extends State<DrawingCanvas> {
  final List<CanvasStroke> strokes = [];
  KidColour _selected = kColours.first;
  double _brushSize = kBrushSizes[1];
  bool _eraser = false;
  String? _stamp;
  bool _announcedFirst = false;

  int get totalPoints => strokes.fold(0, (sum, s) => sum + s.points.length);

  void clear() => setState(strokes.clear);

  Future<void> saveToGallery() async {
    if (strokes.isEmpty) return;
    await ProgressStore.instance.saveDrawing(strokesToJson([
      for (final s in strokes)
        if (s.stamp == null)
          (colour: s.colour, width: s.width, points: s.points),
    ]));
  }

  void _notify() => widget.onStrokeCount?.call(totalPoints, strokes.length);

  void _down(Offset point) {
    // Finishing any real stroke moves the adventure path forward.
    PlayerStore.instance
        .complete(widget.outlinePainter == null ? 'draw1' : 'designs1');
    setState(() {
      if (_stamp != null) {
        strokes.add(CanvasStroke(_selected.colour, 0, stamp: _stamp)
          ..points.add(point));
      } else {
        strokes.add(CanvasStroke(
          _eraser ? Colors.white : _selected.colour,
          _eraser ? _brushSize * 2 : _brushSize,
        )..points.add(point));
      }
    });
    if (!_announcedFirst) {
      _announcedFirst = true;
      AudioService.instance.praise(widget.voiceCharacter);
    }
    _notify();
  }

  void _move(Offset point) {
    if (strokes.isEmpty || strokes.last.stamp != null) return;
    final last = strokes.last.points.last;
    // Thin points: skip micro-moves for smoothness and memory.
    if ((point - last).distance < 2.5) return;
    setState(() => strokes.last.points.add(point));
    _notify();
  }

  void _pickColour(KidColour colour) {
    setState(() {
      _selected = colour;
      _eraser = false;
      _stamp = null;
    });
    final clip = kColourClipKeys[colour.english];
    if (clip != null &&
        (widget.voiceCharacter == 'noor' || widget.voiceCharacter == 'coco')) {
      AudioService.instance.speakClip(
        widget.voiceCharacter,
        clip,
        en: isUrdu
            ? 'یہ ${colour.name} ہے۔ شاباش!'
            : 'This is ${colour.english}. Well done!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: RepaintBoundary(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: GestureDetector(
                  onPanStart: (d) => _down(d.localPosition),
                  onPanUpdate: (d) => _move(d.localPosition),
                  onTapDown: (d) {
                    if (_stamp != null) _down(d.localPosition);
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: _StrokesPainter(strokes),
                        child: const SizedBox.expand(),
                      ),
                      if (widget.outlinePainter != null)
                        IgnorePointer(
                          child: CustomPaint(
                            painter: widget.outlinePainter,
                            child: const SizedBox.expand(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _colourBar(),
        _toolBar(),
      ],
    );
  }

  Widget _colourBar() {
    return SizedBox(
      height: 74,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        itemCount: kColours.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final colour = kColours[i];
          final selected = !_eraser && _stamp == null && colour == _selected;
          return Semantics(
            label: colour.english,
            button: true,
            child: GestureDetector(
              onTap: () => _pickColour(colour),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: selected ? 62 : 54,
                height: selected ? 62 : 54,
                decoration: BoxDecoration(
                  color: colour.colour,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? Colors.black87 : Colors.white,
                    width: selected ? 4 : 2,
                  ),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4),
                  ],
                ),
                child: selected
                    ? const Icon(Icons.check, color: Colors.white, size: 28)
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _toolBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 2, 10, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final size in kBrushSizes)
              _tool(
                selected: _brushSize == size && !_eraser && _stamp == null,
                onTap: () => setState(() {
                  _brushSize = size;
                  _eraser = false;
                  _stamp = null;
                }),
                child: Container(
                  width: size + 8,
                  height: size + 8,
                  decoration: BoxDecoration(
                    color: _selected.colour,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            if (widget.showStamps)
              for (final (emoji, _) in kCanvasStamps)
                _tool(
                  selected: _stamp == emoji,
                  onTap: () => setState(() {
                    _stamp = emoji;
                    _eraser = false;
                  }),
                  child: Text(emoji, style: const TextStyle(fontSize: 26)),
                ),
            _tool(
              selected: _eraser,
              onTap: () => setState(() {
                _eraser = true;
                _stamp = null;
              }),
              child: const Icon(Icons.auto_fix_off, size: 28),
            ),
            _tool(
              selected: false,
              onTap: () => setState(() {
                if (strokes.isNotEmpty) strokes.removeLast();
                _notify();
              }),
              child: const Icon(Icons.undo, size: 28),
            ),
            _tool(
              selected: false,
              onTap: () async {
                await saveToGallery();
                await AudioService.instance.praise(widget.voiceCharacter);
              },
              child: const Icon(Icons.save_alt, size: 28),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tool({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFE0B2) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  selected ? const Color(0xFFFF8A65) : const Color(0xFFFFCCBC),
              width: 3,
            ),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class _StrokesPainter extends CustomPainter {
  _StrokesPainter(this.strokes);
  final List<CanvasStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    for (final stroke in strokes) {
      if (stroke.stamp != null) {
        final tp = TextPainter(
          text: TextSpan(
              text: stroke.stamp, style: const TextStyle(fontSize: 52)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
            canvas, stroke.points.first - Offset(tp.width / 2, tp.height / 2));
        continue;
      }
      final paint = Paint()
        ..color = stroke.colour
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, stroke.width / 2,
            Paint()..color = stroke.colour);
        continue;
      }
      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StrokesPainter old) => true;
}
