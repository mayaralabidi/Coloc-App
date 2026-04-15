import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _taskCollection(String colocId) {
    return _db.collection('colocations').doc(colocId).collection('tasks');
  }

  Stream<List<TaskModel>> getTasksStream(String colocId) {
    return _taskCollection(colocId)
        .orderBy('dueDate')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => TaskModel.fromFirestore(doc)).toList(),
        );
  }

  Future<List<TaskModel>> fetchTasks(String colocId) async {
    final query = await _taskCollection(colocId).orderBy('dueDate').get();
    return query.docs.map((doc) => TaskModel.fromFirestore(doc)).toList();
  }

  Future<void> createTask(TaskModel task) async {
    await _taskCollection(task.colocId).doc(task.id).set(task.toMap());
  }

  Future<void> updateTask(TaskModel task) async {
    await _taskCollection(task.colocId).doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String colocId, String taskId) async {
    await _taskCollection(colocId).doc(taskId).delete();
  }
}
