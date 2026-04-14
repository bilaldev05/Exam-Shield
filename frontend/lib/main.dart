import 'package:flutter/material.dart';
import 'package:frontend/screens/login_screen.dart';



void main() {
  runApp(const ExamShieldApp());
}

class ExamShieldApp extends StatelessWidget {
  const ExamShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}