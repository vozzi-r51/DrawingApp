import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_drawing/canvas/art_files.dart';
import 'package:kids_drawing/l10n.dart';
import 'package:kids_drawing/screens/gallery.dart';
import 'package:kids_drawing/store/pictures.dart';
import 'package:kids_drawing/store/settings.dart';

/// §10: My Pictures shows real files, handles nothing-at-all gracefully, and
/// deleting asks first.
final Uint8List _onePixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

Future<Directory> _prepare(WidgetTester tester, {int pictures = 0}) async {
  SettingsStore.instance.resetForTest(language: 'en');
  final dir = await Directory.systemTemp.createTemp('gallery_test');
  addTearDown(() async {
    PicturesStore.instance.useFilesForTest(null);
    if (await dir.exists()) await dir.delete(recursive: true);
  });
  final store = PicturesStore.instance;
  store.useFilesForTest(await ArtworkFiles.openIn(dir));
  for (var i = 0; i < pictures; i++) {
    await store.save(_onePixel);
  }
  await tester.binding.setSurfaceSize(const Size(400, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  return dir;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('an empty gallery invites the child to draw', (tester) async {
    await _prepare(tester);
    await tester.pumpWidget(const MaterialApp(home: GalleryScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(t('gallery.empty')), findsOneWidget);
    expect(find.text(t('home.draw')), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('saved pictures appear as thumbnails', (tester) async {
    await _prepare(tester, pictures: 3);
    await tester.pumpWidget(const MaterialApp(home: GalleryScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InkWell), findsNWidgets(3));
    expect(find.text(t('gallery.empty')), findsNothing);
  });

  testWidgets('a picture opens and can be deleted after a confirmation',
      (tester) async {
    await _prepare(tester, pictures: 1);
    await tester.pumpWidget(const MaterialApp(home: GalleryScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(PicturesStore.instance.pictures.length, 1);

    await tester.tap(find.byType(InkWell).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(t('gallery.deleteOne')), findsOneWidget);

    await tester.tap(find.text(t('common.delete')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(PicturesStore.instance.pictures, isEmpty);
  });

  testWidgets('cancelling a delete keeps the picture', (tester) async {
    await _prepare(tester, pictures: 1);
    await tester.pumpWidget(const MaterialApp(home: GalleryScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(InkWell).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text(t('common.cancel')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(PicturesStore.instance.pictures.length, 1);
  });
}
