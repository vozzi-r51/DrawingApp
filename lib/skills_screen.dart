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

/// 50 drawing & colouring skills. Each skill is a small gentle
/// activity; finishing earns a star (saved on device) and praise
/// from that skill's character in their own voice.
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
                for (final entry in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(ui(entry.key),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  for (final skill in entry.value)
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: AssetImage(
                              characterById(skill.character).imageAsset),
                        ),
                        title: Text(skill.title(isUrdu),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(skill.prompt(isUrdu)),
                        trailing: Text(
                          '⭐' * ProgressStore.instance.starsFor(skill.id) +
                              '☆' *
                                  (3 -
                                      ProgressStore.instance
                                          .starsFor(skill.id)),
                          style: const TextStyle(fontSize: 16),
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SkillActivityScreen(skill: skill),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SkillActivityScreen extends StatefulWidget {
  const SkillActivityScreen({super.key, required this.skill});
  final DrawingSkill skill;

  @override
  State<SkillActivityScreen> createState() => _SkillActivityScreenState();
}

class _SkillActivityScreenState extends State<SkillActivityScreen> {
  int _points = 0;
  bool _done = false;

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
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                skill.prompt(isUrdu),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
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
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: FilledButton.icon(
                onPressed: _points < 20 || _done
                    ? null
                    : () async {
                        setState(() => _done = true);
                        await ProgressStore.instance.awardStar(skill.id);
                        await AudioService.instance.praise(skill.character);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  ui('Well done! You earned a star ⭐')),
                            ),
                          );
                        }
                      },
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
