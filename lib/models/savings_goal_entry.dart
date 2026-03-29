class SavingsGoalEntry {
  SavingsGoalEntry({
    required this.id,
    required this.titleBn,
    required this.targetBdt,
    required this.savedBdt,
    this.note,
  });

  final String id;
  final String titleBn;
  final double targetBdt;
  final double savedBdt;
  final String? note;

  double get progress => targetBdt <= 0 ? 0 : (savedBdt / targetBdt).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleBn': titleBn,
        'targetBdt': targetBdt,
        'savedBdt': savedBdt,
        if (note != null && note!.isNotEmpty) 'note': note,
      };

  factory SavingsGoalEntry.fromJson(Map<String, dynamic> j) {
    return SavingsGoalEntry(
      id: j['id'] as String? ?? '',
      titleBn: j['titleBn'] as String? ?? '',
      targetBdt: (j['targetBdt'] as num?)?.toDouble() ?? 0,
      savedBdt: (j['savedBdt'] as num?)?.toDouble() ?? 0,
      note: j['note'] as String?,
    );
  }
}
