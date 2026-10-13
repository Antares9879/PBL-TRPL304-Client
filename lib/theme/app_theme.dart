import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryDark = Color(0xFF395135);
  static const Color backgroundLight = Color(0xFFF2F8F2);
  static const Color surfaceWhite = Colors.white;
  static const Color textDark = Color(0xFF2C3E2B);
  static const Color textGrey = Color(0xFF6B726B);
  
  static const Color tagGreen = Color(0xFFCDE2CD);
  static const Color tagRed = Color(0xFFFFD4D4);
  static const Color tagGrey = Color(0xFFE0E0E0);

  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryDark,
        primary: primaryDark,
        surface: surfaceWhite,
      ),
      fontFamily: 'Roboto', // Default sans-serif
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: 'Georgia', color: textDark, fontWeight: FontWeight.bold),
        displayMedium: TextStyle(fontFamily: 'Georgia', color: textDark, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(fontFamily: 'Georgia', color: textDark, fontWeight: FontWeight.bold),
        headlineSmall: TextStyle(fontFamily: 'Georgia', color: textDark, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(fontFamily: 'Georgia', color: textDark, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: textDark),
        bodyMedium: TextStyle(color: textDark),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE5EBE5)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5EBE5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryDark),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceWhite,
        selectedItemColor: primaryDark,
        unselectedItemColor: textGrey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
