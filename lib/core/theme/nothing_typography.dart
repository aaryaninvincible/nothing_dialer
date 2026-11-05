import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nothing_colors.dart';

enum FontStyleCategory {
  nothingDotMatrix('Nothing Dot Matrix', 'Geometric dotted display lettering'),
  claudeSans('Claude Sans', 'Refined editorial clean sans-serif style'),
  modernSans('Modern Sans', 'Clean contemporary typography'),
  minimalSans('Minimal Sans', 'Subtle ultra-clean minimalist text'),
  geometricSans('Geometric Sans', 'Strict geometric proportions'),
  roundedSans('Rounded Sans', 'Soft rounded modern terminals'),
  monospaced('Monospaced', 'Technical code-inspired monospace'),
  elegantSerif('Elegant Serif', 'Timeless editorial serif lettering'),
  condensedDisplay('Condensed Display', 'Narrow high-impact display typeface'),
  handwritten('Handwritten', 'Artisanal script typography'),
  boldDisplay('Bold Display', 'High-contrast heavy display font'),
  systemDefault('System Default', 'Standard Android platform system font');

  final String label;
  final String description;
  const FontStyleCategory(this.label, this.description);
}

class NothingTypography {
  NothingTypography._();

  static TextStyle getStyle(
    FontStyleCategory category, {
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.normal,
    Color color = NothingColors.textPrimary,
    double? letterSpacing,
    double? height,
  }) {
    switch (category) {
      case FontStyleCategory.nothingDotMatrix:
        return GoogleFonts.dotGothic16(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing ?? 1.5,
          height: height,
        );
      case FontStyleCategory.claudeSans:
        return GoogleFonts.newsreader(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing ?? 0.2,
          height: height,
        );
      case FontStyleCategory.modernSans:
        return GoogleFonts.inter(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing,
          height: height,
        );
      case FontStyleCategory.minimalSans:
        return GoogleFonts.plusJakartaSans(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing ?? 0.5,
          height: height,
        );
      case FontStyleCategory.geometricSans:
        return GoogleFonts.spaceGrotesk(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing ?? 0.8,
          height: height,
        );
      case FontStyleCategory.roundedSans:
        return GoogleFonts.comfortaa(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing,
          height: height,
        );
      case FontStyleCategory.monospaced:
        return GoogleFonts.robotoMono(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing ?? 1.0,
          height: height,
        );
      case FontStyleCategory.elegantSerif:
        return GoogleFonts.playfairDisplay(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing ?? 0.3,
          height: height,
        );
      case FontStyleCategory.condensedDisplay:
        return GoogleFonts.oswald(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing ?? 1.2,
          height: height,
        );
      case FontStyleCategory.handwritten:
        return GoogleFonts.caveat(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing ?? 0.5,
          height: height,
        );
      case FontStyleCategory.boldDisplay:
        return GoogleFonts.syne(
          fontSize: fontSize,
          fontWeight: fontWeight == FontWeight.normal ? FontWeight.w800 : fontWeight,
          color: color,
          letterSpacing: letterSpacing ?? 0.4,
          height: height,
        );
      case FontStyleCategory.systemDefault:
        return TextStyle(
          fontFamily: null,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          letterSpacing: letterSpacing,
          height: height,
        );
    }
  }

  // Pre-configured Design Hierarchy Styles
  static TextStyle get dotMatrixHeader => GoogleFonts.dotGothic16(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: NothingColors.textPrimary,
        letterSpacing: 2.0,
      );

  static TextStyle get displayLarge => GoogleFonts.spaceGrotesk(
        fontSize: 34,
        fontWeight: FontWeight.w600,
        color: NothingColors.textPrimary,
        letterSpacing: -0.5,
      );

  static TextStyle get displayMedium => GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: NothingColors.textPrimary,
        letterSpacing: 0.2,
      );

  static TextStyle get titleMedium => GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: NothingColors.textPrimary,
      );

  static TextStyle get bodyLarge => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: NothingColors.textPrimary,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: NothingColors.textSecondary,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: NothingColors.textMuted,
        letterSpacing: 0.4,
      );

  static TextStyle get keypadDigit => GoogleFonts.spaceGrotesk(
        fontSize: 34,
        fontWeight: FontWeight.w400,
        color: NothingColors.textPrimary,
      );

  static TextStyle get keypadLetters => GoogleFonts.spaceGrotesk(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: NothingColors.textSecondary,
        letterSpacing: 2.5,
      );
}
