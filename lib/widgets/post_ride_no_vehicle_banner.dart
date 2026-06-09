import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';

class PostRideNoVehicleBanner extends StatelessWidget {
  final VoidCallback onTap;

  const PostRideNoVehicleBanner({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.primary,
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                text: "Register your vehicle first\n",
                style: TextStyle(
                  color: AppColors.accentOnLight,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  TextSpan(
                    text: "Tap here to add your car details",
                    style: TextStyle(
                      color: AppColors.accentOnLight,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
