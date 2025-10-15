import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const BikiaApp());
}

class BikiaApp extends StatelessWidget {
  const BikiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bikia App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Roboto',
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}