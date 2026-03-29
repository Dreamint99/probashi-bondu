import 'dart:typed_data';

import 'package:probashi_bondu/services/ocr/document_ocr_types.dart';

import 'document_ocr_stub.dart' if (dart.library.io) 'document_ocr_io.dart' as impl;

bool get isDocumentOcrSupported => impl.isDocumentOcrSupported;

Future<DocumentOcrOutput> runDocumentOcr(Uint8List bytes, {required String fileExtension}) =>
    impl.runDocumentOcr(bytes, fileExtension: fileExtension);
