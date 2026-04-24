import 'dart:async';
import 'package:flutter/material.dart';
import 'login_account.dart';

class PawLogo extends StatefulWidget {
  const PawLogo({super.key});

  @override
  State<PawLogo> createState() => _PawLogoState();
}

class _PawLogoState extends State<PawLogo> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 150,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.pets, size: 100, color: Colors.deepOrange);
              },
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.deepOrange),
            ),
          ],
        ),
      ),
    );
  }
}