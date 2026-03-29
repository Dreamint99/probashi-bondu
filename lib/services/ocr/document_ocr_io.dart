import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:probashi_bondu/services/ocr/document_ocr_types.dart';

bool get isDocumentOcrSupported => Platform.isAndroid || Platform.isIOS;

Future<DocumentOcrOutput> runDocumentOcr(Uint8List bytes, {required String fileExtension}) async {
  if (!isDocumentOcrSupported) {
    return DocumentOcrOutput.unsupportedDevice();
  }
  if (bytes.isEmpty) {
    return DocumentOcrOutput.failure('ছবি খালি। আরেকটি ফাইল চেষ্টা করুন।');
  }

  final ext = fileExtension.toLowerCase().replaceAll('.', '');
  if (ext == 'pdf') {
    return DocumentOcrOutput.failure('PDF থেকে সরাসরি স্ক্যান করা যায় না। ছবি (JPG/PNG) তুলুন বা হাতে লিখুন।');
  }
  if (ext != 'jpg' && ext != 'jpeg' && ext != 'png' && ext != 'webp') {
    return DocumentOcrOutput.failure('এই ফরম্যাটে স্ক্যান সমর্থিত নয়। JPG বা PNG ব্যবহার করুন।');
  }

  final dir = await getTemporaryDirectory();
  final safeExt = ext == 'jpeg' ? 'jpg' : ext;
  final file = File(p.join(dir.path, 'pb_ocr_${DateTime.now().microsecondsSinceEpoch}.$safeExt'));
  try {
    await file.writeAsBytes(bytes, flush: true);
    final input = InputImage.fromFilePath(file.path);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognized = await recognizer.processImage(input);
      final buf = StringBuffer();
      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          buf.writeln(line.text);
        }
      }
      final text = buf.toString().trim();
      if (text.isEmpty) {
        return DocumentOcrOutput.failure('কোনো লেখা পড়া যায়নি। আলো ভালো করে আবার তুলুন।');
      }
      return DocumentOcrOutput.ok(text);
    } finally {
      await recognizer.close();
    }
  } catch (_) {
    return DocumentOcrOutput.failure('স্ক্যান ব্যর্থ হয়েছে। আবার চেষ্টা করুন।');
  } finally {
    try {
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }
}
