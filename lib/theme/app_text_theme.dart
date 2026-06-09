import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextTheme {
  static TextTheme dark = const TextTheme(
    titleLarge: TextStyle(
      color: AppColors.textDark,
      fontWeight: FontWeight.w600,
      fontSize: 20,
    ),
    bodyLarge: TextStyle(color: AppColors.textDarkMuted, fontSize: 16),
    bodyMedium: TextStyle(color: AppColors.textDarkSoft, fontSize: 14),
  );
}
