import 'package:flutter/material.dart';

/// Visual theme for the game — clean vector/minimal style.
class RalxTheme {
  RalxTheme._();

  // -- Core palette --
  static const Color background = Color(0xFF1A1A2E);
  static const Color surface = Color(0xFF16213E);
  static const Color wall = Color(0xFF0F3460);
  static const Color wallEdge = Color(0xFF1A5276);

  // -- Game objects --
  static const Color player = Color(0xFF00D4FF);
  static const Color playerAccent = Color(0xFF0097B2);
  static const Color enemy = Color(0xFFFF3366);
  static const Color enemyAccent = Color(0xFFCC0033);
  static const Color flag = Color(0xFFFFD700);
  static const Color flagAccent = Color(0xFFFFA500);
  static const Color fuel = Color(0xFF00FF88);
  static const Color fuelAccent = Color(0xFF00CC6A);

  // -- HUD --
  static const Color hudBackground = Color(0x88000000);
  static const Color fuelFull = Color(0xFF00FF88);
  static const Color fuelMid = Color(0xFFFFD700);
  static const Color fuelLow = Color(0xFFFF3366);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFAABBCC);

  // -- Breakable walls --
  static const Color wallBreakable = Color(0xFFCC7722);
  static const Color wallBreakableCrack = Color(0xFFFFB347);

  // -- Smoke --
  static const Color smoke = Color(0x66AAAAAA);

  // -- UI Screens --
  static const Color buttonPrimary = Color(0xFF00D4FF);
  static const Color buttonDisabled = Color(0xFF444466);
  static const Color currency = Color(0xFFFFD700);

  // -- Flutter ThemeData for UI screens --
  static ThemeData get themeData => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: buttonPrimary,
          surface: surface,
          onPrimary: Color(0xFF000000),
          onSurface: textPrimary,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: textPrimary,
            fontSize: 36,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
          headlineMedium: TextStyle(
            color: textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          bodyLarge: TextStyle(
            color: textSecondary,
            fontSize: 16,
          ),
          bodyMedium: TextStyle(
            color: textSecondary,
            fontSize: 14,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonPrimary,
            foregroundColor: const Color(0xFF000000),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
}
