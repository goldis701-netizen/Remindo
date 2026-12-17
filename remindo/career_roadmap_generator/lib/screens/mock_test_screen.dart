import 'package:flutter/material.dart';

class MockQuestion {
  final String question;
  final List<String> options;
  final int correctAnswer;

  const MockQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
  });
}

class MockTestScreen extends StatefulWidget {
  const MockTestScreen({super.key});

  @override
  State<MockTestScreen> createState() => _MockTestScreenState();
}

class _MockTestScreenState extends State<MockTestScreen> {
  int currentQuestion = 0;

  final List<int?> selectedAnswers = List<int?>.filled(10, null);

  final List<MockQuestion> questions = const [
    MockQuestion(
      question: "What is Flutter?",
      options: [
        "A database",
        "A UI framework",
        "An operating system",
        "A programming language",
      ],
      correctAnswer: 1,
    ),

    MockQuestion(
      question: "Which language is used by Flutter?",
      options: [
        "Java",
        "Python",
        "Dart",
        "C++",
      ],
      correctAnswer: 2,
    ),

    MockQuestion(
      question: "Which widget is used for a screen with changing data?",
      options: [
        "StatelessWidget",
        "StatefulWidget",
        "Container",
        "Text",
      ],
      correctAnswer: 1,
    ),

    MockQuestion(
      question: "Which command gets Flutter packages?",
      options: [
        "flutter install",
        "flutter packages",
        "flutter pub get",
        "flutter download",
      ],
      correctAnswer: 2,
    ),

    MockQuestion(
      question: "Which widget provides a basic visual structure?",
      options: [
        "Scaffold",
        "Column",
        "Text",
        "Icon",
      ],
      correctAnswer: 0,
    ),

    MockQuestion(
      question: "Which widget arranges children vertically?",
      options: [
        "Row",
        "Stack",
        "Column",
        "GridView",
      ],
      correctAnswer: 2,
    ),

    MockQuestion(
      question: "What is used for navigation between screens?",
      options: [
        "Navigator",
        "Builder",
        "Container",
        "Theme",
      ],
      correctAnswer: 0,
    ),

    MockQuestion(
      question: "Which keyword creates an immutable widget?",
      options: [
        "final",
        "const",
        "static",
        "fixed",
      ],
      correctAnswer: 1,
    ),

    MockQuestion(
      question: "Which service can be used for Flutter backend features?",
      options: [
        "Firebase",
        "Photoshop",
        "Excel",
        "Figma",
      ],
      correctAnswer: 0,
    ),

    MockQuestion(
      question: "Which widget allows scrolling through a list?",
      options: [
        "Text",
        "ListView",
        "Icon",
        "Center",
      ],
      correctAnswer: 1,
    ),
  ];

  void selectAnswer(int answer) {
    setState(() {
      selectedAnswers[currentQuestion] = answer;
    });
  }

  void nextQuestion() {
    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion++;
      });
    }
  }

  void previousQuestion() {
    if (currentQuestion > 0) {
      setState(() {
        currentQuestion--;
      });
    }
  }

  int calculateScore() {
    int score = 0;

    for (int i = 0; i < questions.length; i++) {
      if (selectedAnswers[i] == questions[i].correctAnswer) {
        score++;
      }
    }

    return score;
  }

  void submitTest() {
    final unanswered =
        selectedAnswers.where((answer) => answer == null).length;

    if (unanswered > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Please answer all questions. $unanswered remaining.",
          ),
        ),
      );
      return;
    }

    final score = calculateScore();

    showResult(score);
  }

  void showResult(int score) {
    final percentage = score * 10;

    String message;

    if (percentage >= 90) {
      message = "Excellent! You are interview ready 🚀";
    } else if (percentage >= 70) {
      message = "Very good! Keep practicing 💪";
    } else if (percentage >= 50) {
      message = "Good start. Improve your technical skills 📚";
    } else {
      message = "Keep learning and practice more 🌱";
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Mock Test Result",
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.indigo,
                child: Text(
                  "$percentage%",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "$score / ${questions.length} Correct",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                message,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Close"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                setState(() {
                  currentQuestion = 0;

                  for (int i = 0; i < selectedAnswers.length; i++) {
                    selectedAnswers[i] = null;
                  }
                });
              },
              child: const Text("Retake Test"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[currentQuestion];
    final selected = selectedAnswers[currentQuestion];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text("Mock Interview"),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF4F46E5),
                    Color(0xFF7C3AED),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Technical Mock Test 🎯",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    "Test your knowledge before your real interview.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Question Counter
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Question ${currentQuestion + 1} / ${questions.length}",
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  "${(currentQuestion + 1) * 10}%",
                  style: const TextStyle(
                    color: Colors.indigo,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            LinearProgressIndicator(
              value: (currentQuestion + 1) / questions.length,
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
              color: Colors.indigo,
            ),

            const SizedBox(height: 25),

            // Question
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Text(
                  question.question,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Options
            ...List.generate(
              question.options.length,
              (index) {
                final isSelected = selected == index;

                return GestureDetector(
                  onTap: () {
                    selectAnswer(index);
                  },

                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),

                    margin: const EdgeInsets.only(bottom: 12),

                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.indigo.withValues(alpha: 0.1)
                          : Colors.white,

                      borderRadius: BorderRadius.circular(16),

                      border: Border.all(
                        color: isSelected
                            ? Colors.indigo
                            : Colors.grey.shade300,

                        width: isSelected ? 2 : 1,
                      ),
                    ),

                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 17,

                          backgroundColor: isSelected
                              ? Colors.indigo
                              : Colors.grey.shade200,

                          child: Text(
                            String.fromCharCode(65 + index),

                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.black87,

                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: Text(
                            question.options[index],
                            style: const TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),

                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: Colors.indigo,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            // Navigation
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: currentQuestion == 0
                        ? null
                        : previousQuestion,

                    icon: const Icon(Icons.arrow_back),

                    label: const Text("Previous"),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        currentQuestion == questions.length - 1
                            ? submitTest
                            : nextQuestion,

                    icon: Icon(
                      currentQuestion ==
                              questions.length - 1
                          ? Icons.check
                          : Icons.arrow_forward,
                    ),

                    label: Text(
                      currentQuestion ==
                              questions.length - 1
                          ? "Submit"
                          : "Next",
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Test Information
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    const Text(
                      "Test Information",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    infoRow(
                      Icons.help_outline,
                      "Questions",
                      "10",
                    ),

                    infoRow(
                      Icons.timer,
                      "Difficulty",
                      "Intermediate",
                    ),

                    infoRow(
                      Icons.star,
                      "Passing Score",
                      "60%",
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.indigo,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(title),
          ),

          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}