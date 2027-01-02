import 'dart:collection';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'vector_art.dart';
import 'vector_store.dart';
import 'vector_stroke.dart';

/// What a finger does on the paper.
enum VectorTool { fill, brush, eraser, move }

/// The whole interactive state of one vector colouring page: fills, brush
/// strokes, undo/redo, the chosen tool and colour, and save/restore.
///
/// Kept apart from the widget so tests can drive it directly and so the same
/// state can be rendered to an image for export.
class VectorArtState extends ChangeNotifier {
  VectorArtState({required this.art, VectorArtStore? store})
      : _store = store ?? VectorArtStore.instance,
        selectedColour = art.palette.first;

  final VectorArt art;
  final VectorArtStore _store;

  final Map<String, Color> _fills = {};
  final List<VectorBrushStroke> _strokes = [];
  final List<_VectorEdit> _undo = [];
  final List<_VectorEdit> _redo = [];

  Color selectedColour;
  double brushWidth = 7;
  VectorTool tool = VectorTool.fill;

  /// Bumped on every change so the painter repaints exactly once per edit.
  int revision = 0;

  VectorBrushStroke? _live;

  Map<String, Color> get fills => UnmodifiableMapView(_fills);
  List<VectorBrushStroke> get strokes => UnmodifiableListView(_strokes);

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  bool get hasArtwork => _fills.isNotEmpty || _strokes.isNotEmpty;

  /// The colour currently shown for [region]: the child's choice, or the
  /// authored colour until they choose.
  Color colourOf(VectorRegion region) =>
      _fills[region.id] ?? region.defaultFill;

  bool isFilled(VectorRegion region) => _fills.containsKey(region.id);

  int get colouredCount => art.colourableRegions.where(isFilled).length;
  int get colourableCount => art.colourableRegions.length;

  void setTool(VectorTool value) {
    if (tool == value) return;
    tool = value;
    _touch();
  }

  void setColour(Color value) {
    selectedColour = value;
    // Picking a colour means the child wants to use it.
    if (tool == VectorTool.move || tool == VectorTool.eraser) {
      tool = VectorTool.brush;
    }
    _touch();
  }

  void setBrushWidth(double value) {
    brushWidth = value.clamp(2, 30).toDouble();
    _touch();
  }

  // ---------------------------------------------------------------- filling

  /// Fills the topmost region under [point] (viewBox coordinates).
  /// Returns the region that took the colour, or null when the tap landed on
  /// a printed detail or outside the page.
  VectorRegion? fillAt(Offset point) {
    final region = art.regionAt(point);
    if (region == null) return null;
    fillRegion(region, selectedColour);
    return region;
  }

  void fillRegion(VectorRegion region, Color colour) {
    if (!region.colourable) return;
    final before = _fills[region.id];
    if ((before ?? region.defaultFill).toARGB32() == colour.toARGB32() &&
        before != null) {
      return;
    }
    _fills[region.id] = colour;
    _push(_FillEdit(region.id, before, colour));
    _touch();
  }

  // ---------------------------------------------------------------- strokes

  void beginStroke(Offset point) {
    _live = VectorBrushStroke(
      colour: tool == VectorTool.eraser ? const Color(0x00000000) : selectedColour,
      width: tool == VectorTool.eraser ? brushWidth * 2.4 : brushWidth,
      erase: tool == VectorTool.eraser,
    )..points.add(point);
    _strokes.add(_live!);
    _touch();
  }

  void extendStroke(Offset point) {
    final stroke = _live;
    if (stroke == null) return;
    final last = stroke.points.last;
    if ((point - last).distance < 1.2) return;
    stroke.points.add(point);
    _touch();
  }

  /// Finishes the live stroke and makes it undoable.
  VectorBrushStroke? endStroke() {
    final stroke = _live;
    _live = null;
    if (stroke == null) return null;
    if (stroke.points.isEmpty) {
      _strokes.remove(stroke);
      _touch();
      return null;
    }
    _push(_StrokeEdit(stroke));
    _touch();
    return stroke;
  }

  // ------------------------------------------------------------------ edits

  void _push(_VectorEdit edit) {
    _undo.add(edit);
    _redo.clear();
  }

  void undo() {
    if (_undo.isEmpty) return;
    final edit = _undo.removeLast();
    edit.undo(this);
    _redo.add(edit);
    _touch();
  }

  void redo() {
    if (_redo.isEmpty) return;
    final edit = _redo.removeLast();
    edit.redo(this);
    _undo.add(edit);
    _touch();
  }

  /// Wipes the page back to the authored colours. Undoable, so a mis-tap on
  /// a child's finished elephant is never a disaster.
  void clearAll() {
    if (!hasArtwork) return;
    final before = <String, Color>{..._fills};
    final strokes = List<VectorBrushStroke>.from(_strokes);
    _fills.clear();
    _strokes.clear();
    _push(_ClearEdit(before, strokes));
    _touch();
  }

  // ------------------------------------------------------------ save / load

  Future<bool> save() => _store.save(art.id, _fills, _strokes);

  /// Restores previously saved artwork. Returns true when something was
  /// there to restore.
  Future<bool> load() async {
    final saved = await _store.load(art.id);
    if (saved == null || saved.isEmpty) return false;
    _fills
      ..clear()
      ..addAll(saved.fills);
    _strokes
      ..clear()
      ..addAll(saved.strokes);
    _undo.clear();
    _redo.clear();
    _touch();
    return true;
  }

  Future<void> deleteSaved() async {
    _fills.clear();
    _strokes.clear();
    _undo.clear();
    _redo.clear();
    await _store.clear(art.id);
    _touch();
  }

  void _touch() {
    revision++;
    notifyListeners();
  }
}

abstract class _VectorEdit {
  void undo(VectorArtState state);
  void redo(VectorArtState state);
}

class _FillEdit implements _VectorEdit {
  _FillEdit(this.regionId, this.before, this.after);
  final String regionId;
  final Color? before;
  final Color after;

  @override
  void undo(VectorArtState state) {
    if (before == null) {
      state._fills.remove(regionId);
    } else {
      state._fills[regionId] = before!;
    }
  }

  @override
  void redo(VectorArtState state) => state._fills[regionId] = after;
}

class _StrokeEdit implements _VectorEdit {
  _StrokeEdit(this.stroke);
  final VectorBrushStroke stroke;

  @override
  void undo(VectorArtState state) => state._strokes.remove(stroke);

  @override
  void redo(VectorArtState state) {
    if (!state._strokes.contains(stroke)) state._strokes.add(stroke);
  }
}

class _ClearEdit implements _VectorEdit {
  _ClearEdit(this.fills, this.strokes);
  final Map<String, Color> fills;
  final List<VectorBrushStroke> strokes;

  @override
  void undo(VectorArtState state) {
    state._fills
      ..clear()
      ..addAll(fills);
    state._strokes
      ..clear()
      ..addAll(strokes);
  }

  @override
  void redo(VectorArtState state) {
    state._fills.clear();
    state._strokes.clear();
  }
}
