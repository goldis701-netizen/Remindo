import 'package:flutter/material.dart';

class JobReadinessScreen extends StatelessWidget {
  final int quizScore;
  final int resumeScore;
  final int progress;

  const JobReadinessScreen({
    super.key,
    this.quizScore = 80,
    this.resumeScore = 75,
    this.progress = 60,
  });

  int get overallScore {
    return ((quizScore + resumeScore + progress) / 3).round();
  }

  String get status {
    if (overallScore >= 85) {
      return "Job Ready 🚀";
    } else if (overallScore >= 70) {
      return "Almost Ready 💼";
    } else if (overallScore >= 50) {
      return "Keep Learning 📚";
    } else {
      return "Beginner 🌱";
    }
  }

  Color get scoreColor {
    if (overallScore >= 85) return Colors.green;
    if (overallScore >= 70) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Job Readiness")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 70,
                backgroundColor: scoreColor,
                child: Text(
                  "$overallScore%",
                  style: const TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                status,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.quiz),
                  title: const Text("Quiz Score"),
                  trailing: Text("$quizScore%"),
                ),
              ),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.description),
                  title: const Text("Resume Score"),
                  trailing: Text("$resumeScore%"),
                ),
              ),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.bar_chart),
                  title: const Text("Learning Progress"),
                  trailing: Text("$progress%"),
                ),
              ),

              const SizedBox(height: 20),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Suggestions",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 10),

              const ListTile(
                leading: Icon(Icons.check_circle_outline),
                title: Text("Complete your roadmap"),
              ),

              const ListTile(
                leading: Icon(Icons.check_circle_outline),
                title: Text("Build 3-5 Flutter Projects"),
              ),

              const ListTile(
                leading: Icon(Icons.check_circle_outline),
                title: Text("Improve Resume Score above 90"),
              ),

              const ListTile(
                leading: Icon(Icons.check_circle_outline),
                title: Text("Practice Interview Questions"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
