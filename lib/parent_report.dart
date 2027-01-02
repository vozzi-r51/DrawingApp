import 'package:flutter/material.dart';

import 'app_state.dart';
import 'l10n.dart';
import 'profile.dart';
import 'stories_data.dart';
import 'theme3d.dart';
import 'ui_strings.dart';

/// A plain-language report of what the child has finished so far.
///
/// Parents asked for a simple answer to "what has she done?" — not a
/// dashboard. Everything here is read from the on-device stores, so the
/// report works with no network and never leaves the phone.
class ParentReport extends StatelessWidget {
  const ParentReport({super.key});

  @override
  Widget build(BuildContext context) {
    final player = PlayerStore.instance;
    final progress = ProgressStore.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([player, progress]),
      builder: (context, _) {
        final name = player.profile.name.trim();
        // A name typed in either script is inserted as-is; only the fallback
        // needs translating.
        final firstName = name.isEmpty ? t('parents.report.someChild') : name;
        final steps = kAdventure.length;
        final doneSteps = kAdventure
            .where((step) => player.isDone(step.id))
            .length;
        final stars = progress.totalStars;
        final drawings = progress.drawingsCount;
        final skillsTouched = progress.skillStars.values.where((s) => s > 0);
        final skillsMastered = progress.skillStars.values.where((s) => s >= 3);
        final storyPages = progress.totalStoryPagesRead;
        final totalStoryPages =
            kStories.fold<int>(0, (sum, story) => sum + story.pages.length);

        return DepthCard(
          colors: const [Colors.white, Color(0xFFFFF6E6)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('📋', style: TextStyle(fontSize: 26)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tIn('parents.report.title', {'name': firstName}),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Pill(
                      emoji: '⭐',
                      label: tIn('parents.report.stars', {'n': stars})),
                  _Pill(
                      emoji: '🎨',
                      label: tIn('parents.report.drawings', {'n': drawings})),
                  _Pill(
                      emoji: '🧩',
                      label: tIn('parents.report.steps',
                          {'a': doneSteps, 'b': steps})),
                  _Pill(
                      emoji: '📖',
                      label: tIn('parents.report.storyPages',
                          {'a': storyPages, 'b': totalStoryPages})),
                  _Pill(
                      emoji: '✏️',
                      label: tIn('parents.report.skills',
                          {'n': skillsTouched.length})),
                  _Pill(
                      emoji: '🏅',
                      label: tIn('parents.report.mastered',
                          {'n': skillsMastered.length})),
                  _Pill(
                      emoji: '🖍️',
                      label: tIn('parents.report.guided',
                          {'n': progress.pagesGuided})),
                ],
              ),
              const SizedBox(height: 14),
              Text(ui('First steps'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              for (final step in kAdventure)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Icon(
                        player.isDone(step.id)
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        size: 19,
                        color: player.isDone(step.id)
                            ? const Color(0xFF2E9E5B)
                            : Colors.black26,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          step.title(isUrdu),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: player.isDone(step.id)
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (player.isDone(step.id))
                        Text(ui('done'),
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2E9E5B))),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Text(ui('Stories'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              for (final story in kStories)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(story.title(isUrdu),
                            style: const TextStyle(fontSize: 14)),
                      ),
                      Text(
                        tIn('parents.report.pages', {
                          'a': progress.unlockedPage(story.id) + 1,
                          'b': story.pages.length,
                        }),
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                t(doneSteps == 0 && stars == 0 && drawings == 0
                    ? 'parents.report.empty'
                    : 'parents.report.privacy'),
                style: const TextStyle(fontSize: 12.5, color: K3D.inkSoft),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.emoji, required this.label});
  final String emoji;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: K3D.creamDeep, width: 1.4),
      ),
      child: Text(
        '$emoji $label',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }
}
