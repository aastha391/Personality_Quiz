import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'quiz_data.dart';
import 'splash_screen.dart';

void main() {
  runApp(const PersonalityQuizApp());
}

class PersonalityQuizApp extends StatelessWidget {
  const PersonalityQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personality Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'SF Pro Display',
      ),
      home: const SplashScreen(),
    );
  }
}
