import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rank_rusher/models.dart';

class ManageQuizzesScreen extends StatefulWidget {
  const ManageQuizzesScreen({super.key});

  @override
  State<ManageQuizzesScreen> createState() => _ManageQuizzesScreenState();
}

class _ManageQuizzesScreenState extends State<ManageQuizzesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? _selectedSubjectId;
  String? _selectedChapterId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Quizzes'),
      ),
      body: Column(
        children: [
          StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('subjects').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const CircularProgressIndicator();
              }
              final subjects = snapshot.data!.docs;
              return DropdownButtonFormField<String>(
                initialValue: _selectedSubjectId,
                hint: const Text('Select a Subject'),
                onChanged: (value) {
                  setState(() {
                    _selectedSubjectId = value;
                    _selectedChapterId = null;
                  });
                },
                items: subjects.map((subject) {
                  return DropdownMenuItem<String>(
                    value: subject.id,
                    child: Text(subject['name']),
                  );
                }).toList(),
              );
            },
          ),
          if (_selectedSubjectId != null)
            StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('subjects')
                  .doc(_selectedSubjectId)
                  .collection('chapters')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }
                final chapters = snapshot.data!.docs;
                return DropdownButtonFormField<String>(
                  initialValue: _selectedChapterId,
                  hint: const Text('Select a Chapter'),
                  onChanged: (value) {
                    setState(() {
                      _selectedChapterId = value;
                    });
                  },
                  items: chapters.map((chapter) {
                    return DropdownMenuItem<String>(
                      value: chapter.id,
                      child: Text(chapter['name']),
                    );
                  }).toList(),
                );
              },
            ),
          Expanded(
            child: _selectedChapterId == null
                ? const Center(child: Text('Please select a chapter'))
                : StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('subjects')
                        .doc(_selectedSubjectId)
                        .collection('chapters')
                        .doc(_selectedChapterId)
                        .collection('quizzes')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                            child: Text('Error loading quizzes'));
                      }
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }

                      final quizzes = snapshot.data!.docs
                          .map((doc) => Quiz.fromFirestore(doc))
                          .toList();

                      return ListView.builder(
                        itemCount: quizzes.length,
                        itemBuilder: (context, index) {
                          final quiz = quizzes[index];
                          return ListTile(
                            title: Text(quiz.title),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteQuiz(quiz.id),
                            ),
                            onTap: () => _editQuiz(quiz),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _selectedChapterId == null ? null : _addQuiz,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _addQuiz() {
    _showQuizDialog();
  }

  void _editQuiz(Quiz quiz) {
    _showQuizDialog(quiz: quiz);
  }

  void _deleteQuiz(String quizId) {
    _firestore
        .collection('subjects')
        .doc(_selectedSubjectId)
        .collection('chapters')
        .doc(_selectedChapterId)
        .collection('quizzes')
        .doc(quizId)
        .delete();
  }

  void _showQuizDialog({Quiz? quiz}) {
    final titleController = TextEditingController(text: quiz?.title);
    final numberOfQuestionsController =
        TextEditingController(text: quiz?.numberOfQuestions.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(quiz == null ? 'Add Quiz' : 'Edit Quiz'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: numberOfQuestionsController,
                decoration: const InputDecoration(labelText: 'Number of Questions'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text;
                final numberOfQuestions =
                    int.tryParse(numberOfQuestionsController.text) ?? 0;

                if (title.isNotEmpty) {
                  if (quiz == null) {
                    _firestore
                        .collection('subjects')
                        .doc(_selectedSubjectId)
                        .collection('chapters')
                        .doc(_selectedChapterId)
                        .collection('quizzes')
                        .add({
                      'title': title,
                      'numberOfQuestions': numberOfQuestions,
                    });
                  } else {
                    _firestore
                        .collection('subjects')
                        .doc(_selectedSubjectId)
                        .collection('chapters')
                        .doc(_selectedChapterId)
                        .collection('quizzes')
                        .doc(quiz.id)
                        .update({
                      'title': title,
                      'numberOfQuestions': numberOfQuestions,
                    });
                  }
                  Navigator.of(context).pop();
                }
              },
              child: Text(quiz == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }
}
