
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:incar_passenger/app/home/presentation/home_page.dart';
import 'package:incar_passenger/login_screen.dart';
import 'package:incar_passenger/splash_screen.dart';
import 'package:incar_passenger/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'inCar Passenger',
      debugShowCheckedModeBanner: false, // Hiding the debug banner
      theme: AppTheme.darkTheme, // Using the dark theme
      darkTheme: AppTheme.darkTheme, // Providing a dark theme option
      themeMode: ThemeMode.dark, // Force dark mode
      home: const AuthStreamWrapper(), // Set AuthStreamWrapper as the home
    );
  }
}

class AuthStreamWrapper extends StatelessWidget {
  const AuthStreamWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Use a FutureBuilder to show SplashScreen while initializing
    return FutureBuilder(
      // This future simulates the splash screen duration
      future: Future.delayed(const Duration(seconds: 2)), // Adjust duration as needed
      builder: (context, snapshot) {
        // When the future is complete, check the auth state
        if (snapshot.connectionState == ConnectionState.done) {
          return StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, authSnapshot) {
              // Show a loading indicator while checking auth state
              if (authSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  backgroundColor: Colors.black,
                  body: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB4F8C8)))),
                );
              }

              // If user is logged in, show HomePage
              if (authSnapshot.hasData && authSnapshot.data != null) {
                return const HomePage();
              }
              
              // Otherwise, show LoginScreen
              return const LoginScreen();
            },
          );
        }

        // While the future is running (splash screen is showing)
        return const SplashScreen();
      },
    );
  }
}
