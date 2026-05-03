import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';

class AppLoader extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color color;
  final EdgeInsetsGeometry padding;

  const AppLoader({
    super.key,
    this.size = 24,
    this.strokeWidth = 2,
    this.color = AppColors.primary,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            strokeWidth: strokeWidth,
            color: color,
          ),
        ),
      ),
    );
  }
}
