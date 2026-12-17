import 'package:flutter/material.dart';

class ComparisonScreen extends StatelessWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final careers = [
      {
        "role": "Flutter Developer",
        "time": "6 Months",
        "salary": "₹6-12 LPA"
      },
      {
        "role": "AI Engineer",
        "time": "12 Months",
        "salary": "₹15-40 LPA"
      },
      {
        "role": "Frontend Developer",
        "time": "4-6 Months",
        "salary": "₹5-10 LPA"
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Career Comparison")),
      body: ListView.builder(
        itemCount: careers.length,
        itemBuilder: (context, index) {
          final c = careers[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(c["role"]!),
              subtitle: Text(
                "Time: ${c["time"]}\nSalary: ${c["salary"]}",
              ),
            ),
          );
        },
      ),
    );
  }
}