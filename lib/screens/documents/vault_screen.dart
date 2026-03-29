import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/data/vault_document_categories.dart';
import 'package:probashi_bondu/models/vault_item.dart';
import 'package:probashi_bondu/screens/documents/vault_item_detail_screen.dart';
import 'package:probashi_bondu/services/vault_repository.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/document_file_opener.dart';
import 'package:probashi_bondu/widgets/document_scan_source_sheet.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';

String _formatFileSizeBn(int? bytes) {
  if (bytes == null) return '';
  if (bytes < 1024) return '${toBnNumeral(bytes)} বাইট';
  if (bytes < 1024 * 1024) {
    final kb = (bytes / 1024).round();
    return '${toBnNumeral(kb)} কেবি';
  }
  final mb = (bytes / (1024 * 1024)).toStringAsFixed(1);
  return '$mb মেবি';
}

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _filterKey;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<VaultItem> _filter(List<VaultItem> all) {
    return all.where((v) {
      if (_filterKey != null && v.effectiveCategoryKey != _filterKey) return false;
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return v.label.toLowerCase().contains(q) || (v.notes?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Future<void> _openAddFlow() async {
    String cat = kVaultCatOther;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: StatefulBuilder(
              builder: (context, setModal) {
                return Material(
                  borderRadius: BorderRadius.circular(22),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'নতুন নথি',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: cat,
                          decoration: const InputDecoration(
                            labelText: 'বিভাগ',
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                          ),
                          items: kVaultCategoryEntries
                              .map((e) => DropdownMenuItem(value: e.$1, child: Text(e.$2)))
                              .toList(),
                          onChanged: (v) => setModal(() => cat = v ?? kVaultCatOther),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () async {
                            Navigator.pop(ctx);
                            await _pickAndUpload(categoryKey: cat);
                          },
                          child: const Text('ছবি বা নথি বেছে নিন'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickAndUpload({required String categoryKey}) async {
    final out = await showDocumentScanSourceSheet(context, titleBn: 'নথি আপলোড');
    if (!mounted) return;
    if (out.isCancelled || out.file == null) return;

    final repo = context.read<VaultRepository>();
    if (repo.hasSimilarVaultLabel(out.file!.fileName)) {
      final go = await pbShowBanglaConfirm(
        context: context,
        title: 'একই নাম?',
        message: 'একই ফাইলনাম আগে থাকতে পারে। তবু যোগ করবেন?',
        confirmLabel: 'যোগ করুন',
      );
      if (!go) return;
    }

    final err = await repo.addVaultDocument(
      bytes: out.file!.bytes,
      fileName: out.file!.fileName,
      extension: out.file!.extension,
      categoryKey: categoryKey,
      legacyDocumentTypeLabel: vaultCategoryLabelBn(categoryKey),
    );
    if (!mounted) return;
    if (err != null) {
      await pbShowBanglaAlert(context: context, title: 'সমস্যা', message: err);
    }
  }

  Future<void> _openDetail(VaultItem v) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => VaultItemDetailScreen(item: v)),
    );
    if (changed == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('সিকিউর ভল্ট'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddFlow(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('নথি যোগ'),
      ),
      body: Consumer<VaultRepository>(
        builder: (context, repo, _) {
          final filtered = _filter(repo.items.toList());
          return CustomScrollView(
            slivers: [
              if (repo.isUploading)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('আপলোড চলছে…', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: repo.uploadProgress > 0 ? repo.uploadProgress : null,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'নিরাপদ নথি সংরক্ষণ',
                        style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'লগইন ও ফায়ারবেস চালু থাকলে ক্লাউড ব্যাকআপ। বিভাগ ও খোঁজে দ্রুত পাবেন।',
                        style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.35),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (s) => setState(() => _query = s),
                        decoration: InputDecoration(
                          hintText: 'খোঁজ…',
                          prefixIcon: const Icon(Icons.search_rounded),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: const Text('সব'),
                                selected: _filterKey == null,
                                onSelected: (_) => setState(() => _filterKey = null),
                              ),
                            ),
                            ...kVaultCategoryEntries.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(e.$2),
                                  selected: _filterKey == e.$1,
                                  onSelected: (_) => setState(() => _filterKey = e.$1),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.folder_special_outlined, size: 72, color: PbColors.forest.withValues(alpha: 0.25)),
                        const SizedBox(height: 16),
                        Text(
                          repo.items.isEmpty ? 'এখনও কোনো নথি নেই' : 'কোনো ফলাফল নেই',
                          style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          repo.items.isEmpty
                              ? 'পাসপোর্ট, ভিসা, চুক্তি — যেকোনো গুরুত্বপূর্ণ ফাইল এখানে রাখুন।'
                              : 'অন্য বিভাগ বা খোঁজ শব্দ চেষ্টা করুন।',
                          textAlign: TextAlign.center,
                          style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _openAddFlow,
                          icon: const Icon(Icons.upload_rounded),
                          label: const Text('নথি যোগ করুন'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final v = filtered[i];
                        final cat = vaultCategoryLabelBn(v.effectiveCategoryKey);
                        final sizeLine = v.bytesHint != null ? _formatFileSizeBn(v.bytesHint) : '';
                        final meta = [cat, if (sizeLine.isNotEmpty) sizeLine, formatBnFullDate(v.createdAt)].join(' · ');
                        final url = v.storageUrl;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _openDetail(v),
                              child: Ink(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: PbColors.cardStroke),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: PbColors.pastelPurple,
                                              borderRadius: BorderRadius.circular(14),
                                            ),
                                            child: Icon(
                                              v.mimeType?.toLowerCase() == 'pdf'
                                                  ? Icons.picture_as_pdf_rounded
                                                  : Icons.description_rounded,
                                              color: PbColors.iconPurple,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  v.label,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(meta, style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor)),
                                              ],
                                            ),
                                          ),
                                          Icon(Icons.chevron_right_rounded, color: PbColors.textMuted.withValues(alpha: 0.6)),
                                        ],
                                      ),
                                      if (v.notes != null && v.notes!.trim().isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        Text(
                                          v.notes!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: t.bodySmall?.copyWith(height: 1.3),
                                        ),
                                      ],
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          if (url != null)
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                onPressed: repo.isUploading
                                                    ? null
                                                    : () async {
                                                        await viewUserDocument(
                                                          context,
                                                          url: url,
                                                          fileName: v.label,
                                                          mimeType: v.mimeType,
                                                        );
                                                      },
                                                icon: const Icon(Icons.visibility_rounded, size: 18),
                                                label: const Text('দেখুন'),
                                              ),
                                            ),
                                          if (url != null) const SizedBox(width: 8),
                                          Expanded(
                                            child: OutlinedButton.icon(
                                              onPressed: repo.isUploading
                                                  ? null
                                                  : () async {
                                                      if (url != null) {
                                                        final ok = await openDocumentUrlExternally(url);
                                                        if (!context.mounted) return;
                                                        if (!ok) {
                                                          await pbShowBanglaAlert(
                                                            context: context,
                                                            title: 'খোলা যায়নি',
                                                            message: 'ডাউনলোড বা ব্রাউজার চেক করুন।',
                                                          );
                                                        }
                                                      }
                                                    },
                                              icon: const Icon(Icons.download_rounded, size: 18),
                                              label: const Text('ডাউনলোড'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: filtered.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
