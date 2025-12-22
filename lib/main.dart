import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'scaffold_with_bottom_nav_bar.dart';
import 'screens/chapter_screen.dart';
import 'screens/doubt_solver_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quiz_detail_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/result_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/subject_screen.dart';
import 'screens/history_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const RankRusherApp(),
    ),
  );
}

/* ================= THEME PROVIDER ================= */

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

/* ================= ROOT APP ================= */

class RankRusherApp extends StatelessWidget {
  const RankRusherApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primarySeedColor = Colors.deepPurple;

    final textTheme = TextTheme(
      displayLarge:
          GoogleFonts.oswald(fontSize: 48, fontWeight: FontWeight.bold),
      titleLarge: GoogleFonts.roboto(fontSize: 22),
      bodyMedium: GoogleFonts.openSans(fontSize: 14),
    );

    final lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: primarySeedColor),
      textTheme: textTheme,
    );

    final darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySeedColor,
        brightness: Brightness.dark,
      ),
      textTheme: textTheme,
    );

    return Consumer<ThemeProvider>(
      builder: (_, theme, __) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Rank Rusher',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: theme.themeMode,
          routerConfig: _router,
        );
      },
    );
  }
}

/* ================= GO ROUTER ================= */

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
     GoRoute(
      path: '/',
      builder: (_, __) => const SplashScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) {
        return ScaffoldWithBottomNavBar(navigationShell: shell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, __) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/history',
              builder: (_, __) => const HistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    /// Auth / other routes
    GoRoute(
      path: '/login',
      builder: (_, __) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (_, __) => const SignupScreen(),
    ),
    GoRoute(
        path: '/quiz/:quizId',
        builder: (context, state) {
          final quizId = state.pathParameters['quizId']!;
          return QuizDetailScreen(quizId: quizId);
        }),
    GoRoute(
      path: '/subjects/:subjectId',
      builder: (context, state) {
        final subjectId = state.pathParameters['subjectId']!;
        return ChapterScreen(subjectId: subjectId);
      },
    ),
    GoRoute(
      path: '/quiz/:subjectId/:chapterId',
      builder: (context, state) {
        final subjectId = state.pathParameters['subjectId']!;
        final chapterId = state.pathParameters['chapterId']!;
        return QuizScreen(subjectId: subjectId, chapterId: chapterId);
      },
    ),
    GoRoute(
      path: '/result',
      builder: (context, state) {
        final Map<String, int> results = state.extra as Map<String, int>;
        return ResultScreen(
          score: results['score']!,
          totalQuestions: results['totalQuestions']!,
        );
      },
    ),
    GoRoute(
      path: '/doubt-solver',
      builder: (_, __) => const DoubtSolverScreen(),
    ),
    GoRoute(
      path: '/subjects',
      builder: (_, __) => const SubjectScreen(),
    ),
  ],
);
