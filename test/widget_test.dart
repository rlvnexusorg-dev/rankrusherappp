import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:rank_rusher/main.dart';
import 'mock.dart'; // Import the mock setup

void main() {
  // Setup mock Firebase Core before any tests run.
  setupFirebaseAuthMocks();

  setUpAll(() async {
    // Initialize Firebase for testing.
    await Firebase.initializeApp();
  });

  testWidgets('App builds without crashing and navigates to Login Screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const RankRusherApp(),
      ),
    );

    // The first pump triggers the FutureBuilder in SplashScreen
    // but the future is not yet complete.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for all timers and animations to complete, like the splash screen timer.
    // This will allow the navigation to the next screen to happen.
    await tester.pumpAndSettle();

    // After pumpAndSettle, the navigation should be complete.
    // Verify that the LoginScreen is now visible.
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
