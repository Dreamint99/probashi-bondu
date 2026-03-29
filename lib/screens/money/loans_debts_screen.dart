import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/models/loan_ledger_entry.dart';
import 'package:probashi_bondu/services/loan_ledger_repository.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

/// ধার দেওয়া / নেওয়া — আংশিক পরিশোধ সহ।
class LoansDebtsScreen extends StatelessWidget {
  const LoansDebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LoanLedgerRepository>(
      builder: (context, repo, _) {
        final recv = repo.receivables;
        final pay = repo.payables;
        final settled = repo.items.where((e) => e.isSettled).toList();

        return Scaffold(
          backgroundColor: PbColors.pageBackground,
          appBar: AppBar(title: const Text('পাওনা ও দেনা')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAdd(context, repo),
            icon: const Icon(Icons.add_rounded),
            label: const Text('নতুন হিসাব'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            children: [
              if (recv.isNotEmpty) ...[
                _SectionHeader(title: 'আমার পাওনা', subtitle: 'যাদের আমি টাকা ধার দিয়েছি'),
                ...recv.map((e) => _LoanTile(entry: e, repo: repo)),
                const SizedBox(height: 20),
              ],
              if (pay.isNotEmpty) ...[
                _SectionHeader(title: 'আমার দেনা', subtitle: 'যাদের কাছে আমি ধার নিয়েছি'),
                ...pay.map((e) => _LoanTile(entry: e, repo: repo)),
                const SizedBox(height: 20),
              ],
              if (settled.isNotEmpty) ...[
                _SectionHeader(title: 'শেষ হয়েছে', subtitle: 'সম্পূর্ণ পরিশোধ'),
                ...settled.map((e) => _LoanTile(entry: e, repo: repo, dimmed: true)),
              ],
              if (repo.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Column(
                    children: [
                      Icon(Icons.handshake_outlined, size: 56, color: PbColors.textMuted.withValues(alpha: 0.5)),
                      const SizedBox(height: 16),
                      Text(
                        'কোনো হিসাব নেই',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'বন্ধু বা আত্মীয়ের সাথে ধার দেওয়া-নেওয়া এখানে রাখুন।',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => _openAdd(context, repo),
                        child: const Text('হিসাব যোগ করুন'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> _openAdd(BuildContext context, LoanLedgerRepository repo) async {
    final nameCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var iAmLender = true;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSt) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: PbColors.cardStroke),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'নতুন হিসাব',
                        style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: 'নাম / পরিচয়'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: amtCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'মোট টাকা'),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('আমি ধার দিয়েছি'), icon: Icon(Icons.north_east_rounded)),
                          ButtonSegment(value: false, label: Text('আমি ধার নিয়েছি'), icon: Icon(Icons.south_west_rounded)),
                        ],
                        selected: {iAmLender},
                        onSelectionChanged: (s) => setSt(() => iAmLender = s.first),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: noteCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'নোট (ঐচ্ছিক)'),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () {
                          final a = double.tryParse(amtCtrl.text.replaceAll(',', '').trim());
                          if (nameCtrl.text.trim().isEmpty || a == null || a <= 0) {
                            ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('সঠিক তথ্য দিন')));
                            return;
                          }
                          Navigator.pop(ctx, true);
                        },
                        child: const Text('সংরক্ষণ'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (ok == true && context.mounted) {
      final a = double.tryParse(amtCtrl.text.replaceAll(',', '').trim());
      if (a != null && a > 0) {
        await repo.addEntry(
          personName: nameCtrl.text.trim(),
          iAmLender: iAmLender,
          principalBdt: a,
          note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('যোগ হয়েছে')));
        }
      }
    }
  }

  static Future<void> _openPartialPay(BuildContext context, LoanLedgerRepository repo, LoanLedgerEntry e) async {
    if (e.isSettled) return;
    final ctrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(e.personName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('বাকি: ${formatBnMoney(e.remainingBdt)}'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'এখন পরিশোধ (টাকা)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('বাতিল')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('যোগ করুন')),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      final v = double.tryParse(ctrl.text.replaceAll(',', '').trim());
      if (v != null && v > 0) {
        await repo.addRepayment(e.id, v);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('পরিশোধ রেকর্ড হয়েছে')));
        }
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor)),
        ],
      ),
    );
  }
}

class _LoanTile extends StatelessWidget {
  const _LoanTile({required this.entry, required this.repo, this.dimmed = false});

  final LoanLedgerEntry entry;
  final LoanLedgerRepository repo;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final e = entry;
    final color = e.iAmLender ? PbColors.pastelGreen : PbColors.pastelOrange;
    final fg = e.iAmLender ? PbColors.iconGreen : PbColors.iconOrange;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: dimmed ? 0.65 : 1,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PbColors.cardStroke),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.035), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                      child: Icon(e.iAmLender ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: fg),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.personName, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                          Text(
                            e.iAmLender ? 'আমার পাওনা' : 'আমার দেনা',
                            style: t.labelSmall?.copyWith(color: fg, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('মুছবেন?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('না')),
                              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('হ্যাঁ')),
                            ],
                          ),
                        );
                        if (ok == true) {
                          await repo.delete(e.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('মুছে ফেলা হয়েছে')));
                          }
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: PbColors.textMuted,
                    ),
                  ],
                ),
                if (e.note != null && e.note!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(e.note!, style: t.bodySmall?.copyWith(color: PbColors.textMuted)),
                  ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('মোট ${formatBnMoney(e.principalBdt)}', style: t.labelMedium),
                    Text(
                      e.isSettled ? 'সম্পন্ন' : 'বাকি ${formatBnMoney(e.remainingBdt)}',
                      style: t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: e.isSettled ? PbColors.brandGreen : PbColors.forest,
                      ),
                    ),
                  ],
                ),
                if (!e.isSettled) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => LoansDebtsScreen._openPartialPay(context, repo, e),
                      icon: const Icon(Icons.payments_rounded),
                      label: const Text('অংশ পরিশোধ'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
