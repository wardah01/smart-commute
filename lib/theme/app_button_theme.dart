import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppButtonTheme {
  static ElevatedButtonThemeData get light {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.textDark,
        minimumSize: const Size(double.infinity, 50),
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
