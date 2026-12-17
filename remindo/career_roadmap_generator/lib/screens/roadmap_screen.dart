import 'package:flutter/material.dart';

class RoadmapScreen extends StatelessWidget {
  final String career;

  const RoadmapScreen({
    super.key,
    required this.career,
  });

  List<String> getRoadmap() {
    switch (career) {
      case "Flutter Developer":
        return [
          "Learn Dart",
          "Learn Flutter Widgets",
          "State Management",
          "Firebase",
          "REST APIs",
          "Build Projects",
          "Publish App"
        ];

      case "Frontend Developer":
        return [
          "HTML",
          "CSS",
          "JavaScript",
          "React",
          "Projects",
          "Deployment"
        ];

      case "AI Engineer":
        return [
          "Python",
          "Data Structures",
          "Machine Learning",
          "Deep Learning",
          "Projects",
          "Deployment"
        ];

      default:
        return [
          "Start Learning Fundamentals"
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final roadmap = getRoadmap();

    return Scaffold(
      appBar: AppBar(
        title: Text(career),
      ),
      body: ListView.builder(
        itemCount: roadmap.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: CircleAvatar(
                child: Text("${index + 1}"),
              ),
              title: Text(roadmap[index]),
            ),
          );
        },
      ),
    );
  }
}