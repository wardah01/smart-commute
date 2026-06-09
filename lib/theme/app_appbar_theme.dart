import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppAppBarTheme {
  static AppBarTheme dark = const AppBarTheme(
    backgroundColor: AppColors.scaffoldBase,
    elevation: 1,
    iconTheme: IconThemeData(color: AppColors.textDark),
    titleTextStyle: TextStyle(
      color: AppColors.textDark,
      fontSize: 25,
      fontWeight: FontWeight.w600,
    ),
  );
}
