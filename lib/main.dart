import 'package:flutter/material.dart';

void main() {
  runApp(const RameApp());
}

class RameApp extends StatelessWidget {
  const RameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Color(0xFFFAF7FF),
        body: Center(
          child: Text(
            'Ramé ✦',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF7C3AED),
            ),
          ),
        ),
      ),
    );
  }
}