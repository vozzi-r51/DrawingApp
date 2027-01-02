import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'characters.dart';
import 'drawing_canvas.dart';
import 'home.dart';
import 'l10n.dart';
import 'stories_data.dart';
import 'theme3d.dart';
import 'ui_strings.dart';

/// Colouring stories: colour a page, the story moves forward, and
/// the narrator character tells that part of the story in their own
/// voice (with lip-sync) while the text shows in English.
class StoriesScreen extends StatelessWidget {
  const StoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CharacterHeader(characterId: 'haroon', feature: 'stories'),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            isUrdu
                ? 'رنگ بھرو اور سنو!\n'
                    'صفحہ رنگو اور کہانی آگے بڑھے گی۔'
                : 'Colour and Listen!\n'
                    'Colour the page and the story will move forward.',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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
                      title: Text(story.title(isUrdu),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      subtitle: Text(
                        isUrdu
                            ? '${story.pages.length} صفحے · '
                                'صفحہ ${ProgressStore.instance.unlockedPage(story.id) + 1} '
                                'کھلا ہے · '
                                '${characterById(story.narrator).name(true)} سناتے ہیں'
                            : '${story.pages.length} pages · '
                                'page ${ProgressStore.instance.unlockedPage(story.id) + 1} '
                                'unlocked · '
                                'told by ${characterById(story.narrator).nameEn}',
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

/// Points of brush drawing that make a story page count as coloured.
const int kStoryCoverageNeeded = 220;

/// Whether a story page may move on.
///
/// [fills] counts bucket fills, which colour a whole region in one tap — so a
/// page coloured with the bucket must unlock the same as a scribbled one.
bool storyPageReady({required int strokePoints, required int fills}) {
  // A bucket fill colours a whole region in one tap and leaves no brush
  // points behind, so counting only points locked those pages away from the
  // tool the app itself recommends.
  return fills > 0 || strokePoints >= kStoryCoverageNeeded;
}

/// The recorded clip for one page of a story, or null when that story has no
/// human recordings yet.
String? storyClipKeyFor(String storyId, int pageIndex) {
  final family = switch (storyId) {
    'lost-star' => 'story1',
    'rainbow-rocket' => 'story2',
    'fairy-garden' => 'story3',
    // honey-hunt (Bobo's story) has no human recordings yet. Silence is the
    // honest answer: borrowing story 1 played the wrong story in Noor's voice.
    _ => null,
  };
  if (family == null) return null;
  return '${family}_p${pageIndex + 1}';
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
  int _fills = 0;
  bool _narrated = false;

  ColouringStory get story => widget.story;
  StoryPage get page => story.pages[_page];
  bool get _coloured => storyPageReady(strokePoints: _points, fills: _fills);
  bool get _isLast => _page >= story.pages.length - 1;

  String get _storyClipKey => storyClipKeyFor(story.id, _page)!;

  /// True when this story has recorded narration for its pages.
  bool get _hasRecording => storyClipKeyFor(story.id, 0) != null;

  Future<void> _narrate() async {
    setState(() => _narrated = true);
    // With no recording the page still opens, still shows its words and still
    // counts as read — the child simply is not read to.
    if (_hasRecording) {
      await AudioService.instance.speakClip(
        story.narrator,
        _storyClipKey,
        en: page.narrationEn,
      );
    }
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
      _fills = 0;
      _narrated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // New hand-drawn line-art page for this part of the story.
    final pageArt = storyPageAsset(story.id, _page);
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title:
            Text(
              '${story.title(isUrdu)} — '
              '${isUrdu ? 'صفحہ' : 'Page'} ${_page + 1}/${story.pages.length}',
            ),
      ),
      body: Screen3D(
        accent: 'stories',
        child: Padding(
          padding: const EdgeInsets.only(top: kToolbarHeight),
          child: SafeArea(
        child: Column(
          children: [
            CharacterHeader(characterId: story.narrator, feature: 'stories'),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Text(
                page.title(isUrdu),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
            if (_narrated)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Text(
                  page.narration(isUrdu),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            Expanded(
              child: DrawingCanvas(
                key: ValueKey('${story.id}-$_page'),
                backgroundAsset: pageArt,
                voiceCharacter: 'noor',
                onStrokeCount: (points, strokes) {
                  if (points != _points) setState(() => _points = points);
                },
                onFill: () => setState(() => _fills++),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _coloured ? _narrate : null,
                      icon: Icon(
                        _hasRecording ? Icons.volume_up : Icons.menu_book,
                        size: 28,
                      ),
                      label: Text(
                        ui(!_coloured
                            ? 'Colour the page first…'
                            : _hasRecording
                                ? 'Listen to the Story!'
                                : 'Read the Story!'),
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
                        ui(_isLast ? 'Story Finished!' : 'Next Page'),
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
        ),
      ),
    );
  }
}
