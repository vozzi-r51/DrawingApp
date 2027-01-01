import 'package:flutter/material.dart';

import 'home.dart';
import 'l10n.dart';
import 'profile.dart';
import 'theme3d.dart';
import 'ui_strings.dart';

/// Step 5 — Early learning: English letters and numbers.
///
/// The child traces over a big soft character with a finger. Every item
/// has an English name line; praise is specific and there is no
/// wrong state.
class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

const List<(String, String)> kLetters = [
  ('A', 'A — Apple'),
  ('B', 'B — Ball'),
  ('C', 'C — Cat'),
  ('D', 'D — Dog'),
  ('E', 'E — Egg'),
  ('F', 'F — Fish'),
  ('G', 'G — Grapes'),
  ('H', 'H — House'),
];

const List<(String, String)> kNumbers = [
  ('1', '1 — One'),
  ('2', '2 — Two'),
  ('3', '3 — Three'),
  ('4', '4 — Four'),
  ('5', '5 — Five'),
  ('6', '6 — Six'),
  ('7', '7 — Seven'),
  ('8', '8 — Eight'),
  ('9', '9 — Nine'),
  ('10', '10 — Ten'),
];

class _LearningScreenState extends State<LearningScreen> {
  int _tab = 0;
  int _index = 0;
  final List<List<Offset>> _traces = [];
  String _praise = 'Trace over the letter with your finger!';

  List<(String, String)> get _items => _tab == 0 ? kLetters : kNumbers;

  void _next(int delta) {
    setState(() {
      _index = (_index + delta) % _items.length;
      if (_index < 0) _index += _items.length;
      _traces.clear();
      _praise = _items[_index].$2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = _items[_index];
    return Column(
      children: [
        // An animated friend leads every subject: Coco for letters, Bobo
        // for numbers. Tapping speaks a learning line in their own voice.
        CharacterHeader(
          characterId: _tab == 0 ? 'coco' : 'bobo',
          feature: 'learn',
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 0, label: Text(ui('Letters'))),
              ButtonSegment(value: 1, label: Text(ui('Numbers'))),
            ],
            selected: {_tab},
            onSelectionChanged: (s) => setState(() {
              _tab = s.first;
              _index = 0;
              _traces.clear();
              _praise = _items[_index].$2;
            }),
            showSelectedIcon: false,
          ),
        ),
        Text(ui(_praise),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: DepthCard(
              padding: EdgeInsets.zero,
              radius: 24,
              child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: GestureDetector(
                onPanStart: (d) {
                  PlayerStore.instance.complete('learn1');
                  setState(() => _traces.add([d.localPosition]));
                },
                onPanUpdate: (d) => setState(() {
                  if (_traces.isNotEmpty) _traces.last.add(d.localPosition);
                  if (_traces.expand((t) => t).length == 40) {
                    _praise = isUrdu
                        ? 'شاباش! تم نے ${kUrduUi[item.$2] ?? item.$2} بنا لیا!'
                        : 'Well done! You made ${item.$2}!';
                  }
                }),
                child: CustomPaint(
                  painter: _TracePainter(item.$1, _traces),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => _next(-1),
                icon: const Icon(Icons.arrow_back, size: 28),
                label: Text(ui('Back'), style: const TextStyle(fontSize: 17)),
              ),
              IconButton.filledTonal(
                iconSize: 30,
                onPressed: () => setState(_traces.clear),
                icon: const Icon(Icons.refresh),
              ),
              FilledButton.icon(
                onPressed: () => _next(1),
                icon: const Icon(Icons.arrow_forward, size: 28),
                label: Text(ui('Next'), style: const TextStyle(fontSize: 17)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter(this.character, this.traces);
  final String character;
  final List<List<Offset>> traces;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final guide = TextPainter(
      text: TextSpan(
        text: character,
        style: TextStyle(
          fontSize: size.shortestSide * 0.72,
          fontWeight: FontWeight.w800,
          color: const Color(0xFFFFE0B2),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    guide.paint(
        canvas,
        Offset(
            (size.width - guide.width) / 2, (size.height - guide.height) / 2));
    final paint = Paint()
      ..color = const Color(0xFF1E88E5)
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final trace in traces) {
      if (trace.isEmpty) continue;
      final path = Path()..moveTo(trace.first.dx, trace.first.dy);
      for (final p in trace.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      if (trace.length == 1) path.lineTo(trace.first.dx + 0.1, trace.first.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) => true;
}
