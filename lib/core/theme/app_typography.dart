import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static TextTheme get textTheme {
    return GoogleFonts.jetBrainsMonoTextTheme().copyWith(
      bodyLarge: GoogleFonts.jetBrainsMono(fontSize: 16),
      bodyMedium: GoogleFonts.jetBrainsMono(fontSize: 14),
      titleLarge: GoogleFonts.jetBrainsMono(
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
