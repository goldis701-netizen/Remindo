import 'package:flutter/material.dart';
import '../services/salary_service.dart';

class SalaryScreen extends StatefulWidget {
  const SalaryScreen({super.key});

  @override
  State<SalaryScreen> createState() => _SalaryScreenState();
}

class _SalaryScreenState extends State<SalaryScreen> {
  String role = "Flutter Developer";
  int exp = 0;
  String result = "";

  void calculate() {
    setState(() {
      result = SalaryService.predictSalary(role, exp);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Salary Predictor")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButton<String>(
              value: role,
              items: const [
                DropdownMenuItem(
                  value: "Flutter Developer",
                  child: Text("Flutter Developer"),
                ),
                DropdownMenuItem(
                  value: "AI Engineer",
                  child: Text("AI Engineer"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  role = value!;
                });
              },
            ),
            Slider(
              value: exp.toDouble(),
              min: 0,
              max: 10,
              divisions: 10,
              label: "$exp years",
              onChanged: (value) {
                setState(() {
                  exp = value.toInt();
                });
              },
            ),
            ElevatedButton(
              onPressed: calculate,
              child: const Text("Predict Salary"),
            ),
            const SizedBox(height: 20),
            Text(
              result,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),
    );
  }
}