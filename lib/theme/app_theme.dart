import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF16242F);
  static const Color accentColor = Color(0xFFB85FE5);
  static const Color backgroundColor = Colors.white;
  static const Color inputColor = Color(0xFFF5F5F7);
  static const Color textGrey = Color(0xFF8A8A8A);

  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: backgroundColor,

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,

        minimumSize: const Size(double.infinity, 56),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryColor,

        minimumSize: const Size(double.infinity, 56),

        padding: const EdgeInsets.symmetric(
          vertical: 18,
        ),

        side: const BorderSide(
          color: primaryColor,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: inputColor,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 16,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide.none,
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(
          color: primaryColor,
          width: 1,
        ),
      ),

      hintStyle: const TextStyle(
        color: textGrey,
        fontSize: 16,
      ),
    ),
  );
}