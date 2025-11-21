import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sltbtransportservice_pro1/landing/sign_in_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => SignInScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 108, 140, 201),
      body: Center(
        child: Image.asset(
          'assets/home1.png',
          width: 200,
          height: 200,
        ),
      ),
    );
  }
}
