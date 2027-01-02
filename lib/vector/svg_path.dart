import 'dart:ui';

/// Thrown when a path's `d` attribute uses something the engine does not
/// understand. The message names the command so an authoring mistake is
/// obvious in a test log.
class SvgPathException implements Exception {
  SvgPathException(this.message);
  final String message;
  @override
  String toString() => 'SvgPathException: $message';
}

/// The result of parsing one `d` attribute.
class SvgPathData {
  const SvgPathData({
    required this.path,
    required this.closed,
    required this.subpaths,
    required this.hasCurves,
  });

  final Path path;

  /// True when every subpath ends with `Z` — the shape can be bucket-filled.
  final bool closed;

  /// How many `M`/`m` moves the path contains: petals, eye shines and other
  /// details may be several closed shapes inside one region.
  final int subpaths;

  final bool hasCurves;
}

const String _commandChars = 'MmLlHhVvCcSsQqTtZzAa';

final RegExp _token = RegExp(
  r'[MmLlHhVvCcSsQqTtZzAa]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?',
);

/// Parses SVG path data into a [Path].
///
/// Supported: `M m L l H h V v C c S s Q q T t Z z` — everything the Vector
/// Art Engine authors. Arcs (`A`/`a`) are deliberately rejected with a clear
/// error instead of being silently skipped, because the engine keeps every
/// outline on cubic and quadratic curves so region hit-testing stays exact.
SvgPathData parseSvgPathData(String d) {
  final tokens = _token.allMatches(d).map((m) => m.group(0)!).toList();
  if (tokens.isEmpty) {
    throw SvgPathException('empty path data');
  }

  final path = Path();
  var i = 0;
  var subpaths = 0;
  var closedSubpaths = 0;
  var hasCurves = false;
  var command = '';
  var x = 0.0, y = 0.0; // current point
  var sx = 0.0, sy = 0.0; // start of the current subpath
  var lastCx = 0.0, lastCy = 0.0; // last cubic control point
  var lastQx = 0.0, lastQy = 0.0; // last quadratic control point
  var lastWasCubic = false;
  var lastWasQuad = false;

  bool isCommand(String t) => t.length == 1 && _commandChars.contains(t);

  double number() {
    if (i >= tokens.length || isCommand(tokens[i])) {
      throw SvgPathException('path data ended where a number was expected');
    }
    final value = double.parse(tokens[i]);
    i++;
    return value;
  }

  while (i < tokens.length) {
    if (isCommand(tokens[i])) {
      command = tokens[i];
      i++;
    } else if (command.isEmpty) {
      throw SvgPathException('path data must start with a command letter');
    }
    if (command == 'Z' || command == 'z') {
      path.close();
      closedSubpaths++;
      x = sx;
      y = sy;
      lastWasCubic = lastWasQuad = false;
      continue;
    }

    final relative = command == command.toLowerCase();
    final startX = x, startY = y;

    switch (command) {
      case 'M':
      case 'm':
        x = number() + (relative ? startX : 0);
        y = number() + (relative ? startY : 0);
        path.moveTo(x, y);
        sx = x;
        sy = y;
        subpaths++;
        lastWasCubic = lastWasQuad = false;
        // Extra coordinate pairs after a move are implicit line-to's.
        command = relative ? 'l' : 'L';
        break;
      case 'L':
      case 'l':
        x = number() + (relative ? startX : 0);
        y = number() + (relative ? startY : 0);
        path.lineTo(x, y);
        lastWasCubic = lastWasQuad = false;
        break;
      case 'H':
      case 'h':
        x = number() + (relative ? startX : 0);
        y = startY;
        path.lineTo(x, y);
        lastWasCubic = lastWasQuad = false;
        break;
      case 'V':
      case 'v':
        y = number() + (relative ? startY : 0);
        x = startX;
        path.lineTo(x, y);
        lastWasCubic = lastWasQuad = false;
        break;
      case 'C':
      case 'c':
        final x1 = number() + (relative ? startX : 0);
        final y1 = number() + (relative ? startY : 0);
        final x2 = number() + (relative ? startX : 0);
        final y2 = number() + (relative ? startY : 0);
        x = number() + (relative ? startX : 0);
        y = number() + (relative ? startY : 0);
        path.cubicTo(x1, y1, x2, y2, x, y);
        lastCx = x2;
        lastCy = y2;
        hasCurves = true;
        lastWasCubic = true;
        lastWasQuad = false;
        break;
      case 'S':
      case 's':
        final x1 = lastWasCubic ? 2 * startX - lastCx : startX;
        final y1 = lastWasCubic ? 2 * startY - lastCy : startY;
        final x2 = number() + (relative ? startX : 0);
        final y2 = number() + (relative ? startY : 0);
        x = number() + (relative ? startX : 0);
        y = number() + (relative ? startY : 0);
        path.cubicTo(x1, y1, x2, y2, x, y);
        lastCx = x2;
        lastCy = y2;
        hasCurves = true;
        lastWasCubic = true;
        lastWasQuad = false;
        break;
      case 'Q':
      case 'q':
        final x1 = number() + (relative ? startX : 0);
        final y1 = number() + (relative ? startY : 0);
        x = number() + (relative ? startX : 0);
        y = number() + (relative ? startY : 0);
        path.quadraticBezierTo(x1, y1, x, y);
        lastQx = x1;
        lastQy = y1;
        hasCurves = true;
        lastWasQuad = true;
        lastWasCubic = false;
        break;
      case 'T':
      case 't':
        final x1 = lastWasQuad ? 2 * startX - lastQx : startX;
        final y1 = lastWasQuad ? 2 * startY - lastQy : startY;
        x = number() + (relative ? startX : 0);
        y = number() + (relative ? startY : 0);
        path.quadraticBezierTo(x1, y1, x, y);
        lastQx = x1;
        lastQy = y1;
        hasCurves = true;
        lastWasQuad = true;
        lastWasCubic = false;
        break;
      case 'A':
      case 'a':
        throw SvgPathException(
          'arc commands (A/a) are not supported — author outlines with C/Q '
          'curves so region hit-testing stays exact',
        );
      default:
        throw SvgPathException('unknown path command "$command"');
    }
  }

  return SvgPathData(
    path: path,
    closed: subpaths > 0 && closedSubpaths == subpaths,
    subpaths: subpaths,
    hasCurves: hasCurves,
  );
}
