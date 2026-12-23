/// Modello della spesa (tabella `expenses`).
class Expense {
  final String id;
  final String userId;
  final String categoryId;
  final double amount;
  final DateTime date;
  final String? description;

  Expense({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.description,
  });

  factory Expense.fromMap(Map<String, dynamic> m) => Expense(
    id: m['id'] as String,
    userId: m['user_id'] as String,
    categoryId: m['category_id'] as String,
    amount: (m['amount'] as num).toDouble(),
    date: DateTime.parse(m['date'] as String).toLocal(),
    description: m['description'] as String?,
  );

  /// Mappa usata per insert/update. L'id è generato da Supabase.
  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'category_id': categoryId,
    'amount': amount,
    'date': date.toUtc().toIso8601String(),
    'description': description,
  };

  Expense copyWith({
    String? categoryId,
    double? amount,
    DateTime? date,
    String? description,
  }) => Expense(
    id: id,
    userId: userId,
    categoryId: categoryId ?? this.categoryId,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    description: description ?? this.description,
  );
}
