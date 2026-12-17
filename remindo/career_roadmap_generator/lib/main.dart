import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const CareerRoadmapApp());
}

class CareerRoadmapApp extends StatelessWidget {
  const CareerRoadmapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Career Roadmap AI',

      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),

      home: const HomeScreen(),
    );
  }
}