import 'package:flutter/material.dart';

import 'app_state.dart';
import 'profile.dart';
import 'stories_data.dart';
import 'theme3d.dart';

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
        final firstName = name.isEmpty ? 'your child' : name;
        final steps = kAdventure.length;
        final doneSteps = kAdventure
            .where((step) => player.isDone(step.id))
            .length;
        final stars = progress.totalStars;
        final drawings = progress.gallery.length;
        final skillsTouched = progress.skillStars.values.where((s) => s > 0);
        final skillsMastered = progress.skillStars.values.where((s) => s >= 3);
        final storyPages = kStories.fold<int>(
          0,
          (sum, story) => sum + progress.unlockedPage(story.id) + 1,
        );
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
                      'What $firstName has finished',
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
                  _Pill(emoji: '⭐', label: '$stars stars'),
                  _Pill(emoji: '🎨', label: '$drawings drawings saved'),
                  _Pill(
                      emoji: '🧩',
                      label: '$doneSteps of $steps first steps'),
                  _Pill(
                      emoji: '📖',
                      label: '$storyPages of $totalStoryPages story pages'),
                  _Pill(
                      emoji: '✏️',
                      label: '${skillsTouched.length} Art Lab skills tried'),
                  _Pill(
                      emoji: '🏅',
                      label: '${skillsMastered.length} with 3 stars'),
                  _Pill(
                      emoji: '🖍️',
                      label: '${progress.pagesGuided} guided pages finished'),
                ],
              ),
              const SizedBox(height: 14),
              const Text('First steps',
                  style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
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
                          step.titleEn,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: player.isDone(step.id)
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (player.isDone(step.id))
                        const Text('done',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2E9E5B))),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              const Text('Stories',
                  style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              for (final story in kStories)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(story.titleEn,
                            style: const TextStyle(fontSize: 14)),
                      ),
                      Text(
                        '${progress.unlockedPage(story.id) + 1} / '
                        '${story.pages.length} pages',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                doneSteps == 0 && stars == 0 && drawings == 0
                    ? 'Nothing yet — open the app together and finish one '
                        'first step. Every step is gentle, with no timer and '
                        'no losing.'
                    : 'Everything here is stored on this device only. '
                        'Progress unlocks the next activity gently, and '
                        'nothing is ever sent anywhere.',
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
