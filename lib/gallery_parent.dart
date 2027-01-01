import 'dart:math';

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';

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
        if (drawings.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Abhi gallery khali hai.\nDrawing banao aur Save dabao, '
                'tumhari tasveer yahan hamesha ke liye mehfooz rahegi!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
              ),
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: drawings.length,
          itemBuilder: (context, i) => Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
        title: const Text('Meri Drawing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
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
            const Text('Button ko 2 second dabaye rakhein, '
                'phir sawal ka jawab dein.'),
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
                child: Text(held ? '✓ Ho gaya' : 'Dabaye rakhein…',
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
            child: const Text('Band karein'),
          ),
          FilledButton(
            onPressed: held
                ? () => Navigator.pop(
                    context, int.tryParse(controller.text.trim()) == a + b)
                : null,
            child: const Text('Kholein'),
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
            'Kids Drawing mein koi ads, chat, external links ya bache ka '
            'data nahi hai. Sab kuch offline aur device par rehta hai. '
            'Har character ki apni Urdu aur English voice hai '
            '(human-like neural voice, robotic nahi). Language '
            'setting se Urdu, English ya dono chal sakti hain.',
          ),
          const SizedBox(height: 20),
          _choice('Zuban / Language', settings.language,
              ['Both (Urdu + English)', 'Sirf Urdu', 'English only'], (v) {
            settings.language = v;
            settings.save();
          }),
          _choice('Age mode', settings.ageMode,
              ['Chhotay Artist (3–4)', 'Baray Artist (5–7)'], (v) {
            settings.ageMode = v;
            settings.save();
          }),
          _choice('Avatar ki baatein', settings.talkAmount,
              ['Normal', 'Kam', 'Band'], (v) {
            settings.talkAmount = v;
            settings.voiceOn = v != 'Band';
            settings.save();
          }),
          SwitchListTile(
            title: const Text('Character voices'),
            subtitle: const Text('Har character ki apni awaz'),
            value: settings.voiceOn,
            onChanged: (v) {
              settings.voiceOn = v;
              settings.save();
            },
          ),
          SwitchListTile(
            title: const Text('Calm background music'),
            subtitle: const Text('Halki si sukoon wali dhun'),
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
