import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:smart_commute/screens/activity_screen.dart';
import 'package:smart_commute/screens/chat_screen.dart';
import 'package:smart_commute/screens/conversation_screen.dart';
import 'package:smart_commute/screens/main_app_shell.dart';
import 'package:smart_commute/screens/post_ride_screen.dart';
import 'package:smart_commute/screens/register_vehicle_screen.dart';
import 'package:smart_commute/screens/search_ride_screen.dart';
import 'package:smart_commute/screens/signup_screen.dart';
import 'package:smart_commute/screens/notification_screen.dart';
// Import your theme and screens
import 'theme/app_theme_data.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'utils/app_loader.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Commute',
      debugShowCheckedModeBanner: false,

      theme: AppThemeData.darkTheme,

      initialRoute: SplashScreen.id,
     routes: {
  AuthWrapper.id: (context) => AuthWrapper(),
  SplashScreen.id: (context) => SplashScreen(),
  LoginScreen.id: (context) => LoginScreen(),
  SignupScreen.id: (context) => SignupScreen(),
  HomeScreen.id: (context) => HomeScreen(),
  PostRideScreen.id: (context) => PostRideScreen(),
  SearchRideScreen.id: (context) => SearchRideScreen(),
  MainAppShell.id: (context) => MainAppShell(),
  RegisterVehicleScreen.id: (context) => RegisterVehicleScreen(),
  ActivityScreen.id: (context) => ActivityScreen(),
  NotificationScreen.id: (context) => NotificationScreen(),
  
  // Clean initialization without any hardcoded placeholder strings
  ChatsScreen.id: (context) => const ChatsScreen(),
  ConversationScreen.id: (context) => const ConversationScreen(),
},
    );
  }
}

class AuthWrapper extends StatelessWidget {
  static const String id = 'auth_wrapper';
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text("Firebase Connection Error: ${snapshot.error}"),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: AppLoader(size: 32, strokeWidth: 3),
          );
        }

        if (snapshot.hasData) {
          return const HomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
