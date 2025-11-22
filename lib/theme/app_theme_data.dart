import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_color_scheme.dart';
import 'app_text_theme.dart';
import 'app_input_theme.dart';
import 'app_button_theme.dart';
import 'app_appbar_theme.dart';

class AppThemeData {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      colorScheme: AppColorScheme.light,
      scaffoldBackgroundColor: AppColors.backgroundLight,

      textTheme: AppTextTheme.light,
      inputDecorationTheme: AppInputTheme.light,
      elevatedButtonTheme: AppButtonTheme.light,
      appBarTheme: AppAppBarTheme.light,

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        backgroundColor: AppColors.textLight,
        elevation: 5,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
