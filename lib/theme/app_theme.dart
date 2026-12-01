import 'package:flutter/material.dart';

/// Paleta oficial de marca y logotipo de HappyBee.
/// Referencia: `assets/brand/brand-guidelines.md`.
abstract final class HappyBeeColors {
  // Colores corporativos
  static const Color beeYellow = Color(0xFFFEEF2F);
  static const Color happyBlue = Color(0xFF2773BA);
  static const Color mediumSkyBlue = Color(0xFF72A4D2);
  static const Color softSkyBlue = Color(0xFF98BBDE);
  static const Color pastelBlue = Color(0xFFCFE3F6);
  static const Color lightIceBlue = Color(0xFFE1EEF9);
  static const Color appBackground = Color(0xFFEEF5FC);
  static const Color warmHoneyCream = Color(0xFFFDFAD7);

  // Colores del logotipo
  static const Color logoYellow = Color(0xFFFCDA00);
  static const Color logoCharcoal = Color(0xFF231F20);
  static const Color wingLightCyan = Color(0xFFBAE4EF);
  static const Color wingSlateBlue = Color(0xFF6F9FAF);
  static const Color wingHighlight = Color(0xFFEBF4F7);
}

/// Familias tipográficas oficiales definidas en la guía de marca.
abstract final class HappyBeeTypography {
  static const String titleFont = 'Louis George Cafe Bold';
  static const String displayFont = 'Heatwood';
}

/// Tema Material 3 para HappyBee MVP.
abstract final class HappyBeeTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: HappyBeeColors.happyBlue,
      onPrimary: Colors.white,
      primaryContainer: HappyBeeColors.pastelBlue,
      onPrimaryContainer: HappyBeeColors.logoCharcoal,
      secondary: HappyBeeColors.beeYellow,
      onSecondary: HappyBeeColors.logoCharcoal,
      secondaryContainer: HappyBeeColors.warmHoneyCream,
      onSecondaryContainer: HappyBeeColors.logoCharcoal,
      tertiary: HappyBeeColors.mediumSkyBlue,
      onTertiary: Colors.white,
      surface: Colors.white,
      onSurface: HappyBeeColors.logoCharcoal,
      surfaceContainerHighest: HappyBeeColors.lightIceBlue,
      outline: HappyBeeColors.softSkyBlue,
    );

    const textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: HappyBeeTypography.displayFont,
        fontSize: 38,
        fontWeight: FontWeight.bold,
        color: HappyBeeColors.happyBlue,
      ),
      displayMedium: TextStyle(
        fontFamily: HappyBeeTypography.displayFont,
        fontSize: 30,
        fontWeight: FontWeight.bold,
        color: HappyBeeColors.happyBlue,
      ),
      headlineMedium: TextStyle(
        fontFamily: HappyBeeTypography.titleFont,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: HappyBeeColors.logoCharcoal,
      ),
      titleLarge: TextStyle(
        fontFamily: HappyBeeTypography.titleFont,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: HappyBeeColors.happyBlue,
      ),
      titleMedium: TextStyle(
        fontFamily: HappyBeeTypography.titleFont,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: HappyBeeColors.logoCharcoal,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: HappyBeeColors.logoCharcoal,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: HappyBeeColors.logoCharcoal,
      ),
      labelLarge: TextStyle(
        fontFamily: HappyBeeTypography.titleFont,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: HappyBeeColors.appBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: HappyBeeColors.happyBlue,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: HappyBeeTypography.titleFont,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: HappyBeeColors.pastelBlue),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: HappyBeeColors.beeYellow,
          foregroundColor: HappyBeeColors.logoCharcoal,
          minimumSize: const Size.fromHeight(50),
          elevation: 1,
          textStyle: const TextStyle(
            fontFamily: HappyBeeTypography.titleFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: HappyBeeColors.happyBlue,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: HappyBeeColors.happyBlue, width: 1.5),
          textStyle: const TextStyle(
            fontFamily: HappyBeeTypography.titleFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: HappyBeeColors.happyBlue,
          textStyle: const TextStyle(
            fontFamily: HappyBeeTypography.titleFont,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: HappyBeeColors.lightIceBlue,
        labelStyle: const TextStyle(color: HappyBeeColors.logoCharcoal),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HappyBeeColors.softSkyBlue),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HappyBeeColors.softSkyBlue),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: HappyBeeColors.happyBlue,
            width: 2,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: HappyBeeColors.logoCharcoal,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
