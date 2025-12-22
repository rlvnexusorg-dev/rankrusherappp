# Rank Rusher App Blueprint

## Overview

Rank Rusher is a mobile application designed to help students prepare for their exams. The app provides a platform for students to take quizzes, track their progress, and get their doubts cleared by an AI-powered assistant.

## Features

- **User Authentication:** Students can create an account or log in to access the app's features.
- **Splash Screen:** A beautiful splash screen with a Lottie animation is displayed when the app is launched.
- **Subject Selection:** Students can choose from a variety of subjects to practice from a dynamic grid layout.
- **Chapter-wise Quizzes:** Each subject is divided into chapters, and students can take quizzes for each chapter.
- **Quiz Interface:** The app provides a user-friendly interface for taking quizzes, with multiple-choice questions and a timer.
- **Result Analysis:** After completing a quiz, students can view their score and the total number of questions.
- **AI Doubt Solver:** A dedicated `FloatingActionButton` provides quick access for students to ask their doubts to an AI-powered assistant and get instant answers.
- **Navigation:** A bottom navigation bar provides easy access to the Home, History (previously Tests), and Profile screens.

## Design

- **Theme:** The app uses a modern and clean design with a consistent color scheme and typography, based on Material 3. The primary color is a deep purple.
- **Layout:** The app has a user-friendly layout with intuitive navigation. The home screen features a grid of subject cards for easy browsing and a gradient background.
- **Components:** The app uses a variety of UI components, including cards with elevation and rounded corners, buttons, text fields, and icons, to create a visually appealing and interactive experience.
- **Animations:** The app uses Lottie animations to enhance the user experience, starting with a custom animation on the splash screen.

## Implementation

- **Framework:** The app is built using the Flutter framework and the Dart programming language.
- **Routing:** The app uses the `go_router` package for navigation and routing, supporting nested routes and path parameters.
- **State Management:** The app uses `StatefulWidget` for local screen state and `StreamBuilder` to reactively display data from Firebase.

### Data Modeling & Services (Refactored)

- **Consolidated Models:** To ensure type safety and resolve loading issues, all data models (`Subject`, `Chapter`, `Question`) have been consolidated into a single `lib/models.dart` file. Each model includes a `fromFirestore` factory constructor to parse Firestore documents.
- **Typed Firebase Service:** The `lib/services/firebase_service.dart` has been refactored to use these models. It now returns strongly-typed streams and futures (e.g., `Stream<List<Subject>>`, `Future<List<Question>>`) instead of raw `QuerySnapshot` objects.
- **Reactive UI:** The UI screens (`HomeScreen`, `ChapterScreen`, `QuizScreen`) have been updated to consume the typed data from the `FirebaseService`, making the code cleaner, more robust, and less prone to runtime errors.

- **AI Integration:** The AI Doubt Solver is powered by a placeholder and is ready for integration with a powerful AI model like Google's Gemini.
