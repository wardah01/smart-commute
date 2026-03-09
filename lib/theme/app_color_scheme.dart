import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppColorScheme {
  static ColorScheme dark = const ColorScheme.dark(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    onPrimary: Colors.black,
    onSecondary: Colors.black,
    onBackground: AppColors.textDarkMuted,
    onSurface: AppColors.textDarkMuted,
  );
}
