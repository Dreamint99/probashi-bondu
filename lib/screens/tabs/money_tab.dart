import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/screens/money/income_expense_screen.dart';
import 'package:probashi_bondu/screens/money/loans_debts_screen.dart';
import 'package:probashi_bondu/screens/money/remittance_tracker_screen.dart';
import 'package:probashi_bondu/screens/money/savings_tracker_screen.dart';
import 'package:probashi_bondu/screens/tools/embassy_list_screen.dart';
import 'package:probashi_bondu/services/embassy_repository.dart';
import 'package:probashi_bondu/services/loan_ledger_repository.dart';
import 'package:probashi_bondu/services/probashi_expense_repository.dart';
import 'package:probashi_bondu/services/remittance_repository.dart';
import 'package:probashi_bondu/services/savings_goal_repository.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

/// প্রবাসী সেবা হাব — দূতাবাস, খরচ, সঞ্চয়, সহায়তা।
class MoneyTab extends StatefulWidget {
  const MoneyTab({super.key});

  @override
  State<MoneyTab> createState() => _MoneyTabState();
}

class _MoneyTabState extends State<MoneyTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EmbassyRepository>().ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProfileStore>().savedProfile;
    final remit = context.watch<RemittanceRepository>();
    final expenses = context.watch<ProbashiExpenseRepository>();
    final goals = context.watch<SavingsGoalRepository>();
    final loans = context.watch<LoanLedgerRepository>();

    final now = DateTime.now();
    final monthExp = expenses.sumForMonth(now);
    final openLoans = loans.receivables.length + loans.payables.length;
    final alertBn = _documentAlertBn(profile);

    return ColoredBox(
      color: PbColors.pageBackground,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'প্রবাসী সেবা',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: PbColors.forest,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ভিসা, দূতাবাস, খরচ ও সহায়তা — এক জায়গায়',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).hintColor,
                          height: 1.35,
                        ),
                  ),
                  const SizedBox(height: 18),
                  _HubHeaderCard(
                    countryLabel: profile?.currentCountry ?? 'দেশ সেট করুন',
                    alertLine: alertBn,
                    quickStat1: formatBnMoney(remit.sumCurrentCalendarMonthBdt()),
                    quickStat1Label: 'এই মাসে পাঠানো',
                    quickStat2: formatBnMoney(monthExp),
                    quickStat2Label: 'এই মাসে খরচ',
                    openLoans: openLoans,
                    goalsCount: goals.items.length,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  'সেবাসমূহ',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: PbColors.forest,
                      ),
                ),
                const SizedBox(height: 12),
                _HubServiceCard(
                  icon: Icons.account_balance_rounded,
                  iconBg: PbColors.pastelBlue,
                  iconFg: PbColors.iconBlue,
                  title: 'দূতাবাস তথ্য',
                  subtitle: 'বাংলাদেশ মিশন · কল · মানচিত্র · শেয়ার',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const EmbassyListScreen()),
                  ),
                ),
                const SizedBox(height: 10),
                _HubServiceCard(
                  icon: Icons.receipt_long_rounded,
                  iconBg: PbColors.pastelOrange,
                  iconFg: PbColors.iconOrange,
                  title: 'প্রবাসে খরচ',
                  subtitle: 'হালকা খাতা · বিভাগ · মাসিক সারাংশ',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const IncomeExpenseScreen()),
                  ),
                ),
                const SizedBox(height: 10),
                _HubServiceCard(
                  icon: Icons.flag_rounded,
                  iconBg: PbColors.pastelTeal,
                  iconFg: PbColors.iconTeal,
                  title: 'সঞ্চয় লক্ষ্য',
                  subtitle: goals.items.isEmpty ? 'ছোট লক্ষ্য ও অগ্রগতি' : '${toBnNumeral(goals.items.length)} টি লক্ষ্য চলছে',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SavingsTrackerScreen()),
                  ),
                ),
                const SizedBox(height: 10),
                _HubServiceCard(
                  icon: Icons.handshake_rounded,
                  iconBg: PbColors.pastelPurple,
                  iconFg: PbColors.iconPurple,
                  title: 'পাওনা ও দেনা',
                  subtitle: openLoans == 0 ? 'ধার দেওয়া-নেওয়া ট্র্যাক' : '${toBnNumeral(openLoans)} টি খোলা হিসাব',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const LoansDebtsScreen()),
                  ),
                ),
                const SizedBox(height: 10),
                _HubServiceCard(
                  icon: Icons.family_restroom_rounded,
                  iconBg: PbColors.pastelGreen,
                  iconFg: PbColors.iconGreen,
                  title: 'বাড়িতে পাঠানো',
                  subtitle: 'পরিবারে টাকা পাঠানোর রেকর্ড',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const RemittanceTrackerScreen()),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

String _documentAlertBn(UserProfile? p) {
  if (p == null || !p.hasMinimumProfile) {
    return 'প্রোফাইল সম্পূর্ণ করলে পাসপোর্ট সতর্কতা দেখাবে';
  }
  int? days(DateTime? d) {
    if (d == null) return null;
    final n = DateTime.now();
    final t = DateTime(n.year, n.month, n.day);
    final e = DateTime(d.year, d.month, d.day);
    return e.difference(t).inDays;
  }

  final pd = days(p.passportExpiry);
  final td = days(p.trcExpiry);
  if (p.passportExpiry == null || p.trcExpiry == null) {
    return 'নথির মেয়াদ প্রোফাইলে যোগ করুন';
  }
  if (pd != null && pd < 0) return 'পাসপোর্ট মেয়াদ শেষ — আপডেট করুন';
  if (td != null && td < 0) return 'রেসিডেন্সি মেয়াদ শেষ — আপডেট করুন';
  if (pd != null && pd <= 30) return 'পাসপোর্ট মেয়াদ শীঘ্রই — সতর্ক থাকুন';
  if (td != null && td <= 30) return 'রেসিডেন্সি মেয়াদ শীঘ্রই — সতর্ক থাকুন';
  return 'দস্তখত ও মেয়াদ ঠিক আছে';
}

class _HubHeaderCard extends StatelessWidget {
  const _HubHeaderCard({
    required this.countryLabel,
    required this.alertLine,
    required this.quickStat1,
    required this.quickStat1Label,
    required this.quickStat2,
    required this.quickStat2Label,
    required this.openLoans,
    required this.goalsCount,
  });

  final String countryLabel;
  final String alertLine;
  final String quickStat1;
  final String quickStat1Label;
  final String quickStat2;
  final String quickStat2Label;
  final int openLoans;
  final int goalsCount;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final urgent = alertLine.contains('শেষ') || alertLine.contains('সতর্ক');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PbColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.public_rounded, color: PbColors.forest.withValues(alpha: 0.85), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'বর্তমান: $countryLabel',
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: urgent ? PbColors.pastelOrange.withValues(alpha: 0.45) : PbColors.pastelGreen.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  urgent ? Icons.warning_amber_rounded : Icons.verified_user_outlined,
                  size: 20,
                  color: urgent ? PbColors.iconOrange : PbColors.iconGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    alertLine,
                    style: t.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: PbColors.forest,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniStat(value: quickStat1, label: quickStat1Label),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStat(value: quickStat2, label: quickStat2Label),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ChipStat(icon: Icons.handshake_outlined, text: 'খোলা হিসাব ${toBnNumeral(openLoans)}'),
              const SizedBox(width: 8),
              _ChipStat(icon: Icons.flag_outlined, text: 'লক্ষ্য ${toBnNumeral(goalsCount)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PbColors.brandCreamDeep.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest)),
          const SizedBox(height: 2),
          Text(label, style: t.labelSmall?.copyWith(color: PbColors.textMuted, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ChipStat extends StatelessWidget {
  const _ChipStat({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PbColors.cardStroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: PbColors.forestMuted),
          const SizedBox(width: 6),
          Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _HubServiceCard extends StatelessWidget {
  const _HubServiceCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: PbColors.cardStroke),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 28, color: iconFg),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.3),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: PbColors.textMuted.withValues(alpha: 0.7)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
