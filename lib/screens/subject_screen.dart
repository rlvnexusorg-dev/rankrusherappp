import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rank_rusher/models.dart';
import 'package:rank_rusher/services/firebase_service.dart';

class SubjectScreen extends StatelessWidget {
  final String subjectId;

  const SubjectScreen({super.key, required this.subjectId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chapters'),
      ),
      body: FutureBuilder<Subject?>(
        future: FirebaseService.getSubject(subjectId),
        builder: (context, subjectSnapshot) {
          if (subjectSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (subjectSnapshot.hasError || !subjectSnapshot.hasData) {
            return const Center(child: Text('Subject not found.'));
          }

          final subject = subjectSnapshot.data!;

          return StreamBuilder<List<Chapter>>(
            stream: FirebaseService.getChapters(subjectId),
            builder: (context, chapterSnapshot) {
              if (chapterSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (chapterSnapshot.hasError) {
                return Center(child: Text('Error: ${chapterSnapshot.error}'));
              }

              final chapters = chapterSnapshot.data ?? [];

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Hero(
                      tag: 'subject_image_${subject.id}',
                      child: Image.network(
                        subject.thumbnail,
                        fit: BoxFit.cover,
                        height: 200,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subject.name,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subject.description,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final chapter = chapters[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: ListTile(
                            title: Text(chapter.name),
                            subtitle: Text(chapter.description),
                            onTap: () => context.go('/subjects/$subjectId/chapters/${chapter.id}'),
                          ),
                        );
                      },
                      childCount: chapters.length,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
