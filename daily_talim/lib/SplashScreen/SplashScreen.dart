import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF101720), // ব্যাকগ্রাউন্ড রঙ
      body: Center(
        child: Image.asset(
          'assets/SplashScreen.png',
          width: 500,  // ইমেজের প্রস্থ
          height: 300, // ইমেজের উচ্চতা
          fit: BoxFit.cover,  // ইমেজটিকে স্ক্রীনে পুরোপুরি ফিট করতে ব্যবহার
        ),
      ),
    );
  }
}
