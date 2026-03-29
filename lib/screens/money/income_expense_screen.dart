import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/data/expense_categories.dart';
import 'package:probashi_bondu/models/probashi_expense_entry.dart';
import 'package:probashi_bondu/services/probashi_expense_repository.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

/// হালকা খরচ ট্র্যাকার (আর্থিক অ্যাপ নয়)।
class IncomeExpenseScreen extends StatelessWidget {
  const IncomeExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProbashiExpenseRepository>(
      builder: (context, repo, _) {
        final now = DateTime.now();
        final monthTotal = repo.sumForMonth(now);

        return Scaffold(
          backgroundColor: PbColors.pageBackground,
          appBar: AppBar(title: const Text('প্রবাসে খরচ')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddSheet(context, repo),
            icon: const Icon(Icons.add_rounded),
            label: const Text('খরচ যোগ'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            children: [
              _MonthSummaryCard(
                total: monthTotal,
                monthLabel: formatBnFullDate(DateTime(now.year, now.month, 1)),
              ),
              const SizedBox(height: 20),
              Text(
                'সব লেনদেন',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: PbColors.forest,
                    ),
              ),
              const SizedBox(height: 12),
              if (repo.items.isEmpty)
                _EmptyExpense(onAdd: () => _openAddSheet(context, repo))
              else
                ...repo.items.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ExpenseCard(
                        entry: e,
                        onDelete: () async {
                          await repo.delete(e.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('মুছে ফেলা হয়েছে')),
                            );
                          }
                        },
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }

  static Future<void> _openAddSheet(BuildContext context, ProbashiExpenseRepository repo) async {
    final today = DateTime.now();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String category = kProbashiExpenseCategories.first;
    var date = today;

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
                        'নতুন খরচ',
                        style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'টাকার পরিমাণ',
                          hintText: 'যেমন ১৫০০',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: category,
                        decoration: const InputDecoration(labelText: 'বিভাগ'),
                        items: kProbashiExpenseCategories
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setSt(() => category = v ?? category),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        title: const Text('তারিখ'),
                        subtitle: Text(formatBnFullDate(date)),
                        trailing: const Icon(Icons.calendar_today_rounded),
                        onTap: () async {
                          final p = await showDatePicker(
                            context: ctx,
                            initialDate: date,
                            firstDate: DateTime(today.year - 2),
                            lastDate: DateTime(today.year + 1),
                          );
                          if (p != null) setSt(() => date = p);
                        },
                      ),
                      TextField(
                        controller: noteCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'নোট (ঐচ্ছিক)'),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () {
                          final v = double.tryParse(amountCtrl.text.replaceAll(',', '').trim());
                          if (v == null || v <= 0) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(content: Text('সঠিক পরিমাণ লিখুন')),
                            );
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
      final v = double.tryParse(amountCtrl.text.replaceAll(',', '').trim());
      if (v != null && v > 0) {
        await repo.add(
          amount: v,
          categoryBn: category,
          date: date,
          note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('খরচ যোগ হয়েছে')),
          );
        }
      }
    }
  }
}

class _MonthSummaryCard extends StatelessWidget {
  const _MonthSummaryCard({required this.total, required this.monthLabel});

  final double total;
  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            PbColors.forest.withValues(alpha: 0.92),
            PbColors.brandNavyLight.withValues(alpha: 0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: PbColors.forest.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'চলতি মাস · $monthLabel',
            style: t.labelLarge?.copyWith(color: PbColors.salam.withValues(alpha: 0.95), fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            formatBnMoney(total),
            style: t.headlineMedium?.copyWith(color: PbColors.onForest, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({required this.entry, required this.onDelete});

  final ProbashiExpenseEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: PbColors.badgeRed.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: PbColors.badgeRed),
      ),
      onDismissed: (_) => onDelete(),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onLongPress: () {
            showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('মুছবেন?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('না')),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onDelete();
                    },
                    child: const Text('হ্যাঁ'),
                  ),
                ],
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PbColors.cardStroke),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: PbColors.pastelOrange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.receipt_long_rounded, color: PbColors.iconOrange),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.categoryBn, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      Text(
                        formatBnFullDate(entry.date),
                        style: t.labelSmall?.copyWith(color: Theme.of(context).hintColor),
                      ),
                      if (entry.note != null && entry.note!.isNotEmpty)
                        Text(entry.note!, style: t.bodySmall?.copyWith(color: PbColors.textMuted)),
                    ],
                  ),
                ),
                Text(
                  formatBnMoney(entry.amount),
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyExpense extends StatelessWidget {
  const _EmptyExpense({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PbColors.cardStroke),
      ),
      child: Column(
        children: [
          Icon(Icons.savings_outlined, size: 48, color: PbColors.textMuted.withValues(alpha: 0.6)),
          const SizedBox(height: 12),
          Text(
            'এখনও কোনো খরচ নেই',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'দৈনন্দিন খরচ যোগ করে মাস শেষে ধারণা রাখুন।',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onAdd, child: const Text('প্রথম খরচ যোগ করুন')),
        ],
      ),
    );
  }
}
