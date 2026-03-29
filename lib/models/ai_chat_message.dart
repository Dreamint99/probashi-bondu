import 'package:cloud_firestore/cloud_firestore.dart';

enum AiMessageRole { user, model }

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.imageUrl,
    this.imageMime,
    required this.createdAt,
    this.localOnly = false,
  });

  final String id;
  final AiMessageRole role;
  final String text;
  final String? imageUrl;
  final String? imageMime;
  final DateTime createdAt;
  final bool localOnly;

  static AiChatMessage fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final r = m['role'] as String? ?? 'user';
    return AiChatMessage(
      id: d.id,
      role: r == 'model' ? AiMessageRole.model : AiMessageRole.user,
      text: m['text'] as String? ?? '',
      imageUrl: m['imageUrl'] as String?,
      imageMime: m['imageMime'] as String?,
      createdAt: _ts(m['createdAt']) ?? DateTime.now(),
    );
  }

  static DateTime? _ts(dynamic v) {
    if (v is Timestamp) return v.toDate();
    return null;
  }

  Map<String, dynamic> toWriteMap() {
    return {
      'role': role == AiMessageRole.model ? 'model' : 'user',
      'text': text,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (imageMime != null) 'imageMime': imageMime,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
