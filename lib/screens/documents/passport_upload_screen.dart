import 'package:flutter/material.dart';
import 'package:probashi_bondu/models/picked_document_file.dart';
import 'package:probashi_bondu/screens/documents/passport_ocr_confirm_screen.dart';
import 'package:probashi_bondu/services/ocr/document_ocr.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/passport_field_parser.dart';
import 'package:probashi_bondu/widgets/document_scan_source_sheet.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';

/// পাসপোর্ট ছবি বাছাই → OCR (ML Kit) → যাচাই স্ক্রিন।
class PassportUploadScreen extends StatefulWidget {
  const PassportUploadScreen({super.key});

  @override
  State<PassportUploadScreen> createState() => _PassportUploadScreenState();
}

class _PassportUploadScreenState extends State<PassportUploadScreen> {
  PickedDocumentFile? _picked;
  bool _picking = false;
  bool _ocrRunning = false;

  Future<void> _pickSource() async {
    if (_picking || _ocrRunning) return;
    setState(() => _picking = true);
    try {
      final out = await showDocumentScanSourceSheet(
        context,
        titleBn: 'পাসপোর্ট ছবি বা ফাইল',
      );
      if (!mounted) return;
      if (out.isCancelled || out.file == null) return;
      setState(() => _picked = out.file);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _runOcrAndReview() async {
    final f = _picked;
    if (f == null) return;
    if (f.extension?.toLowerCase() == 'pdf') {
      await pbShowBanglaAlert(
        context: context,
        title: 'PDF',
        message: 'PDF থেকে সরাসরি স্ক্যান হয় না। JPG/PNG তুলুন বা হাতে তথ্য লিখুন।',
      );
      _goManualReview();
      return;
    }
    if (!isDocumentOcrSupported) {
      await pbShowBanglaAlert(
        context: context,
        title: 'স্ক্যান',
        message:
            'এই ডিভাইসে অটো স্ক্যান চালু নেই। হাতে তথ্য লিখে সংরক্ষণ করুন অথবা অ্যান্ড্রয়াইড/আইফোনে চেষ্টা করুন।',
      );
      _goManualReview();
      return;
    }

    setState(() => _ocrRunning = true);
    try {
      final result = await runDocumentOcr(f.bytes, fileExtension: f.extension ?? 'jpg');
      if (!mounted) return;
      if (!result.success) {
        await pbShowBanglaAlert(
          context: context,
          title: 'স্ক্যান সম্পূর্ণ হয়নি',
          message: result.errorMessageBn ?? 'আবার চেষ্টা করুন।',
        );
        return;
      }
      final raw = result.rawText ?? '';
      final parsed = parsePassportOcrText(raw);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PassportOcrConfirmScreen(
            pickedFile: f,
            ocrPrefill: parsed,
            rawOcrText: raw,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _ocrRunning = false);
    }
  }

  void _goManualReview() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PassportOcrConfirmScreen(pickedFile: _picked),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final picked = _picked;

    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(title: const Text('পাসপোর্ট স্ক্যান')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: PbColors.cardStroke),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: PbColors.pastelBlue,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.document_scanner_rounded, color: PbColors.iconBlue, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'অটো স্ক্যানে লেখা পড়া',
                        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'ছবি তুলুন বা গ্যালারি থেকে বেছে নিন। স্ক্যান শেষে ফর্ম নিজে যাচাই করে সংরক্ষণ করবেন।',
                  style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _picking || _ocrRunning ? null : _pickSource,
            icon: _picking
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.add_a_photo_rounded),
            label: Text(_picking ? 'খোলা হচ্ছে…' : 'ছবি বা ফাইল বেছে নিন'),
          ),
          if (picked != null) ...[
            const SizedBox(height: 20),
            Text('প্রিভিউ', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: picked.isLikelyImage
                    ? Image.memory(picked.bytes, fit: BoxFit.contain)
                    : ColoredBox(
                        color: Colors.white,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.picture_as_pdf_rounded, size: 56, color: PbColors.forest.withValues(alpha: 0.4)),
                              const SizedBox(height: 8),
                              Text(picked.fileName, textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _picking || _ocrRunning ? null : _pickSource,
              icon: const Icon(Icons.swap_horiz_rounded),
              label: const Text('অন্য ফাইল'),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: _ocrRunning ? null : _runOcrAndReview,
              icon: _ocrRunning
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_fix_high_rounded),
              label: Text(_ocrRunning ? 'স্ক্যান চলছে…' : 'স্ক্যান করে ফর্ম খুলুন'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _ocrRunning ? null : _goManualReview,
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('স্ক্যান ছাড়াই হাতে লিখুন'),
            ),
          ],
        ],
      ),
    );
  }
}
