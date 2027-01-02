import 'dart:convert';
import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';

import 'vector_stroke.dart';

/// Artwork the child has saved: which region holds which colour, plus any
/// brush strokes on top.
class VectorSavedArt {
  const VectorSavedArt({required this.fills, required this.strokes});

  final Map<String, Color> fills;
  final List<VectorBrushStroke> strokes;

  bool get isEmpty => fills.isEmpty && strokes.isEmpty;
}

/// On-device storage for vector artwork. One JSON key per illustration,
/// written only to `SharedPreferences`: no account, no network, nothing
/// leaves the phone — the same rule as the rest of the app.
class VectorArtStore {
  VectorArtStore._();
  static final VectorArtStore instance = VectorArtStore._();

  static String keyFor(String artId) => 'vectorArt:$artId';

  Future<VectorSavedArt?> load(String artId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(keyFor(artId));
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final fills = <String, Color>{};
      (json['fills'] as Map<String, dynamic>? ?? const {}).forEach((id, v) {
        if (v is num) fills[id] = Color(v.toInt());
      });
      final strokes = <VectorBrushStroke>[];
      for (final s in (json['strokes'] as List<dynamic>? ?? const [])) {
        if (s is Map<String, dynamic>) {
          strokes.add(VectorBrushStroke.fromJson(s));
        }
      }
      return VectorSavedArt(fills: fills, strokes: strokes);
    } catch (_) {
      // Damaged saved art must never stop the page from opening.
      return null;
    }
  }

  Future<bool> save(
    String artId,
    Map<String, Color> fills,
    List<VectorBrushStroke> strokes,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = <String, dynamic>{
        'fills': {
          for (final entry in fills.entries) entry.key: entry.value.toARGB32(),
        },
        'strokes': [for (final s in strokes) s.toJson()],
      };
      return await prefs.setString(keyFor(artId), jsonEncode(data));
    } catch (_) {
      return false;
    }
  }

  Future<void> clear(String artId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(keyFor(artId));
    } catch (_) {
      // Nothing to do: the artwork simply stays as it is.
    }
  }
}
