import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'catalog.dart';
import 'characters.dart';
import 'drawing_canvas.dart';
import 'home.dart';
import 'stories_data.dart';

/// Colouring stories: colour a page, the story moves forward, and
/// the narrator character tells that part of the story in their own
/// voice (with lip-sync) while the text shows in English + Urdu.
class StoriesScreen extends StatelessWidget {
  const StoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CharacterHeader(characterId: 'haroon'),
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'Rang Bharo, Kahani Suno!\n'
            'Colour the page and the story will move forward.',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: ProgressStore.instance,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              children: [
                for (final story in kStories)
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                        radius: 30,
                        backgroundImage: AssetImage(
                            characterById(story.narrator).imageAsset),
                      ),
                      title: Text('${story.titleEn}\n${story.titleUr}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      subtitle: Text(
                        '${story.pages.length} safhe · '
                        '${ProgressStore.instance.unlockedPage(story.id) + 1} '
                        'safha khula hai · '
                        '${characterById(story.narrator).nameEn} sunaye ga/gi',
                      ),
                      trailing: const Icon(Icons.play_circle_fill, size: 40),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoryReaderScreen(story: story),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({super.key, required this.story});
  final ColouringStory story;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  int _page = 0;
  int _points = 0;
  bool _narrated = false;

  /// Points of drawing needed before the page counts as coloured.
  static const int _coverageNeeded = 220;

  ColouringStory get story => widget.story;
  StoryPage get page => story.pages[_page];
  bool get _coloured => _points >= _coverageNeeded;
  bool get _isLast => _page >= story.pages.length - 1;

  String get _storyClipKey {
    final number = switch (story.id) {
      'lost-star' => 1,
      'rainbow-rocket' => 2,
      'fairy-garden' => 3,
      _ => 1,
    };
    return 'story${number}_p${_page + 1}';
  }

  Future<void> _narrate() async {
    setState(() => _narrated = true);
    await AudioService.instance.speakClip(
      story.narrator,
      _storyClipKey,
      en: page.narrationEn,
      ur: page.narrationUr,
    );
    await ProgressStore.instance.unlockPage(story.id, _page + 1);
  }

  void _nextPage() {
    if (_isLast) {
      AudioService.instance.praise(story.narrator);
      Navigator.pop(context);
      return;
    }
    setState(() {
      _page++;
      _points = 0;
      _narrated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // A lightweight design whose outline matches the story scene.
    final sceneDesign = ColouringDesign(
      id: '${story.id}-page-$_page',
      categoryId: 'scenery',
      nameEn: page.titleEn,
      nameUr: page.titleUr,
      motif: page.motif,
      seed: page.seed,
    );
    return Scaffold(
      appBar: AppBar(
        title:
            Text('${story.titleEn} — Safha ${_page + 1}/${story.pages.length}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            CharacterHeader(characterId: story.narrator),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Text(
                '${page.titleEn} — ${page.titleUr}',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
            if (_narrated)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Text(
                  '${page.narrationEn}\n${page.narrationUr}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            Expanded(
              child: DrawingCanvas(
                key: ValueKey('${story.id}-$_page'),
                outlinePainter: DesignOutlinePainter(design: sceneDesign),
                voiceCharacter: 'noor',
                onStrokeCount: (points, strokes) {
                  if (points != _points) setState(() => _points = points);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _coloured ? _narrate : null,
                      icon: const Icon(Icons.volume_up, size: 28),
                      label: Text(
                        _coloured ? 'Kahani Suno!' : 'Pehle rang bharo…',
                        style: const TextStyle(fontSize: 17),
                      ),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(58)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _narrated ? _nextPage : null,
                      icon: Icon(
                          _isLast ? Icons.celebration : Icons.arrow_forward,
                          size: 28),
                      label: Text(
                        _isLast ? 'Kahani Khatam!' : 'Agla Safha',
                        style: const TextStyle(fontSize: 17),
                      ),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(58)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
