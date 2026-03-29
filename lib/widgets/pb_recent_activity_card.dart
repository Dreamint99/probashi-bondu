import 'package:flutter/material.dart';
import 'package:probashi_bondu/services/probashi_expense_repository.dart';
import 'package:probashi_bondu/services/remittance_repository.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

class _ActivityLine {
  const _ActivityLine({required this.icon, required this.title, required this.subtitle, required this.at});
  final IconData icon;
  final String title;
  final String subtitle;
  final DateTime at;
}

/// রেমিট্যান্স ও খরচ থেকে সাম্প্রতিক কার্যক্রম (সর্বোচ্চ ৩টি)।
class PbRecentActivityCard extends StatelessWidget {
  const PbRecentActivityCard({
    super.key,
    required this.remittanceRepo,
    required this.expenseRepo,
  });

  final RemittanceRepository remittanceRepo;
  final ProbashiExpenseRepository expenseRepo;

  static List<_ActivityLine> _merge(RemittanceRepository r, ProbashiExpenseRepository e) {
    final out = <_ActivityLine>[];
    for (final x in r.items.take(8)) {
      out.add(
        _ActivityLine(
          icon: Icons.send_rounded,
          title: 'রেমিট্যান্স · ${formatBnMoney(x.amountBdt)}',
          subtitle: x.note != null && x.note!.trim().isNotEmpty ? x.note!.trim() : formatBnFullDate(x.sentAt),
          at: x.sentAt,
        ),
      );
    }
    for (final x in e.items.take(8)) {
      out.add(
        _ActivityLine(
          icon: Icons.receipt_long_rounded,
          title: '${x.categoryBn} · ${formatBnMoney(x.amount)}',
          subtitle: x.note != null && x.note!.trim().isNotEmpty ? x.note!.trim() : formatBnFullDate(x.date),
          at: x.date,
        ),
      );
    }
    out.sort((a, b) => b.at.compareTo(a.at));
    if (out.length > 3) return out.sublist(0, 3);
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final lines = _merge(remittanceRepo, expenseRepo);

    if (lines.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: PbColors.pageBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PbColors.cardStroke),
        ),
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 48, color: PbColors.forestMuted.withValues(alpha: 0.45)),
            const SizedBox(height: 12),
            Text(
              'এখনো কোনো কার্যক্রম নেই',
              style: t.titleSmall?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'রেমিট্যান্স বা খরচ যোগ করুন',
              textAlign: TextAlign.center,
              style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PbColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0) Divider(height: 20, color: PbColors.cardStroke.withValues(alpha: 0.65)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: PbColors.pastelTeal.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(lines[i].icon, size: 22, color: PbColors.iconTeal),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lines[i].title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest, height: 1.2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lines[i].subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
