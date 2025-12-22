import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rank_rusher/models.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ================= AUTH =================

  static Future<bool> isLoggedIn() async {
    return _auth.currentUser != null;
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // ================= SUBJECT =================

  static Stream<List<Subject>> getSubjects() {
    return _firestore
        .collection('subjects')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Subject.fromFirestore(doc)).toList(),
        );
  }

  static Future<Subject?> getSubject(String subjectId) async {
    final doc = await _firestore.collection('subjects').doc(subjectId).get();
    return doc.exists ? Subject.fromFirestore(doc) : null;
  }

  // ================= CHAPTER =================

  static Stream<List<Chapter>> getChapters(String subjectId) {
    return _firestore
        .collection('chapters')
        .where('subjectId', isEqualTo: subjectId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Chapter.fromFirestore(doc)).toList(),
        );
  }

  static Future<Chapter?> getChapter(
      String subjectId, String chapterId) async {
    final doc =
        await _firestore.collection('chapters').doc(chapterId).get();
    return doc.exists ? Chapter.fromFirestore(doc) : null;
  }

  // ================= QUIZ =================

  static Stream<List<Quiz>> getQuizzes(
      String subjectId, String chapterId) {
    return _firestore
        .collection('quizzes')
        .where('chapterId', isEqualTo: chapterId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Quiz.fromFirestore(doc)).toList(),
        );
  }

  static Future<List<Question>> getQuestions(String quizId) async {
    final snapshot = await _firestore
        .collection('quizzes')
        .doc(quizId)
        .collection('questions')
        .get();

    return snapshot.docs
        .map((doc) => Question.fromFirestore(doc))
        .toList();
  }

  // ================= 🔥 BANNERS (NEW) =================
  // Firestore collection: banners
  // Field required: imageUrl (String)
  // Optional: isActive (bool)

  static Stream<List<String>> getBannerImages() {
    return _firestore
        .collection('banners')
        .where('isActive', isEqualTo: true) // optional but recommended
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => doc['imageUrl'] as String)
              .toList(),
        );
  }
}
