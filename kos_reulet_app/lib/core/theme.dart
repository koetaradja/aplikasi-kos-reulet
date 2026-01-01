import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors from React Theme
  static const Color darkBg = Color(0xFF1C1C1E);
  static const Color lightBg = Color(0xFFF2F2F7);

  static const Color darkCard = Color(0xFF2C2C2E);
  static const Color lightCard = Colors.white;

  static const Color accent = Color(0xFFFF9F0A); // Orange
  static const Color success = Color(0xFF30D158); // Green
  static const Color danger = Color(0xFFFF453A); // Red
  static const Color warning = Color(0xFFFF9500); // Amber/Orange for warning

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: accent,
      scaffoldBackgroundColor: lightBg,
      colorScheme: const ColorScheme.light(
        primary: accent,
        secondary: accent,
        surface: lightCard,
        error: danger,
      ),
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: const Color(0xFF1C1C1E),
        displayColor: const Color(0xFF1C1C1E),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: accent,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accent,
        surface: darkCard,
        error: danger,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData.dark().textTheme,
      ).apply(bodyColor: Colors.white, displayColor: Colors.white),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }
}
