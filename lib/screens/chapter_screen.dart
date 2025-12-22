import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rank_rusher/models.dart';
import 'package:rank_rusher/services/firebase_service.dart';

class ChapterScreen extends StatelessWidget {
  final String subjectId;
  final String chapterId;

  const ChapterScreen({super.key, required this.subjectId, required this.chapterId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quizzes'),
      ),
      body: FutureBuilder<Chapter?>(
        future: FirebaseService.getChapter(subjectId, chapterId),
        builder: (context, chapterSnapshot) {
          if (chapterSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (chapterSnapshot.hasError || !chapterSnapshot.hasData) {
            return const Center(child: Text('Chapter not found.'));
          }

          final chapter = chapterSnapshot.data!;

          return StreamBuilder<List<Quiz>>(
            stream: FirebaseService.getQuizzes(subjectId, chapterId),
            builder: (context, quizSnapshot) {
              if (quizSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (quizSnapshot.hasError) {
                return Center(child: Text('Error: ${quizSnapshot.error}'));
              }

              final quizzes = quizSnapshot.data ?? [];

              return ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chapter.name,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          chapter.description,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  ...quizzes.map((quiz) {
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(quiz.title),
                        subtitle: Text('${quiz.numberOfQuestions} questions'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => context.go('/subjects/$subjectId/chapters/$chapterId/quizzes/${quiz.id}'),
                      ),
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
