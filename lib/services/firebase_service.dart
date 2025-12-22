import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rank_rusher/models.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Stream<List<Subject>> getSubjects() {
    return _firestore
        .collection('subjects')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Subject.fromFirestore(doc)).toList());
  }

  static Stream<List<Chapter>> getChapters(String subjectId) {
    return _firestore
        .collection('chapters')
        .where('subjectId', isEqualTo: subjectId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Chapter.fromFirestore(doc)).toList());
  }

  static Future<List<Question>> getQuestions(String chapterId) async {
    final snapshot = await _firestore
        .collection('chapters')
        .doc(chapterId)
        .collection('questions')
        .get();
    return snapshot.docs.map((doc) => Question.fromFirestore(doc)).toList();
  }
}
