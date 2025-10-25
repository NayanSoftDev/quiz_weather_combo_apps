import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../models/quiz_model.dart' show QuizResult;

class QuizScoreCard extends StatelessWidget {
  final QuizResult result;
  final VoidCallback onPlayAgain;
  final VoidCallback onGoHome;

  const QuizScoreCard({
    super.key,
    required this.result,
    required this.onPlayAgain,
    required this.onGoHome,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Result Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: result.performanceColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                result.percentage >= 90
                    ? Icons.celebration_rounded
                    : result.percentage >= 70
                    ? Icons.emoji_events_rounded
                    : result.percentage >= 50
                    ? Icons.thumb_up_rounded
                    : Icons.autorenew_rounded,
                size: 40,
                color: result.performanceColor,
              ),
            ),
            const SizedBox(height: 20),

            // Performance Text
            Text(
              result.performanceText,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: result.performanceColor,
              ),
            ),
            const SizedBox(height: 8),

            // Score
            Text(
              '${result.score}/${result.totalQuestions}',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(
              'Correct Answers',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),

            // Percentage Bar
            Container(
              width: double.infinity,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOut,
                    width: (MediaQuery.of(context).size.width - 80) * (result.percentage / 100),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          result.performanceColor,
                          result.performanceColor.withOpacity(0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${result.percentage.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onPlayAgain,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: result.performanceColor),
                    ),
                    child: Text(
                      'Play Again',
                      style: TextStyle(
                        color: result.performanceColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onGoHome,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: result.performanceColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}