import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/models/picked_document_file.dart';
import 'package:probashi_bondu/navigation/main_shell.dart';
import 'package:probashi_bondu/screens/documents/trc_hub_screen.dart';
import 'package:probashi_bondu/services/documents_service.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/document_expiry_status.dart';
import 'package:probashi_bondu/utils/document_file_opener.dart';
import 'package:probashi_bondu/utils/firebase_error_messages_bn.dart';
import 'package:probashi_bondu/utils/passport_field_parser.dart';
import 'package:probashi_bondu/widgets/motion/pb_scale_wrap.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';

/// পাসপোর্ট তথ্য যাচাই, সম্পাদনা ও সংরক্ষণ। OCR প্রিফিল + হাতে সম্পাদনা।
class PassportOcrConfirmScreen extends StatefulWidget {
  const PassportOcrConfirmScreen({
    super.key,
    this.pickedFile,
    this.ocrPrefill,
    this.rawOcrText,
  });

  final PickedDocumentFile? pickedFile;
  final PassportOcrFields? ocrPrefill;
  final String? rawOcrText;

  @override
  State<PassportOcrConfirmScreen> createState() => _PassportOcrConfirmScreenState();
}

class _PassportOcrConfirmScreenState extends State<PassportOcrConfirmScreen> {
  final _nameCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  final _nationalityCtrl = TextEditingController();
  final _genderCtrl = TextEditingController();
  final _issuingCountryCtrl = TextEditingController();
  final _mrzCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime? _dob;
  DateTime? _expiry;
  DateTime? _issue;

  String? _existingStorageUrl;
  String? _priorStoragePath;
  String? _existingFileName;
  String? _existingMimeType;

  bool _prefillLoading = true;
  bool _hadExistingRecord = false;
  bool _saving = false;
  double _uploadProgress = 0;
  bool _prefillScheduled = false;

  late Set<String> _suggestedKeys;
  String? _rawOcrDisplay;
  bool _showRawOcr = false;

  @override
  void initState() {
    super.initState();
    _suggestedKeys = {...?widget.ocrPrefill?.suggestedFieldKeys};
    _rawOcrDisplay = widget.rawOcrText;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _numberCtrl.dispose();
    _nationalityCtrl.dispose();
    _genderCtrl.dispose();
    _issuingCountryCtrl.dispose();
    _mrzCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  DateTime? _parseIso(dynamic v) {
    if (v is! String || v.isEmpty) return null;
    return DateTime.tryParse(v);
  }

  void _applyOcrPrefillIfNeeded() {
    final o = widget.ocrPrefill;
    if (o == null) return;
    if (_nameCtrl.text.trim().isEmpty && o.fullName != null) _nameCtrl.text = o.fullName!;
    if (_numberCtrl.text.trim().isEmpty && o.passportNumber != null) _numberCtrl.text = o.passportNumber!;
    if (_dob == null && o.dateOfBirth != null) _dob = o.dateOfBirth;
    if (_expiry == null && o.expiryDate != null) _expiry = o.expiryDate;
    if (_issue == null && o.issueDate != null) _issue = o.issueDate;
    if (_nationalityCtrl.text.trim().isEmpty && o.nationality != null) _nationalityCtrl.text = o.nationality!;
    if (_genderCtrl.text.trim().isEmpty && o.gender != null) _genderCtrl.text = o.gender!;
    if (_issuingCountryCtrl.text.trim().isEmpty && o.issuingCountry != null) {
      _issuingCountryCtrl.text = o.issuingCountry!;
    }
    if (_mrzCtrl.text.trim().isEmpty && o.mrzRaw != null) _mrzCtrl.text = o.mrzRaw!;
  }

  Future<void> _loadPrefill() async {
    final store = context.read<UserProfileStore>().savedProfile;
    Map<String, dynamic>? cloud;
    try {
      cloud = await DocumentsService.instance.fetchPassportDocumentMap();
    } catch (_) {}

    if (!mounted) return;

    final p = store;
    final c = cloud;

    _nameCtrl.text = (c?['fullNameOnPassport'] as String?)?.trim().isNotEmpty == true
        ? (c!['fullNameOnPassport'] as String).trim()
        : (p?.passportNameOnDocument?.trim().isNotEmpty == true ? p!.passportNameOnDocument!.trim() : '');
    _numberCtrl.text = (c?['passportNumber'] as String?)?.trim().isNotEmpty == true
        ? (c!['passportNumber'] as String).trim()
        : (p?.passportNumber ?? '');
    _dob = _parseIso(c?['dateOfBirth']) ?? p?.passportDateOfBirth;
    _expiry = _parseIso(c?['expiryDate']) ?? p?.passportExpiry;
    _issue = _parseIso(c?['issueDate']) ?? p?.passportIssueDate;

    _nationalityCtrl.text = (c?['nationality'] as String?) ?? p?.passportNationalityOnDocument ?? '';
    _genderCtrl.text = (c?['gender'] as String?) ?? p?.passportGenderOnDocument ?? '';
    _issuingCountryCtrl.text = (c?['issuingCountry'] as String?) ?? p?.passportIssuingCountry ?? '';
    _mrzCtrl.text = (c?['mrzRaw'] as String?) ?? p?.passportMrzRaw ?? '';
    _notesCtrl.text = (c?['notes'] as String?) ?? p?.passportDocumentNotes ?? '';

    _existingStorageUrl = (c?['storageUrl'] as String?) ?? p?.passportStorageUrl;
    _priorStoragePath = (c?['storagePath'] as String?) ?? p?.passportStoragePath;
    _existingFileName = (c?['fileName'] as String?) ?? p?.passportFileName;
    _existingMimeType = (c?['mimeType'] as String?);

    _hadExistingRecord = c != null ||
        (p?.passportNumber != null && p!.passportNumber!.trim().isNotEmpty) ||
        p?.passportExpiry != null;

    _applyOcrPrefillIfNeeded();
    if (_rawOcrDisplay == null || _rawOcrDisplay!.isEmpty) {
      _rawOcrDisplay = widget.rawOcrText;
    }

    setState(() => _prefillLoading = false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefillScheduled) return;
    _prefillScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPrefill());
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 30, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: now,
      locale: const Locale('bn', 'BD'),
    );
    if (d != null) setState(() => _dob = d);
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _expiry ?? now.add(const Duration(days: 365 * 5)),
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: DateTime(now.year + 25),
      locale: const Locale('bn', 'BD'),
    );
    if (d != null) setState(() => _expiry = d);
  }

  Future<void> _pickIssue() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _issue ?? now.subtract(const Duration(days: 365)),
      firstDate: DateTime(1990),
      lastDate: now.add(const Duration(days: 365)),
      locale: const Locale('bn', 'BD'),
    );
    if (d != null) setState(() => _issue = d);
  }

  Future<void> _viewExisting() async {
    final url = _existingStorageUrl;
    if (url == null || url.isEmpty) return;
    await viewUserDocument(
      context,
      url: url,
      fileName: _existingFileName,
      mimeType: _existingMimeType,
    );
  }

  Future<void> _downloadExisting() async {
    final url = _existingStorageUrl;
    if (url == null || url.isEmpty) return;
    final ok = await openDocumentUrlExternally(url);
    if (!ok && mounted) {
      await pbShowBanglaAlert(
        context: context,
        title: 'খোলা যায়নি',
        message: 'লিংক খুলতে ব্যর্থ। ইন্টারনেট ও ব্রাউজার চেক করুন।',
      );
    }
  }

  bool _passportNumberLooksValid(String n) {
    final t = n.trim().toUpperCase();
    if (t.length < 6 || t.length > 15) return false;
    return RegExp(r'^[A-Z0-9]+$').hasMatch(t);
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final num = _numberCtrl.text.trim().toUpperCase();
    if (name.isEmpty) {
      await pbShowBanglaAlert(context: context, title: 'নাম লাগবে', message: 'পাসপোর্টে যে নাম আছে তা লিখুন।');
      return;
    }
    if (num.isEmpty) {
      await pbShowBanglaAlert(context: context, title: 'নম্বর লাগবে', message: 'পাসপোর্ট নম্বর লিখুন।');
      return;
    }
    if (!_passportNumberLooksValid(num)) {
      await pbShowBanglaAlert(
        context: context,
        title: 'নম্বর যাচাই করুন',
        message: 'পাসপোর্ট নম্বর সাধারণত ৬–১৫ অক্ষরের বর্ণমালা ও সংখ্যা হয়।',
      );
      return;
    }
    if (_dob == null) {
      await pbShowBanglaAlert(context: context, title: 'জন্মতারিখ', message: 'জন্মতারিখ নির্বাচন করুন।');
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
          message: 'ইস্যুর তারিখ মেয়াদ শেষের পরে হতে পারে না।',
        );
        return;
      }
    }

    final dobD = DateTime(_dob!.year, _dob!.month, _dob!.day);
    final expD = DateTime(_expiry!.year, _expiry!.month, _expiry!.day);
    if (!dobD.isBefore(expD)) {
      await pbShowBanglaAlert(
        context: context,
        title: 'তারিখ ত্রুটি',
        message: 'জন্মতারিখ মেয়াদ শেষের আগে হতে হবে।',
      );
      return;
    }

    final picked = widget.pickedFile;
    final hasFile = picked != null || (_existingStorageUrl != null && _existingStorageUrl!.isNotEmpty);

    if (!hasFile) {
      final ok = await pbShowBanglaConfirm(
        context: context,
        title: 'ফাইল ছাড়াই সংরক্ষণ?',
        message: 'কোনো স্ক্যান সংযুক্ত নেই। শুধু তথ্য সংরক্ষণ করবেন?',
        confirmLabel: 'হ্যাঁ, সংরক্ষণ',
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
          logicalFolder: 'passport',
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

      final nat = _nationalityCtrl.text.trim();
      final gen = _genderCtrl.text.trim();
      final issC = _issuingCountryCtrl.text.trim();
      final mrz = _mrzCtrl.text.trim();
      final notes = _notesCtrl.text.trim();

      await DocumentsService.instance.savePassportDocumentRecord(
        fullNameOnPassport: name,
        passportNumber: num,
        dateOfBirth: _dob!,
        expiryDate: _expiry!,
        storageUrl: finalUrl,
        storagePath: finalPath,
        fileName: finalName,
        mimeType: finalMime,
        nationality: nat.isEmpty ? null : nat,
        gender: gen.isEmpty ? null : gen,
        issueDate: _issue,
        issuingCountry: issC.isEmpty ? null : issC,
        mrzRaw: mrz.isEmpty ? null : mrz,
        notes: notes.isEmpty ? null : notes,
      );

      if (!mounted) return;
      await context.read<UserProfileStore>().applyPassportDocument(
            expiryDate: _expiry!,
            nameOnPassport: name,
            passportNumber: num,
            dateOfBirthOnPassport: _dob!,
            storageUrl: finalUrl,
            storagePath: finalPath,
            fileName: finalName,
            nationalityOnDocument: nat.isEmpty ? null : nat,
            genderOnDocument: gen.isEmpty ? null : gen,
            issueDate: _issue,
            issuingCountry: issC.isEmpty ? null : issC,
            mrzRaw: mrz.isEmpty ? null : mrz,
            documentNotes: notes.isEmpty ? null : notes,
          );

      if (replacedFile && oldPathToDelete != newUploadPath) {
        await DocumentsService.instance.deleteStorageAtPath(oldPathToDelete);
      }

      if (!mounted) return;
      setState(() {
        _saving = false;
        _existingStorageUrl = finalUrl;
        _priorStoragePath = finalPath;
        _existingFileName = finalName;
        _existingMimeType = finalMime;
      });

      if (!mounted) return;
      await pbShowBanglaSuccessSheet(
        context: context,
        title: _hadExistingRecord ? 'আপডেট সম্পন্ন' : 'সংরক্ষণ সম্পন্ন',
        message: 'পাসপোর্ট তথ্য সংরক্ষিত হয়েছে। সংরক্ষণের আগে যাচাই করেছেন — ভালো কাজ।',
        primaryLabel: 'হোমে যান',
        onPrimary: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => const MainShell()),
            (r) => false,
          );
        },
        secondaryLabel: 'পারমিট হাব',
        onSecondary: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TrcHubScreen()),
          );
        },
      );
    } catch (e, st) {
      debugPrint('Passport save: $e\n$st');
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

  InputDecoration _dec(String label, String key) {
    return InputDecoration(
      labelText: label,
      suffixIcon: _suggestedKeys.contains(key)
          ? Padding(
              padding: const EdgeInsets.only(right: 12, top: 12),
              child: Text(
                'স্ক্যান',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: PbColors.iconTeal,
                    ),
              ),
            )
          : null,
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final picked = widget.pickedFile;

    if (_prefillLoading) {
      return Scaffold(
        backgroundColor: PbColors.pageBackground,
        appBar: AppBar(title: const Text('পাসপোর্ট তথ্য')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final hasExistingFile = _existingStorageUrl != null && _existingStorageUrl!.isNotEmpty;
    final st = documentExpiryStatusFor(_expiry);

    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: Text(_hadExistingRecord ? 'পাসপোর্ট যাচাই ও সংরক্ষণ' : 'নতুন পাসপোর্ট'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  PbColors.pastelBlue.withValues(alpha: 0.55),
                  PbColors.brandCreamDeep.withValues(alpha: 0.4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PbColors.cardStroke),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.verified_user_rounded, color: PbColors.forest, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'স্ক্যান থেকে পাওয়া তথ্য',
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'সংরক্ষণের আগে সব তথ্য নিজে যাচাই করুন। ভুল হলে সম্পাদনা করুন।',
                  style: t.bodySmall?.copyWith(color: PbColors.forest.withValues(alpha: 0.85), height: 1.35),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: Icon(Icons.event_rounded, size: 18, color: _chipColor(st)),
                      label: Text('${documentExpiryLabelBn(st)} · ${expiryCountdownBn(_expiry)}'),
                      backgroundColor: Colors.white.withValues(alpha: 0.9),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (picked != null && picked.isLikelyImage) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.memory(picked.bytes, fit: BoxFit.cover),
              ),
            ),
          ],
          if (picked == null && hasExistingFile) ...[
            const SizedBox(height: 16),
            _FileCard(
              fileName: _existingFileName,
              onView: _saving ? null : _viewExisting,
              onDownload: _saving ? null : _downloadExisting,
            ),
          ],
          const SizedBox(height: 20),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: _dec('পাসপোর্ট অনুযায়ী পূর্ণ নাম', 'fullName'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _numberCtrl,
            decoration: _dec('পাসপোর্ট নম্বর', 'passportNumber'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nationalityCtrl,
            decoration: _dec('জাতীয়তা (যেমন BGD)', 'nationality'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _genderCtrl,
            decoration: _dec('লিঙ্গ', 'gender'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _issuingCountryCtrl,
            decoration: _dec('ইস্যুকারী দেশ (৩ অক্ষর)', 'issuingCountry'),
          ),
          const SizedBox(height: 12),
          _DatePickRow(
            label: 'জন্মতারিখ',
            labelKey: 'dateOfBirth',
            value: _dob,
            suggestedKeys: _suggestedKeys,
            onTap: _saving ? null : _pickDob,
          ),
          const SizedBox(height: 10),
          _DatePickRow(
            label: 'ইস্যুর তারিখ (ঐচ্ছিক)',
            labelKey: 'issueDate',
            value: _issue,
            suggestedKeys: _suggestedKeys,
            onTap: _saving ? null : _pickIssue,
          ),
          const SizedBox(height: 10),
          _DatePickRow(
            label: 'মেয়াদ শেষ',
            labelKey: 'expiryDate',
            value: _expiry,
            suggestedKeys: _suggestedKeys,
            onTap: _saving ? null : _pickExpiry,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _mrzCtrl,
            maxLines: 4,
            decoration: _dec('MRZ / মেশিন পাঠ্য (ঐচ্ছিক)', 'mrzRaw'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'নোট',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
          ),
          if (_rawOcrDisplay != null && _rawOcrDisplay!.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: ExpansionTile(
                initiallyExpanded: _showRawOcr,
                onExpansionChanged: (v) => setState(() => _showRawOcr = v),
                title: Text(
                  'স্ক্যান থেকে পুরো লেখা',
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: SelectableText(
                      _rawOcrDisplay!,
                      style: t.bodySmall?.copyWith(height: 1.4, fontFamily: 'monospace'),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_saving) ...[
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _uploadProgress > 0 ? _uploadProgress : null,
                minHeight: 6,
                backgroundColor: PbColors.pastelGreen.withValues(alpha: 0.35),
                color: PbColors.forest,
              ),
            ),
            const SizedBox(height: 8),
            Text('আপলোড ও সংরক্ষণ চলছে…', style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor)),
          ],
          const SizedBox(height: 28),
          PbScaleWrap(
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'অপেক্ষা করুন…' : 'তথ্য নিশ্চিত করে সংরক্ষণ করুন'),
            ),
          ),
        ],
      ),
    );
  }

  Color _chipColor(DocumentExpiryStatus s) {
    switch (s) {
      case DocumentExpiryStatus.expired:
        return PbColors.iconRed;
      case DocumentExpiryStatus.soonExpire:
        return PbColors.iconOrange;
      case DocumentExpiryStatus.active:
        return PbColors.iconGreen;
      case DocumentExpiryStatus.incomplete:
        return PbColors.textMuted;
    }
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({required this.fileName, required this.onView, required this.onDownload});

  final String? fileName;
  final VoidCallback? onView;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PbColors.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.attach_file_rounded, color: PbColors.iconGreen, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'সংযুক্ত: ${fileName ?? 'ফাইল'}',
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: PbColors.forest),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onView,
                  icon: const Icon(Icons.visibility_rounded, size: 20),
                  label: const Text('দেখুন'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onDownload,
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: const Text('ডাউনলোড'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DatePickRow extends StatelessWidget {
  const _DatePickRow({
    required this.label,
    required this.labelKey,
    required this.value,
    required this.suggestedKeys,
    required this.onTap,
  });

  final String label;
  final String labelKey;
  final DateTime? value;
  final Set<String> suggestedKeys;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final showBadge = suggestedKeys.contains(labelKey);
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
                    if (showBadge) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: PbColors.pastelTeal.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'স্ক্যান',
                          style: t.labelSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.iconTeal),
                        ),
                      ),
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
              Icon(Icons.calendar_month_rounded, color: PbColors.forest.withValues(alpha: 0.6)),
            ],
          ),
        ),
      ),
    );
  }
}
