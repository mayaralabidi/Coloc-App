import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseModel {
  final String id;
  final String title;
  final double amount;
  final String paidById;
  final List<String> splitWithIds;
  final DateTime date;
  final String category;
  final String colocId;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.paidById,
    required this.splitWithIds,
    required this.date,
    this.category = 'Courses',
    this.colocId = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'paidById': paidById,
      'splitWithIds': splitWithIds,
      'date': Timestamp.fromDate(date),
      'category': category,
      'colocId': colocId,
    };
  }

  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ExpenseModel(
      id: doc.id,
      title: data['title'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      paidById: data['paidById'] ?? '',
      splitWithIds: List<String>.from(data['splitWithIds'] ?? []),
      date: (data['date'] as Timestamp).toDate(),
      category: data['category'] ?? 'Courses',
      colocId: data['colocId'] ?? '',
    );
  }
}
