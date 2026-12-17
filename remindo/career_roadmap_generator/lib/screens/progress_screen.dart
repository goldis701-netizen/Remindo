import 'package:flutter/material.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {

  final List<Map<String, dynamic>> skills = [
    {"title": "Learn Dart", "done": false},
    {"title": "Flutter Widgets", "done": false},
    {"title": "State Management", "done": false},
    {"title": "Firebase", "done": false},
    {"title": "REST APIs", "done": false},
    {"title": "Build Portfolio Project", "done": false},
  ];

  double get progress {
    int completed = skills.where((e) => e["done"] == true).length;
    return completed / skills.length;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Tracker"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            const SizedBox(height: 10),

            Text(
              "Overall Progress",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            LinearProgressIndicator(
              value: progress,
              minHeight: 12,
            ),

            const SizedBox(height: 10),

            Text(
              "${(progress * 100).toInt()}% Completed",
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 25),

            Expanded(
              child: ListView.builder(
                itemCount: skills.length,

                itemBuilder: (context, index) {

                  return CheckboxListTile(

                    title: Text(skills[index]["title"]),

                    value: skills[index]["done"],

                    onChanged: (value) {

                      setState(() {

                        skills[index]["done"] = value!;

                      });

                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}