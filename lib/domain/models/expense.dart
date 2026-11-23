class Expense {
  const Expense({
    this.id,
    required this.date,
    required this.amount,
    required this.category,
    this.note,
    required this.createdAt,
  });

  final int? id;

  /// Tanggal kalender lokal (tanpa jam).
  final DateTime date;
  final int amount;
  final String category;
  final String? note;
  final DateTime createdAt;
}
