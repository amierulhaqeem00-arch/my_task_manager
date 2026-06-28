import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _taskCollection {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('tasks');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getTasks() {
    return _taskCollection
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> addTask({
    required String title,
    required String description,
  }) async {
    await _taskCollection.add({
      'title': title.trim(),
      'description': description.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTask({
    required String taskId,
    required String title,
    required String description,
  }) async {
    await _taskCollection.doc(taskId).update({
      'title': title.trim(),
      'description': description.trim(),
    });
  }

  Future<void> deleteTask(String taskId) async {
    await _taskCollection.doc(taskId).delete();
  }
}