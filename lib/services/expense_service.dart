import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense_model.dart';

class ExpenseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Stream of expenses for a colocation ─────────────────────────────────
  Stream<List<ExpenseModel>> getExpensesStream(String colocId) {
    return _db
        .collection('expenses')
        .where('colocId', isEqualTo: colocId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => ExpenseModel.fromFirestore(doc)).toList());
  }

  // ── Create a new expense ────────────────────────────────────────────────
  Future<void> createExpense(ExpenseModel expense) async {
    await _db.collection('expenses').doc().set(expense.toMap());
  }

  // ── Fetch expenses (legacy/one-time) ───────────────────────────────────
  Future<List<ExpenseModel>> fetchExpenses(String colocId) async {
    final query = await _db
        .collection('expenses')
        .where('colocId', isEqualTo: colocId)
        .orderBy('date', descending: true)
        .get();
    
    return query.docs.map((doc) => ExpenseModel.fromFirestore(doc)).toList();
  }
}
