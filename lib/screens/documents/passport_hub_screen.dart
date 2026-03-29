import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/screens/documents/passport_ocr_confirm_screen.dart';
import 'package:probashi_bondu/screens/documents/passport_upload_screen.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/document_expiry_status.dart';
import 'package:probashi_bondu/utils/document_file_opener.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';

/// পাসপোর্ট মডিউল — সারাংশ, মেয়াদ, দ্রুত কাজ।
class PassportHubScreen extends StatelessWidget {
  const PassportHubScreen({super.key});

  bool _hasPassport(UserProfileStore s) {
    final p = s.savedProfile;
    if (p == null) return false;
    return (p.passportNumber?.trim().isNotEmpty ?? false) || p.passportExpiry != null;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(title: const Text('পাসপোর্ট')),
      body: Consumer<UserProfileStore>(
        builder: (context, store, _) {
          final has = _hasPassport(store);
          final p = store.savedProfile;
          final st = documentExpiryStatusFor(p?.passportExpiry);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: PbColors.cardStroke),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 6)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: PbColors.pastelBlue,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.menu_book_rounded, color: PbColors.iconBlue, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            has ? 'আপনার পাসপোর্ট' : 'পাসপোর্ট যোগ করুন',
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                          ),
                        ),
                      ],
                    ),
                    if (has) ...[
                      const SizedBox(height: 14),
                      _InfoRow(icon: Icons.badge_outlined, text: p?.passportNumber ?? '—'),
                      _InfoRow(icon: Icons.person_outline, text: p?.passportNameOnDocument ?? '—'),
                      _InfoRow(
                        icon: Icons.event_rounded,
                        text: p?.passportExpiry != null ? formatBnFullDate(p!.passportExpiry!) : 'মেয়াদ সেট নেই',
                      ),
                      const SizedBox(height: 10),
                      Chip(
                        avatar: Icon(Icons.shield_outlined, size: 18, color: _statusColor(st)),
                        label: Text('${documentExpiryLabelBn(st)} · ${expiryCountdownBn(p?.passportExpiry)}'),
                        backgroundColor: PbColors.brandCreamDeep.withValues(alpha: 0.6),
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      Text(
                        'প্রবাসে পাসপোর্ট সবচেয়ে গুরুত্বপূর্ণ নথি। স্ক্যান বা হাতে তথ্য রাখুন।',
                        style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.4),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (has && (p?.passportStorageUrl != null && p!.passportStorageUrl!.isNotEmpty))
                OutlinedButton.icon(
                  onPressed: () async {
                    await viewUserDocument(
                      context,
                      url: p.passportStorageUrl!,
                      fileName: p.passportFileName,
                      mimeType: null,
                    );
                  },
                  icon: const Icon(Icons.visibility_rounded),
                  label: const Text('সংযুক্ত ফাইল দেখুন'),
                ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PassportUploadScreen()),
                  );
                },
                icon: const Icon(Icons.document_scanner_rounded),
                label: Text(has ? 'নতুন স্ক্যান / ফাইল' : 'স্ক্যান বা আপলোড'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PassportOcrConfirmScreen()),
                  );
                },
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text('তথ্য সম্পাদনা'),
              ),
              if (has) ...[
                const SizedBox(height: 24),
                Text(
                  'বিপদজনক অঞ্চল',
                  style: t.labelLarge?.copyWith(color: PbColors.iconOrange, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await pbShowBanglaConfirm(
                      context: context,
                      title: 'পাসপোর্ট তথ্য মুছবেন?',
                      message: 'ফায়ারবেসে থাকা পাসপোর্ট রেকর্ড ও ফাইল মুছে যাবে।',
                      confirmLabel: 'মুছুন',
                    );
                    if (!ok || !context.mounted) return;
                    final path = context.read<UserProfileStore>().savedProfile?.passportStoragePath;
                    await context.read<UserProfileStore>().clearPassportDocument(
                          storagePathToDelete: path,
                        );
                    if (context.mounted) {
                      await pbShowBanglaAlert(
                        context: context,
                        title: 'মুছে ফেলা হয়েছে',
                        message: 'পাসপোর্ট তথ্য সরানো হয়েছে।',
                      );
                    }
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('পাসপোর্ট তথ্য মুছুন'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Color _statusColor(DocumentExpiryStatus s) {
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: PbColors.forestMuted),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.3))),
        ],
      ),
    );
  }
}
