import 'dart:isolate';
import 'dart:typed_data';

/// The bucket tool's flood fill, kept pure so it can run on a background
/// isolate and be tested without a widget tree.
///
/// Everything here works on raw RGBA bytes: no Flutter, no I/O, no plugins.

/// How much bigger than the layout the fill is rasterised.
///
/// Filling at logical pixels and then painting the result over a 3× screen is
/// what made bucket fills look soft and let colour leak along thin lines. The
/// raster is made at the device's own density (up to 2×, so a fill on a phone
/// stays a few megabytes instead of tens).
double fillRasterScale(double devicePixelRatio) {
  if (!devicePixelRatio.isFinite || devicePixelRatio <= 0) return 1;
  return devicePixelRatio.clamp(1.0, 2.0).toDouble();
}

/// Scanline-scanned flood fill with a tolerance, so anti-aliased line art
/// still stops the colour instead of leaking through it.
///
/// [px] is RGBA, row-major. Returns the number of pixels that took the colour
/// (0 when the seed is already that colour or sits on a different region).
int floodFillRgba(
  Uint8List px, {
  required int width,
  required int height,
  required int seedX,
  required int seedY,
  required int r,
  required int g,
  required int b,
  int tolerance = 64,
}) {
  if (width <= 0 || height <= 0) return 0;
  if (seedX < 0 || seedX >= width || seedY < 0 || seedY >= height) return 0;
  final start = (seedY * width + seedX) * 4;
  if (start + 3 >= px.length) return 0;
  final tr = px[start];
  final tg = px[start + 1];
  final tb = px[start + 2];
  // Nothing to do when the target already has this colour.
  if (tr == r && tg == g && tb == b) return 0;

  final seen = Uint8List(width * height);
  final stack = <int>[seedY * width + seedX];
  var filled = 0;
  while (stack.isNotEmpty) {
    final p = stack.removeLast();
    if (seen[p] == 1) continue;
    seen[p] = 1;
    final i = p * 4;
    final dr = (px[i] - tr).abs();
    final dg = (px[i + 1] - tg).abs();
    final db = (px[i + 2] - tb).abs();
    if (dr + dg + db > tolerance) continue;
    px[i] = r;
    px[i + 1] = g;
    px[i + 2] = b;
    px[i + 3] = 255;
    filled++;
    final x = p % width;
    final y = p ~/ width;
    if (x > 0) stack.add(p - 1);
    if (x < width - 1) stack.add(p + 1);
    if (y > 0) stack.add(p - width);
    if (y < height - 1) stack.add(p + width);
  }
  return filled;
}

/// Runs [floodFillRgba] on a background isolate so a tap never freezes the
/// screen while a 1600×900 raster is scanned.
///
/// The bytes are moved with [TransferableTypedData], so they are not copied
/// twice to get there and back.
Future<Uint8List> floodFillOffThread(
  Uint8List px, {
  required int width,
  required int height,
  required int seedX,
  required int seedY,
  required int r,
  required int g,
  required int b,
  int tolerance = 64,
}) async {
  final carried = TransferableTypedData.fromList([px]);
  final result = await Isolate.run(() {
    final bytes = carried.materialize().asUint8List();
    floodFillRgba(
      bytes,
      width: width,
      height: height,
      seedX: seedX,
      seedY: seedY,
      r: r,
      g: g,
      b: b,
      tolerance: tolerance,
    );
    return TransferableTypedData.fromList([bytes]);
  });
  return result.materialize().asUint8List();
}
