import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/fieldforce_logo.png',
              width: 140,
              height: 140,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 20),

            const Text(
              'FieldForce',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'FIELD SERVICE MANAGEMENT',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.5,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 30),

            const CircularProgressIndicator(),
          ],
        ),
      )

    );
  }
}