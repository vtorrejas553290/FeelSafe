import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "YOUR_API_KEY",
      authDomain: "safealert.firebaseapp.com",
      databaseURL: "https://safealert-default-rtdb.firebaseio.com",
      projectId: "safealert",
      storageBucket: "safealert.appspot.com",
      messagingSenderId: "000000000000",
      appId: "1:000000000000:android:xxxxxxxx",
    ),
  );
  runApp(const SafeAlertApp());
}

class SafeAlertApp extends StatelessWidget {
  const SafeAlertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Safe-Alert',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB71C1C), // UM maroon
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}
