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

/// The folder is created in `setUp`, which runs outside the widget test's fake
/// async zone. Real file IO inside a `testWidgets` body never completes — that
/// is what hung the suite for twenty minutes — so anything that touches the
/// disk goes here or inside `tester.runAsync`.
late Directory _dir;

Future<void> _pumpGallery(WidgetTester tester, {int pictures = 0}) async {
  SettingsStore.instance.resetForTest(language: 'en');
  await tester.runAsync(() async {
    for (var i = 0; i < pictures; i++) {
      await PicturesStore.instance.save(_onePixel);
    }
  });
  await tester.binding.setSurfaceSize(const Size(400, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: GalleryScreen()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    _dir = await Directory.systemTemp.createTemp('gallery_test');
    PicturesStore.instance.useFilesForTest(await ArtworkFiles.openIn(_dir));
  });

  tearDown(() async {
    PicturesStore.instance.useFilesForTest(null);
    if (await _dir.exists()) await _dir.delete(recursive: true);
  });

  testWidgets('an empty gallery invites the child to draw', (tester) async {
    await _pumpGallery(tester);
    await tester.pumpWidget(const MaterialApp(home: GalleryScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(t('gallery.empty')), findsOneWidget);
    expect(find.text(t('home.draw')), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('saved pictures appear as thumbnails', (tester) async {
    await _pumpGallery(tester, pictures: 3);
    expect(find.byKey(const ValueKey('picture-tile')), findsNWidgets(3));
    expect(find.text(t('gallery.empty')), findsNothing);
  });

  testWidgets('a picture opens and can be deleted after a confirmation',
      (tester) async {
    await _pumpGallery(tester, pictures: 1);
    expect(PicturesStore.instance.pictures.length, 1);

    await tester.tap(find.byKey(const ValueKey('picture-tile')).first);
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
    await _pumpGallery(tester, pictures: 1);
    await tester.tap(find.byKey(const ValueKey('picture-tile')).first);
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
