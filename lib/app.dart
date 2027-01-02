import 'package:flutter/material.dart';

import 'design/theme.dart';
import 'design/tokens.dart';
import 'l10n.dart';
import 'screens/home.dart';
import 'store/settings.dart';

/// The whole app: one MaterialApp, one direction, one language at a time.
///
/// It rebuilds when the parent changes the language, so the switch is instant
/// and complete — no screen can be left in the old language or the old
/// direction (R9).
class KidsDrawingApp extends StatelessWidget {
  const KidsDrawingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SettingsStore.instance,
      builder: (context, _) {
        return MaterialApp(
          // Keyed on the language on purpose: an identical `const` child is
          // skipped by the framework, so without this Home kept the old words
          // after a parent switched language (caught by home_test).
          key: ValueKey<bool>(isUrdu),
          title: t('app.title'),
          debugShowCheckedModeBanner: false,
          theme: appTheme(urdu: isUrdu),
          builder: (context, child) => Directionality(
            textDirection: appTextDirection,
            child: MediaQuery.withClampedTextScaling(
              minScaleFactor: TypeScale.minScale,
              maxScaleFactor: TypeScale.maxScale,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}
