import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppAppBarTheme {
  static AppBarTheme dark = const AppBarTheme(
    backgroundColor: Colors.transparent, 
    elevation: 0,                      
    centerTitle: true,
    iconTheme: IconThemeData(color: AppColors.textDark),
    titleTextStyle: TextStyle(
      color: AppColors.textDark,
      fontSize: 20,                     
      fontWeight: FontWeight.bold,      
    ),
  );
}