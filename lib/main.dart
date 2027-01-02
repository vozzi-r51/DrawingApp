import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'store/pictures.dart';
import 'store/settings.dart';

/// Kids Drawing — a drawing and colouring app for children aged 3 to 7.
///
/// Portrait only, offline, no accounts, no adverts, no scores. The child meets
/// Home and nothing else: one big Draw door, one big Colour door, and their own
/// pictures along the bottom.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait only (R2). The Android manifest pins the same orientation; this
  // covers the rest of the surface and any device that ignores the manifest.
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);

  // Startup must never crash on a real device: if storage is unavailable the
  // app opens with defaults and the canvas tells the child honestly when a
  // picture cannot be saved.
  await _safeStartupStep(SettingsStore.instance.load);
  await _safeStartupStep(PicturesStore.instance.load);

  runApp(const KidsDrawingApp());
}

Future<void> _safeStartupStep(Future<void> Function() step) async {
  try {
    await step();
  } catch (error, stack) {
    debugPrint('Startup step skipped: $error\n$stack');
  }
}
