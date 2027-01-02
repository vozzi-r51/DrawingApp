import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'characters.dart';
import 'device_check_screen.dart';
import 'home.dart';
import 'l10n.dart';
import 'parent_report.dart';
import 'profile.dart';
import 'theme3d.dart';
import 'ui_strings.dart';
import 'design/components/states.dart';
import 'design/responsive.dart';

/// Gallery (on-device persistence) and parent area.
///
/// Artwork stays on the device. Nothing outside the child area is
/// reachable without the parent gate: press-and-hold, then a simple
/// maths question. No ads, no external links in the child area.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProgressStore.instance,
      builder: (context, _) {
        final artwork = ProgressStore.instance.artworks;
        final legacy = ProgressStore.instance.gallery;
        final total = artwork.length + legacy.length;
        // A friend is always present, even before the first drawing.
        final header = const CharacterHeader(
          characterId: 'haroon',
          feature: 'draw',
        );
        if (total == 0) {
          // Design-system §5.13: an empty screen is one sentence on paper, not
          // a bare centred label — and it scrolls in a short landscape frame.
          return Column(
            children: [
              header,
              Expanded(
                child: EmptyState(
                  message: isUrdu
                      ? 'گیلری ابھی خالی ہے۔ ایک ڈرائنگ بناؤ اور محفوظ کرو، '
                          'تمہاری تصویر یہاں محفوظ رہے گی!'
                      : 'Your gallery is empty. Make a drawing and tap Save, '
                          'and your picture will stay safe here!',
                ),
              ),
            ],
          );
        }
        return Column(
          children: [
            header,
            Expanded(
              child: GridView.builder(
                // Artwork used to hide behind the nav bar here (fixed 12 dp
                // bottom against `extendBody: true`).
                padding: insetsForSize(MediaQuery.sizeOf(context),
                    top: 8, bottom: navBarHeight(context) + Space.s4),
                gridDelegate: appGridDelegate(context,
                    maxCard: 190, aspect: 1.0, gutter: Space.s3),
                itemCount: total,
                itemBuilder: (context, i) => Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _GalleryViewScreen(index: i),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: i < artwork.length
                          ? _ArtImage(artwork[i].png)
                          : CustomPaint(
                              painter: GalleryPainter(
                                  legacy[i - artwork.length]),
                              child: const SizedBox.expand(),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "Show off" view: the child's art in a warm frame, one picture per
/// page, with a friend standing beside it.
class _GalleryViewScreen extends StatefulWidget {
  const _GalleryViewScreen({required this.index});
  final int index;

  @override
  State<_GalleryViewScreen> createState() => _GalleryViewScreenState();
}

class _GalleryViewScreenState extends State<_GalleryViewScreen> {
  late final PageController _controller =
      PageController(initialPage: widget.index);
  late int _page = widget.index;

  Future<void> _confirmDelete(int index) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isUrdu ? 'مٹا دیں؟' : 'Delete this drawing?'),
        content: Text(
          isUrdu
              ? 'یہ تصویر گیلری سے ہٹ جائے گی۔'
              : 'It will be removed from the gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(isUrdu ? 'نہیں' : 'Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(isUrdu ? 'مٹا دو' : 'Delete'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    final store = ProgressStore.instance;
    if (index < store.artworks.length) {
      await store.deleteArtwork(index);
    } else {
      await store.deleteDrawing(index - store.artworks.length);
    }
    if (!mounted) return;
    if (store.drawingsCount == 0) {
      Navigator.pop(context);
    } else {
      setState(() {
        _page = 0;
        if (_controller.hasClients) _controller.jumpToPage(0);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProgressStore.instance,
      builder: (context, _) {
        final artwork = ProgressStore.instance.artworks;
        final legacy = ProgressStore.instance.gallery;
        final total = artwork.length + legacy.length;
        if (total == 0) return const SizedBox.shrink();
        final name = PlayerStore.instance.profile.name.trim();
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(isUrdu ? 'میری ڈرائنگ' : 'My art'),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: isUrdu ? 'مٹا دو' : 'Delete',
                onPressed: () => _confirmDelete(_page),
              ),
            ],
          ),
          body: Screen3D(
            accent: 'gallery',
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: kToolbarHeight),
                child: Column(
                  children: [
                    const CharacterHeader(
                      characterId: 'haroon',
                      feature: 'draw',
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: total,
                        onPageChanged: (page) => setState(() => _page = page),
                        itemBuilder: (context, i) => _FramedArt(
                          png: i < artwork.length ? artwork[i].png : null,
                          strokes: i < artwork.length
                              ? null
                              : legacy[i - artwork.length],
                          caption: name.isEmpty
                              ? (isUrdu
                                  ? 'میرا فن ${num3(i + 1)}'
                                  : 'My art ${i + 1}')
                              : (isUrdu
                                  ? '${name} کا فن ${num3(i + 1)}'
                                  : '$name\'s art ${i + 1}'),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < total; i++)
                            Container(
                              width: i == _page ? 20 : 9,
                              height: 9,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: i == _page
                                    ? K3D.ink
                                    : K3D.ink.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(6),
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
      },
    );
  }
}

/// The flattened picture, or the strokes of a picture saved by an older
/// build, drawn on a plain white page.
class _ArtImage extends StatelessWidget {
  const _ArtImage(this.png);

  final Uint8List png;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: Image.memory(
        png,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image_outlined, size: 34),
        ),
      ),
    );
  }
}

/// One drawing on a warm paper frame, with the child's name underneath.
class _FramedArt extends StatelessWidget {
  const _FramedArt({this.png, this.strokes, required this.caption});

  /// The saved picture (new artwork).
  final Uint8List? png;

  /// Raw strokes of a picture saved by an older build.
  final List<Map<String, dynamic>>? strokes;

  final String caption;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFF6E9), Color(0xFFF3DFC0)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: K3D.depth(blur: 26, y: 13),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: png != null
                        ? _ArtImage(png!)
                        : CustomPaint(
                            painter: GalleryPainter(strokes ?? const []),
                            child: const SizedBox.expand(),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              caption,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: K3D.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints a saved drawing (JSON strokes) scaled to fit.
class GalleryPainter extends CustomPainter {
  GalleryPainter(this.strokes);
  final List<Map<String, dynamic>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    canvas.save();
    canvas.scale(size.width / 600, size.height / 600);
    for (final stroke in strokes) {
      final points = (stroke['p'] as List<dynamic>? ?? [])
          .map((v) => (v as num).toDouble())
          .toList();
      if (points.length < 2) continue;
      final paint = Paint()
        ..color = Color((stroke['c'] as num?)?.toInt() ?? 0xFF000000)
        ..strokeWidth = (stroke['w'] as num?)?.toDouble() ?? 10
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(points[0], points[1]);
      for (var i = 2; i + 1 < points.length; i += 2) {
        path.lineTo(points[i], points[i + 1]);
      }
      if (points.length == 2) path.lineTo(points[0] + 0.1, points[1]);
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(GalleryPainter old) => true;
}

/// Parent gate. Returns true only after press-and-hold and a correct
/// simple maths answer.
Future<bool> showParentGate(BuildContext context) async {
  final random = Random();
  final a = 3 + random.nextInt(7);
  final b = 2 + random.nextInt(6);
  final controller = TextEditingController();
  var held = false;

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Parents only'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Press and hold the button for 2 seconds, '
                'then answer the question.'),
            const SizedBox(height: 16),
            GestureDetector(
              onLongPress: () => setState(() => held = true),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: held ? Colors.green.shade100 : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(held ? '✓ Done' : 'Press and hold…',
                    style: const TextStyle(fontSize: 17)),
              ),
            ),
            const SizedBox(height: 16),
            Text('$a + $b = ?',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              enabled: held,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: held
                ? () => Navigator.pop(
                    context, int.tryParse(controller.text.trim()) == a + b)
                : null,
            child: const Text('Open'),
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}

/// Parent settings, persisted on device and wired to audio.
class ParentSettingsScreen extends StatelessWidget {
  const ParentSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t('parents.title'),
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            ui('Everything stays on this device. No ads, no accounts, '
                'no internet.'),
          ),
          const SizedBox(height: 16),
          const ParentReport(),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.language, color: Color(0xFFF2734F)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t('parents.language'),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              ChoiceChip(
                label: const Text('English'),
                selected: settings.language == 'en',
                onSelected: (_) {
                  settings.language = 'en';
                  settings.save();
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('اردو'),
                selected: settings.language == 'ur',
                onSelected: (_) {
                  settings.language = 'ur';
                  settings.save();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFFFFF3E3),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('parents.profile'),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Builder(builder: (context) {
                    final kid = PlayerStore.instance.profile;
                    final friend = characterById(kid.avatarId);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${kid.name.isEmpty ? '—' : kid.name} · '
                          '${num3(kid.age)} · ${friend.name(isUrdu)}',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isUrdu
                              ? 'ہر دوست کے ۵۰ منظور شدہ جملے — کل '
                                  '${num3(kCharacters.fold(0, (s, c) => s + c.dialogueCount))}'
                              : '50 approved lines per friend — '
                                  '${kCharacters.fold(0, (s, c) => s + c.dialogueCount)} in total',
                          style: const TextStyle(fontSize: 13),
                        ),
                        Text(
                          isUrdu
                              ? 'مہم: ${num3(PlayerStore.instance.finishedSteps)} / ${num3(PlayerStore.instance.totalSteps)} مکمل'
                              : 'Adventure: ${PlayerStore.instance.finishedSteps} / ${PlayerStore.instance.totalSteps} steps done',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // The release check: five things that only a real phone can answer.
          Card(
            color: const Color(0xFFEFF7F1),
            child: ListTile(
              leading: const Icon(Icons.fact_check_rounded,
                  color: Color(0xFF2E9E5B)),
              title: Text(t('parents.checkDevice'),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(t('parents.checkDeviceSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const DeviceCheckScreen()),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _choice(t('parents.ageMode'), settings.ageMode,
              ['Little Artist (3–4)', 'Big Artist (5–7)'], (v) {
            settings.ageMode = v;
            settings.save();
          }),
          _choice(t('parents.talk'), settings.talkAmount,
              ['Normal', 'Less', 'Off'], (v) {
            settings.talkAmount = v;
            settings.voiceOn = v != 'Off';
            settings.save();
          }),
          SwitchListTile(
            title: Text(t('parents.voice')),
            // Honest about the one language that has no recordings yet.
            subtitle: Text(isUrdu
                ? ui('No Urdu voice yet — the friends stay quiet in Urdu')
                : ui('Each character has its own friendly voice')),
            value: settings.voiceOn,
            onChanged: (v) {
              settings.voiceOn = v;
              settings.save();
            },
          ),
          SwitchListTile(
            title: Text(t('parents.music')),
            subtitle: Text(ui('A soft, calm tune')),
            value: settings.musicOn,
            onChanged: (v) async {
              settings.musicOn = v;
              await settings.save();
              await AudioService.instance.applyMusicSettings();
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.volume_down),
                Expanded(
                  child: Slider(
                    value: settings.musicVolume,
                    min: 0,
                    max: 0.8,
                    onChanged: (v) async {
                      settings.musicVolume = v;
                      await settings.save();
                      await AudioService.instance.applyMusicSettings();
                    },
                  ),
                ),
                const Icon(Icons.volume_up),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _choice(String title, String value, List<String> options,
      ValueChanged<String> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final option in options)
                ChoiceChip(
                  // Translated for the eye, the stored value stays English so
                  // an older save keeps working.
                  label: Text(ui(option)),
                  selected: value == option,
                  onSelected: (_) => onChanged(option),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
