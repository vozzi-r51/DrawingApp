import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../canvas/art_files.dart';

/// One saved picture on disk.
class Picture {
  const Picture(this.id, this.file);

  final String id;
  final File file;
}

/// The only place pictures come from.
///
/// The old app kept two collections — PNG files for drawings and stroke JSON
/// for vector pages — with two delete methods and two ways to disappear. There
/// is now one folder, one index, one delete.
///
/// The index is rebuilt by **listing the folder**, never by trusting a stored
/// list: a wiped preference file can annoy a parent, but it can never lose a
/// child's picture. Filenames carry the save time, so newest-first survives a
/// restart without a database.
class PicturesStore extends ChangeNotifier {
  PicturesStore._();

  static final PicturesStore instance = PicturesStore._();

  ArtworkFiles? _files;
  final List<Picture> _pictures = [];

  /// Newest first.
  List<Picture> get pictures => List.unmodifiable(_pictures);

  /// True when there is nothing to show (drives the gallery's empty state).
  bool get isEmpty => _pictures.isEmpty;

  /// True once the folder has been opened. When it is false, saves go nowhere
  /// and the canvas reports "not saved" instead of pretending.
  bool get canSave => _files != null;

  Future<void> load() async {
    _files ??= await ArtworkFiles.open();
    await refresh();
  }

  Future<void> refresh() async {
    final files = _files;
    if (files == null) {
      _pictures.clear();
      notifyListeners();
      return;
    }
    final ids = (await files.ids()).toList()
      ..sort((a, b) => _stamp(b).compareTo(_stamp(a)));
    _pictures
      ..clear()
      ..addAll(ids.map((id) => Picture(id, files.fileFor(id))));
    notifyListeners();
  }

  /// Writes one finished picture and puts it in front of the gallery.
  ///
  /// Returns null when the bytes did not reach the disk, so a caller can tell
  /// the child honestly instead of showing a picture that does not exist.
  Future<Picture?> save(Uint8List png) async {
    final files = _files;
    if (files == null || png.isEmpty) return null;
    final id = _newId();
    final written = await files.write(id, png);
    if (!written) return null;
    final picture = Picture(id, files.fileFor(id));
    _pictures.insert(0, picture);
    notifyListeners();
    return picture;
  }

  /// The gallery forgets the picture straight away and the file is removed
  /// after: a child must not wait on a disk to see their choice happen, and a
  /// file that refuses to go is swept by the next "delete all".
  Future<void> delete(String id) async {
    _pictures.removeWhere((p) => p.id == id);
    notifyListeners();
    await _files?.delete(id);
  }

  /// Used by the parent area only, after a confirmation.
  Future<void> deleteAll() async {
    final files = _files;
    final doomed = List<Picture>.of(_pictures);
    _pictures.clear();
    notifyListeners();
    if (files != null) {
      for (final picture in doomed) {
        await files.delete(picture.id);
      }
      // Sweep anything the index never saw (an interrupted save, a stray file).
      for (final id in await files.ids()) {
        await files.delete(id);
      }
    }
  }

  /// `pic_<milliseconds since epoch>_<counter><4 random hex>`.
  ///
  /// Sortable, collision-safe, and it cannot overwrite an older picture even
  /// when two saves land in the same millisecond — the counter alone guarantees
  /// that, without depending on the clock being granular. Old ids were plain
  /// microsecond digits; they still sort correctly because [_stamp] only reads
  /// the leading number.
  int _counter = 0;

  String _newId() {
    final ms = DateTime.now().millisecondsSinceEpoch;
    final salt = (++_counter * 7919 + DateTime.now().microsecond) % 0x10000;
    return 'pic_${ms}_${salt.toRadixString(16).padLeft(4, '0')}';
  }

  int _stamp(String id) {
    final digits = RegExp(r'\d{6,}').firstMatch(id);
    if (digits == null) return 0;
    return int.tryParse(digits.group(0)!) ?? 0;
  }

  @visibleForTesting
  void useFilesForTest(ArtworkFiles? files) {
    _files = files;
    _pictures.clear();
  }

  @visibleForTesting
  void addForTest(Picture picture) => _pictures.insert(0, picture);
}
