import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class QuizDetailScreen extends StatelessWidget {
  final String quizId;

  const QuizDetailScreen({super.key, required this.quizId});

  @override
  Widget build(BuildContext context) {
    // Dummy data for subjects, chapters, and questions
    final Map<String, dynamic> quizData = {
      'cls12sci': {
        'title': 'Class 12 Science',
        'subjects': [
          {
            'name': 'Physics',
            'chapters': [
              {'name': 'Electric Charges and Fields', 'questions': 10},
              {'name': 'Electrostatic Potential and Capacitance', 'questions': 12},
            ],
          },
          {
            'name': 'Chemistry',
            'chapters': [
              {'name': 'The Solid State', 'questions': 8},
              {'name': 'Solutions', 'questions': 15},
            ],
          },
          {
            'name': 'Maths',
            'chapters': [
              {'name': 'Relations and Functions', 'questions': 10},
              {'name': 'Inverse Trigonometric Functions', 'questions': 7},
            ],
          },
        ],
      },
      'biharbrd': {
        'title': 'Bihar Board तैयारी',
        'subjects': [
          {
            'name': 'Physics',
            'chapters': [
              {'name': 'Light - Reflection and Refraction', 'questions': 15},
              {'name': 'Human Eye and Colourful World', 'questions': 10},
            ],
          },
          {
            'name': 'Biology',
            'chapters': [
              {'name': 'Life Processes', 'questions': 20},
              {'name': 'Control and Coordination', 'questions': 15},
            ],
          },
        ],
      },
    };

    final quiz = quizData[quizId];
    final subjects = quiz?['subjects'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(quiz?['title'] ?? 'Quiz Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final subject = subjects[index];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ExpansionTile(
              title: Text(
                subject['name'],
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              children: (subject['chapters'] as List<dynamic>).map<Widget>((chapter) {
                return ListTile(
                  title: Text(chapter['name']),
                  subtitle: Text('${chapter['questions']} questions'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    context.go('/quiz'); // Navigate to the quiz screen
                  },
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
