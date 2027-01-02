import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../audio_service.dart';
import '../home.dart';
import '../l10n.dart';
import '../theme3d.dart';
import '../ui_strings.dart';
import 'vector_art.dart';
import 'vector_art_state.dart';
import 'vector_painter.dart';

/// Interactive colouring for a vector illustration.
///
/// Nothing here replaces the existing colouring pages: this is the Vector Art
/// Engine's own screen, opened from Designs, so the working raster pages stay
/// exactly as they are.
///
/// A child gets: tap-to-fill on independently identified regions, a palette
/// plus any custom colour, brush and eraser on top, undo/redo, pinch-zoom and
/// pan, and save/restore on the device. The artwork itself is pure vectors, so
/// it stays crisp at every zoom and needs no image files at all.
class VectorColourScreen extends StatefulWidget {
  const VectorColourScreen({super.key, required this.art, this.state});

  final VectorArt art;

  /// Injectable for tests; when omitted the screen owns its state.
  final VectorArtState? state;

  @override
  State<VectorColourScreen> createState() => _VectorColourScreenState();
}

class _VectorColourScreenState extends State<VectorColourScreen>
    with WidgetsBindingObserver {
  late final VectorArtState _state = widget.state ?? VectorArtState(art: widget.art);
  final TransformationController _zoom = TransformationController();
  late final bool _ownsState = widget.state == null;

  bool _busy = false;

  /// True once the page has decided to close; the guard then lets it go.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_ownsState) _restore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _zoom.dispose();
    if (_ownsState) _state.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    // Leaving the screen (or the app) must not wait for the debounce timer.
    _state.flushAutosave();
    super.deactivate();
  }

  Future<void> _restore() async {
    final had = await _state.load();
    if (had && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ui('Your saved picture is back'))),
      );
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    final ok = await _state.save();
    _toast(ui(ok ? 'Saved on this phone' : 'Could not save — try again'));
  }

  /// Back button: write what can be written, then leave. If the write fails
  /// the child is asked before a page is thrown away.
  Future<void> _leave() async {
    if (_leaving) return;
    final kept = await _state.flushAutosave();
    if (!mounted) return;
    if (!kept) {
      final stay = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(ui('Could not keep this picture')),
          content: Text(ui('Stay on this page and try Save once more?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(ui('Stay')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(ui('Leave')),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (stay == true) return; // the child chose to stay and retry
    }
    setState(() => _leaving = true);
    Navigator.of(context).maybePop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The system can kill a backgrounded app without warning: write now.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _state.flushAutosave();
    }
  }

  Future<void> _export() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await renderVectorArtPng(
        widget.art,
        fills: _state.fills,
        strokes: _state.strokes,
        pixelSize: 1200,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(ui('Picture ready')),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (bytes.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(Uint8List.fromList(bytes)),
                  ),
                const SizedBox(height: 10),
                Text(
                  '${ui('PNG')} · ${(bytes.length / 1024).round()} KB',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(ui('Done')),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickCustomColour() async {
    final picked = await showModalBottomSheet<Color>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _CustomColourSheet(initial: _state.selectedColour),
    );
    if (picked != null) _state.setColour(picked);
  }

  void _handleTap(Offset viewBoxPoint) {
    if (_state.tool != VectorTool.fill) return;
    final region = _state.fillAt(viewBoxPoint);
    if (region != null) {
      AudioService.instance.say('noor', 'fill');
    }
  }

  void _handleDown(Offset viewBoxPoint) {
    if (_state.tool == VectorTool.brush || _state.tool == VectorTool.eraser) {
      _state.beginStroke(viewBoxPoint);
    }
  }

  void _handleMove(Offset viewBoxPoint) {
    if (_state.tool == VectorTool.brush || _state.tool == VectorTool.eraser) {
      _state.extendStroke(viewBoxPoint);
    }
  }

  void _handleUp() {
    if (_state.tool == VectorTool.brush || _state.tool == VectorTool.eraser) {
      _state.endStroke();
    }
  }

  @override
  Widget build(BuildContext context) {
    final art = widget.art;
    return PopScope(
      // The page saves itself, so this is a belt-and-braces guard: it only
      // stops the child when the write really failed.
      canPop: _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _leave();
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(art.title(isUrdu)),
          actions: [
            AnimatedBuilder(
              animation: _state,
              builder: (context, _) => Row(
                children: [
                  IconButton(
                    tooltip: ui('Undo'),
                    onPressed: _state.canUndo ? _state.undo : null,
                    icon: const Icon(Icons.undo_rounded),
                  ),
                  IconButton(
                    tooltip: ui('Redo'),
                    onPressed: _state.canRedo ? _state.redo : null,
                    icon: const Icon(Icons.redo_rounded),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: ui('Save'),
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
            ),
            IconButton(
              tooltip: ui('Export'),
              onPressed: _busy ? null : _export,
              icon: const Icon(Icons.ios_share_rounded),
            ),
          ],
        ),
        body: Screen3D(
          accent: 'designs',
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: kToolbarHeight),
              child: Column(
                children: [
                  CharacterHeader(characterId: 'zimal', feature: 'colour'),
                  _statusChip(),
                  Expanded(child: _paper(art)),
                  _toolbar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusChip() {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${ui('Colours used')}: '
              '${num3(_state.colouredCount)} / ${num3(_state.colourableCount)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 10),
            if (_state.colourableCount > 0 && _state.hasArtwork)
              Flexible(
                child: Text(
                  ui('Colour it your way'),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _paper(VectorArt art) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        final size = Size(side, side * art.viewBox.height / art.viewBox.width);
        Offset toViewBox(Offset local) => Offset(
              local.dx * art.viewBox.width / size.width,
              local.dy * art.viewBox.height / size.height,
            );
        return InteractiveViewer(
          transformationController: _zoom,
          minScale: 0.8,
          maxScale: 5,
          panEnabled: _state.tool == VectorTool.move,
          scaleEnabled: true,
          boundaryMargin: const EdgeInsets.all(96),
          child: Center(
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => _handleTap(toViewBox(details.localPosition)),
                onPanStart: (details) =>
                    _handleDown(toViewBox(details.localPosition)),
                onPanUpdate: (details) =>
                    _handleMove(toViewBox(details.localPosition)),
                onPanEnd: (_) => _handleUp(),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: K3D.depth(blur: 18, y: 6),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedBuilder(
                      animation: _state,
                      builder: (context, _) => CustomPaint(
                        painter: VectorArtPainter(
                          art: art,
                          fills: _state.fills,
                          strokes: _state.strokes,
                          revision: _state.revision,
                        ),
                        size: size,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _toolbar() {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
        child: DepthCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _toolButton(VectorTool.fill, Icons.format_color_fill_rounded,
                      'Fill'),
                  _toolButton(VectorTool.brush, Icons.brush_rounded, 'Brush'),
                  _toolButton(
                      VectorTool.eraser, Icons.auto_fix_off_rounded, 'Rub out'),
                  _toolButton(VectorTool.move, Icons.open_with_rounded, 'Move'),
                  IconButton(
                    tooltip: ui('Clear page'),
                    onPressed: _state.hasArtwork ? _state.clearAll : null,
                    icon: const Icon(Icons.restart_alt_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final colour in widget.art.palette)
                      _swatch(colour),
                    _customSwatch(),
                  ],
                ),
              ),
              if (_state.tool == VectorTool.brush ||
                  _state.tool == VectorTool.eraser)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final width in const [5.0, 10.0, 18.0])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: GestureDetector(
                          onTap: () => _state.setBrushWidth(width),
                          child: Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: (_state.brushWidth - width).abs() < 0.1
                                  ? K3D.mango
                                  : Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: K3D.depth(blur: 6, y: 3),
                            ),
                            child: Container(
                              width: width + 4,
                              height: width + 4,
                              decoration: const BoxDecoration(
                                color: K3D.ink,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolButton(VectorTool tool, IconData icon, String label) {
    final selected = _state.tool == tool;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: GestureDetector(
        onTap: () => _state.setTool(tool),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? K3D.mango : Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: K3D.depth(blur: 8, y: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: selected ? Colors.white : K3D.ink),
              Text(
                ui(label),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : K3D.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _swatch(Color colour) {
    final selected = _state.selectedColour.toARGB32() == colour.toARGB32();
    return GestureDetector(
      onTap: () => _state.setColour(colour),
      child: Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          color: colour,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? K3D.ink : Colors.white,
            width: selected ? 3 : 2,
          ),
          boxShadow: K3D.depth(blur: 6, y: 2),
        ),
        child: selected
            ? Icon(
                Icons.check_rounded,
                size: 18,
                color: colour.computeLuminance() > 0.6
                    ? K3D.ink
                    : Colors.white,
              )
            : null,
      ),
    );
  }

  Widget _customSwatch() {
    return GestureDetector(
      onTap: _pickCustomColour,
      child: Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: K3D.ink, width: 2),
        ),
        child: const Icon(Icons.colorize_rounded, size: 20, color: K3D.ink),
      ),
    );
  }
}

/// Any colour the child wants: a hue slider plus a light-to-dark slider, with
/// a live swatch. No dependencies, works offline, and big enough for small
/// fingers.
class _CustomColourSheet extends StatefulWidget {
  const _CustomColourSheet({required this.initial});
  final Color initial;

  @override
  State<_CustomColourSheet> createState() => _CustomColourSheetState();
}

class _CustomColourSheetState extends State<_CustomColourSheet> {
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);

  @override
  Widget build(BuildContext context) {
    final colour = _hsv.toColor();
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: K3D.depth(blur: 20, y: 8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ui('Any colour you like'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Container(
              height: 46,
              decoration: BoxDecoration(
                color: colour,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: K3D.ink, width: 2),
              ),
            ),
            const SizedBox(height: 10),
            _slider(
              label: ui('Hue'),
              value: _hsv.hue,
              max: 360,
              onChanged: (v) => setState(() => _hsv = _hsv.withHue(v)),
            ),
            _slider(
              label: ui('Light'),
              value: _hsv.value * 100,
              max: 100,
              onChanged: (v) =>
                  setState(() => _hsv =
                      _hsv.withValue((v / 100).clamp(0.15, 1).toDouble())),
            ),
            _slider(
              label: ui('Soft'),
              value: _hsv.saturation * 100,
              max: 100,
              onChanged: (v) => setState(() => _hsv = _hsv
                  .withSaturation((v / 100).clamp(0.05, 1).toDouble())),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(ui('Cancel')),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, colour),
                    child: Text(ui('Use this colour')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider({
    required String label,
    required double value,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 54,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          child: Slider(value: value, max: max, onChanged: onChanged),
        ),
      ],
    );
  }
}
