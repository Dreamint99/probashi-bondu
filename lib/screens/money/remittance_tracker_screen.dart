import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/models/remittance_entry.dart';
import 'package:probashi_bondu/services/remittance_repository.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';

class RemittanceTrackerScreen extends StatelessWidget {
  const RemittanceTrackerScreen({super.key});

  Future<void> _openAddSheet(BuildContext context) async {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final result = await showModalBottomSheet<_RemitDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final pad = MediaQuery.viewInsetsOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: pad),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: PbColors.cardStroke,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'নতুন রেমিট্যান্স',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        color: PbColors.forest,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'যে টাকা পাঠিয়েছেন, তার পরিমাণ লিখুন (বাংলাদেশি টাকায়)।',
                  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: Theme.of(ctx).hintColor),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'পরিমাণ (৳)',
                    hintText: 'যেমন ২৫০০০',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'মন্তব্য (ঐচ্ছিক)',
                    hintText: 'ব্যাংক, চ্যানেল বা বিশেষ নোট',
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    final v = double.tryParse(amountCtrl.text.replaceAll(',', '').trim());
                    if (v == null || v <= 0) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('সঠিক পরিমাণ লিখুন')),
                      );
                      return;
                    }
                    final n = noteCtrl.text.trim();
                    Navigator.pop(
                      ctx,
                      _RemitDraft(amountBdt: v, note: n.isEmpty ? null : n),
                    );
                  },
                  child: const Text('সংরক্ষণ করুন'),
                ),
              ],
            ),
          ),
        );
      },
    );

    amountCtrl.dispose();
    noteCtrl.dispose();
    if (result == null || !context.mounted) return;

    await context.read<RemittanceRepository>().addEntry(amountBdt: result.amountBdt, note: result.note);
    if (context.mounted) {
      await pbShowBanglaAlert(
        context: context,
        title: 'সংরক্ষিত হয়েছে',
        message: 'রেমিট্যান্স যোগ হয়েছে। হোম স্ক্রিনের কার্ডেও দেখা যাবে।',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(title: const Text('রেমিট্যান্স ট্র্যাকার')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('নতুন এন্ট্রি'),
      ),
      body: Consumer<RemittanceRepository>(
        builder: (context, repo, _) {
          if (repo.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: PbColors.pastelGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(Icons.send_rounded, size: 48, color: PbColors.iconGreen),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'এখনও কিছু যোগ করেননি',
                      textAlign: TextAlign.center,
                      style: t.titleMedium?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'প্রতিবার টাকা পাঠালে এখানে লিখে রাখুন—হোমে মোট ও চলতি মাস দেখা যাবে।',
                      textAlign: TextAlign.center,
                      style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.35),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            itemCount: repo.items.length,
            itemBuilder: (context, i) {
              final RemittanceEntry e = repo.items[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: PbColors.cardStroke),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    leading: CircleAvatar(
                      backgroundColor: PbColors.pastelGreen,
                      child: Icon(Icons.payments_rounded, color: PbColors.iconGreen, size: 22),
                    ),
                    title: Text(
                      formatBnMoney(e.amountBdt),
                      style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                    ),
                    subtitle: e.note != null && e.note!.isNotEmpty
                        ? Text(e.note!, maxLines: 2, overflow: TextOverflow.ellipsis)
                        : Text(formatBnFullDate(e.sentAt), style: t.bodySmall),
                    trailing: Text(
                      formatBnFullDate(e.sentAt),
                      style: t.labelSmall?.copyWith(color: Theme.of(context).hintColor),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _RemitDraft {
  const _RemitDraft({required this.amountBdt, this.note});
  final double amountBdt;
  final String? note;
}
