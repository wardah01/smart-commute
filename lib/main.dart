import 'package:flutter/material.dart';
import 'package:smart_commute/screens/common/login_screen.dart';
import 'package:smart_commute/theme/app_theme_data.dart';
    import 'package:firebase_core/firebase_core.dart';
    import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print("DEBUG: Starting Firebase initialization test...");
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 10)); // Don't let it hang forever
    print("DEBUG: Firebase initialized successfully!");
  } catch (e) {
    print("DEBUG: Firebase initialization failed: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Commute',
      theme: AppThemeData.lightTheme,
    
      home: LoginScreen(),
    );
  }
}

