import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_theme.dart';

class AppInputTheme {
  static InputDecorationTheme get light {
    final labelStyle = AppTextTheme.light.bodyMedium!;
    final hintStyle = labelStyle.copyWith(color: const Color(0xFFBDBDBD));

    return InputDecorationTheme(
      filled: true,
      fillColor: AppColors.textLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 2,
        ),
      ),
      labelStyle: labelStyle,
      hintStyle: hintStyle,
    );
  }
}
