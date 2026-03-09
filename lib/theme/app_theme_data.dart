import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_color_scheme.dart';
import 'app_text_theme.dart';
import 'app_input_theme.dart';
import 'app_button_theme.dart';
import 'app_appbar_theme.dart';

class AppThemeData {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      colorScheme: AppColorScheme.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,

      textTheme: AppTextTheme.dark,
      inputDecorationTheme: AppInputTheme.dark,
      elevatedButtonTheme: AppButtonTheme.dark,
      appBarTheme: AppAppBarTheme.dark,
    );
  }
}
