
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 50,
              // TODO: Add user profile image
              child: Icon(Icons.person, size: 50),
            ),
            const SizedBox(height: 16.0),
            const Text(
              'User Name', // TODO: Replace with actual user name
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'user.email@example.com', // TODO: Replace with actual user email
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const Divider(height: 32.0),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Test History'),
              onTap: () {
                // TODO: Navigate to test history screen
              },
            ),
            ListTile(
              leading: const Icon(Icons.leaderboard),
              title: const Text('Leaderboard'),
              onTap: () {
                // TODO: Navigate to leaderboard screen
              },
            ),
            ListTile(
              leading: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
              title: const Text('Toggle Theme'),
              onTap: () {
                themeProvider.toggleTheme();
              },
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                // TODO: Implement logout
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
