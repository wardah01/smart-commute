import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppAppBarTheme {
  static AppBarTheme get light {
    return const AppBarTheme(
      backgroundColor: AppColors.primary,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.textLight),
      titleTextStyle: TextStyle(
        color: AppColors.textLight,
        fontWeight: FontWeight.w600,
        fontSize: 20,
      ),
    );
  }
}
