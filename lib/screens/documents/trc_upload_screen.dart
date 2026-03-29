import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/models/picked_document_file.dart';
import 'package:probashi_bondu/navigation/main_shell.dart';
import 'package:probashi_bondu/services/documents_service.dart';
import 'package:probashi_bondu/services/ocr/document_ocr.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/document_expiry_status.dart';
import 'package:probashi_bondu/utils/document_file_opener.dart';
import 'package:probashi_bondu/utils/firebase_error_messages_bn.dart';
import 'package:probashi_bondu/utils/residence_permit_field_parser.dart';
import 'package:probashi_bondu/widgets/document_scan_source_sheet.dart';
import 'package:probashi_bondu/widgets/motion/pb_scale_wrap.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';

/// রেসিডেন্সি / TRC — OCR + সম্পূর্ণ ফর্ম + সংরক্ষণ।
class TrcUploadScreen extends StatefulWidget {
  const TrcUploadScreen({super.key});

  @override
  State<TrcUploadScreen> createState() => _TrcUploadScreenState();
}

class _TrcUploadScreenState extends State<TrcUploadScreen> {
  final _titleCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _natCtrl = TextEditingController();
  final _sponsorCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _jobCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime? _expiry;
  DateTime? _issue;
  PickedDocumentFile? _picked;

  String? _existingStorageUrl;
  String? _priorStoragePath;
  String? _existingFileName;
  String? _existingMimeType;

  bool _prefillLoading = true;
  bool _hadExistingRecord = false;
  bool _picking = false;
  bool _saving = false;
  bool _ocrRunning = false;
  double _uploadProgress = 0;

  Set<String> _suggestedKeys = {};
  String? _rawOcr;
  bool _showRaw = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _refCtrl.dispose();
    _typeCtrl.dispose();
    _nameCtrl.dispose();
    _natCtrl.dispose();
    _sponsorCtrl.dispose();
    _countryCtrl.dispose();
    _jobCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  DateTime? _parseIso(dynamic v) {
    if (v is! String || v.isEmpty) return null;
    return DateTime.tryParse(v);
  }

  Future<void> _loadPrefill() async {
    final store = context.read<UserProfileStore>().savedProfile;
    Map<String, dynamic>? cloud;
    try {
      cloud = await DocumentsService.instance.fetchTrcDocumentMap();
    } catch (_) {}

    if (!mounted) return;

    final p = store;
    final c = cloud;

    _titleCtrl.text = (c?['title'] as String?)?.trim().isNotEmpty == true
        ? (c!['title'] as String).trim()
        : (p?.trcTitle?.trim().isNotEmpty == true ? p!.trcTitle!.trim() : '');
    _refCtrl.text = (c?['reference'] as String?)?.trim().isNotEmpty == true
        ? (c!['reference'] as String).trim()
        : (p?.trcReference ?? '');
    _typeCtrl.text = (c?['documentType'] as String?) ?? p?.trcDocumentType ?? '';
    _nameCtrl.text = (c?['fullNameOnDocument'] as String?) ?? p?.trcFullNameOnDocument ?? '';
    _natCtrl.text = (c?['nationality'] as String?) ?? p?.trcNationalityOnDocument ?? '';
    _sponsorCtrl.text = (c?['sponsorOrEmployer'] as String?) ?? p?.trcSponsorOrEmployer ?? '';
    _countryCtrl.text = (c?['country'] as String?) ?? p?.trcCountry ?? '';
    _jobCtrl.text = (c?['occupation'] as String?) ?? p?.trcOccupation ?? '';
    _notesCtrl.text = (c?['notes'] as String?) ?? p?.trcDocumentNotes ?? '';

    _expiry = _parseIso(c?['expiryDate']) ?? p?.trcExpiry;
    _issue = _parseIso(c?['issueDate']) ?? p?.trcIssueDate;

    _existingStorageUrl = (c?['storageUrl'] as String?) ?? p?.trcStorageUrl;
    _priorStoragePath = (c?['storagePath'] as String?) ?? p?.trcStoragePath;
    _existingFileName = (c?['fileName'] as String?) ?? p?.trcFileName;
    _existingMimeType = (c?['mimeType'] as String?);

    _hadExistingRecord =
        c != null || p?.trcExpiry != null || (p?.trcTitle != null && p!.trcTitle!.trim().isNotEmpty);

    setState(() => _prefillLoading = false);
  }

  bool _prefOnce = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefOnce) return;
    _prefOnce = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPrefill());
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _expiry ?? now.add(const Duration(days: 365)),
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: DateTime(now.year + 20),
      locale: const Locale('bn', 'BD'),
    );
    if (d != null) setState(() => _expiry = d);
  }

  Future<void> _pickIssue() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _issue ?? now.subtract(const Duration(days: 180)),
      firstDate: DateTime(2000),
      lastDate: now.add(const Duration(days: 365)),
      locale: const Locale('bn', 'BD'),
    );
    if (d != null) setState(() => _issue = d);
  }

  Future<void> _pickFileSheet() async {
    if (_picking || _saving) return;
    setState(() => _picking = true);
    try {
      final out = await showDocumentScanSourceSheet(context, titleBn: 'পারমিট ফাইল');
      if (!mounted) return;
      if (out.isCancelled || out.file == null) return;
      setState(() => _picked = out.file);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _clearPicked() => setState(() => _picked = null);

  Future<void> _runOcr() async {
    final f = _picked;
    if (f == null) return;
    if (f.extension?.toLowerCase() == 'pdf') {
      await pbShowBanglaAlert(
        context: context,
        title: 'ফাইলের ধরন',
        message: 'এ ধরনের ফাইল স্ক্যান হয় না। ছবি ব্যবহার করুন।',
      );
      return;
    }
    if (!isDocumentOcrSupported) {
      await pbShowBanglaAlert(
        context: context,
        title: 'স্ক্যান',
        message: 'এই ডিভাইসে ML Kit নেই। হাতে লিখুন।',
      );
      return;
    }
    setState(() => _ocrRunning = true);
    try {
      final r = await runDocumentOcr(f.bytes, fileExtension: f.extension ?? 'jpg');
      if (!mounted) return;
      if (!r.success) {
        await pbShowBanglaAlert(context: context, title: 'স্ক্যান', message: r.errorMessageBn ?? '');
        return;
      }
      final raw = r.rawText ?? '';
      final parsed = parseResidenceOcrText(raw);
      setState(() {
        _rawOcr = raw;
        _suggestedKeys = {...parsed.suggestedFieldKeys};
        if (_typeCtrl.text.trim().isEmpty && parsed.documentType != null) _typeCtrl.text = parsed.documentType!;
        if (_refCtrl.text.trim().isEmpty && parsed.permitId != null) _refCtrl.text = parsed.permitId!;
        if (_nameCtrl.text.trim().isEmpty && parsed.fullName != null) _nameCtrl.text = parsed.fullName!;
        if (_sponsorCtrl.text.trim().isEmpty && parsed.sponsorOrEmployer != null) {
          _sponsorCtrl.text = parsed.sponsorOrEmployer!;
        }
        if (_countryCtrl.text.trim().isEmpty && parsed.country != null) _countryCtrl.text = parsed.country!;
        if (_issue == null && parsed.issueDate != null) _issue = parsed.issueDate;
        if (_expiry == null && parsed.expiryDate != null) _expiry = parsed.expiryDate;
      });
      if (mounted) {
        await pbShowBanglaAlert(
          context: context,
          title: 'স্ক্যান সম্পন্ন',
          message: 'তথ্য ফর্মে ভরা হয়েছে। সংরক্ষণের আগে যাচাই করুন।',
        );
      }
    } finally {
      if (mounted) setState(() => _ocrRunning = false);
    }
  }

  Future<void> _viewExisting() async {
    final url = _existingStorageUrl;
    if (url == null || url.isEmpty) return;
    await viewUserDocument(context, url: url, fileName: _existingFileName, mimeType: _existingMimeType);
  }

  Future<void> _downloadExisting() async {
    final url = _existingStorageUrl;
    if (url == null || url.isEmpty) return;
    final ok = await openDocumentUrlExternally(url);
    if (!ok && mounted) {
      await pbShowBanglaAlert(context: context, title: 'খোলা যায়নি', message: 'লিংক খুলতে ব্যর্থ।');
    }
  }

  InputDecoration _d(String label, String key) {
    return InputDecoration(
      labelText: label,
      suffixIcon: _suggestedKeys.contains(key)
          ? Padding(
              padding: const EdgeInsets.only(right: 12, top: 12),
              child: Text(
                'স্ক্যান',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.iconTeal),
              ),
            )
          : null,
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
    );
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      await pbShowBanglaAlert(
        context: context,
        title: 'শিরোনাম লাগবে',
        message: 'যেমন: কাজের পারমিট, রেসিডেন্স কার্ড।',
      );
      return;
    }
    if (_expiry == null) {
      await pbShowBanglaAlert(context: context, title: 'মেয়াদ শেষ', message: 'মেয়াদ শেষের তারিখ নির্বাচন করুন।');
      return;
    }
    if (_issue != null) {
      final i = DateTime(_issue!.year, _issue!.month, _issue!.day);
      final e = DateTime(_expiry!.year, _expiry!.month, _expiry!.day);
      if (i.isAfter(e)) {
        await pbShowBanglaAlert(
          context: context,
          title: 'তারিখ ত্রুটি',
          message: 'ইস্যুর তারিখ মেয়াদের পরে হতে পারে না।',
        );
        return;
      }
    }

    final picked = _picked;
    final hasFile = picked != null || (_existingStorageUrl != null && _existingStorageUrl!.isNotEmpty);
    if (!hasFile) {
      final ok = await pbShowBanglaConfirm(
        context: context,
        title: 'ফাইল ছাড়াই সংরক্ষণ?',
        message: 'শুধু তথ্য সংরক্ষণ করবেন?',
        confirmLabel: 'হ্যাঁ',
      );
      if (!ok) return;
    }

    setState(() {
      _saving = true;
      _uploadProgress = 0;
    });

    String? newUploadPath;
    String? newUploadUrl;

    try {
      if (picked != null) {
        final up = await DocumentsService.instance.uploadUserFile(
          bytes: picked.bytes,
          logicalFolder: 'trc',
          fileName: picked.fileName,
          contentType: DocumentsService.mimeFromExtension(picked.extension),
          onProgress: (p) {
            if (mounted) setState(() => _uploadProgress = p);
          },
        );
        newUploadPath = up?.path;
        newUploadUrl = up?.url;
      }

      final finalUrl = newUploadUrl ?? _existingStorageUrl;
      final finalPath = newUploadPath ?? _priorStoragePath;
      final finalName = picked?.fileName ?? _existingFileName;
      final finalMime = picked?.extension ?? _existingMimeType;

      final oldPathToDelete = _priorStoragePath;
      final replacedFile = picked != null && oldPathToDelete != null && oldPathToDelete.isNotEmpty && newUploadPath != null;

      final refTrim = _refCtrl.text.trim();
      final refVal = refTrim.isEmpty ? null : refTrim;

      await DocumentsService.instance.saveTrcDocumentRecord(
        title: title,
        reference: refVal,
        expiryDate: _expiry!,
        storageUrl: finalUrl,
        storagePath: finalPath,
        fileName: finalName,
        mimeType: finalMime,
        documentType: _typeCtrl.text.trim().isEmpty ? null : _typeCtrl.text.trim(),
        fullNameOnDocument: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
        nationality: _natCtrl.text.trim().isEmpty ? null : _natCtrl.text.trim(),
        sponsorOrEmployer: _sponsorCtrl.text.trim().isEmpty ? null : _sponsorCtrl.text.trim(),
        issueDate: _issue,
        country: _countryCtrl.text.trim().isEmpty ? null : _countryCtrl.text.trim(),
        occupation: _jobCtrl.text.trim().isEmpty ? null : _jobCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );

      if (!mounted) return;
      await context.read<UserProfileStore>().applyTrcDocument(
            expiryDate: _expiry!,
            title: title,
            reference: refVal,
            storageUrl: finalUrl,
            storagePath: finalPath,
            fileName: finalName,
            documentType: _typeCtrl.text.trim().isEmpty ? null : _typeCtrl.text.trim(),
            fullNameOnDocument: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
            nationalityOnDocument: _natCtrl.text.trim().isEmpty ? null : _natCtrl.text.trim(),
            sponsorOrEmployer: _sponsorCtrl.text.trim().isEmpty ? null : _sponsorCtrl.text.trim(),
            issueDate: _issue,
            country: _countryCtrl.text.trim().isEmpty ? null : _countryCtrl.text.trim(),
            occupation: _jobCtrl.text.trim().isEmpty ? null : _jobCtrl.text.trim(),
            documentNotes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          );

      if (replacedFile && oldPathToDelete != newUploadPath) {
        await DocumentsService.instance.deleteStorageAtPath(oldPathToDelete);
      }

      if (!mounted) return;
      setState(() {
        _saving = false;
        _picked = null;
        _existingStorageUrl = finalUrl;
        _priorStoragePath = finalPath;
        _existingFileName = finalName;
        _existingMimeType = finalMime;
      });

      if (!mounted) return;
      await pbShowBanglaSuccessSheet(
        context: context,
        title: _hadExistingRecord ? 'পারমিট আপডেট' : 'পারমিট সংরক্ষিত',
        message: 'তথ্য সংরক্ষিত। মেয়াদ: ${documentExpiryLabelBn(documentExpiryStatusFor(_expiry))}।',
        primaryLabel: 'হাবে ফিরুন',
        onPrimary: () {
          final nav = Navigator.of(context);
          nav.pop();
          nav.pop();
        },
        secondaryLabel: 'হোম',
        onSecondary: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => const MainShell()),
            (r) => false,
          );
        },
      );
    } catch (e, st) {
      debugPrint('TRC save: $e\n$st');
      if (newUploadPath != null) {
        await DocumentsService.instance.deleteStorageAtPath(newUploadPath);
      }
      if (mounted) {
        setState(() => _saving = false);
        await pbShowBanglaAlert(
          context: context,
          title: 'সংরক্ষণ হয়নি',
          message: firebaseErrorMessageBn(e),
          retryLabel: 'ঠিক আছে',
          onRetry: () {},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    if (_prefillLoading) {
      return Scaffold(
        backgroundColor: PbColors.pageBackground,
        appBar: AppBar(title: const Text('রেসিডেন্স পারমিট')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final hasExistingFile = _existingStorageUrl != null && _existingStorageUrl!.isNotEmpty;
    final picked = _picked;

    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(title: Text(_hadExistingRecord ? 'পারমিট সম্পাদনা' : 'রেসিডেন্স পারমিট')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [PbColors.pastelGreen.withValues(alpha: 0.45), PbColors.brandCreamDeep.withValues(alpha: 0.4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PbColors.cardStroke),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'স্ক্যান থেকে পাওয়া তথ্য',
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                ),
                const SizedBox(height: 6),
                Text(
                  'সংরক্ষণের আগে সব যাচাই করুন। অটো স্ক্যান মোবাইলে কাজ করে।',
                  style: t.bodySmall?.copyWith(color: PbColors.forest.withValues(alpha: 0.85), height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(controller: _titleCtrl, decoration: _d('শিরোনাম (আবশ্যক)', 'title')),
          const SizedBox(height: 12),
          TextField(controller: _typeCtrl, decoration: _d('ডকুমেন্টের ধরন', 'documentType')),
          const SizedBox(height: 12),
          TextField(controller: _refCtrl, decoration: _d('আইডি / রেফারেন্স নম্বর', 'permitId')),
          const SizedBox(height: 12),
          TextField(controller: _nameCtrl, decoration: _d('পূর্ণ নাম (নথি অনুযায়ী)', 'fullName')),
          const SizedBox(height: 12),
          TextField(controller: _natCtrl, decoration: _d('জাতীয়তা', 'nationality')),
          const SizedBox(height: 12),
          TextField(controller: _sponsorCtrl, decoration: _d('স্পন্সর / নিয়োগকর্তা', 'sponsorOrEmployer')),
          const SizedBox(height: 12),
          TextField(controller: _countryCtrl, decoration: _d('দেশ', 'country')),
          const SizedBox(height: 12),
          TextField(controller: _jobCtrl, decoration: _d('পেশা (ঐচ্ছিক)', 'occupation')),
          const SizedBox(height: 12),
          _DateRow(label: 'ইস্যুর তারিখ (ঐচ্ছিক)', value: _issue, onTap: _saving ? null : _pickIssue, suggest: _suggestedKeys.contains('issueDate')),
          const SizedBox(height: 10),
          _DateRow(label: 'মেয়াদ শেষ (আবশ্যক)', value: _expiry, onTap: _saving ? null : _pickExpiry, suggest: _suggestedKeys.contains('expiryDate')),
          const SizedBox(height: 16),
          TextField(controller: _notesCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'নোট', border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))))),
          const SizedBox(height: 20),
          Text('ফাইল', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (picked != null) ...[
            AspectRatio(
              aspectRatio: 16 / 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: picked.isLikelyImage
                    ? Image.memory(picked.bytes, fit: BoxFit.cover)
                    : ColoredBox(
                        color: Colors.white,
                        child: Center(child: Icon(Icons.picture_as_pdf_rounded, size: 48, color: PbColors.forest.withValues(alpha: 0.4))),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: _ocrRunning || _saving ? null : _runOcr,
              icon: _ocrRunning
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_fix_high_rounded),
              label: Text(_ocrRunning ? 'স্ক্যান…' : 'স্ক্যান দিয়ে ফর্ম ভরুন'),
            ),
            TextButton.icon(onPressed: _saving ? null : _clearPicked, icon: const Icon(Icons.close_rounded), label: const Text('ফাইল সরান')),
          ] else if (hasExistingFile) ...[
            OutlinedButton.icon(onPressed: _saving ? null : _viewExisting, icon: const Icon(Icons.visibility_rounded), label: const Text('বিদ্যমান ফাইল দেখুন')),
            OutlinedButton.icon(onPressed: _saving ? null : _downloadExisting, icon: const Icon(Icons.download_rounded), label: const Text('ডাউনলোড')),
            OutlinedButton.icon(
              onPressed: _picking || _saving ? null : _pickFileSheet,
              icon: const Icon(Icons.sync_rounded),
              label: const Text('নতুন ফাইল'),
            ),
          ] else
            OutlinedButton.icon(
              onPressed: _picking || _saving ? null : _pickFileSheet,
              icon: _picking
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_picking ? '…' : 'ফাইল বেছে নিন'),
            ),
          if (_rawOcr != null && _rawOcr!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            ExpansionTile(
              title: const Text('স্ক্যানের কাঁচা লেখা'),
              initiallyExpanded: _showRaw,
              onExpansionChanged: (v) => setState(() => _showRaw = v),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(_rawOcr!, style: t.bodySmall?.copyWith(fontFamily: 'monospace', height: 1.35)),
                ),
              ],
            ),
          ],
          if (_saving) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(value: _uploadProgress > 0 ? _uploadProgress : null),
          ],
          const SizedBox(height: 24),
          PbScaleWrap(
            child: FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'সংরক্ষণ…' : 'তথ্য নিশ্চিত করে সংরক্ষণ')),
          ),
        ],
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.label, required this.value, required this.onTap, required this.suggest});

  final String label;
  final DateTime? value;
  final VoidCallback? onTap;
  final bool suggest;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: PbColors.cardStroke),
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(child: Text(label, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600))),
                    if (suggest) ...[
                      const SizedBox(width: 8),
                      Text('স্ক্যান', style: t.labelSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.iconTeal)),
                    ],
                  ],
                ),
              ),
              Text(
                value != null ? formatBnFullDate(value!) : 'নির্বাচন করুন',
                style: t.bodyMedium?.copyWith(
                  color: value != null ? PbColors.forest : Theme.of(context).hintColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.event_rounded, color: PbColors.forest.withValues(alpha: 0.6)),
            ],
          ),
        ),
      ),
    );
  }
}
