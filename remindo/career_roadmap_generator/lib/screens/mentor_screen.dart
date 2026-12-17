import 'package:flutter/material.dart';

class MentorScreen extends StatelessWidget {
  const MentorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Career Mentor"),
      ),
      body: const Center(
        child: Text(
          "AI Mentor Screen",
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}