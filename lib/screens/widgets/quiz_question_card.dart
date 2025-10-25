import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class QuizQuestionCard extends StatelessWidget {
  final String question;
  final List<String> options;
  final int? selectedAnswer;
  final int correctAnswerIndex;
  final bool showResults;
  final Function(int) onAnswerSelected;

  const QuizQuestionCard({
    super.key,
    required this.question,
    required this.options,
    required this.selectedAnswer,
    required this.correctAnswerIndex,
    required this.showResults,
    required this.onAnswerSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            ...options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final isSelected = selectedAnswer == index;
              final isCorrect = index == correctAnswerIndex;

              Color getBorderColor() {
                if (!showResults) {
                  return isSelected ? Colors.blue : Colors.grey[300]!;
                }
                if (isCorrect) return Colors.green;
                if (isSelected && !isCorrect) return Colors.red;
                return Colors.grey[300]!;
              }

              Color getBackgroundColor() {
                if (!showResults) {
                  return isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent;
                }
                if (isCorrect) return Colors.green.withOpacity(0.1);
                if (isSelected && !isCorrect) return Colors.red.withOpacity(0.1);
                return Colors.transparent;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: getBackgroundColor(),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => onAnswerSelected(index),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: getBorderColor(),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          // Option indicator
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? getBorderColor() : Colors.transparent,
                              border: Border.all(
                                color: getBorderColor(),
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? Icon(
                              showResults
                                  ? (isCorrect ? Icons.check_rounded : Icons.close_rounded)
                                  : Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                                : showResults && isCorrect
                                ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.green,
                            )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                color: getTextColor(context, isSelected, showResults, isCorrect),
                              ),
                            ),
                          ),
                          if (showResults) ...[
                            const SizedBox(width: 8),
                            Icon(
                              isCorrect
                                  ? Icons.check_circle_rounded
                                  : (isSelected ? Icons.cancel_rounded : null),
                              color: isCorrect ? Colors.green : Colors.red,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Color getTextColor(BuildContext context, bool isSelected, bool showResults, bool isCorrect) {
    if (!showResults) {
      return isSelected ? Colors.blue : Colors.black87;
    }
    if (isCorrect) return Colors.green;
    if (isSelected && !isCorrect) return Colors.red;
    return Colors.black87;
  }
}
