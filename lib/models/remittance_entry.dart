class RemittanceEntry {
  RemittanceEntry({
    required this.id,
    required this.amountBdt,
    required this.sentAt,
    this.note,
    this.exchangeNote,
  });

  final String id;
  final double amountBdt;
  final DateTime sentAt;
  final String? note;
  final String? exchangeNote;

  Map<String, dynamic> toJson() => {
        'id': id,
        'amountBdt': amountBdt,
        'sentAt': sentAt.toIso8601String(),
        'note': note,
        'exchangeNote': exchangeNote,
      };

  static RemittanceEntry fromJson(Map<String, dynamic> j) {
    return RemittanceEntry(
      id: j['id'] as String? ?? '',
      amountBdt: (j['amountBdt'] as num?)?.toDouble() ?? 0,
      sentAt: DateTime.tryParse(j['sentAt'] as String? ?? '') ?? DateTime.now(),
      note: j['note'] as String?,
      exchangeNote: j['exchangeNote'] as String?,
    );
  }
}
