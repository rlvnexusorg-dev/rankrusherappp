import 'package:cloud_firestore/cloud_firestore.dart';

/// ================= SUBJECT =================
class Subject {
  final String id;
  final String name;
  final String description;
  final String thumbnail;

  Subject({
    required this.id,
    required this.name,
    required this.description,
    required this.thumbnail,
  });

  factory Subject.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Subject(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      thumbnail: data['thumbnail'] ?? '',
    );
  }
}

/// ================= CHAPTER =================
class Chapter {
  final String id;
  final String name;
  final String description;
  final String subjectId;

  Chapter({
    required this.id,
    required this.name,
    required this.description,
    required this.subjectId,
  });

  factory Chapter.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Chapter(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      subjectId: data['subjectId'] ?? '',
    );
  }
}

/// ================= QUIZ =================
class Quiz {
  final String id;
  final String title;
  final int numberOfQuestions;

  Quiz({
    required this.id,
    required this.title,
    required this.numberOfQuestions,
  });

  factory Quiz.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Quiz(
      id: doc.id,
      title: data['title'] ?? '',
      numberOfQuestions: data['numberOfQuestions'] ?? 0,
    );
  }
}

/// ================= QUESTION =================
class Question {
  final String id;
  final String question;
  final List<String> options;
  final String answer;

  Question({
    required this.id,
    required this.question,
    required this.options,
    required this.answer,
  });

  factory Question.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Question(
      id: doc.id,
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      answer: data['answer'] ?? '',
    );
  }
}

/// ================= BANNER (🔥 NEW) =================
/// Firestore collection: banners
/// Fields:
///  - imageUrl (String)
///  - title (optional)
///  - actionRoute (optional)
///  - isActive (bool, optional)
class BannerModel {
  final String id;
  final String imageUrl;
  final String? title;
  final String? actionRoute;
  final bool isActive;

  BannerModel({
    required this.id,
    required this.imageUrl,
    this.title,
    this.actionRoute,
    this.isActive = true,
  });

  factory BannerModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BannerModel(
      id: doc.id,
      imageUrl: data['imageUrl'] ?? '',
      title: data['title'],
      actionRoute: data['actionRoute'],
      isActive: data['isActive'] ?? true,
    );
  }
}
