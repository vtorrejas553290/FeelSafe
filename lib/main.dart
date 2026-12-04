import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart'; // <-- Import the file
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Updated the class name to FeelSafeApp
  runApp(const FeelSafeApp());
}

// Updated class name
class FeelSafeApp extends StatelessWidget {
  const FeelSafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FeelSafe', // Updated Title
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB71C1C)),
        useMaterial3: true,
        fontFamily: 'Roboto', // (Optional) Ensures a clean modern font
      ),
      home: const DashboardScreen(),
    );
  }
}
