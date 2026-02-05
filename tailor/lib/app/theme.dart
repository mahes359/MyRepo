import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData light(ColorScheme scheme) {
    return ThemeData(
      colorScheme: scheme,
      textTheme: GoogleFonts.poppinsTextTheme(),
      cardTheme: const CardThemeData(
        elevation: 2,
        margin: EdgeInsets.all(8),
      ),
      useMaterial3: true,
    );
  }

  static ThemeData dark(ColorScheme scheme) {
    return ThemeData(
      colorScheme: scheme,
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      cardTheme: const CardThemeData(
        elevation: 2,
        margin: EdgeInsets.all(8),
      ),
      useMaterial3: true,
    );
  }
}
