import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rank_rusher/screens/admin/admin_home_screen.dart';
import 'package:rank_rusher/screens/admin/admin_login_screen.dart';
import 'package:rank_rusher/screens/admin/manage_chapters_screen.dart';
import 'package:rank_rusher/screens/admin/manage_quizzes_screen.dart';
import 'package:rank_rusher/screens/admin/manage_subjects_screen.dart';
import 'package:rank_rusher/screens/chapter_screen.dart';
import 'package:rank_rusher/screens/doubt_solver_screen.dart';
import 'package:rank_rusher/screens/history_screen.dart';
import 'package:rank_rusher/screens/home_screen.dart';
import 'package:rank_rusher/screens/profile_screen.dart';
import 'package:rank_rusher/screens/quiz_screen.dart';
import 'package:rank_rusher/screens/result_screen.dart';
import 'package:rank_rusher/screens/splash_screen.dart';
import 'package:rank_rusher/screens/subject_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/doubt-solver',
      builder: (context, state) => const DoubtSolverScreen(),
    ),
    GoRoute(
        path: '/subjects/:subjectId',
        builder: (context, state) {
          final subjectId = state.pathParameters['subjectId']!;
          return SubjectScreen(subjectId: subjectId);
        }),
    GoRoute(
        path: '/subjects/:subjectId/chapters/:chapterId',
        builder: (context, state) {
          final subjectId = state.pathParameters['subjectId']!;
          final chapterId = state.pathParameters['chapterId']!;
          return ChapterScreen(subjectId: subjectId, chapterId: chapterId);
        }),
    GoRoute(
        path: '/subjects/:subjectId/chapters/:chapterId/quizzes/:quizId',
        builder: (context, state) {
          final subjectId = state.pathParameters['subjectId']!;
          final chapterId = state.pathParameters['chapterId']!;
          final quizId = state.pathParameters['quizId']!;
          return QuizScreen(
            subjectId: subjectId,
            chapterId: chapterId,
            quizId: quizId,
          );
        }),
    GoRoute(
        path: '/result/:subjectId/:chapterId/:quizId',
        builder: (context, state) {
          final subjectId = state.pathParameters['subjectId']!;
          final chapterId = state.pathParameters['chapterId']!;
          final quizId = state.pathParameters['quizId']!;
          final score = int.parse(state.uri.queryParameters['score'] ?? '0');
          final totalQuestions =
              int.parse(state.uri.queryParameters['totalQuestions'] ?? '0');
          return ResultScreen(
            subjectId: subjectId,
            chapterId: chapterId,
            quizId: quizId,
            score: score,
            totalQuestions: totalQuestions,
          );
        }),
    GoRoute(
      path: '/admin',
      redirect: (_, __) => '/admin/login',
    ),
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/admin/home',
      builder: (context, state) => const AdminHomeScreen(),
    ),
    GoRoute(
      path: '/admin/manage_subjects',
      builder: (context, state) => const ManageSubjectsScreen(),
    ),
    GoRoute(
      path: '/admin/manage_chapters',
      builder: (context, state) => const ManageChaptersScreen(),
    ),
    GoRoute(
      path: '/admin/manage_quizzes',
      builder: (context, state) => const ManageQuizzesScreen(),
    ),
  ],
);
