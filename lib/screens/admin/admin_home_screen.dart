import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildManagementCard(
            context,
            title: 'Manage Subjects',
            icon: Icons.subject,
            onTap: () => context.go('/admin/manage_subjects'),
          ),
          _buildManagementCard(
            context,
            title: 'Manage Chapters',
            icon: Icons.book,
            onTap: () => context.go('/admin/manage_chapters'),
          ),
          _buildManagementCard(
            context,
            title: 'Manage Quizzes',
            icon: Icons.quiz,
            onTap: () => context.go('/admin/manage_quizzes'),
          ),
        ],
      ),
    );
  }

  Widget _buildManagementCard(BuildContext context,
      {required String title, required IconData icon, required VoidCallback onTap}) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        onTap: onTap,
      ),
    );
  }
}
