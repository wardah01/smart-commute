import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextTheme {
  static TextTheme get light {
    final base = GoogleFonts.roboto(color: AppColors.textDark, fontSize: 16);

    return TextTheme(
      titleLarge: base.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      bodyMedium: base,
      bodySmall: base.copyWith(
        fontSize: 14,
        color: const Color(0xFF757575),
      ),
      labelLarge: base.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
