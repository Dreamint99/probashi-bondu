import 'package:cloud_firestore/cloud_firestore.dart';

class AiChatSession {
  const AiChatSession({
    required this.id,
    required this.dayKey,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String dayKey;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;

  static AiChatSession fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return AiChatSession(
      id: d.id,
      dayKey: m['dayKey'] as String? ?? '',
      title: m['title'] as String? ?? 'চ্যাট',
      createdAt: _ts(m['createdAt']) ?? DateTime.now(),
      updatedAt: _ts(m['updatedAt']) ?? DateTime.now(),
    );
  }

  static DateTime? _ts(dynamic v) {
    if (v is Timestamp) return v.toDate();
    return null;
  }

  Map<String, dynamic> toWriteMap() {
    return {
      'dayKey': dayKey,
      'title': title,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
