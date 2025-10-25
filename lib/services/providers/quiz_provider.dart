import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/quiz_model.dart';
import '../service/quiz_service.dart';

class QuizProvider with ChangeNotifier {
  final QuizService _quizService = QuizService();

  List<QuizQuestion> _questions = [];
  int _currentQuestionIndex = 0;
  List<int?> _userAnswers = [];
  bool _isLoading = false;
  QuizResult? _lastResult;
  List<QuizResult> _quizHistory = [];

  List<QuizQuestion> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  int? get currentUserAnswer => _userAnswers.isNotEmpty && _currentQuestionIndex < _userAnswers.length
      ? _userAnswers[_currentQuestionIndex]
      : null;
  bool get isLoading => _isLoading;
  QuizResult? get lastResult => _lastResult;
  List<QuizResult> get quizHistory => _quizHistory;
  bool get isQuizCompleted => _currentQuestionIndex >= _questions.length;

  int get score {
    int correctAnswers = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_userAnswers[i] == _questions[i].correctAnswerIndex) {
        correctAnswers++;
      }
    }
    return correctAnswers;
  }

  int get totalQuestions => _questions.length;
  double get progress => totalQuestions > 0 ? (currentQuestionIndex + 1) / totalQuestions : 0;

  QuizProvider() {
    _loadQuizHistory();
  }

  Future<void> _loadQuizHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList('quiz_history') ?? [];
      _quizHistory = historyJson.map((json) => QuizResult.fromJson(jsonDecode(json))).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading quiz history: $e');
    }
  }

  Future<void> _saveQuizHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = _quizHistory.map((result) => jsonEncode(result.toJson())).toList();
      await prefs.setStringList('quiz_history', historyJson);
    } catch (e) {
      debugPrint('Error saving quiz history: $e');
    }
  }

  Future<void> loadQuestions() async {
    _isLoading = true;
    notifyListeners();

    try {
      _questions = await _quizService.loadQuizQuestions();
      _userAnswers = List.filled(_questions.length, null);
      _currentQuestionIndex = 0;
      _lastResult = null;
    } catch (e) {
      throw Exception('Failed to load questions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void answerQuestion(int answerIndex) {
    if (_currentQuestionIndex < _questions.length) {
      _userAnswers[_currentQuestionIndex] = answerIndex;
      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < _questions.length) {
      _currentQuestionIndex = index;
      notifyListeners();
    }
  }

  void completeQuiz() {
    _lastResult = QuizResult(
      score: score,
      totalQuestions: _questions.length,
      timestamp: DateTime.now(),
    );

    // Add to history
    _quizHistory.insert(0, _lastResult!);
    _saveQuizHistory();

    notifyListeners();
  }

  void resetQuiz() {
    _currentQuestionIndex = 0;
    _userAnswers = List.filled(_questions.length, null);
    _lastResult = null;
    notifyListeners();
  }

  void clearHistory() {
    _quizHistory.clear();
    _saveQuizHistory();
    notifyListeners();
  }

  bool isAnswerCorrect(int questionIndex) {
    return _userAnswers[questionIndex] == _questions[questionIndex].correctAnswerIndex;
  }

  String getCorrectAnswer(int questionIndex) {
    return _questions[questionIndex].options[_questions[questionIndex].correctAnswerIndex];
  }
}