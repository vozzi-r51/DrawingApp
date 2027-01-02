import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Finished pictures live in **files**, one PNG per picture, in the app's own
/// documents folder (`artworks/<id>.png`).
///
/// They used to be base64 strings inside `SharedPreferences`. That works for a
/// handful of pictures and then falls over: preferences are loaded into memory
/// as one block at startup, so every saved drawing made the whole app slower
/// to open, and a single large value can be rejected by the platform. Files
/// also survive a preferences wipe.
///
/// Nothing leaves the device: the folder is private to the app.
class ArtworkFiles {
  ArtworkFiles(this.directory);

  final Directory directory;

  /// Opens the real folder, or returns null when there is no writable file
  /// system (unit tests, or a platform that refuses the plugin). Callers then
  /// fall back to the old preference storage, so a picture is never lost just
  /// because the folder is unavailable.
  static Future<ArtworkFiles?> open() async {
    try {
      // Bounded: a platform that never answers must not hold up startup.
      final documents = await getApplicationDocumentsDirectory()
          .timeout(const Duration(seconds: 3));
      return await openIn(Directory('${documents.path}/artworks'));
    } catch (_) {
      return null;
    }
  }

  /// Opens (and creates) a specific folder — used by tests and by the
  /// migration.
  static Future<ArtworkFiles> openIn(Directory directory) async {
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return ArtworkFiles(directory);
  }

  File fileFor(String id) => File('${directory.path}/$id.png');

  /// Writes one picture. Returns false when the bytes did not reach the disk,
  /// so the caller can keep the old storage path instead of pretending.
  Future<bool> write(String id, Uint8List png) async {
    try {
      await fileFor(id).writeAsBytes(png, flush: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Uint8List?> read(String id) async {
    try {
      final file = fileFor(id);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      return bytes.isEmpty ? null : bytes;
    } catch (_) {
      return null;
    }
  }

  /// Deletes one picture. A failed delete must not throw: the index is
  /// rewritten anyway, so the picture simply stops being listed.
  Future<void> delete(String id) async {
    try {
      final file = fileFor(id);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Left on disk; the gallery no longer points at it.
    }
  }

  /// Ids of the pictures actually on disk. This is how the gallery builds its
  /// index — by listing the folder, never by trusting a stored list — and how
  /// "delete all" finds a file an interrupted save left behind.
  Future<Set<String>> ids() async {
    try {
      final found = <String>{};
      await for (final entry in directory.list()) {
        final name = entry.uri.pathSegments.last;
        if (!name.endsWith('.png')) continue;
        found.add(name.substring(0, name.length - 4));
      }
      return found;
    } catch (_) {
      return <String>{};
    }
  }
}
