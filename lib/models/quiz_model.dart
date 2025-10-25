
import 'package:flutter/material.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correctAnswerIndex'],
    );
  }
}

class QuizResult {
  final int score;
  final int totalQuestions;
  final DateTime timestamp;
  final double percentage;

  QuizResult({
    required this.score,
    required this.totalQuestions,
    required this.timestamp,
  }) : percentage = (score / totalQuestions) * 100;

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'totalQuestions': totalQuestions,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'percentage': percentage,
    };
  }

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      score: json['score'],
      totalQuestions: json['totalQuestions'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
    );
  }

  String get performanceText {
    if (percentage >= 90) return 'Excellent! 🎉';
    if (percentage >= 70) return 'Great Job! 👍';
    if (percentage >= 50) return 'Good Effort! 😊';
    return 'Keep Practicing! 💪';
  }

  Color get performanceColor {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 70) return Colors.blue;
    if (percentage >= 50) return Colors.orange;
    return Colors.red;
  }
}