class ExpenseModel {
  final String id;
  final String title;
  final double amount;
  final String paidById;
  final List<String> splitWithIds;
  final DateTime date;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.paidById,
    required this.splitWithIds,
    required this.date,
  });
}
