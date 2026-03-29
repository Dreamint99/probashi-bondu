/// প্রবাসে ধার দেওয়া / নেওয়া হিসাব।
class LoanLedgerEntry {
  LoanLedgerEntry({
    required this.id,
    required this.personName,
    required this.iAmLender,
    required this.principalBdt,
    required this.repaidBdt,
    this.note,
    required this.startedAt,
  });

  final String id;
  final String personName;

  /// true: আমি ধার দিয়েছি (অন্যের পাওনা) · false: আমি ধার নিয়েছি (আমার দেনা)
  final bool iAmLender;
  final double principalBdt;
  final double repaidBdt;
  final String? note;
  final DateTime startedAt;

  double get remainingBdt {
    final r = principalBdt - repaidBdt;
    return r < 0 ? 0 : r;
  }

  bool get isSettled => remainingBdt <= 0.001;

  Map<String, dynamic> toJson() => {
        'id': id,
        'personName': personName,
        'iAmLender': iAmLender,
        'principalBdt': principalBdt,
        'repaidBdt': repaidBdt,
        if (note != null && note!.isNotEmpty) 'note': note,
        'startedAt': startedAt.toIso8601String(),
      };

  factory LoanLedgerEntry.fromJson(Map<String, dynamic> j) {
    return LoanLedgerEntry(
      id: j['id'] as String? ?? '',
      personName: j['personName'] as String? ?? '',
      iAmLender: j['iAmLender'] as bool? ?? true,
      principalBdt: (j['principalBdt'] as num?)?.toDouble() ?? 0,
      repaidBdt: (j['repaidBdt'] as num?)?.toDouble() ?? 0,
      note: j['note'] as String?,
      startedAt: DateTime.tryParse(j['startedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
