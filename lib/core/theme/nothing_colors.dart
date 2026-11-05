import 'package:flutter/material.dart';

class NothingColors {
  NothingColors._();

  // Pure AMOLED Monochrome Palette
  static const Color black = Color(0xFF000000);
  static const Color darkBackground = Color(0xFF080808);
  static const Color surface = Color(0xFF101010);
  static const Color surfaceElevated = Color(0xFF181818);
  static const Color surfaceCard = Color(0xFF141414);

  // Border & Outlines
  static const Color border = Color(0xFF242424);
  static const Color borderSubtle = Color(0xFF1C1C1C);
  static const Color borderHighlight = Color(0x33FFFFFF);

  // Typography Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1A1A1);
  static const Color textMuted = Color(0xFF666666);
  static const Color textDisabled = Color(0xFF3E3E3E);

  // Glass Surfaces
  static const Color glassBackground = Color(0x99101010);
  static const Color glassSurface = Color(0x80181818);
  static const Color glassHighlight = Color(0x22FFFFFF);
  static const Color glassBorder = Color(0x2EFFFFFF);

  // Action Accents (Nothing-Signature Red indicator & Calling actions)
  static const Color nothingRed = Color(0xFFD71920); // Authentic Nothing signature red indicator
  static const Color callGreen = Color(0xFF22C55E);  // Accept call / active call indicator
  static const Color callRed = Color(0xFFEF4444);    // Decline / End call
  static const Color silver = Color(0xFFD1D5DB);
}
