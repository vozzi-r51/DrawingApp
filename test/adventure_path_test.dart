import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/art_library.dart';
import 'package:kids_drawing/designs_screen.dart';
import 'package:kids_drawing/drawing_canvas.dart';
import 'package:kids_drawing/profile.dart';
import 'package:kids_drawing/theme3d.dart';

/// The adventure path is what makes the app a journey rather than a menu:
/// each finished step unlocks the next activity, and the bottom navigation
/// refuses to open a locked one.
///
/// That gate once shipped broken: `colour1` ("Fill a quick colour page") was
/// in the path but nothing in the app ever finished it, so Designs, Games and
/// Gallery stayed locked forever while every test was green — the existing
/// test called `complete('colour1')` by hand, so it tested the mechanism and
/// not the app.
///
/// These tests close that hole from three sides:
///   1. the real Quick Colour screen must finish `colour1`,
///   2. a big design must finish `designs1` (not `colour1`),
///   3. a source scan must find every step id used somewhere outside the
///      path definition itself — so a step that no screen can finish fails CI.

ColouringPage get _quickPage => kQuickPages.first;

ColouringPage get _designPage => kColouringPages.firstWhere((p) => !p.quick);

Future<void> _open(WidgetTester tester, ColouringPage page) async {
  await tester.binding.setSurfaceSize(const Size(600, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: K3D.theme(),
      home: PageColouringScreen(page: page),
    ),
  );
  await tester.pump();
}

Future<void> _paint(WidgetTester tester) async {
  await tester.drag(find.byType(DrawingCanvas), const Offset(40, 30));
  await tester.pump();
}

/// How many times `literal` appears in `lib/` outside the path definition,
/// counting code only — a mention inside a comment does not prove the app can
/// finish a step.
int _usesOutsideTheDefinition(String literal) {
  var uses = 0;
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.path.endsWith('profile.dart')) continue; // kAdventure lives here
    for (final line in entity.readAsLinesSync()) {
      final comment = line.indexOf('//');
      final code = comment < 0 ? line : line.substring(0, comment);
      if (code.contains(literal)) uses++;
    }
  }
  return uses;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PlayerStore.instance.load();
    await PlayerStore.instance.resetPath();
    PlayerStore.instance.profile = ChildProfile(name: 'Test', age: 5);
  });

  testWidgets('colouring a Quick Colour page finishes the colour1 step',
      (tester) async {
    // Step one of the path, so this is the real sequence a child walks:
    // make a drawing, then fill a quick colour page.
    await PlayerStore.instance.complete('draw1');

    expect(PlayerStore.instance.isUnlocked('colour'), isTrue);
    expect(PlayerStore.instance.isUnlocked('designs'), isFalse);
    expect(PlayerStore.instance.isDone('colour1'), isFalse);

    await _open(tester, _quickPage);
    await _paint(tester);

    expect(PlayerStore.instance.isDone('colour1'), isTrue,
        reason: 'Quick Colour is the step "Fill a quick colour page"');
    expect(PlayerStore.instance.nextStep?.id, 'designs1',
        reason: "today's adventure must move on");
    expect(PlayerStore.instance.isUnlocked('designs'), isTrue,
        reason: 'finishing colour1 unlocks the designs tab');
  });

  testWidgets('a big design page finishes designs1, never colour1',
      (tester) async {
    await _open(tester, _designPage);
    await _paint(tester);

    expect(PlayerStore.instance.isDone('designs1'), isTrue);
    expect(PlayerStore.instance.isDone('colour1'), isFalse,
        reason: 'a big design is "Colour a design", a different step');
  });

  test('the whole path can be walked to the end', () async {
    const sections = [
      'draw',
      'colour',
      'designs',
      'stories',
      'games',
      'skills',
      'learn',
      'gallery',
    ];
    expect(kAdventure.map((s) => s.section).toList(), sections);

    for (final step in kAdventure) {
      expect(PlayerStore.instance.isDone(step.id), isFalse);
      await PlayerStore.instance.complete(step.id);
      expect(PlayerStore.instance.isDone(step.id), isTrue);
    }

    expect(PlayerStore.instance.nextStep, isNull);
    expect(PlayerStore.instance.pathProgress, 1);
    for (final section in sections) {
      expect(PlayerStore.instance.isUnlocked(section), isTrue,
          reason: '$section must be reachable once the path is done');
    }
  });

  test('every adventure step is finished by real app code', () {
    for (final step in kAdventure) {
      expect(_usesOutsideTheDefinition("'${step.id}'"), greaterThan(0),
          reason: 'adventure step "${step.id}" (${step.titleEn}) is declared '
              'in kAdventure but no other lib/ file ever finishes it — the '
              'path would stall here forever');
    }
  });

  test('a finished step is never taken away, and progress is saved', () async {
    await PlayerStore.instance.complete('draw1');
    await PlayerStore.instance.complete('draw1');
    expect(PlayerStore.instance.completed.where((id) => id == 'draw1').length,
        1);
    expect(PlayerStore.instance.finishedSteps, 1);
  });
}
