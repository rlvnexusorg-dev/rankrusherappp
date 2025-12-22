import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rank_rusher/models.dart';

class ManageChaptersScreen extends StatefulWidget {
  const ManageChaptersScreen({super.key});

  @override
  State<ManageChaptersScreen> createState() => _ManageChaptersScreenState();
}

class _ManageChaptersScreenState extends State<ManageChaptersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? _selectedSubjectId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Chapters'),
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
          Expanded(
            child: _selectedSubjectId == null
                ? const Center(child: Text('Please select a subject'))
                : StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('subjects')
                        .doc(_selectedSubjectId)
                        .collection('chapters')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                            child: Text('Error loading chapters'));
                      }
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }

                      final chapters = snapshot.data!.docs
                          .map((doc) => Chapter.fromFirestore(doc))
                          .toList();

                      return ListView.builder(
                        itemCount: chapters.length,
                        itemBuilder: (context, index) {
                          final chapter = chapters[index];
                          return ListTile(
                            title: Text(chapter.name),
                            subtitle: Text(chapter.description),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () =>
                                  _deleteChapter(chapter.id),
                            ),
                            onTap: () => _editChapter(chapter),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _selectedSubjectId == null ? null : _addChapter,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _addChapter() {
    _showChapterDialog();
  }

  void _editChapter(Chapter chapter) {
    _showChapterDialog(chapter: chapter);
  }

  void _deleteChapter(String chapterId) {
    _firestore
        .collection('subjects')
        .doc(_selectedSubjectId)
        .collection('chapters')
        .doc(chapterId)
        .delete();
  }

  void _showChapterDialog({Chapter? chapter}) {
    final nameController = TextEditingController(text: chapter?.name);
    final descriptionController =
        TextEditingController(text: chapter?.description);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(chapter == null ? 'Add Chapter' : 'Edit Chapter'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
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
                final name = nameController.text;
                final description = descriptionController.text;

                if (name.isNotEmpty && description.isNotEmpty) {
                  if (chapter == null) {
                    _firestore
                        .collection('subjects')
                        .doc(_selectedSubjectId)
                        .collection('chapters')
                        .add({
                      'name': name,
                      'description': description,
                      'subjectId': _selectedSubjectId,
                    });
                  } else {
                    _firestore
                        .collection('subjects')
                        .doc(_selectedSubjectId)
                        .collection('chapters')
                        .doc(chapter.id)
                        .update({
                      'name': name,
                      'description': description,
                    });
                  }
                  Navigator.of(context).pop();
                }
              },
              child: Text(chapter == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }
}
