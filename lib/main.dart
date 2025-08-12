import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// Keep Firebase imports but comment them out - DISCONNECTED FROM FIREBASE
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';

import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'home_screen.dart';
import 'activity_heatmap.dart';
import 'diary_screen.dart';
import 'weather_screen.dart';
import 'coding_tracker_screen.dart';
import 'models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase disconnected - comment out Firebase initialization
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  runApp(const EnriApp());
}

class EnriApp extends StatelessWidget {
  const EnriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Enri',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.dark(
          primary: Colors.black,
          secondary: Colors.tealAccent,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF1A1A1A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: Colors.tealAccent, width: 2),
          ),
          labelStyle: TextStyle(color: Colors.white70),
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
