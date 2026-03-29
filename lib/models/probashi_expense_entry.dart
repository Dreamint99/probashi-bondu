class ProbashiExpenseEntry {
  ProbashiExpenseEntry({
    required this.id,
    required this.amount,
    required this.categoryBn,
    required this.date,
    this.note,
  });

  final String id;
  final double amount;
  final String categoryBn;
  final DateTime date;
  final String? note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'categoryBn': categoryBn,
        'date': date.toIso8601String(),
        if (note != null && note!.isNotEmpty) 'note': note,
      };

  factory ProbashiExpenseEntry.fromJson(Map<String, dynamic> j) {
    return ProbashiExpenseEntry(
      id: j['id'] as String? ?? '',
      amount: (j['amount'] as num?)?.toDouble() ?? 0,
      categoryBn: j['categoryBn'] as String? ?? 'অন্যান্য',
      date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
      note: j['note'] as String?,
    );
  }
}
