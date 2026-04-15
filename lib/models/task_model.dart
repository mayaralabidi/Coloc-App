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
  final String createdByName;
  final DateTime createdAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.assignedToId,
    required this.dueDate,
    this.category = 'Ménage',
    this.colocId = '',
    this.createdByName = 'Inconnu',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'assignedToId': assignedToId,
      'dueDate': Timestamp.fromDate(dueDate),
      'category': category,
      'colocId': colocId,
      'createdByName': createdByName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    String? assignedToId,
    DateTime? dueDate,
    String? category,
    String? colocId,
    String? createdByName,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      assignedToId: assignedToId ?? this.assignedToId,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      colocId: colocId ?? this.colocId,
      createdByName: createdByName ?? this.createdByName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      return TaskModel(
        id: doc.id,
        title: 'Erreur',
        description: '',
        assignedToId: '',
        dueDate: DateTime.now(),
      );
    }
    return TaskModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      isCompleted: data['isCompleted'] ?? false,
      assignedToId: data['assignedToId'] ?? '',
      dueDate: data['dueDate'] is Timestamp
          ? (data['dueDate'] as Timestamp).toDate()
          : DateTime.now(),
      category: data['category'] ?? 'Ménage',
      colocId: data['colocId'] ?? '',
      createdByName: data['createdByName'] ?? 'Inconnu',
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}
