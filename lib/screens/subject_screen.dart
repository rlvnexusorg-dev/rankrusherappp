
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SubjectScreen extends StatelessWidget {
  const SubjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy data for subjects
    final List<Map<String, dynamic>> subjects = [
      {
        'name': 'Physics',
        'description': 'Mechanics, Thermodynamics, Electromagnetism, etc.',
        'icon': Icons.science_outlined,
      },
      {
        'name': 'Chemistry',
        'description': 'Organic, Inorganic, Physical, Analytical, etc.',
        'icon': Icons.science,
      },
      {
        'name': 'Biology',
        'description': 'Zoology, Botany, Genetics, Ecology, etc.',
        'icon': Icons.biotech,
      },
      {
        'name': 'Maths',
        'description': 'Algebra, Geometry, Trigonometry, Calculus, etc.',
        'icon': Icons.calculate,
      },
      {
        'name': 'History',
        'description': 'Ancient, Medieval, Modern, World History, etc.',
        'icon': Icons.history_edu,
      },
      {
        'name': 'Geography',
        'description': 'Physical, Human, Environmental, World Geography, etc.',
        'icon': Icons.map,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final subject = subjects[index];
          return Card(
            elevation: 2.0,
            margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16.0),
              leading: Icon(subject['icon'], size: 40.0, color: Theme.of(context).colorScheme.primary),
              title: Text(
                subject['name'],
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              subtitle: Text(subject['description']),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => context.go('/chapters'), // Navigate to chapters for the selected subject
            ),
          );
        },
      ),
    );
  }
}
