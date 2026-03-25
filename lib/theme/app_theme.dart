import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors inspired by the girl's palette
  static const Color primary = Color(0xFFFFB7C5);      // soft pink
  static const Color secondary = Color(0xFFFFE066);    // sunny yellow
  static const Color accent = Color(0xFF98E8C1);       // mint green
  static const Color coral = Color(0xFFFF6B6B);        // coral red
  static const Color background = Color(0xFFFFF8F0);   // warm cream
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF3D2C2C);
  static const Color textMuted = Color(0xFFB0908F);
  static const Color blocked = Color(0xFFD3C4C4);      // greyed out for blocked tasks

  // Status colors
  static const Color statusTodo = Color(0xFFFFE066);
  static const Color statusInProgress = Color(0xFFFFB347);
  static const Color statusDone = Color(0xFF98E8C1);

  static ThemeData get theme => ThemeData(
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          background: background,
        ),
        textTheme: GoogleFonts.nunitoTextTheme().copyWith(
          displayLarge: GoogleFonts.nunito(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
          displayMedium: GoogleFonts.nunito(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: textDark,
          ),
          bodyLarge: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
          bodyMedium: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textMuted,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardWhite,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: primary, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: textDark,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            textStyle: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
}