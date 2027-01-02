import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/canvas/art_files.dart';
import 'package:kids_drawing/store/pictures.dart';

/// §12: a picture that is saved is really on disk, survives a restart, and a
/// picture that is deleted really goes. One store, one folder, no database.
Uint8List _png() => Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 1, 2, 3]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late PicturesStore store;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('pictures_test');
    store = PicturesStore.instance;
    store.useFilesForTest(await ArtworkFiles.openIn(dir));
  });

  tearDown(() async {
    store.useFilesForTest(null);
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('a saved picture is a real PNG file', () async {
    expect(store.canSave, isTrue);
    final saved = await store.save(_png());
    expect(saved, isNotNull);
    expect(saved!.file.existsSync(), isTrue);
    expect(saved.file.readAsBytesSync(), _png());
  });

  test('the newest picture comes first', () async {
    await store.save(_png());
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = await store.save(_png());
    expect(store.pictures.first.id, second!.id);
    expect(store.pictures.length, 2);
  });

  test('the index is rebuilt from the folder, not from memory', () async {
    await store.save(_png());
    // Simulate a restart: forget everything, then load the same folder.
    store.useFilesForTest(await ArtworkFiles.openIn(dir));
    await store.refresh();
    expect(store.pictures.length, 1);
  });

  test('deleting removes the file and the entry', () async {
    final saved = (await store.save(_png()))!;
    await store.delete(saved.id);
    expect(store.pictures, isEmpty);
    expect(saved.file.existsSync(), isFalse);
  });

  test('delete all empties the folder, including stray files', () async {
    await store.save(_png());
    await store.save(_png());
    File('${dir.path}/stray.png').writeAsBytesSync(_png());
    await store.deleteAll();
    expect(store.isEmpty, isTrue);
    expect(dir.listSync().whereType<File>(), isEmpty);
  });

  test('a save with no folder reports failure instead of pretending', () async {
    store.useFilesForTest(null);
    expect(store.canSave, isFalse);
    expect(await store.save(_png()), isNull);
  });

  test('empty bytes are never written', () async {
    expect(await store.save(Uint8List(0)), isNull);
  });

  test('two saves in the same millisecond do not overwrite each other',
      () async {
    final a = await store.save(_png());
    final b = await store.save(_png());
    expect(a!.id, isNot(b!.id));
    expect(dir.listSync().whereType<File>().length, 2);
  });
}
