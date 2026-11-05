import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'nothing_colors.dart';
import 'nothing_typography.dart';

class NothingTheme {
  NothingTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NothingColors.black,
      canvasColor: NothingColors.black,
      primaryColor: NothingColors.textPrimary,
      splashColor: Colors.transparent,
      highlightColor: Colors.white.withOpacity(0.06),
      colorScheme: const ColorScheme.dark(
        primary: NothingColors.textPrimary,
        secondary: NothingColors.silver,
        surface: NothingColors.surface,
        background: NothingColors.black,
        error: NothingColors.callRed,
        onPrimary: NothingColors.black,
        onSecondary: NothingColors.black,
        onSurface: NothingColors.textPrimary,
        onBackground: NothingColors.textPrimary,
        onError: NothingColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: NothingColors.black,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: NothingTypography.displayMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: NothingColors.surface,
        modalBackgroundColor: NothingColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: NothingColors.surface,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: NothingColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: NothingColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
