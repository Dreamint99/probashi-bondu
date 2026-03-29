import 'dart:typed_data';

import 'package:probashi_bondu/services/ocr/document_ocr_types.dart';

bool get isDocumentOcrSupported => false;

Future<DocumentOcrOutput> runDocumentOcr(Uint8List bytes, {required String fileExtension}) async {
  return DocumentOcrOutput.unsupportedWeb();
}
