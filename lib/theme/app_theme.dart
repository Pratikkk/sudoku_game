import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────
//  Color tokens — used everywhere in the app
// ─────────────────────────────────────────────
class AppColors {
  // Light mode
  static const lightBackground   = Color(0xFFF5F3EF);
  static const lightSurface      = Color(0xFFFFFFFF);
  static const lightPrimary      = Color(0xFF2563EB); // bold blue
  static const lightAccent       = Color(0xFFEFF6FF); // light blue tint
  static const lightBorder       = Color(0xFFD1D5DB);
  static const lightText         = Color(0xFF111827);
  static const lightTextMuted    = Color(0xFF6B7280);
  static const lightCellFixed    = Color(0xFFF3F4F6); // pre-filled cells
  static const lightError        = Color(0xFFEF4444);
  static const lightHighlight    = Color(0xFFDBEAFE); // same row/col/box
  static const lightSelected     = Color(0xFF2563EB); // selected cell

  // Dark mode
  static const darkBackground    = Color(0xFF0F172A);
  static const darkSurface       = Color(0xFF1E293B);
  static const darkPrimary       = Color(0xFF3B82F6);
  static const darkAccent        = Color(0xFF1E3A5F);
  static const darkBorder        = Color(0xFF334155);
  static const darkText          = Color(0xFFF1F5F9);
  static const darkTextMuted     = Color(0xFF94A3B8);
  static const darkCellFixed     = Color(0xFF273549);
  static const darkError         = Color(0xFFF87171);
  static const darkHighlight     = Color(0xFF1E3A5F);
  static const darkSelected      = Color(0xFF3B82F6);
}

// ─────────────────────────────────────────────
//  Theme builder
// ─────────────────────────────────────────────
class AppTheme {
  // Clean sans-serif for numbers, elegant display font for headings
  static TextTheme _buildTextTheme(Color textColor, Color mutedColor) {
    return GoogleFonts.dmSansTextTheme().copyWith(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      titleLarge: GoogleFonts.dmSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: GoogleFonts.dmSans(
        fontSize: 16,
        color: textColor,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: 14,
        color: mutedColor,
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: AppColors.lightPrimary,
        surface: AppColors.lightSurface,
        error: AppColors.lightError,
      ),
      textTheme: _buildTextTheme(AppColors.lightText, AppColors.lightTextMuted),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.lightText,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lightPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimary,
        surface: AppColors.darkSurface,
        error: AppColors.darkError,
      ),
      textTheme: _buildTextTheme(AppColors.darkText, AppColors.darkTextMuted),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.darkText,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
    );
  }
}
