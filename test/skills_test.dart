import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/skills_data.dart';
import 'package:kids_drawing/skills_screen.dart';
import 'package:kids_drawing/theme3d.dart';

DrawingSkill _skill(String id) => kSkills.firstWhere((s) => s.id == id);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.instance.skillStars.clear();
  });

  test('all fifty skills have three steps, in both languages', () {
    expect(kSkills.length, 50);
    for (final skill in kSkills) {
      expect(skill.steps.length, kSkillSteps);
      expect(skill.steps.first.en, skill.promptEn);
      for (final step in skill.steps) {
        expect(step.en.trim(), isNotEmpty);
        expect(step.ur.trim(), isNotEmpty);
      }
    }
  });

  testWidgets('a new skill opens at step one, with the 1-2-3 bar',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final skill = _skill('fm-01');
    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: SkillActivityScreen(skill: skill)),
    );
    await tester.pump();

    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text(skill.promptEn), findsOneWidget);
  });

  testWidgets('two stars remembered: the child comes back to step three',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final skill = _skill('fm-02');
    ProgressStore.instance.skillStars[skill.id] = 2;

    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: SkillActivityScreen(skill: skill)),
    );
    await tester.pump();

    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(find.text(skill.steps.last.en), findsOneWidget);
    // Two finished steps are ticked, the third is still to do.
    expect(find.text('✓'), findsNWidgets(2));
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('the skills list shows each child their next step',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: K3D.theme(), home: const Scaffold(body: SkillsScreen())),
    );
    await tester.pump();

    expect(find.text('Step 1 of 3'), findsWidgets);
    expect(find.byType(ThreeStepBar), findsNothing);
  });
}
