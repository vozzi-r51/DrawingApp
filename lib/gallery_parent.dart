import 'dart:math';

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'characters.dart';
import 'home.dart';
import 'l10n.dart';
import 'parent_report.dart';
import 'profile.dart';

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
        final drawings = ProgressStore.instance.gallery;
        // A friend is always present, even before the first drawing.
        final header = const CharacterHeader(
          characterId: 'haroon',
          feature: 'draw',
        );
        if (drawings.isEmpty) {
          return Column(
            children: [
              header,
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      isUrdu
                          ? 'گیلری ابھی خالی ہے۔\nایک ڈرائنگ بناؤ اور محفوظ کرو، '
                              'تمہاری تصویر یہاں محفوظ رہے گی!'
                          : 'Your gallery is empty.\nMake a drawing and tap Save, '
                              'and your picture will stay safe here!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w600),
                    ),
                  ),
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
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: drawings.length,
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
                      child: CustomPaint(
                        painter: GalleryPainter(drawings[i]),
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

class _GalleryViewScreen extends StatelessWidget {
  const _GalleryViewScreen({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isUrdu ? 'میری ڈرائنگ' : 'My Drawing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: isUrdu ? 'مٹا دو' : 'Delete',
            onPressed: () async {
              await ProgressStore.instance.deleteDrawing(index);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: CustomPaint(
            painter: GalleryPainter(ProgressStore.instance.gallery[index]),
            child: const SizedBox.expand(),
          ),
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
          const Text('Parent Settings',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Kids Drawing has no ads, chat, external links or child '
            'data. Everything stays offline on this device. '
            'Each character has its own friendly English voice '
            '(human-like, not robotic).',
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
          _choice('Age mode', settings.ageMode,
              ['Little Artist (3–4)', 'Big Artist (5–7)'], (v) {
            settings.ageMode = v;
            settings.save();
          }),
          _choice('How much characters talk', settings.talkAmount,
              ['Normal', 'Less', 'Off'], (v) {
            settings.talkAmount = v;
            settings.voiceOn = v != 'Off';
            settings.save();
          }),
          SwitchListTile(
            title: const Text('Character voices'),
            subtitle: const Text('Each character has its own voice'),
            value: settings.voiceOn,
            onChanged: (v) {
              settings.voiceOn = v;
              settings.save();
            },
          ),
          SwitchListTile(
            title: const Text('Calm background music'),
            subtitle: const Text('A soft, calm tune'),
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
                  label: Text(option),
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
