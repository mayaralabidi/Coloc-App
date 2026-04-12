import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final String assignedToId;
  final DateTime dueDate;
  final String category;
  final String colocId;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.assignedToId,
    required this.dueDate,
    this.category = 'Ménage',
    this.colocId = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'assignedToId': assignedToId,
      'dueDate': Timestamp.fromDate(dueDate),
      'category': category,
      'colocId': colocId,
    };
  }

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      isCompleted: data['isCompleted'] ?? false,
      assignedToId: data['assignedToId'] ?? '',
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      category: data['category'] ?? 'Ménage',
      colocId: data['colocId'] ?? '',
    );
  }
}
