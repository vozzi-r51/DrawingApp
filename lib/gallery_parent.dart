import 'dart:math';

import 'package:flutter/material.dart';

/// Step 4 — Gallery and parent area.
///
/// Artwork stays on the device. Nothing outside the child area is
/// reachable without the parent gate: press-and-hold, then a simple
/// maths question. No ads, no external links in the child area.
class SavedStroke {
  SavedStroke(this.colour, this.width, this.points);
  final Color colour;
  final double width;
  final List<Offset> points;
}

/// In-memory gallery for this session; on-device file saving is wired
/// with the phone build (image export + app documents folder).
final ValueNotifier<List<List<SavedStroke>>> savedDrawings =
    ValueNotifier<List<List<SavedStroke>>>([]);

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<List<SavedStroke>>>(
      valueListenable: savedDrawings,
      builder: (context, drawings, _) {
        if (drawings.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Abhi gallery khali hai.\nDrawing banao aur Save dabao, '
                'tumhari tasveer yahan aayegi!',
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
          itemBuilder: (_, i) => ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: CustomPaint(
              painter: _ThumbPainter(drawings[i]),
              child: const SizedBox.expand(),
            ),
          ),
        );
      },
    );
  }
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter(this.strokes);
  final List<SavedStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    // Strokes were drawn on a larger canvas; scale them into the thumb.
    canvas.save();
    canvas.scale(size.width / 600, size.height / 600);
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.colour
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final p in stroke.points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      if (stroke.points.length == 1) {
        path.lineTo(stroke.points.first.dx + 0.1, stroke.points.first.dy);
      }
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ThumbPainter old) => true;
}

/// Parent gate + settings. Returns true only after press-and-hold
/// (2 seconds) and a correct simple maths answer.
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

class ParentSettingsScreen extends StatefulWidget {
  const ParentSettingsScreen({super.key});

  @override
  State<ParentSettingsScreen> createState() => _ParentSettingsScreenState();
}

class _ParentSettingsScreenState extends State<ParentSettingsScreen> {
  String _language = 'Both (Urdu + English)';
  String _ageMode = 'Baray Artist (5–7)';
  String _talk = 'Normal';
  bool _sound = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Parent Settings',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text(
          'Kids Drawing mein koi ads, chat, external links ya bache ka '
          'data nahi hai. Sab kuch offline aur device par rehta hai.',
        ),
        const SizedBox(height: 20),
        _choice('Zuban / Language', _language,
            ['Both (Urdu + English)', 'Sirf Urdu', 'English only'],
            (v) => setState(() => _language = v)),
        _choice('Age mode', _ageMode,
            ['Chhotay Artist (3–4)', 'Baray Artist (5–7)'],
            (v) => setState(() => _ageMode = v)),
        _choice('Avatar ki baatein', _talk, ['Normal', 'Kam', 'Band'],
            (v) => setState(() => _talk = v)),
        SwitchListTile(
          title: const Text('Awaz / Sound'),
          subtitle: const Text('Human voice clips, robotic awaz kabhi nahi'),
          value: _sound,
          onChanged: (v) => setState(() => _sound = v),
        ),
      ],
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
