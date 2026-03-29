import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/navigation/main_shell.dart';
import 'package:probashi_bondu/screens/documents/trc_upload_screen.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/document_expiry_status.dart';
import 'package:probashi_bondu/utils/document_file_opener.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';

/// রেসিডেন্স / TRC মডিউল।
class TrcHubScreen extends StatelessWidget {
  const TrcHubScreen({super.key});

  bool _hasTrc(UserProfileStore s) {
    final p = s.savedProfile;
    if (p == null) return false;
    return p.trcExpiry != null || (p.trcTitle?.trim().isNotEmpty ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(title: const Text('রেসিডেন্স পারমিট')),
      body: Consumer<UserProfileStore>(
        builder: (context, store, _) {
          final has = _hasTrc(store);
          final p = store.savedProfile;
          final st = documentExpiryStatusFor(p?.trcExpiry);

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
                            color: PbColors.pastelGreen,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.badge_rounded, color: PbColors.iconGreen, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            has ? 'আপনার পারমিট' : 'পারমিট যোগ করুন',
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                          ),
                        ),
                      ],
                    ),
                    if (has) ...[
                      const SizedBox(height: 14),
                      _Row(icon: Icons.title_rounded, text: p?.trcTitle ?? '—'),
                      _Row(icon: Icons.numbers_rounded, text: p?.trcReference ?? 'রেফারেন্স নেই'),
                      _Row(
                        icon: Icons.event_rounded,
                        text: p?.trcExpiry != null ? formatBnFullDate(p!.trcExpiry!) : 'মেয়াদ সেট নেই',
                      ),
                      const SizedBox(height: 10),
                      Chip(
                        avatar: Icon(Icons.shield_outlined, size: 18, color: _c(st)),
                        label: Text('${documentExpiryLabelBn(st)} · ${expiryCountdownBn(p?.trcExpiry)}'),
                        backgroundColor: PbColors.pastelTeal.withValues(alpha: 0.35),
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      Text(
                        'কাজের পারমিট, আইডি বা রেসিডেন্স কার্ডের মেয়াদ মনে রাখুন। স্ক্যান ও সতর্কতা একসাথে।',
                        style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.4),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (has && (p?.trcStorageUrl != null && p!.trcStorageUrl!.isNotEmpty))
                OutlinedButton.icon(
                  onPressed: () async {
                    await viewUserDocument(
                      context,
                      url: p.trcStorageUrl!,
                      fileName: p.trcFileName,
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
                    MaterialPageRoute<void>(builder: (_) => const TrcUploadScreen()),
                  );
                },
                icon: const Icon(Icons.edit_note_rounded),
                label: Text(has ? 'সম্পাদনা / স্ক্যান' : 'যোগ করুন'),
              ),
              if (has) ...[
                const SizedBox(height: 24),
                Text('বিপদজনক অঞ্চল', style: t.labelLarge?.copyWith(color: PbColors.iconOrange, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await pbShowBanglaConfirm(
                      context: context,
                      title: 'পারমিটের তথ্য মুছবেন?',
                      message: 'ক্লাউড রেকর্ড ও ফাইল মুছে যাবে।',
                      confirmLabel: 'মুছুন',
                    );
                    if (!ok || !context.mounted) return;
                    final path = context.read<UserProfileStore>().savedProfile?.trcStoragePath;
                    await context.read<UserProfileStore>().clearTrcDocument(
                          storagePathToDelete: path,
                        );
                    if (!context.mounted) return;
                    await pbShowBanglaAlert(
                      context: context,
                      title: 'মুছে ফেলা হয়েছে',
                      message: 'পারমিটের তথ্য সরানো হয়েছে।',
                    );
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute<void>(builder: (_) => const MainShell()),
                      (r) => false,
                    );
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('পারমিট মুছুন'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Color _c(DocumentExpiryStatus s) {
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

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.text});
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
