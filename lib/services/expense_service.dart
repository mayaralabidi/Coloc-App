import '../models/expense_model.dart';

class ExpenseService {
  Future<List<ExpenseModel>> fetchExpenses() async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      ExpenseModel(
        id: "e1",
        title: "Courses de la semaine",
        amount: 85.50,
        paidById: "u1",
        splitWithIds: ["u1", "u2", "u3", "u4"],
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      ExpenseModel(
        id: "e2",
        title: "Facture Internet",
        amount: 29.99,
        paidById: "u2",
        splitWithIds: ["u1", "u2", "u3", "u4"],
        date: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }
}
