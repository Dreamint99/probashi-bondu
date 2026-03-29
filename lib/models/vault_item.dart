import 'package:probashi_bondu/data/vault_document_categories.dart';

class VaultItem {
  VaultItem({
    required this.id,
    required this.label,
    required this.createdAt,
    this.storageUrl,
    this.storagePath,
    this.mimeType,
    this.bytesHint,
    this.documentType,
    this.categoryKey,
    this.notes,
    this.backStorageUrl,
    this.backStoragePath,
    this.backMimeType,
    this.backFileName,
    this.backBytesHint,
    this.updatedAt,
  });

  final String id;
  final String label;
  final DateTime createdAt;
  final String? storageUrl;
  final String? storagePath;
  final String? mimeType;
  final int? bytesHint;
  /// লেগাসি বাংলা বা মুক্ত টেক্সট
  final String? documentType;
  /// স্থির কী: passport, visa, …
  final String? categoryKey;
  final String? notes;
  final String? backStorageUrl;
  final String? backStoragePath;
  final String? backMimeType;
  final String? backFileName;
  final int? backBytesHint;
  final DateTime? updatedAt;

  String get effectiveCategoryKey =>
      (categoryKey != null && categoryKey!.isNotEmpty) ? categoryKey! : vaultLegacyDocumentTypeToKey(documentType);

  VaultItem copyWith({
    String? label,
    String? documentType,
    String? categoryKey,
    String? notes,
    String? storageUrl,
    String? storagePath,
    String? mimeType,
    int? bytesHint,
    String? backStorageUrl,
    String? backStoragePath,
    String? backMimeType,
    String? backFileName,
    int? backBytesHint,
    DateTime? updatedAt,
  }) {
    return VaultItem(
      id: id,
      label: label ?? this.label,
      createdAt: createdAt,
      storageUrl: storageUrl ?? this.storageUrl,
      storagePath: storagePath ?? this.storagePath,
      mimeType: mimeType ?? this.mimeType,
      bytesHint: bytesHint ?? this.bytesHint,
      documentType: documentType ?? this.documentType,
      categoryKey: categoryKey ?? this.categoryKey,
      notes: notes ?? this.notes,
      backStorageUrl: backStorageUrl ?? this.backStorageUrl,
      backStoragePath: backStoragePath ?? this.backStoragePath,
      backMimeType: backMimeType ?? this.backMimeType,
      backFileName: backFileName ?? this.backFileName,
      backBytesHint: backBytesHint ?? this.backBytesHint,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'createdAt': createdAt.toIso8601String(),
        'storageUrl': storageUrl,
        'storagePath': storagePath,
        'mimeType': mimeType,
        'bytesHint': bytesHint,
        'documentType': documentType,
        'categoryKey': categoryKey,
        'notes': notes,
        'backStorageUrl': backStorageUrl,
        'backStoragePath': backStoragePath,
        'backMimeType': backMimeType,
        'backFileName': backFileName,
        'backBytesHint': backBytesHint,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  static VaultItem fromJson(Map<String, dynamic> j) {
    DateTime? p(String? k) {
      final s = j[k] as String?;
      if (s == null || s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    return VaultItem(
      id: j['id'] as String? ?? '',
      label: j['label'] as String? ?? 'ফাইল',
      createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      storageUrl: j['storageUrl'] as String?,
      storagePath: j['storagePath'] as String?,
      mimeType: j['mimeType'] as String?,
      bytesHint: (j['bytesHint'] as num?)?.toInt(),
      documentType: j['documentType'] as String?,
      categoryKey: j['categoryKey'] as String?,
      notes: j['notes'] as String?,
      backStorageUrl: j['backStorageUrl'] as String?,
      backStoragePath: j['backStoragePath'] as String?,
      backMimeType: j['backMimeType'] as String?,
      backFileName: j['backFileName'] as String?,
      backBytesHint: (j['backBytesHint'] as num?)?.toInt(),
      updatedAt: p('updatedAt'),
    );
  }
}
