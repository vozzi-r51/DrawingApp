import 'package:flutter/material.dart';

import '../l10n.dart';

/// One colour a child can pick, with its English name.
///
/// The name exists for screen readers and for the label under a selected
/// swatch — the swatch itself is always the colour, never a word.
class KidColour {
  const KidColour(this.colour, this.english);

  final Color colour;
  final String english;

  String get name => isUrdu ? (kColourUrdu[english] ?? english) : english;
}

/// Twelve colours, chosen to cover what children actually ask for and to stay
/// distinguishable on a cheap phone screen in daylight.
const List<KidColour> kColours = [
  KidColour(Color(0xFFE53935), 'Red'),
  KidColour(Color(0xFFFB8C00), 'Orange'),
  KidColour(Color(0xFFFDD835), 'Yellow'),
  KidColour(Color(0xFF43A047), 'Green'),
  KidColour(Color(0xFF1E88E5), 'Blue'),
  KidColour(Color(0xFF8E24AA), 'Purple'),
  KidColour(Color(0xFFEC407A), 'Pink'),
  KidColour(Color(0xFF6D4C41), 'Brown'),
  KidColour(Color(0xFF212121), 'Black'),
  KidColour(Color(0xFF00ACC1), 'Sky Blue'),
  KidColour(Color(0xFF7CB342), 'Light Green'),
  KidColour(Color(0xFFFF7043), 'Peach'),
];

/// Three brush sizes, small enough for a detail and big enough for a toddler's
/// whole hand: 6 dp, 14 dp, 26 dp stroke widths.
const List<double> kBrushSizes = [6, 14, 26];
