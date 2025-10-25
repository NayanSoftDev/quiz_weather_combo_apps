// import 'dart:convert';
// import 'package:flutter/services.dart';
// import '../../models/quiz_model.dart';
//
//
// class QuizService {
//   Future<List<QuizQuestion>> loadQuizQuestions() async {
//     // Simulate loading from local JSON
//     await Future.delayed(const Duration(milliseconds: 500));
//
//     // Static questions data
//     return [
//       QuizQuestion(
//         question: "What is the capital of France?",
//         options: ["London", "Paris", "Berlin"],
//         correctAnswerIndex: 1,
//       ),
//       QuizQuestion(
//         question: "Which planet is known as the Red Planet?",
//         options: ["Venus", "Mars", "Jupiter"],
//         correctAnswerIndex: 1,
//       ),
//       QuizQuestion(
//         question: "What is 2 + 2?",
//         options: ["3", "4", "5"],
//         correctAnswerIndex: 1,
//       ),
//       QuizQuestion(
//         question: "Which language is used for Flutter development?",
//         options: ["Java", "Dart", "Swift"],
//         correctAnswerIndex: 1,
//       ),
//       QuizQuestion(
//         question: "What is the largest mammal?",
//         options: ["Elephant", "Blue Whale", "Giraffe"],
//         correctAnswerIndex: 1,
//       ),
//     ];
//   }
// }


import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/quiz_model.dart';

class QuizService {
  Future<List<QuizQuestion>> loadQuizQuestions() async {
    final String jsonString = await rootBundle.loadString('assets/questions.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    return jsonList.map((item) => QuizQuestion.fromJson(item)).toList();
  }
}