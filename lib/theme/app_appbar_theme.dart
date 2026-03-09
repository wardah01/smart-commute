import 'package:flutter/material.dart';

class AppAppBarTheme {
  static AppBarTheme dark = const AppBarTheme(
    backgroundColor: Colors.black,
    elevation: 1,
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 25,
      fontWeight: FontWeight.w600,
    ),
  );
}

