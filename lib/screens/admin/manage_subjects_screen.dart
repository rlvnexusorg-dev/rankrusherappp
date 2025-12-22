import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rank_rusher/models.dart';

class ManageSubjectsScreen extends StatefulWidget {
  const ManageSubjectsScreen({super.key});

  @override
  State<ManageSubjectsScreen> createState() => _ManageSubjectsScreenState();
}

class _ManageSubjectsScreenState extends State<ManageSubjectsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Subjects'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('subjects').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading subjects'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final subjects = snapshot.data!.docs
              .map((doc) => Subject.fromFirestore(doc))
              .toList();

          return ListView.builder(
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              final subject = subjects[index];
              return ListTile(
                title: Text(subject.name),
                subtitle: Text(subject.description),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteSubject(subject.id),
                ),
                onTap: () => _editSubject(subject),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addSubject,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _addSubject() {
    _showSubjectDialog();
  }

  void _editSubject(Subject subject) {
    _showSubjectDialog(subject: subject);
  }

  void _deleteSubject(String subjectId) {
    _firestore.collection('subjects').doc(subjectId).delete();
  }

  void _showSubjectDialog({Subject? subject}) {
    final _nameController = TextEditingController(text: subject?.name);
    final _descriptionController =
        TextEditingController(text: subject?.description);
    final _thumbnailController =
        TextEditingController(text: subject?.thumbnail);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(subject == null ? 'Add Subject' : 'Edit Subject'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextField(
                controller: _thumbnailController,
                decoration: const InputDecoration(labelText: 'Thumbnail URL'),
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
                final name = _nameController.text;
                final description = _descriptionController.text;
                final thumbnail = _thumbnailController.text;

                if (name.isNotEmpty &&
                    description.isNotEmpty &&
                    thumbnail.isNotEmpty) {
                  if (subject == null) {
                    _firestore.collection('subjects').add({
                      'name': name,
                      'description': description,
                      'thumbnail': thumbnail,
                    });
                  } else {
                    _firestore.collection('subjects').doc(subject.id).update({
                      'name': name,
                      'description': description,
                      'thumbnail': thumbnail,
                    });
                  }
                  Navigator.of(context).pop();
                }
              },
              child: Text(subject == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }
}
