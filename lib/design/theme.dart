import 'package:flutter/material.dart';

import 'tokens.dart';

/// The one theme of the app.
///
/// It carries no decoration the child did not ask for: paper background, ink
/// text, one accent per screen, no gradients, no shadows beyond the single soft
/// one in [Elevation]. Urdu gets its own font and the taller line box from
/// [TypeScale.forLanguage], which is what stops Nastaliq descenders clipping.
ThemeData appTheme({required bool urdu}) {
  final fontFamily = urdu ? 'NotoNastaliqUrdu' : 'Fredoka';
  TextStyle style(TextStyle base) => TypeScale.forLanguage(base, urdu: urdu);

  return ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: Palette.paper1,
    canvasColor: Palette.paper1,
    splashFactory: InkSparkle.splashFactory,
    colorScheme: ColorScheme.fromSeed(seedColor: Palette.primary)
        .copyWith(surface: Palette.paper0),
    appBarTheme: AppBarTheme(
      backgroundColor: Palette.paper1,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: style(TypeScale.heading),
      iconTheme: const IconThemeData(color: Palette.ink700, size: 28),
    ),
    textTheme: TextTheme(
      displaySmall: style(TypeScale.display),
      titleLarge: style(TypeScale.title),
      titleMedium: style(TypeScale.heading),
      bodyMedium: style(TypeScale.body),
      bodySmall: style(TypeScale.caption),
      labelSmall: style(TypeScale.micro),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Palette.ink900,
      contentTextStyle: style(TypeScale.body).copyWith(color: Palette.paper0),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.paper0,
      shape: RoundedRectangleBorder(borderRadius: Radii.rLg),
      titleTextStyle: style(TypeScale.heading),
      contentTextStyle: style(TypeScale.body),
    ),
    dividerTheme: const DividerThemeData(color: Palette.paperEdge, thickness: 1),
  );
}
