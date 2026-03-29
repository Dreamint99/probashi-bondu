import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/data/vault_document_categories.dart';
import 'package:probashi_bondu/models/vault_item.dart';
import 'package:probashi_bondu/services/vault_repository.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/document_file_opener.dart';
import 'package:probashi_bondu/widgets/document_scan_source_sheet.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';
import 'package:share_plus/share_plus.dart';

class VaultItemDetailScreen extends StatefulWidget {
  const VaultItemDetailScreen({super.key, required this.item});

  final VaultItem item;

  @override
  State<VaultItemDetailScreen> createState() => _VaultItemDetailScreenState();
}

class _VaultItemDetailScreenState extends State<VaultItemDetailScreen> {
  late TextEditingController _labelCtrl;
  late TextEditingController _notesCtrl;
  late String _categoryKey;
  bool _saving = false;
  bool _uploadingBack = false;

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.item.label);
    _notesCtrl = TextEditingController(text: widget.item.notes ?? '');
    _categoryKey = widget.item.effectiveCategoryKey;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveMeta() async {
    final label = _labelCtrl.text.trim();
    if (label.isEmpty) {
      await pbShowBanglaAlert(context: context, title: 'নাম লাগবে', message: 'নথির নাম লিখুন।');
      return;
    }
    if (!mounted) return;
    setState(() => _saving = true);
    final repo = context.read<VaultRepository>();
    final err = await repo.updateVaultItem(
      widget.item.copyWith(
        label: label,
        categoryKey: _categoryKey,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        documentType: vaultCategoryLabelBn(_categoryKey),
      ),
    );
    if (mounted) setState(() => _saving = false);
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (err != null) {
      await pbShowBanglaAlert(context: context, title: 'সমস্যা', message: err);
    } else {
      await pbShowBanglaAlert(context: context, title: 'সংরক্ষিত', message: 'মেটাডেটা আপডেট হয়েছে।');
      if (!mounted) return;
      nav.pop(true);
    }
  }

  Future<void> _addBack() async {
    setState(() => _uploadingBack = true);
    try {
      final out = await showDocumentScanSourceSheet(context, titleBn: 'ব্যাক সাইড ছবি', allowPdf: false);
      if (!mounted) return;
      if (out.isCancelled || out.file == null) return;
      if (!mounted) return;
      final err = await context.read<VaultRepository>().attachBackToVaultItem(
            widget.item.id,
            bytes: out.file!.bytes,
            fileName: out.file!.fileName,
            extension: out.file!.extension,
          );
      if (!mounted) return;
      final nav = Navigator.of(context);
      if (err != null) {
        await pbShowBanglaAlert(context: context, title: 'সমস্যা', message: err);
      } else {
        await pbShowBanglaAlert(context: context, title: 'যোগ হয়েছে', message: 'ব্যাক সাইড সংযুক্ত।');
        if (!mounted) return;
        nav.pop(true);
      }
    } finally {
      if (mounted) setState(() => _uploadingBack = false);
    }
  }

  Future<void> _share(String? url) async {
    if (url == null || url.isEmpty) return;
    await SharePlus.instance.share(ShareParams(text: url));
  }

  Future<void> _delete() async {
    final ok = await pbShowBanglaConfirm(
      context: context,
      title: 'মুছবেন?',
      message: '«${widget.item.label}» স্থায়ীভাবে সরানো হবে।',
      confirmLabel: 'মুছুন',
    );
    if (!ok || !mounted) return;
    final err = await context.read<VaultRepository>().removeItem(widget.item.id);
    if (!mounted) return;
    if (err != null) {
      await pbShowBanglaAlert(context: context, title: 'সমস্যা', message: err);
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final v = widget.item;

    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(title: const Text('নথির বিবরণ')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _labelCtrl,
            decoration: const InputDecoration(
              labelText: 'নাম',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _categoryKey,
            decoration: const InputDecoration(
              labelText: 'বিভাগ',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
            items: kVaultCategoryEntries
                .map(
                  (e) => DropdownMenuItem(value: e.$1, child: Text(e.$2)),
                )
                .toList(),
            onChanged: (x) => setState(() => _categoryKey = x ?? kVaultCatOther),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _notesCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'নোট',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'আপলোড: ${formatBnFullDate(v.createdAt)}',
            style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor),
          ),
          const SizedBox(height: 20),
          Text('ফাইল', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (v.storageUrl != null)
            _ActionTile(
              icon: Icons.visibility_rounded,
              title: 'সামনের পাশ দেখুন',
              onTap: () => viewUserDocument(context, url: v.storageUrl!, fileName: v.label, mimeType: v.mimeType),
            ),
          if (v.storageUrl != null)
            _ActionTile(
              icon: Icons.share_rounded,
              title: 'লিংক শেয়ার',
              onTap: () => _share(v.storageUrl),
            ),
          if (v.backStorageUrl != null) ...[
            _ActionTile(
              icon: Icons.flip_to_back_rounded,
              title: 'ব্যাক সাইড দেখুন',
              onTap: () => viewUserDocument(
                context,
                url: v.backStorageUrl!,
                fileName: v.backFileName ?? 'back',
                mimeType: v.backMimeType,
              ),
            ),
            _ActionTile(
              icon: Icons.share_rounded,
              title: 'ব্যাক লিংক শেয়ার',
              onTap: () => _share(v.backStorageUrl),
            ),
          ] else
            OutlinedButton.icon(
              onPressed: _uploadingBack ? null : _addBack,
              icon: _uploadingBack
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add_rounded),
              label: Text(_uploadingBack ? 'আপলোড…' : 'ব্যাক সাইড যোগ করুন'),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _saveMeta,
            child: Text(_saving ? 'সংরক্ষণ…' : 'মেটাডেটা সংরক্ষণ'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('মুছে ফেলুন'),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: PbColors.cardStroke),
          ),
          leading: Icon(icon, color: PbColors.forest),
          title: Text(title),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        ),
      ),
    );
  }
}
