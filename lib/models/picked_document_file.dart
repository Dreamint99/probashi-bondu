import 'dart:typed_data';

/// পাসপোর্ট/টিআরসি আপলোড স্ক্রিন থেকে নিশ্চিতকরণ স্ক্রিনে পাঠানোর জন্য।
class PickedDocumentFile {
  PickedDocumentFile({
    required this.bytes,
    required this.fileName,
    this.extension,
  });

  final Uint8List bytes;
  final String fileName;
  final String? extension;

  bool get isLikelyImage {
    final e = extension?.toLowerCase() ?? '';
    return e == 'jpg' || e == 'jpeg' || e == 'png' || e == 'webp' || e == 'gif' || e == 'heic';
  }
}
