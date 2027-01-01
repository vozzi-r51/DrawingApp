import 'package:flutter/material.dart';

/// Step 5 — Early learning: English letters, Urdu haroof, numbers.
///
/// The child traces over a big soft character with a finger. Every item
/// has an Urdu/English name line for the human voice recording; praise
/// is specific and there is no wrong state.
class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

const List<(String, String)> kLetters = [
  ('A', 'A — Apple, Seb'),
  ('B', 'B — Ball, Gend'),
  ('C', 'C — Cat, Billi'),
  ('D', 'D — Dog, Kutta'),
  ('E', 'E — Egg, Anda'),
  ('F', 'F — Fish, Machli'),
  ('G', 'G — Grapes, Angoor'),
  ('H', 'H — House, Ghar'),
];

const List<(String, String)> kHaroof = [
  ('ا', 'Alif — Anaar'),
  ('ب', 'Bay — Bakri'),
  ('پ', 'Pay — Patang'),
  ('ت', 'Tay — Titli'),
  ('ث', 'Say — Samar'),
  ('ج', 'Jeem — Jahaz'),
  ('چ', 'Chay — Chirya'),
  ('ح', 'Hay — Halwa'),
];

const List<(String, String)> kNumbers = [
  ('1', 'Ek — One'),
  ('2', 'Do — Two'),
  ('3', 'Teen — Three'),
  ('4', 'Chaar — Four'),
  ('5', 'Paanch — Five'),
  ('6', 'Chhay — Six'),
  ('7', 'Saat — Seven'),
  ('8', 'Aath — Eight'),
  ('9', 'Nau — Nine'),
  ('10', 'Das — Ten'),
];

class _LearningScreenState extends State<LearningScreen> {
  int _tab = 0;
  int _index = 0;
  final List<List<Offset>> _traces = [];
  String _praise = 'Ungli se harf ke upar phero!';

  List<(String, String)> get _items => [
        _tab == 0
            ? kLetters
            : _tab == 1
                ? kHaroof
                : kNumbers
      ][0];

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
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('ABC Letters')),
              ButtonSegment(value: 1, label: Text('Urdu Haroof')),
              ButtonSegment(value: 2, label: Text('Numbers 1–10')),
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
        Text(_praise,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: GestureDetector(
                onPanStart: (d) =>
                    setState(() => _traces.add([d.localPosition])),
                onPanUpdate: (d) => setState(() {
                  if (_traces.isNotEmpty) _traces.last.add(d.localPosition);
                  if (_traces.expand((t) => t).length == 40) {
                    _praise = 'Shabash! Tum ne ${item.$2} bana liya!';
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
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => _next(-1),
                icon: const Icon(Icons.arrow_back, size: 28),
                label: const Text('Pichla', style: TextStyle(fontSize: 17)),
              ),
              IconButton.filledTonal(
                iconSize: 30,
                onPressed: () => setState(_traces.clear),
                icon: const Icon(Icons.refresh),
              ),
              FilledButton.icon(
                onPressed: () => _next(1),
                icon: const Icon(Icons.arrow_forward, size: 28),
                label: const Text('Agla', style: TextStyle(fontSize: 17)),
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
