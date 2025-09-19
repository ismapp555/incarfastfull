import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:incar_driver/presentation/screens/wrapper.dart';
import 'package:incar_driver/presentation/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'inCar Driver',
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.darkTheme,
      home: const Wrapper(),
    );
  }
}
