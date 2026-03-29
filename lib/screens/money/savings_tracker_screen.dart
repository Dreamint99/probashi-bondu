import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/models/savings_goal_entry.dart';
import 'package:probashi_bondu/services/savings_goal_repository.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

/// সরল সঞ্চয় লক্ষ্য ও অগ্রগতি।
class SavingsTrackerScreen extends StatelessWidget {
  const SavingsTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SavingsGoalRepository>(
      builder: (context, repo, _) {
        return Scaffold(
          backgroundColor: PbColors.pageBackground,
          appBar: AppBar(title: const Text('সঞ্চয় লক্ষ্য')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddGoal(context, repo),
            icon: const Icon(Icons.flag_rounded),
            label: const Text('নতুন লক্ষ্য'),
          ),
          body: repo.items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.savings_rounded, size: 56, color: PbColors.textMuted.withValues(alpha: 0.5)),
                        const SizedBox(height: 16),
                        Text(
                          'কোনো লক্ষ্য নেই',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'জরুরি তহবিল বা দেশে যাওয়ার জন্য ছোট লক্ষ্য সেট করুন।',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: () => _openAddGoal(context, repo),
                          child: const Text('লক্ষ্য যোগ করুন'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  itemCount: repo.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, i) {
                    final g = repo.items[i];
                    return _GoalCard(
                      goal: g,
                      onUpdateSaved: () => _openUpdateSaved(context, repo, g),
                      onDelete: () => _confirmDelete(context, repo, g),
                    );
                  },
                ),
        );
      },
    );
  }

  static Future<void> _openAddGoal(BuildContext context, SavingsGoalRepository repo) async {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('নতুন লক্ষ্য'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'লক্ষ্যের নাম'),
              ),
              TextField(
                controller: targetCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'লক্ষ্য টাকা'),
              ),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'নোট (ঐচ্ছিক)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('বাতিল')),
          FilledButton(
            onPressed: () {
              final t = double.tryParse(targetCtrl.text.replaceAll(',', '').trim());
              if (titleCtrl.text.trim().isEmpty || t == null || t <= 0) {
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('সঠিক তথ্য দিন')));
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('যোগ করুন'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      final t = double.tryParse(targetCtrl.text.replaceAll(',', '').trim());
      if (t != null && t > 0) {
        await repo.addGoal(
          titleBn: titleCtrl.text.trim(),
          targetBdt: t,
          note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('লক্ষ্য যোগ হয়েছে')));
        }
      }
    }
  }

  static Future<void> _openUpdateSaved(BuildContext context, SavingsGoalRepository repo, SavingsGoalEntry g) async {
    final ctrl = TextEditingController(text: g.savedBdt.toStringAsFixed(0));

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(g.titleBn),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'জমা হয়েছে (টাকা)',
            helperText: 'এখন পর্যন্ত কত জমা করেছেন',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('বাতিল')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('সংরক্ষণ'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      final v = double.tryParse(ctrl.text.replaceAll(',', '').trim());
      if (v != null && v >= 0) {
        await repo.updateSaved(g.id, v);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('আপডেট হয়েছে')));
        }
      }
    }
  }

  static Future<void> _confirmDelete(BuildContext context, SavingsGoalRepository repo, SavingsGoalEntry g) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('মুছবেন?'),
        content: Text(g.titleBn),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('না')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('হ্যাঁ')),
        ],
      ),
    );
    if (ok == true) {
      await repo.delete(g.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('মুছে ফেলা হয়েছে')));
      }
    }
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.onUpdateSaved,
    required this.onDelete,
  });

  final SavingsGoalEntry goal;
  final VoidCallback onUpdateSaved;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = goal.progress.clamp(0.0, 1.0);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onUpdateSaved,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: PbColors.cardStroke),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 5)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(goal.titleBn, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    color: PbColors.textMuted,
                  ),
                ],
              ),
              if (goal.note != null && goal.note!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(goal.note!, style: t.bodySmall?.copyWith(color: PbColors.textMuted)),
                ),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: p,
                  minHeight: 10,
                  backgroundColor: PbColors.brandCreamDeep,
                  color: PbColors.brandGreen,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatBnMoney(goal.savedBdt),
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                  ),
                  Text(
                    '/ ${formatBnMoney(goal.targetBdt)}',
                    style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'ট্যাপ করে জমার পরিমাণ আপডেট করুন',
                style: t.labelSmall?.copyWith(color: PbColors.brandGreen, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
