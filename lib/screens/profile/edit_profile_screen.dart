import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/data/bd_districts.dart';
import 'package:probashi_bondu/data/countries_data.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/widgets/bn_country_search_sheet.dart';

void _copyDocumentFields(UserProfile from, UserProfile to) {
  to
    ..totalRemittanceBdt = from.totalRemittanceBdt
    ..passportExpiry = from.passportExpiry
    ..trcExpiry = from.trcExpiry
    ..passportNumber = from.passportNumber
    ..passportNameOnDocument = from.passportNameOnDocument
    ..passportDateOfBirth = from.passportDateOfBirth
    ..passportStorageUrl = from.passportStorageUrl
    ..passportStoragePath = from.passportStoragePath
    ..passportFileName = from.passportFileName
    ..trcTitle = from.trcTitle
    ..trcReference = from.trcReference
    ..trcStorageUrl = from.trcStorageUrl
    ..trcStoragePath = from.trcStoragePath
    ..trcFileName = from.trcFileName
    ..passportNationalityOnDocument = from.passportNationalityOnDocument
    ..passportGenderOnDocument = from.passportGenderOnDocument
    ..passportIssueDate = from.passportIssueDate
    ..passportIssuingCountry = from.passportIssuingCountry
    ..passportMrzRaw = from.passportMrzRaw
    ..passportDocumentNotes = from.passportDocumentNotes
    ..trcDocumentType = from.trcDocumentType
    ..trcFullNameOnDocument = from.trcFullNameOnDocument
    ..trcNationalityOnDocument = from.trcNationalityOnDocument
    ..trcSponsorOrEmployer = from.trcSponsorOrEmployer
    ..trcIssueDate = from.trcIssueDate
    ..trcCountry = from.trcCountry
    ..trcOccupation = from.trcOccupation
    ..trcDocumentNotes = from.trcDocumentNotes;
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late UserProfile _p;
  final _nameCtrl = TextEditingController();
  final _jobCtrl = TextEditingController();
  final _salaryCtrl = TextEditingController();
  final _remitCtrl = TextEditingController();
  final _tripsCtrl = TextEditingController();
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final store = context.read<UserProfileStore>();
    _p = (store.savedProfile ?? UserProfile()).copy();
    _syncCtrls();
  }

  void _syncCtrls() {
    _nameCtrl.text = _p.fullName;
    _jobCtrl.text = _p.jobTitle;
    _salaryCtrl.text = _p.monthlySalary != null ? _p.monthlySalary!.toString() : '';
    _remitCtrl.text = _p.remittanceLastMonthBdt != null ? _p.remittanceLastMonthBdt!.toString() : '';
    _tripsCtrl.text = toBnNumeral(_p.tripsHomeCount);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _jobCtrl.dispose();
    _salaryCtrl.dispose();
    _remitCtrl.dispose();
    _tripsCtrl.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate({
    required String title,
    required DateTime? current,
    required void Function(DateTime?) onSet,
    required DateTime first,
    required DateTime last,
    bool allowClear = false,
  }) async {
    if (allowClear && current != null) {
      final go = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Material(
              borderRadius: BorderRadius.circular(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('তারিখ বদলান'),
                    onTap: () => Navigator.pop(ctx, 'pick'),
                  ),
                  ListTile(
                    title: const Text('সরান'),
                    onTap: () => Navigator.pop(ctx, 'clear'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      if (go == 'clear') {
        onSet(null);
        _markDirty();
        setState(() {});
        return;
      }
      if (go != 'pick') return;
    }
    if (!mounted) return;
    final d = await showDatePicker(
      context: context,
      helpText: title,
      initialDate: current ?? DateTime.now(),
      firstDate: first,
      lastDate: last,
    );
    if (d != null) {
      onSet(d);
      _markDirty();
      setState(() {});
    }
  }

  Future<void> _save() async {
    _p.fullName = _nameCtrl.text.trim();
    _p.jobTitle = _jobCtrl.text.trim();
    _p.monthlySalary = double.tryParse(_salaryCtrl.text.replaceAll(',', '.'));
    _p.remittanceLastMonthBdt = double.tryParse(_remitCtrl.text.replaceAll(',', '.'));
    final tripsBn = _tripsCtrl.text.trim();
    if (tripsBn.isEmpty) {
      _p.tripsHomeCount = 0;
    } else {
      final latin = tripsBn.replaceAllMapped(RegExp(r'[০-৯]'), (m) {
        const bn = '০১২৩৪৫৬৭৮৯';
        final i = bn.indexOf(m.group(0)!);
        return i >= 0 ? '$i' : m.group(0)!;
      });
      _p.tripsHomeCount = int.tryParse(latin.replaceAll(RegExp(r'[^\d]'), '')) ?? _p.tripsHomeCount;
    }

    if (_p.fullName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('নাম লিখুন')));
      return;
    }

    final store = context.read<UserProfileStore>();
    final prev = store.savedProfile;
    final out = _p.copy();
    if (prev != null) _copyDocumentFields(prev, out);

    await store.saveProfile(out);
    if (!mounted) return;
    setState(() => _dirty = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('সংরক্ষিত হয়েছে'), behavior: SnackBarBehavior.floating),
    );
    Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscard() async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('সংরক্ষণ হয়নি'),
        content: const Text('বের হলে পরিবর্তন হারিয়ে যাবে।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('থাকুন')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('বের হন')),
        ],
      ),
    );
    return r ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final needDistrict = isBangladeshNationality(_p.nationality);
    final today = DateTime.now();
    final lastDate = DateTime(today.year + 2, 12, 31);

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: PbColors.pageBackground,
        appBar: AppBar(
          title: const Text('এডিট প্রোফাইল'),
          centerTitle: false,
          actions: [
            TextButton(
              onPressed: _save,
              child: const Text('সংরক্ষণ', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _SectionTitle(title: 'মৌলিক', subtitle: 'নাম ও পরিচয়'),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'পুরো নাম',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => _markDirty(),
            ),
            const SizedBox(height: 12),
            _dateRow(
              context,
              label: 'জন্মতারিখ',
              value: _p.dateOfBirth,
              onTap: () => _pickDate(
                title: 'জন্মতারিখ',
                current: _p.dateOfBirth,
                onSet: (d) => _p.dateOfBirth = d,
                first: DateTime(1940),
                last: today,
              ),
            ),
            const SizedBox(height: 8),
            Text('লিঙ্গ', style: t.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['পুরুষ', 'মহিলা', 'অন্যান্য'].map((g) {
                final sel = _p.gender == g;
                return ChoiceChip(
                  label: Text(g),
                  selected: sel,
                  onSelected: (_) {
                    setState(() {
                      _p.gender = g;
                      _dirty = true;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            _SectionTitle(title: 'অবস্থান', subtitle: 'দেশ ও জাতীয়তা'),
            _countryRow(context, label: 'বর্তমান দেশ', value: _p.currentCountry, onPick: (v) {
              setState(() {
                _p.currentCountry = v;
                _markDirty();
              });
            }),
            const SizedBox(height: 10),
            _countryRow(context, label: 'জাতীয়তা', value: _p.nationality, onPick: (v) {
              setState(() {
                _p.nationality = v;
                if (!isBangladeshNationality(v)) _p.district = null;
                _markDirty();
              });
            }),
            if (needDistrict) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _p.district != null && kBdDistricts.contains(_p.district) ? _p.district : null,
                decoration: const InputDecoration(
                  labelText: 'জেলা',
                  border: OutlineInputBorder(),
                ),
                items: kBdDistricts.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) {
                  setState(() {
                    _p.district = v;
                    _markDirty();
                  });
                },
              ),
            ],
            const SizedBox(height: 22),
            _SectionTitle(title: 'ব্যক্তিগত', subtitle: 'ধর্ম'),
            DropdownButtonFormField<String>(
              value: ['ইসলাম', 'হিন্দু', 'বৌদ্ধ', 'খ্রিস্টান', 'অন্যান্য'].contains(_p.religion) ? _p.religion : null,
              decoration: const InputDecoration(
                labelText: 'ধর্ম',
                border: OutlineInputBorder(),
              ),
              items: ['ইসলাম', 'হিন্দু', 'বৌদ্ধ', 'খ্রিস্টান', 'অন্যান্য']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _p.religion = v;
                  _markDirty();
                });
              },
            ),
            const SizedBox(height: 22),
            _SectionTitle(title: 'প্রবাস', subtitle: 'তারিখ ও পরিকল্পনা'),
            _dateRow(
              context,
              label: 'প্রবাস শুরু',
              value: _p.firstArrivalAbroad,
              onTap: () => _pickDate(
                title: 'প্রবাস শুরু',
                current: _p.firstArrivalAbroad,
                onSet: (d) => _p.firstArrivalAbroad = d,
                first: DateTime(1970),
                last: lastDate,
              ),
            ),
            const SizedBox(height: 8),
            _dateRow(
              context,
              label: 'শেষ বাংলা সফর',
              value: _p.lastVisitHome,
              onTap: () => _pickDate(
                title: 'শেষ বাংলা সফর',
                current: _p.lastVisitHome,
                onSet: (d) => _p.lastVisitHome = d,
                first: DateTime(1970),
                last: lastDate,
              ),
            ),
            const SizedBox(height: 8),
            _dateRow(
              context,
              label: 'পরবর্তী যাত্রা (ঐচ্ছিক)',
              value: _p.plannedNextMove,
              onTap: () => _pickDate(
                title: 'পরবর্তী যাত্রা',
                current: _p.plannedNextMove,
                onSet: (d) => _p.plannedNextMove = d,
                first: DateTime(today.year - 1),
                last: lastDate,
                allowClear: true,
              ),
            ),
            const SizedBox(height: 22),
            _SectionTitle(title: 'কর্ম ও অর্থ', subtitle: 'চাকরি ও রেমিট্যান্স'),
            TextField(
              controller: _jobCtrl,
              decoration: const InputDecoration(
                labelText: 'চাকরির ধরন / পদ',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _markDirty(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _salaryCtrl,
              decoration: const InputDecoration(
                labelText: 'মাসিক বেতন (ঐচ্ছিক)',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
              onChanged: (_) => _markDirty(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _remitCtrl,
              decoration: const InputDecoration(
                labelText: 'গত মাসে পাঠানো (টাকা, ঐচ্ছিক)',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
              onChanged: (_) => _markDirty(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tripsCtrl,
              decoration: const InputDecoration(
                labelText: 'দেশে গেছেন (বার)',
                border: OutlineInputBorder(),
                hintText: 'যেমন: ৩',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[০-৯0-9]'))],
              onChanged: (_) => _markDirty(),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text('সংরক্ষণ করুন', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateRow(
    BuildContext context, {
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: PbColors.cardStroke),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: t.labelMedium?.copyWith(color: PbColors.textMuted, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      value == null ? 'নির্বাচন করুন' : formatBnFullDate(value),
                      style: t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: value == null ? Theme.of(context).hintColor : PbColors.forest,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.calendar_month_rounded, color: PbColors.forest.withValues(alpha: 0.55)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countryRow(
    BuildContext context, {
    required String label,
    required String? value,
    required void Function(String) onPick,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () async {
          final v = await showBnCountrySearchSheet(context);
          if (v != null) onPick(v);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: PbColors.cardStroke),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: PbColors.textMuted, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      value ?? 'খুঁজে বেছে নিন',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: value == null ? Theme.of(context).hintColor : PbColors.forest,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.public_rounded, color: PbColors.forest.withValues(alpha: 0.55)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.titleSmall?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w900)),
          Text(subtitle, style: t.labelSmall?.copyWith(color: PbColors.textMuted, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
