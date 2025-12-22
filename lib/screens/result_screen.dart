import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ResultScreen extends StatelessWidget {
  final String subjectId;
  final String chapterId;
  final String quizId;
  final int score;
  final int totalQuestions;

  const ResultScreen({
    super.key,
    required this.subjectId,
    required this.chapterId,
    required this.quizId,
    required this.score,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Result'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('You scored $score out of $totalQuestions', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.go('/home'), // Navigate back to home
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
