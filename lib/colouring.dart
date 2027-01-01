import 'package:flutter/material.dart';

/// Step 3 — Colouring pages and stamps.
///
/// Big outlines a 5–7 year old can colour inside, plus tap-to-place
/// stamps. Ages 3–4 can scribble over the same pages freely; there is
/// no wrong state, score or timer.
class ColouringScreen extends StatefulWidget {
  const ColouringScreen({super.key});

  @override
  State<ColouringScreen> createState() => _ColouringScreenState();
}

class _Mark {
  _Mark.stroke(this.colour, this.width) : stamp = null;
  _Mark.stamp(this.stamp)
      : colour = Colors.black,
        width = 0;
  final Color colour;
  final double width;
  final String? stamp;
  final List<Offset> points = [];
}

const List<(String, String)> kPages = [
  ('Seb', 'Apple'),
  ('Machli', 'Fish'),
  ('Ghar', 'House'),
  ('Phool', 'Flower'),
];

const List<(String, String)> kStamps = [
  ('⭐', 'Sitara'),
  ('❤️', 'Dil'),
  ('🌸', 'Phool'),
  ('☀️', 'Sooraj'),
  ('🦋', 'Titli'),
];

const List<Color> kPalette = [
  Color(0xFFE53935), Color(0xFFFB8C00), Color(0xFFFDD835),
  Color(0xFF43A047), Color(0xFF1E88E5), Color(0xFF8E24AA),
  Color(0xFFEC407A), Color(0xFF6D4C41), Color(0xFF212121),
  Color(0xFF00ACC1), Color(0xFF7CB342), Color(0xFFFF7043),
];

class _ColouringScreenState extends State<ColouringScreen> {
  final List<_Mark> _marks = [];
  int _page = 0;
  Color _colour = kPalette.first;
  String? _stamp;
  String _praise = 'Rang chuno aur tasveer mein bharo!';

  void _down(Offset p) {
    setState(() {
      if (_stamp != null) {
        _marks.add(_Mark.stamp(_stamp)..points.add(p));
        _praise = 'Wah! Kitna pyara stamp lagaya. Shabash!';
      } else {
        _marks.add(_Mark.stroke(_colour, 16)..points.add(p));
      }
    });
  }

  void _move(Offset p) {
    if (_marks.isEmpty || _marks.last.stamp != null) return;
    setState(() => _marks.last.points.add(p));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(_praise,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        ),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: kPages.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => ChoiceChip(
              label: Text('${kPages[i].$1} — ${kPages[i].$2}',
                  style: const TextStyle(fontSize: 16)),
              selected: _page == i,
              onSelected: (_) => setState(() {
                _page = i;
                _marks.clear();
                _praise = 'Ye hai ${kPages[i].$1}. Is mein rang bharo!';
              }),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: GestureDetector(
                onPanStart: (d) => _down(d.localPosition),
                onPanUpdate: (d) => _move(d.localPosition),
                child: CustomPaint(
                  painter: _ColouringPainter(_marks, _page),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: kPalette.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => setState(() {
                _colour = kPalette[i];
                _stamp = null;
              }),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: kPalette[i],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _stamp == null && _colour == kPalette[i]
                        ? Colors.black87
                        : Colors.white,
                    width: 4,
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final (emoji, name) in kStamps)
                GestureDetector(
                  onTap: () => setState(() {
                    _stamp = emoji;
                    _praise = '$name stamp! Safhe par tap karo.';
                  }),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _stamp == emoji
                          ? const Color(0xFFFFE0B2)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: const Color(0xFFFFCCBC), width: 3),
                    ),
                    alignment: Alignment.center,
                    child: Text(emoji, style: const TextStyle(fontSize: 28)),
                  ),
                ),
              IconButton.filledTonal(
                iconSize: 30,
                onPressed: () => setState(() {
                  if (_marks.isNotEmpty) _marks.removeLast();
                }),
                icon: const Icon(Icons.undo),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColouringPainter extends CustomPainter {
  _ColouringPainter(this.marks, this.page);
  final List<_Mark> marks;
  final int page;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    for (final mark in marks) {
      if (mark.stamp != null) {
        final tp = TextPainter(
          text: TextSpan(
              text: mark.stamp, style: const TextStyle(fontSize: 54)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, mark.points.first - Offset(tp.width / 2, tp.height / 2));
        continue;
      }
      final paint = Paint()
        ..color = mark.colour
        ..strokeWidth = mark.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(mark.points.first.dx, mark.points.first.dy);
      for (final p in mark.points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      if (mark.points.length == 1) {
        path.lineTo(mark.points.first.dx + 0.1, mark.points.first.dy);
      }
      canvas.drawPath(path, paint);
    }
    _outline(canvas, size);
  }

  void _outline(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF444444)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cx = size.width / 2, cy = size.height / 2;
    final s = size.shortestSide;
    final path = Path();
    switch (page) {
      case 0: // apple
        path.addOval(Rect.fromCircle(
            center: Offset(cx, cy + s * 0.08), radius: s * 0.30));
        path.moveTo(cx, cy - s * 0.20);
        path.quadraticBezierTo(
            cx + s * 0.05, cy - s * 0.38, cx + s * 0.16, cy - s * 0.40);
      case 1: // fish
        path.addOval(Rect.fromCenter(
            center: Offset(cx - s * 0.05, cy),
            width: s * 0.64,
            height: s * 0.40));
        path.moveTo(cx + s * 0.24, cy);
        path.lineTo(cx + s * 0.44, cy - s * 0.18);
        path.lineTo(cx + s * 0.44, cy + s * 0.18);
        path.close();
        path.addOval(Rect.fromCircle(
            center: Offset(cx - s * 0.24, cy - s * 0.03), radius: s * 0.025));
      case 2: // house
        path.addRect(Rect.fromLTWH(
            cx - s * 0.26, cy - s * 0.02, s * 0.52, s * 0.36));
        path.moveTo(cx - s * 0.34, cy - s * 0.02);
        path.lineTo(cx, cy - s * 0.34);
        path.lineTo(cx + s * 0.34, cy - s * 0.02);
        path.addRect(Rect.fromLTWH(
            cx - s * 0.08, cy + s * 0.12, s * 0.16, s * 0.22));
      case 3: // flower
        for (var i = 0; i < 6; i++) {
          final a = i * 3.14159 / 3;
          path.addOval(Rect.fromCircle(
            center: Offset(cx + s * 0.20 * _cos(a),
                cy - s * 0.12 + s * 0.20 * _sin(a)),
            radius: s * 0.13,
          ));
        }
        path.addOval(Rect.fromCircle(
            center: Offset(cx, cy - s * 0.12), radius: s * 0.07));
        path.moveTo(cx, cy + s * 0.02);
        path.lineTo(cx, cy + s * 0.40);
    }
    canvas.drawPath(path, paint);
  }

  double _cos(double a) => [1, .5, -.5, -1, -.5, .5][(a / 1.047).round() % 6];
  double _sin(double a) => [0, .866, .866, 0, -.866, -.866][(a / 1.047).round() % 6];

  @override
  bool shouldRepaint(_ColouringPainter old) => true;
}
