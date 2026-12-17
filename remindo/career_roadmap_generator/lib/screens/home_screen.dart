import 'package:flutter/material.dart';

import 'career_selection_screen.dart';
import 'quiz_screen.dart';
import 'progress_screen.dart';
import 'resume_screen.dart';
import 'mentor_screen.dart';
import 'salary_screen.dart';
import 'comparison_screen.dart';
import 'job_readiness_screen.dart';
import 'mock_test_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Roadmap AI'),
        centerTitle: true,
      ),

      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,

        children: [
          _card(
            context,
            'Career Goal',
            Icons.flag,
            Colors.indigo,
            const CareerSelectionScreen(),
          ),

          _card(
            context,
            'Mock Test',
            Icons.assignment,
            Colors.deepPurple,
            const MockTestScreen(),
          ),

          _card(
            context,
            'Skill Quiz',
            Icons.quiz,
            Colors.orange,
            const QuizScreen(),
          ),

          _card(
            context,
            'Progress',
            Icons.bar_chart,
            Colors.green,
            const ProgressScreen(),
          ),

          _card(
            context,
            'Resume',
            Icons.description,
            Colors.blue,
            const ResumeScreen(),
          ),

          _card(
            context,
            'AI Mentor',
            Icons.smart_toy,
            Colors.purple,
            const MentorScreen(),
          ),

          _card(
            context,
            'Salary',
            Icons.currency_rupee,
            Colors.teal,
            const SalaryScreen(),
          ),

          _card(
            context,
            'Compare',
            Icons.compare_arrows,
            Colors.deepOrange,
            const ComparisonScreen(),
          ),

          _card(
            context,
            'Job Readiness',
            Icons.workspace_premium,
            Colors.red,
            const JobReadinessScreen(),
          ),
        ],
      ),
    );
  }

  Widget _card(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Widget screen,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 5,

      child: InkWell(
        borderRadius: BorderRadius.circular(20),

        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => screen,
            ),
          );
        },

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Icon(
              Icons.arrow_forward,
              color: color,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}