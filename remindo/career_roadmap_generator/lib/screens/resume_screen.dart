import 'package:flutter/material.dart';

class ResumeScreen extends StatefulWidget {
  const ResumeScreen({super.key});

  @override
  State<ResumeScreen> createState() => _ResumeScreenState();
}

class _ResumeScreenState extends State<ResumeScreen> {
  bool education = false;
  bool projects = false;
  bool skills = false;
  bool github = false;
  bool linkedin = false;
  bool internship = false;

  int get score {
    int total = 0;
    if (education) total += 15;
    if (projects) total += 25;
    if (skills) total += 20;
    if (github) total += 15;
    if (linkedin) total += 10;
    if (internship) total += 15;
    return total;
  }

  String get feedback {
    if (score >= 90) return "Excellent Resume";
    if (score >= 75) return "Very Good Resume";
    if (score >= 60) return "Good Resume";
    return "Needs Improvement";
  }

  Widget buildCheck(String title, bool value, Function(bool?) onChanged) {
    return CheckboxListTile(
      title: Text(title),
      value: value,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Resume Analyzer"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildCheck("Education Added", education,
                (v) => setState(() => education = v!)),
            buildCheck("Projects Added", projects,
                (v) => setState(() => projects = v!)),
            buildCheck("Skills Added", skills,
                (v) => setState(() => skills = v!)),
            buildCheck("GitHub Link", github,
                (v) => setState(() => github = v!)),
            buildCheck("LinkedIn Profile", linkedin,
                (v) => setState(() => linkedin = v!)),
            buildCheck("Internship Experience", internship,
                (v) => setState(() => internship = v!)),

            const SizedBox(height: 20),

            LinearProgressIndicator(
              value: score / 100,
              minHeight: 12,
            ),

            const SizedBox(height: 15),

            Text(
              "Resume Score : $score / 100",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              feedback,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 25),

            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: const [
                    Text(
                      "Suggestions",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.check_circle),
                      title: Text("Add 3-5 Projects"),
                    ),
                    ListTile(
                      leading: Icon(Icons.check_circle),
                      title: Text("Include GitHub Repository"),
                    ),
                    ListTile(
                      leading: Icon(Icons.check_circle),
                      title: Text("Add Technical Skills"),
                    ),
                    ListTile(
                      leading: Icon(Icons.check_circle),
                      title: Text("Mention Internship"),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}