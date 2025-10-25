import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/providers/quiz_provider.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().loadQuestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<QuizProvider>(
        builder: (context, quizProvider, child) {
          if (quizProvider.isLoading) {
            return _buildLoadingScreen();
          }

          if (quizProvider.questions.isEmpty) {
            return _buildErrorScreen();
          }

          if (quizProvider.isQuizCompleted || quizProvider.lastResult != null) {
            return _buildResultsScreen(quizProvider);
          }

          return _buildQuizScreen(quizProvider);
        },
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text(
            'Loading Questions...',
            style: TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 64, color: Colors.red),
          const SizedBox(height: 20),
          const Text(
            'Failed to load questions',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => context.read<QuizProvider>().loadQuestions(),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizScreen(QuizProvider quizProvider) {
    final question = quizProvider.questions[quizProvider.currentQuestionIndex];
    final currentAnswer = quizProvider.currentUserAnswer;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress Bar
          LinearProgressIndicator(
            value: (quizProvider.currentQuestionIndex + 1) / quizProvider.questions.length,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
          const SizedBox(height: 20),

          // Question Counter
          Text(
            'Question ${quizProvider.currentQuestionIndex + 1} of ${quizProvider.questions.length}',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 10),

          // Question Text
          Text(
            question.question,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),

          // Options
          Expanded(
            child: ListView.builder(
              itemCount: question.options.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  color: currentAnswer == index ? Colors.blue.withOpacity(0.1) : null,
                  child: ListTile(
                    title: Text(
                      question.options[index],
                      style: TextStyle(
                        fontWeight: currentAnswer == index ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    leading: Radio<int>(
                      value: index,
                      groupValue: currentAnswer,
                      onChanged: (value) {
                        quizProvider.answerQuestion(value!);
                      },
                    ),
                    onTap: () {
                      quizProvider.answerQuestion(index);
                    },
                  ),
                );
              },
            ),
          ),

          // Navigation Buttons
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: quizProvider.currentQuestionIndex > 0
                    ? () => quizProvider.previousQuestion()
                    : null,
                child: const Text('Previous'),
              ),

              // Current Score Display
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Score: ${quizProvider.score}/${quizProvider.questions.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),

              ElevatedButton(
                onPressed: currentAnswer != null
                    ? () {
                  if (quizProvider.currentQuestionIndex < quizProvider.questions.length - 1) {
                    quizProvider.nextQuestion();
                  } else {
                    // Last question - complete the quiz
                    quizProvider.completeQuiz();
                  }
                }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  quizProvider.currentQuestionIndex < quizProvider.questions.length - 1
                      ? 'Next'
                      : 'Finish Quiz',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultsScreen(QuizProvider quizProvider) {
    final score = quizProvider.score;
    final totalQuestions = quizProvider.questions.length;
    final percentage = (score / totalQuestions) * 100;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Result Icon
            Icon(
              percentage >= 60 ? Icons.celebration : Icons.sentiment_dissatisfied,
              size: 80,
              color: percentage >= 60 ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 20),

            // Title
            const Text(
              'Quiz Completed!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Score Display
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue),
              ),
              child: Column(
                children: [
                  Text(
                    'Your Final Score',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$score/$totalQuestions',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 24,
                      color: percentage >= 60 ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),


            Text(
              _getPerformanceMessage(percentage),
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    quizProvider.resetQuiz();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Play Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.home),
                  label: const Text('Home'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getPerformanceMessage(double percentage) {
    if (percentage >= 90) return 'Excellent! You are a quiz master! 🎉';
    if (percentage >= 80) return 'Great job! You know your stuff! 👍';
    if (percentage >= 70) return 'Good work! Keep it up! 😊';
    if (percentage >= 60) return 'Not bad! You passed! ✅';
    if (percentage >= 50) return 'You can do better! Try again! 💪';
    return 'Keep practicing! You will improve! 📚';
  }
}