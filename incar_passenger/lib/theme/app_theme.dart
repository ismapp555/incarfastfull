
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Defines the visual style for the inCar Passenger application.
class AppTheme {
  // --- Colors ---
  static const Color _pistachio = Color(0xFF84B067);
  static const Color _black = Color(0xFF000000);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _lightGrey = Color(0xFFB0B0B0);

  // --- Dark Theme (InDrive inspired) ---
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: _black,
    primaryColor: _pistachio,

    // Define the color scheme
    colorScheme: const ColorScheme.dark(
      primary: _pistachio,
      secondary: _pistachio,
      surface: _black,
      onPrimary: _white,
      onSecondary: _black,
      onSurface: _white,
      error: Colors.redAccent,
      onError: _white,
    ),

    // Define text theme
    textTheme: GoogleFonts.poppinsTextTheme(
      TextTheme(
        // Main text style
        bodyLarge: const TextStyle(color: _white),
        // Secondary text style
        bodyMedium: const TextStyle(color: _lightGrey),
        // Headlines
        headlineSmall: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: _white),
        titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: _white),
      ),
    ),

    // Define AppBar theme
    appBarTheme: AppBarTheme(
      backgroundColor: _black,
      elevation: 0,
      iconTheme: const IconThemeData(color: _pistachio),
      titleTextStyle: GoogleFonts.poppins(
        color: _pistachio,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),

    // Define ElevatedButton theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _pistachio,
        foregroundColor: _black, // Text color for elevated buttons
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    ),

    // Define OutlinedButton theme
    outlinedButtonTheme: OutlinedButtonThemeData(
       style: OutlinedButton.styleFrom(
         foregroundColor: _pistachio,
         side: const BorderSide(color: _pistachio, width: 2),
         shape: RoundedRectangleBorder(
           borderRadius: BorderRadius.circular(12),
         ),
         padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
         textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 16,
         ),
       )
    ),
    
    // Define input fields theme
    inputDecorationTheme: InputDecorationTheme(
       labelStyle: const TextStyle(color: _lightGrey),
       hintStyle: const TextStyle(color: _lightGrey),
       enabledBorder: OutlineInputBorder(
         borderRadius: BorderRadius.circular(12),
         borderSide: const BorderSide(color: _lightGrey),
       ),
       focusedBorder: OutlineInputBorder(
         borderRadius: BorderRadius.circular(12),
         borderSide: const BorderSide(color: _pistachio, width: 2),
       ),
       errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent)
        ),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 2)
        ),
    ),

    // Define BottomNavigationBar theme
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: _black,
      selectedItemColor: _pistachio,
      unselectedItemColor: _lightGrey,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),
  );

  // An example of how this theme would be used in a MaterialApp
  /*
  void main() {
    runApp(const MyApp());
  }

  class MyApp extends StatelessWidget {
    const MyApp({super.key});

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        title: 'inCar Passenger',
        theme: AppTheme.darkTheme, // Use the dark theme here
        home: const LoginScreen(), 
      );
    }
  }
  */
  
  // Kept light theme for reference or future use, but it's unused now.
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _pistachio,
      brightness: Brightness.light,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(),
  );
}
