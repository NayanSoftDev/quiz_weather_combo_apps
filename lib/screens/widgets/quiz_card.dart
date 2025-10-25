import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/quiz_model.dart';
import '../../services/providers/quiz_provider.dart';

class QuizCard extends StatelessWidget {
  final VoidCallback onTap;
  final QuizResult? latestResult;

  const QuizCard({
    super.key,
    required this.onTap,
    this.latestResult,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(
                    Icons.quiz_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                  if (latestResult != null) _buildLatestScoreBadge(latestResult!),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Play Quiz',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Test your knowledge with fun multiple-choice questions',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              _buildQuizStats(context),
              const SizedBox(height: 8),
              _buildStartButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLatestScoreBadge(QuizResult result) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            result.percentage >= 70 ? Icons.celebration_rounded :
            result.percentage >= 50 ? Icons.emoji_events_rounded : Icons.autorenew_rounded,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            '${result.score}/${result.totalQuestions}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizStats(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);

    return FutureBuilder<void>(
      future: _loadQuizStats(quizProvider),
      builder: (context, snapshot) {
        final totalQuizzes = quizProvider.quizHistory.length;
        final averageScore = totalQuizzes > 0
            ? quizProvider.quizHistory.map((r) => r.percentage).reduce((a, b) => a + b) / totalQuizzes
            : 0;

        return Row(
          children: [
            _buildStatItem(
              icon: Icons.quiz_rounded,
              value: totalQuizzes.toString(),
              label: 'Attempts',
            ),
            const SizedBox(width: 16),
            _buildStatItem(
              icon: Icons.leaderboard_rounded,
              value: '${averageScore.toStringAsFixed(0)}%',
              label: 'Average',
            ),
            const SizedBox(width: 16),
            _buildStatItem(
              icon: Icons.emoji_events_rounded,
              value: quizProvider.quizHistory.where((r) => r.percentage >= 70).length.toString(),
              label: 'Wins',
            ),
          ],
        );
      },
    );
  }

  Future<void> _loadQuizStats(QuizProvider quizProvider) async {
    // Ensure quiz history is loaded
    if (quizProvider.quizHistory.isEmpty) {
      // This will trigger the provider to load history
      await Future.delayed(Duration.zero);
    }
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.white.withOpacity(0.8),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF667EEA),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Start Quiz',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}