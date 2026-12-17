import '../models/question_model.dart';

List<QuestionModel> questions = [
  QuestionModel(
    question: "How comfortable are you with Dart?",
    options: [
      "Beginner",
      "Intermediate",
      "Advanced",
      "Expert",
    ],
    answer: 3,
  ),
  QuestionModel(
    question: "Have you built a Flutter project?",
    options: [
      "No",
      "1 Project",
      "2-3 Projects",
      "More than 5",
    ],
    answer: 3,
  ),
  QuestionModel(
    question: "How well do you know Git & GitHub?",
    options: [
      "Never Used",
      "Basic",
      "Good",
      "Excellent",
    ],
    answer: 3,
  ),
  QuestionModel(
    question: "Have you used Firebase?",
    options: [
      "Never",
      "Authentication Only",
      "Firestore + Auth",
      "Advanced Firebase",
    ],
    answer: 3,
  ),
  QuestionModel(
    question: "Rate your problem-solving skills.",
    options: [
      "Beginner",
      "Average",
      "Good",
      "Excellent",
    ],
    answer: 3,
  ),
];