import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens pulled directly from the Mojma'ak Figma file.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFF4A261);
  static const Color textPrimary = Color(0xFF00001D);
  static const Color textSecondary = Color(0xFF666677);
  static const Color inputBackground = Color(0xFFF3F4F6);
  static const Color background = Color(0xFFFDFDFE);
  static const Color white = Color(0xFFFFFFFF);
  static const Color gray700 = Color(0xFF374151);
  static const Color error = Color(0xFFD92D20);
  static const Color success = Color(0xFF12B76A);
}

class AppTheme {
  AppTheme._();

  // Tajawal is used for headings and field labels.
  static TextStyle tajawal({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.tajawal(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  // Almarai is used for body text and buttons.
  static TextStyle almarai({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.almarai(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static const double inputHeight = 44;
  static const double inputRadius = 8;
  static const double inputBorderWidth = 1.5;
  static const double buttonHeight = 56;
  static const double buttonRadius = 8;

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: GoogleFonts.almarai().fontFamily,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        constraints: const BoxConstraints(minHeight: inputHeight),
        hintStyle: almarai(fontSize: 14, color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(
            color: AppColors.inputBackground,
            width: inputBorderWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(
            color: AppColors.inputBackground,
            width: inputBorderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: inputBorderWidth,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: inputBorderWidth,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: almarai(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
