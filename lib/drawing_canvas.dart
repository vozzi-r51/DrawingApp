import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'canvas_fill.dart';
import 'characters.dart';
import 'main.dart' show KidColour, kColours, kBrushSizes;
import 'l10n.dart';
import 'ui_strings.dart' as strings;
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

/// Longest side of a saved picture, in pixels. Big enough to look sharp in
/// the gallery and in a print, small enough that one PNG stays a few dozen
/// kilobytes on the device.
const double kSavedMaxSide = 1100;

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
    this.onTouch,
    this.onFill,
    this.showStamps = true,
    this.saveLabel = 'Save',
    this.backgroundAsset,
    this.adventureStep,
  });

  /// Optional colouring outline drawn above the child's strokes.
  final CustomPainter? outlinePainter;

  /// Character who names colours aloud (noor/coco have colour clips).
  final String voiceCharacter;

  /// Called with total drawn points — used for story coverage checks.
  final void Function(int totalPoints, int strokeCount)? onStrokeCount;

  /// Called once for every paint action — a new stroke, a stamp or a bucket
  /// fill. The guided colouring steps use this so that filling with the
  /// bucket and drawing with the brush count exactly the same.
  final VoidCallback? onTouch;

  /// Called when a bucket fill succeeds. Filling clears the brush strokes, so
  /// screens that count progress need this to know the page was coloured.
  final VoidCallback? onFill;

  final bool showStamps;
  final String saveLabel;

  /// Optional line-art colouring page drawn under the child's strokes
  /// (the new hand-drawn artwork in assets/art/pages). Because the page is
  /// rasterised together with the strokes, the bucket tool fills its
  /// regions exactly.
  final String? backgroundAsset;

  /// Adventure step finished by the first paint action on this canvas.
  ///
  /// Defaults to `designs1` on a colouring page and `draw1` on a blank
  /// canvas. Quick Colour passes `colour1` explicitly, because its pages
  /// are the step "Fill a quick colour page" — without this the step could
  /// never be finished and the adventure path stalled at step two.
  final String? adventureStep;

  @override
  State<DrawingCanvas> createState() => DrawingCanvasState();
}

class DrawingCanvasState extends State<DrawingCanvas> {
  final List<CanvasStroke> strokes = [];

  /// Rasterised layer that holds everything already bucket-filled, so a
  /// fill survives further drawing (and undo never removes a fill).
  ui.Image? _base;

  /// The colouring page behind the strokes, once decoded.
  ui.Image? _bgImage;

  /// Bucket ("quick fill") tool: tap a region and it fills with colour.
  bool _fillMode = false;
  bool _filling = false;
  Size _canvasSize = Size.zero;

  /// What a bucket fill swallowed, so it can be put back. A fill folds the
  /// finished strokes into one raster layer; without this, undo could only
  /// pop a stroke that no longer exists and the fill was permanent.
  final List<_FillUndo> _fillUndo = [];

  /// How many fills can be undone (each holds one image).
  static const int kFillUndoDepth = 4;

  /// True when the last edit that can be undone is a bucket fill.
  bool get canUndoFill => _fillUndo.isNotEmpty;

  KidColour _selected = kColours.first;
  double _brushSize = kBrushSizes[1];
  bool _eraser = false;
  String? _stamp;
  bool _announcedFirst = false;

  @override
  void initState() {
    super.initState();
    _loadBackground();
  }

  Future<void> _loadBackground() async {
    final asset = widget.backgroundAsset;
    if (asset == null) return;
    try {
      final data = await rootBundle.load(asset);
      final codec =
          await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() => _bgImage = frame.image);
    } catch (_) {
      // A missing page still leaves a usable blank canvas.
    }
  }

  int get totalPoints => strokes.fold(0, (sum, s) => sum + s.points.length);

  /// Size of the painting area in logical pixels. The saved picture is a
  /// scaled copy of exactly this rectangle, so tests can map a stroke to its
  /// pixel in the PNG.
  Size get canvasSize => _canvasSize;

  void clear() => setState(() {
        strokes.clear();
        _base?.dispose();
        _base = null;
        for (final undo in _fillUndo) {
          undo.dispose();
        }
        _fillUndo.clear();
      });

  @override
  void dispose() {
    _base?.dispose();
    _bgImage?.dispose();
    for (final undo in _fillUndo) {
      undo.dispose();
    }
    _fillUndo.clear();
    super.dispose();
  }

  /// Tap-to-fill: rasterise what is on the page, flood-fill the tapped
  /// region with the chosen colour, and keep the result as the new base
  /// Tap-to-fill: rasterise what is on the page, flood-fill the tapped
  /// region with the chosen colour, and keep the result as the new base
  /// layer. Works for free drawing, designs, colouring pages and stories
  /// — the same canvas is used everywhere.
  ///
  /// Two things matter for a child's finger: the scan happens on a background
  /// isolate (a full-screen flood fill used to freeze the page for a moment),
  /// and the raster is made at the screen's own density so the colour does not
  /// look soft and does not leak along thin lines. The previous layer is kept
  /// so the fill can be undone like any other edit.
  Future<void> bucketFillAt(Offset point) async {
    if (_filling) return;
    final size = _canvasSize;
    if (size.width < 4 || size.height < 4) return;
    setState(() => _filling = true);
    try {
      // Fill at device resolution (bounded by the engine), not at layout size.
      final scale = fillRasterScale(
          MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0);
      final w = (size.width * scale).round().clamp(4, 4096);
      final h = (size.height * scale).round().clamp(4, 4096);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Offset.zero & size);
      canvas.scale(scale);
      _StrokesPainter(strokes, _base, _bgImage).paint(canvas, size);
      widget.outlinePainter?.paint(canvas, size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(w, h);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      picture.dispose();
      if (data == null) return;

      final pixels = data.buffer.asUint8List();
      final sx = (point.dx * scale).round().clamp(0, w - 1);
      final sy = (point.dy * scale).round().clamp(0, h - 1);
      final argb = _selected.colour.toARGB32();
      final filledPixels = await floodFillOffThread(
        pixels,
        width: w,
        height: h,
        seedX: sx,
        seedY: sy,
        r: (argb >> 16) & 0xFF,
        g: (argb >> 8) & 0xFF,
        b: argb & 0xFF,
      );

      final completer = Completer<ui.Image>();
      ui.decodeImageFromPixels(
        filledPixels,
        w,
        h,
        ui.PixelFormat.rgba8888,
        completer.complete,
      );
      final filled = await completer.future;
      if (!mounted) {
        filled.dispose();
        return;
      }
      setState(() {
        // Keep what the fill swallowed, so undo can put it back.
        _fillUndo.add(_FillUndo(_base, List<CanvasStroke>.of(strokes)));
        while (_fillUndo.length > kFillUndoDepth) {
          _fillUndo.removeAt(0).dispose();
        }
        _base = filled;
        strokes.clear();
      });
      _notify();
      widget.onTouch?.call();
      widget.onFill?.call();
      _advanceAdventure();
      AudioService.instance.say(widget.voiceCharacter, 'fill');
    } catch (_) {
      // Filling is a bonus: if this device cannot rasterise, keep drawing.
    } finally {
      if (mounted) setState(() => _filling = false);
    }
  }

  /// Undo one edit: a bucket fill if there is one, otherwise the last stroke.
  void undo() {
    setState(() {
      if (_fillUndo.isNotEmpty) {
        final last = _fillUndo.removeLast();
        _base?.dispose();
        _base = last.base;
        strokes
          ..clear()
          ..addAll(last.strokes);
        last.strokes.clear();
        return;
      }
      if (strokes.isNotEmpty) strokes.removeLast();
    });
    _notify();
  }

  /// Saves the picture exactly as the child sees it: the paper, the page
  /// line art, every bucket fill ([_base]), every stroke and every stamp are
  /// flattened into one PNG.
  ///
  /// Returns true only when the bytes really reached the gallery, so the
  /// caller can praise the child honestly.
  Future<bool> saveToGallery() async {
    final size = _canvasSize;
    if (size.width < 4 || size.height < 4) return false;
    try {
      // Cap the saved resolution: a phone canvas stays a small PNG, but the
      // picture is still printed-page sharp.
      final scale =
          (kSavedMaxSide / size.longestSide).clamp(0.4, 1.0).toDouble();
      final outWidth = (size.width * scale).round();
      final outHeight = (size.height * scale).round();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Offset.zero & size);
      canvas.scale(scale);
      _StrokesPainter(strokes, _base, _bgImage).paint(canvas, size);
      widget.outlinePainter?.paint(canvas, size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(outWidth, outHeight);
      picture.dispose();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) return false;
      final saved =
          await ProgressStore.instance.saveArtwork(data.buffer.asUint8List());
      return saved != null;
    } catch (_) {
      // A device that cannot rasterise must never lose the child's drawing
      // silently: the caller shows an honest "not saved" line.
      return false;
    }
  }

  void _notify() => widget.onStrokeCount?.call(totalPoints, strokes.length);

  /// The adventure step any paint action on this canvas finishes.
  String get _adventureStepId =>
      widget.adventureStep ??
      ((widget.outlinePainter != null || widget.backgroundAsset != null)
          ? 'designs1'
          : 'draw1');

  /// A brush stroke, a stamp and a bucket fill all move the path forward the
  /// same way — a child who colours a page entirely with the bucket still
  /// finishes the step.
  void _advanceAdventure() => PlayerStore.instance.complete(_adventureStepId);

  /// A tap: a dot with the brush, an erased dot with the eraser, one stamp,
  /// or a bucket fill. Everything a small child tries before they learn to
  /// drag.
  void _tap(Offset point) {
    if (_fillMode) {
      bucketFillAt(point);
      return;
    }
    _down(point);
  }

  void _down(Offset point) {
    // Finishing any real stroke moves the adventure path forward.
    _advanceAdventure();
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
    widget.onTouch?.call();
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
    // The paper is always laid out left-to-right, whatever the language: a
    // mirrored canvas would put the child's own strokes on the wrong side and
    // move the tools with them. Text around it stays right-to-left in Urdu.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: LayoutBuilder(builder: (context, constraints) {
                _canvasSize = constraints.biggest;
                return RepaintBoundary(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: GestureDetector(
                      // A drag draws a line, a tap draws a dot — and every
                      // action is decided on release, so one touch is exactly
                      // one action. Filling a page from a swipe, or stamping
                      // twice because a small finger moved a millimetre, is
                      // not something a child can understand or undo.
                      onPanStart: (d) {
                        if (!_fillMode) _down(d.localPosition);
                      },
                      onPanUpdate: (d) {
                        if (!_fillMode) _move(d.localPosition);
                      },
                      onTapUp: (d) => _tap(d.localPosition),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(
                            painter: _StrokesPainter(strokes, _base, _bgImage),
                            child: const SizedBox.expand(),
                          ),
                          if (widget.outlinePainter != null)
                            IgnorePointer(
                              child: CustomPaint(
                                painter: widget.outlinePainter,
                                child: const SizedBox.expand(),
                              ),
                            ),
                          if (_filling)
                            const ColoredBox(
                              color: Color(0x22FFFFFF),
                              child: Center(
                                child: CircularProgressIndicator(strokeWidth: 3),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          _colourBar(),
          _toolBar(),
        ],
      ),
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
            label: colour.name,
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
            _tool(
              selected: _fillMode,
              onTap: () => setState(() {
                _fillMode = !_fillMode;
                _eraser = false;
                _stamp = null;
              }),
              child: const Icon(Icons.format_color_fill_rounded, size: 28),
              label: 'Fill',
            ),
            for (final size in kBrushSizes)
              _tool(
                selected:
                    _brushSize == size && !_eraser && _stamp == null && !_fillMode,
                onTap: () => setState(() {
                  _brushSize = size;
                  _eraser = false;
                  _stamp = null;
                  _fillMode = false;
                }),
                child: Container(
                  width: size + 8,
                  height: size + 8,
                  decoration: BoxDecoration(
                    color: _selected.colour,
                    shape: BoxShape.circle,
                  ),
                ),
                label: isUrdu ? 'برش کا سائز' : 'Brush size $size',
              ),
            if (widget.showStamps)
              for (final (emoji, _) in kCanvasStamps)
                _tool(
                  selected: _stamp == emoji,
                  onTap: () => setState(() {
                    _stamp = emoji;
                    _eraser = false;
                    _fillMode = false;
                  }),
                  child: Text(emoji, style: const TextStyle(fontSize: 26)),
                  label: 'Stamp',
                ),
            _tool(
              selected: _eraser,
              onTap: () => setState(() {
                _eraser = true;
                _stamp = null;
                _fillMode = false;
              }),
              child: const Icon(Icons.auto_fix_off, size: 28),
              label: 'Eraser',
            ),
            _tool(
              selected: false,
              onTap: undo,
              child: const Icon(Icons.undo, size: 28),
              label: 'Undo',
            ),
            _tool(
              selected: false,
              onTap: () async {
                final saved = await saveToGallery();
                if (!mounted) return;
                if (saved) {
                  await AudioService.instance.praise(widget.voiceCharacter);
                } else {
                  // Never pretend: tell the child gently, keep the drawing.
                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                    SnackBar(content: Text(t('canvas.notSaved'))),
                  );
                }
              },
              child: const Icon(Icons.save_alt, size: 28),
              label: 'Save',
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
    required String label,
  }) {
    return Semantics(
      // Icon-only buttons are silent to a screen reader without this.
      label: strings.ui(label),
      button: true,
      selected: selected,
      child: Padding(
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
      ),
    );
  }
}

/// One undoable bucket fill: the layers it replaced.
class _FillUndo {
  _FillUndo(this.base, this.strokes);

  final ui.Image? base;
  final List<CanvasStroke> strokes;

  void dispose() => base?.dispose();
}

class _StrokesPainter extends CustomPainter {
  _StrokesPainter(this.strokes, [this.base, this.background]);
  final List<CanvasStroke> strokes;

  /// Already-filled layer (bucket fill), painted under the strokes.
  final ui.Image? base;

  /// The colouring page (line art) under everything, if any.
  final ui.Image? background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final page = background;
    if (page != null) {
      final src =
          Rect.fromLTWH(0, 0, page.width.toDouble(), page.height.toDouble());
      final fitted = applyBoxFit(BoxFit.contain, src.size, size);
      final dst =
          Alignment.center.inscribe(fitted.destination, Offset.zero & size);
      canvas.drawImageRect(
        page,
        src,
        dst,
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    final image = base;
    if (image != null) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Offset.zero & size,
        // The fill raster is made at screen density, so this is a downscale:
        // filtering it is what keeps the colour edges clean on a 3× phone.
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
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
