import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:probashi_bondu/models/picked_document_file.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';

/// ক্যামেরা / গ্যালারি / ফাইল — নথি বাছাই।
enum DocumentPickResultKind { imageBytes, cancelled }

class DocumentPickOutcome {
  DocumentPickOutcome.cancelled()
      : kind = DocumentPickResultKind.cancelled,
        file = null;

  DocumentPickOutcome.image(this.file) : kind = DocumentPickResultKind.imageBytes;

  final DocumentPickResultKind kind;
  final PickedDocumentFile? file;

  bool get isCancelled => kind == DocumentPickResultKind.cancelled;
}

/// বটমশিট থেকে উৎস বেছে নিন।
Future<DocumentPickOutcome> showDocumentScanSourceSheet(
  BuildContext context, {
  required String titleBn,
  bool allowPdf = true,
}) async {
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Text(
                  titleBn,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                ),
                const SizedBox(height: 8),
                if (!kIsWeb)
                  ListTile(
                    leading: Icon(Icons.photo_camera_rounded, color: PbColors.iconBlue),
                    title: const Text('ক্যামেরা'),
                    subtitle: const Text('ছবি তুলুন'),
                    onTap: () => Navigator.pop(ctx, 'cam'),
                  ),
                ListTile(
                  leading: Icon(Icons.photo_library_rounded, color: PbColors.iconGreen),
                  title: const Text('গ্যালারি'),
                  subtitle: const Text('ছবি বেছে নিন'),
                  onTap: () => Navigator.pop(ctx, 'gal'),
                ),
                if (allowPdf)
                  ListTile(
                    leading: Icon(Icons.folder_open_rounded, color: PbColors.iconPurple),
                    title: const Text('ফাইল'),
                    subtitle: const Text('নথি বা ছবি (ডিভাইস থেকে)'),
                    onTap: () => Navigator.pop(ctx, 'file'),
                  ),
                ListTile(
                  leading: Icon(Icons.close_rounded, color: Theme.of(ctx).hintColor),
                  title: const Text('বাতিল'),
                  onTap: () => Navigator.pop(ctx),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );
    },
  );

  if (choice == null) return DocumentPickOutcome.cancelled();

  if (choice == 'cam' || choice == 'gal') {
    final picker = ImagePicker();
    final x = choice == 'cam'
        ? await picker.pickImage(source: ImageSource.camera, imageQuality: 92)
        : await picker.pickImage(source: ImageSource.gallery, imageQuality: 92);
    if (x == null) return DocumentPickOutcome.cancelled();
    final bytes = await x.readAsBytes();
    if (bytes.isEmpty) return DocumentPickOutcome.cancelled();
    final name = x.name;
    final ext = name.contains('.') ? name.split('.').last : 'jpg';
    return DocumentPickOutcome.image(PickedDocumentFile(bytes: bytes, fileName: name, extension: ext));
  }

  if (choice == 'file') {
    final r = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: allowPdf
          ? const ['jpg', 'jpeg', 'png', 'pdf', 'webp']
          : const ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (r == null || r.files.isEmpty) return DocumentPickOutcome.cancelled();
    final f = r.files.single;
    final b = f.bytes;
    if (b == null || b.isEmpty) return DocumentPickOutcome.cancelled();
    return DocumentPickOutcome.image(
      PickedDocumentFile(bytes: b, fileName: f.name, extension: f.extension),
    );
  }

  return DocumentPickOutcome.cancelled();
}
