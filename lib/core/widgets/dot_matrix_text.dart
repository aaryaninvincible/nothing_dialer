import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/nothing_colors.dart';

class DotMatrixText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final double letterSpacing;
  final FontWeight fontWeight;
  final TextAlign textAlign;
  final bool showLiveDot;

  const DotMatrixText(
    this.text, {
    super.key,
    this.fontSize = 20,
    this.color = NothingColors.textPrimary,
    this.letterSpacing = 2.0,
    this.fontWeight = FontWeight.w600,
    this.textAlign = TextAlign.start,
    this.showLiveDot = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget textWidget = Text(
      text.toUpperCase(),
      textAlign: textAlign,
      style: GoogleFonts.dotGothic16(
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
      ),
    );

    if (showLiveDot) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 8),
            decoration: const BoxDecoration(
              color: NothingColors.nothingRed,
              shape: BoxShape.circle,
            ),
          ),
          textWidget,
        ],
      );
    }

    return textWidget;
  }
}
