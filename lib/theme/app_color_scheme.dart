import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppColorScheme {
  static ColorScheme dark = const ColorScheme.dark(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: AppColors.surfaceDark,
    onPrimary: AppColors.accentOnLight,
    onSecondary: AppColors.accentOnLight,
    onSurface: AppColors.textDarkMuted,
  );
}
