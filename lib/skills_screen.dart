import 'package:flutter/material.dart';

import 'l10n.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'characters.dart';
import 'drawing_canvas.dart';
import 'home.dart';
import 'skills_data.dart';
import 'theme3d.dart';
import 'ui_strings.dart';

/// "Step 2 of 3" — Urdu digits when the app is in Urdu.
String _stepCaption(int step) => isUrdu
    ? 'مرحلہ ${num3(step)} از ${num3(kSkillSteps)}'
    : 'Step $step of $kSkillSteps';

String _nextStepLine(int step) => isUrdu
    ? 'مرحلہ ${num3(step)}! ایک اور قدم 🎉'
    : 'Step $step! One more 🎉';

String get _allStepsLine => isUrdu
    ? 'تینوں مرحلے مکمل! شاندار 🎉'
    : 'All three steps done! Brilliant 🎉';

/// 50 drawing & colouring skills, each with three gentle steps.
/// Finishing a step earns a star (saved on device) and praise from that
/// skill's character in their own voice. Nothing is timed and nothing can
/// be lost: stopping after step one keeps the first star forever.
class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<DrawingSkill>>{};
    for (final skill in kSkills) {
      groups.putIfAbsent(skill.group, () => []).add(skill);
    }
    return Column(
      children: [
        const CharacterHeader(characterId: 'bobo', feature: 'skills'),
        AnimatedBuilder(
          animation: ProgressStore.instance,
          builder: (context, _) => Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              '${t('skills.title')} — '
              '${isUrdu ? 'تمہارے ستارے' : 'your stars'}: '
              '${num3(ProgressStore.instance.totalStars)} ⭐',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: ProgressStore.instance,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              children: [
                for (final entry in groups.entries) ... [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(ui(entry.key),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  for (final skill in entry.value) _SkillCard(skill: skill),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One skill in the list: the step the child is on right now, and the
/// stars earned so far.
class _SkillCard extends StatelessWidget {
  const _SkillCard({required this.skill});

  final DrawingSkill skill;

  @override
  Widget build(BuildContext context) {
    final stars = ProgressStore.instance.starsFor(skill.id);
    final steps = skill.steps;
    final index = stars >= kSkillSteps ? kSkillSteps - 1 : stars;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: AssetImage(characterById(skill.character).imageAsset),
        ),
        title: Text(skill.title(isUrdu),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(steps[index].text(isUrdu)),
            const SizedBox(height: 3),
            Text(
              stars >= kSkillSteps
                  ? _allStepsLine
                  : _stepCaption(stars + 1),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: K3D.ink,
              ),
            ),
          ],
        ),
        trailing: Text(
          '⭐' * stars + '☆' * (kSkillSteps - stars),
          style: const TextStyle(fontSize: 16),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SkillActivityScreen(skill: skill),
          ),
        ),
      ),
    );
  }
}

/// Whether the current skill step has enough painting behind it.
///
/// [fills] counts bucket fills: filling the whole page with the bucket is a
/// finished picture, so it must earn the star even though it leaves no
/// brush points.
bool skillStepReady({
  required int points,
  required int fills,
  required int needed,
}) {
  // A finished page, however it was coloured, is a finished step.
  return fills > 0 || points >= needed;
}

class SkillActivityScreen extends StatefulWidget {
  const SkillActivityScreen({super.key, required this.skill});
  final DrawingSkill skill;

  @override
  State<SkillActivityScreen> createState() => _SkillActivityScreenState();
}

class _SkillActivityScreenState extends State<SkillActivityScreen> {
  /// 1-based step the child is on; it starts where their stars left off,
  /// so a child who stopped after step one comes back to step two.
  late int _step;

  /// True once all three steps are done — the drawing stays open.
  late bool _done;

  int _points = 0;
  int _fills = 0;

  @override
  void initState() {
    super.initState();
    final stars = ProgressStore.instance.starsFor(widget.skill.id);
    _done = stars >= kSkillSteps;
    _step = _done ? kSkillSteps : stars + 1;
  }

  List<SkillStep> get _steps => widget.skill.steps;

  SkillStep get _current => _steps[_step - 1];

  /// Drawing needed for the current step: gently more each time, never a
  /// test — twenty points is a few seconds of finger drawing.
  int get _need => 20 + 12 * (_step - 1);

  Future<void> _finish() async {
    final skill = widget.skill;
    final wasLast = _step >= kSkillSteps;
    await ProgressStore.instance.awardStar(skill.id);
    await AudioService.instance.praise(skill.character);
    if (!mounted) return;
    setState(() {
      if (wasLast) {
        _done = true;
      } else {
        _step += 1;
        // The next step asks for new painting, not the last step's marks.
        _points = 0;
        _fills = 0;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_done ? _allStepsLine : _nextStepLine(_step)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final skill = widget.skill;
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(skill.title(isUrdu)),
      ),
      body: Screen3D(
        accent: 'skills',
        child: Padding(
          padding: const EdgeInsets.only(top: kToolbarHeight),
          child: SafeArea(
            child: Column(
              children: [
                CharacterHeader(characterId: skill.character, feature: 'skills'),
                ThreeStepBar(current: _step, count: kSkillSteps),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: Column(
                    children: [
                      Text(
                        _done ? _allStepsLine : _stepCaption(_step),
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _current.text(isUrdu),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: DrawingCanvas(
                    voiceCharacter:
                        (skill.character == 'noor' || skill.character == 'coco')
                            ? skill.character
                            : 'noor',
                    onStrokeCount: (points, strokes) =>
                        setState(() => _points = points),
                    onFill: () => setState(() => _fills++),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: FilledButton.icon(
                    onPressed: !skillStepReady(
                                points: _points, fills: _fills, needed: _need) ||
                            _done
                        ? null
                        : _finish,
                    icon: const Icon(Icons.star, size: 28),
                    label: Text(
                      ui(_done ? 'Done! ⭐' : 'Done! Give Me a Star'),
                      style: const TextStyle(fontSize: 18),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(60),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
