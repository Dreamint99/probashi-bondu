/// স্মার্ট নোটিফিকেশনের ধরন (ইনবক্স ও চ্যানেল)।
enum SmartNotificationKind {
  prayer,
  document,
  dailyLife,
  featureTip,
  activity,
  remittance,
  system,
}

extension SmartNotificationKindX on SmartNotificationKind {
  String get inboxTypeKey {
    switch (this) {
      case SmartNotificationKind.prayer:
        return 'prayer';
      case SmartNotificationKind.document:
        return 'document';
      case SmartNotificationKind.dailyLife:
        return 'daily';
      case SmartNotificationKind.featureTip:
        return 'tip';
      case SmartNotificationKind.activity:
        return 'activity';
      case SmartNotificationKind.remittance:
        return 'remit';
      case SmartNotificationKind.system:
        return 'system';
    }
  }
}

/// ইনবক্সে দেখানো একক বার্তা।
class NotificationInboxItem {
  const NotificationInboxItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
  });

  final String id;
  final SmartNotificationKind kind;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  NotificationInboxItem copyWith({bool? read}) {
    return NotificationInboxItem(
      id: id,
      kind: kind,
      title: title,
      body: body,
      createdAt: createdAt,
      read: read ?? this.read,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.inboxTypeKey,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'read': read,
      };

  static NotificationInboxItem? fromJson(Map<String, dynamic>? j) {
    if (j == null) return null;
    final id = j['id'] as String?;
    final title = j['title'] as String?;
    final body = j['body'] as String?;
    final createdAt = DateTime.tryParse(j['createdAt'] as String? ?? '');
    if (id == null || title == null || body == null || createdAt == null) return null;
    final k = j['kind'] as String? ?? 'system';
    final kind = _kindFromKey(k);
    return NotificationInboxItem(
      id: id,
      kind: kind,
      title: title,
      body: body,
      createdAt: createdAt,
      read: j['read'] as bool? ?? false,
    );
  }

  static SmartNotificationKind _kindFromKey(String k) {
    switch (k) {
      case 'prayer':
        return SmartNotificationKind.prayer;
      case 'document':
        return SmartNotificationKind.document;
      case 'daily':
        return SmartNotificationKind.dailyLife;
      case 'tip':
        return SmartNotificationKind.featureTip;
      case 'activity':
        return SmartNotificationKind.activity;
      case 'remit':
        return SmartNotificationKind.remittance;
      default:
        return SmartNotificationKind.system;
    }
  }
}
