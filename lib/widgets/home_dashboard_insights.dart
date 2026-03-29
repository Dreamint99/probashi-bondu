import 'dart:async';

import 'package:flutter/material.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/screens/documents/passport_hub_screen.dart';
import 'package:probashi_bondu/screens/documents/trc_hub_screen.dart';
import 'package:probashi_bondu/screens/documents/vault_screen.dart';
import 'package:probashi_bondu/services/remittance_repository.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_cardinal_words.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/widgets/motion/pb_scale_wrap.dart';
import 'package:probashi_bondu/widgets/motion/pb_staggered.dart';

/// দিন বদলে (মধ্যরাত পার হলে) স্বয়ংক্রিয় রিফ্রেশ — প্রোফাইলের [firstArrivalAbroad] + আজকের তারিখ।
class HomeWelcomeAndAbroad extends StatefulWidget {
  const HomeWelcomeAndAbroad({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<HomeWelcomeAndAbroad> createState() => _HomeWelcomeAndAbroadState();
}

class _HomeWelcomeAndAbroadState extends State<HomeWelcomeAndAbroad> with WidgetsBindingObserver {
  Timer? _tick;
  DateTime _anchor = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tick = Timer.periodic(const Duration(minutes: 1), (_) => _bumpIfDayChanged());
  }

  void _bumpIfDayChanged() {
    final n = DateTime.now();
    if (n.year != _anchor.year || n.month != _anchor.month || n.day != _anchor.day) {
      setState(() => _anchor = n);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _bumpIfDayChanged();
  }

  @override
  void dispose() {
    _tick?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arrival = widget.profile.firstArrivalAbroad;
    final now = DateTime.now();

    return PbStaggeredItem(
      index: 0,
      child: arrival != null
          ? _AbroadHeroCard(
              arrival: arrival,
              breakdown: abroadBreakdownFrom(arrival, now),
              primaryDaysPhrase: probashiDaysPrimaryPhrase(inclusiveAbroadDays(arrival, now)),
            )
          : const _AbroadPlaceholderCard(),
    );
  }
}

class _AbroadHeroCard extends StatelessWidget {
  const _AbroadHeroCard({
    required this.arrival,
    required this.breakdown,
    required this.primaryDaysPhrase,
  });

  final DateTime arrival;
  final AbroadBreakdown breakdown;
  final String primaryDaysPhrase;

  String _meaningLine() {
    if (breakdown.totalDays <= 0) return 'তারিখ যাচাই করুন';
    if (breakdown.totalDays == 1) return 'আজই প্রথম দিন';
    return 'অর্থাৎ ${breakdown.toBnSentence()}';
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PbColors.forest,
            PbColors.forestDark,
            PbColors.forest.withValues(alpha: 0.92),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: PbColors.forest.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.flight_takeoff_rounded, color: PbColors.salam.withValues(alpha: 0.96), size: 30),
          ),
          const SizedBox(height: 14),
          Text(
            'আপনি প্রবাসে আছেন',
            textAlign: TextAlign.center,
            style: t.titleSmall?.copyWith(
              color: PbColors.salam.withValues(alpha: 0.9),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'আজ পর্যন্ত',
            textAlign: TextAlign.center,
            style: t.labelMedium?.copyWith(
              color: PbColors.salam.withValues(alpha: 0.62),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            primaryDaysPhrase,
            textAlign: TextAlign.center,
            style: t.headlineMedium?.copyWith(
              color: PbColors.onForest,
              fontWeight: FontWeight.w900,
              height: 1.2,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              _meaningLine(),
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(
                color: PbColors.salam.withValues(alpha: 0.88),
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.calendar_today_rounded, size: 15, color: PbColors.salam.withValues(alpha: 0.75)),
                const SizedBox(width: 8),
                Text(
                  formatBnFullDate(arrival),
                  style: t.labelMedium?.copyWith(
                    color: PbColors.salam.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AbroadPlaceholderCard extends StatelessWidget {
  const _AbroadPlaceholderCard();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: PbColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PbColors.pastelTeal.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(Icons.edit_calendar_rounded, color: PbColors.iconTeal, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'প্রবাস শুরুর তারিখ',
                  style: t.titleSmall?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  'প্রোফাইলে যোগ করলে দিন গণনা শুরু হবে',
                  style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardStatusSection extends StatelessWidget {
  const DashboardStatusSection({
    super.key,
    required this.profile,
    required this.onOpenTravelProfile,
  });

  final UserProfile profile;
  final VoidCallback onOpenTravelProfile;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final planned = profile.plannedNextMove;
    final DateTime? nextTrip = (planned != null && planned.isAfter(now)) ? planned : null;

    return LayoutBuilder(
      builder: (context, c) {
        final gap = c.maxWidth < 360 ? 10.0 : 14.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PbStaggeredItem(
              index: 0,
              child: const _LifeStatusHeader(),
            ),
            SizedBox(height: gap),
            PbStaggeredItem(
              index: 1,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _PremiumStatCard(
                      icon: Icons.public_rounded,
                      iconBg: PbColors.pastelBlue,
                      iconFg: PbColors.iconBlue,
                      title: 'অবস্থান',
                      value: profile.currentCountry ?? 'সেট নয়',
                      valueMuted: profile.currentCountry == null,
                      subtitle: 'গৃহযাত্রা · ${toBnNumeral(profile.tripsHomeCount)} বার',
                      showSubtitle: true,
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    child: _DocSummaryCard(
                      passportExpiry: profile.passportExpiry,
                      trcExpiry: profile.trcExpiry,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: gap),
            PbStaggeredItem(
              index: 2,
              child: nextTrip != null
                  ? _PremiumStatCard(
                      icon: Icons.event_available_rounded,
                      iconBg: PbColors.pastelOrange,
                      iconFg: PbColors.iconOrange,
                      title: 'পরবর্তী ভ্রমণ',
                      value: countdownBn(nextTrip, now),
                      subtitle: formatBnFullDate(nextTrip),
                      showSubtitle: true,
                    )
                  : _NextTravelEmptyCard(onAdd: onOpenTravelProfile),
            ),
          ],
        );
      },
    );
  }
}

class _LifeStatusHeader extends StatelessWidget {
  const _LifeStatusHeader();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'জীবন ও অবস্থা',
          style: t.titleLarge?.copyWith(
            color: PbColors.forest,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'আপনার দেশ, ভ্রমণ ও নথি — এক নজরে',
          style: t.labelMedium?.copyWith(
            color: PbColors.textMuted,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

class _NextTravelEmptyCard extends StatelessWidget {
  const _NextTravelEmptyCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onAdd,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          constraints: const BoxConstraints(minHeight: 132),
          padding: const EdgeInsets.fromLTRB(14, 16, 12, 16),
          decoration: BoxDecoration(
            color: PbColors.brandCreamDeep.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: PbColors.cardStroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.flight_rounded, size: 24, color: PbColors.forest.withValues(alpha: 0.45)),
                  ),
                  const Spacer(),
                  Icon(Icons.add_circle_outline_rounded, color: PbColors.textMuted.withValues(alpha: 0.65), size: 22),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'পরবর্তী যাত্রা নেই',
                style: t.titleSmall?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                'প্রোফাইলে ভ্রমণের তথ্য যোগ করুন',
                style: t.labelSmall?.copyWith(color: Theme.of(context).hintColor, height: 1.3, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardFinancialSection extends StatelessWidget {
  const DashboardFinancialSection({
    super.key,
    required this.profile,
    required this.remittanceRepo,
  });

  final UserProfile profile;
  final RemittanceRepository remittanceRepo;

  @override
  Widget build(BuildContext context) {
    final hasTracker = remittanceRepo.items.isNotEmpty;
    final remit = hasTracker ? remittanceRepo.sumCurrentCalendarMonthBdt() : profile.remittanceLastMonthBdt;
    final total = hasTracker ? remittanceRepo.grandTotalBdt() : profile.totalRemittanceBdt;

    return LayoutBuilder(
      builder: (context, c) {
        final gap = c.maxWidth < 360 ? 10.0 : 12.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'আর্থিক',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: PbColors.forest,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.35,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              hasTracker ? 'ট্র্যাকার অনুযায়ী' : 'প্রোফাইলের তথ্য',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: PbColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _PremiumStatCard(
                    icon: Icons.payments_rounded,
                    iconBg: PbColors.pastelGreen,
                    iconFg: PbColors.iconGreen,
                    title: hasTracker ? 'মাস' : 'গত মাস',
                    value: formatBnMoney(remit),
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: _PremiumStatCard(
                    icon: Icons.stacked_line_chart_rounded,
                    iconBg: PbColors.pastelPurple,
                    iconFg: PbColors.iconPurple,
                    title: 'মোট',
                    value: formatBnMoney(total > 0 ? total : null),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PremiumStatCard extends StatelessWidget {
  const _PremiumStatCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.value,
    this.subtitle,
    this.showSubtitle = false,
    this.valueMuted = false,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String value;
  final String? subtitle;
  final bool showSubtitle;
  final bool valueMuted;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final sub = subtitle;
    final valColor = valueMuted ? Theme.of(context).hintColor : PbColors.forest;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
      constraints: const BoxConstraints(minHeight: 124),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PbColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 24, color: iconFg),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: t.labelSmall?.copyWith(
              color: PbColors.textMuted,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.titleMedium?.copyWith(
              color: valColor,
              fontWeight: FontWeight.w900,
              height: 1.18,
              letterSpacing: -0.35,
            ),
          ),
          if (showSubtitle && sub != null && sub.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.labelSmall?.copyWith(
                color: Theme.of(context).hintColor,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _DocU { missing, ok, warn, urgent, expired }

class _DocSummaryCard extends StatelessWidget {
  const _DocSummaryCard({this.passportExpiry, this.trcExpiry});

  final DateTime? passportExpiry;
  final DateTime? trcExpiry;

  static _DocU _urgency(DateTime? d) {
    if (d == null) return _DocU.missing;
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final exp = DateTime(d.year, d.month, d.day);
    final days = exp.difference(today).inDays;
    if (days < 0) return _DocU.expired;
    if (days <= 30) return _DocU.urgent;
    if (days <= 90) return _DocU.warn;
    return _DocU.ok;
  }

  static int _rank(_DocU u) {
    switch (u) {
      case _DocU.expired:
        return 5;
      case _DocU.urgent:
        return 4;
      case _DocU.warn:
        return 3;
      case _DocU.missing:
        return 2;
      case _DocU.ok:
        return 1;
    }
  }

  static Color _tintBg(_DocU u) {
    switch (u) {
      case _DocU.missing:
        return PbColors.pastelBlue.withValues(alpha: 0.35);
      case _DocU.ok:
        return PbColors.pastelGreen.withValues(alpha: 0.4);
      case _DocU.warn:
        return PbColors.pastelOrange.withValues(alpha: 0.4);
      case _DocU.urgent:
        return PbColors.pastelOrange.withValues(alpha: 0.55);
      case _DocU.expired:
        return PbColors.pastelRed.withValues(alpha: 0.38);
    }
  }

  static Color _tintBorder(_DocU u) {
    switch (u) {
      case _DocU.missing:
        return PbColors.pastelBlue;
      case _DocU.ok:
        return PbColors.pastelGreen;
      case _DocU.warn:
      case _DocU.urgent:
        return PbColors.pastelOrange;
      case _DocU.expired:
        return PbColors.pastelRed;
    }
  }

  String _lineBn(String label, DateTime? d) {
    if (d == null) return '$label · সেট নয়';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(d.year, d.month, d.day);
    final days = exp.difference(today).inDays;
    if (days < 0) return '$label · মেয়াদ শেষ';
    if (days == 0) return '$label · আজ শেষ';
    if (days <= 30) return '$label · ${toBnNumeral(days)} দিন';
    if (days <= 90) return '$label · ${toBnNumeral(days)} দিন';
    return '$label · ঠিক';
  }

  static String _overallStatusBn(_DocU worst) {
    switch (worst) {
      case _DocU.missing:
        return 'যোগ করুন';
      case _DocU.expired:
        return 'মেয়াদ শেষ';
      case _DocU.urgent:
        return 'জরুরি';
      case _DocU.warn:
        return 'সতর্ক';
      case _DocU.ok:
        return 'ঠিক আছে';
    }
  }

  void _openSheet(BuildContext context) {
    final pMiss = passportExpiry == null;
    final tMiss = trcExpiry == null;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: PbColors.cardStroke),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    'নথি',
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                  ),
                  const SizedBox(height: 6),
                  if (pMiss || tMiss)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'পাসপোর্ট ও রেসিডেন্সির মেয়াদ সেট করলে মনে করিয়ে দেব।',
                        textAlign: TextAlign.center,
                        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Theme.of(ctx).hintColor),
                      ),
                    ),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: Icon(Icons.menu_book_rounded, color: PbColors.iconBlue),
                    title: const Text('পাসপোর্ট'),
                    subtitle: Text(pMiss ? 'আপলোড ও তথ্য যোগ করুন' : 'আপডেট করুন'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PassportHubScreen()));
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.badge_outlined, color: PbColors.iconTeal),
                    title: const Text('রেসিডেন্সি'),
                    subtitle: Text(tMiss ? 'মেয়াদ ও ফাইল যোগ করুন' : 'আপডেট করুন'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TrcHubScreen()));
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.folder_special_outlined, color: PbColors.iconPurple),
                    title: const Text('নিরাপদ ভল্ট'),
                    subtitle: const Text('গুরুত্বপূর্ণ ফাইল'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const VaultScreen()));
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pu = _urgency(passportExpiry);
    final tu = _urgency(trcExpiry);
    final worst = _rank(pu) >= _rank(tu) ? pu : tu;
    final t = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openSheet(context),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 118),
          padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
          decoration: BoxDecoration(
            color: _tintBg(worst),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _tintBorder(worst)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.verified_user_outlined, color: PbColors.forest.withValues(alpha: 0.9), size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'নথি',
                      style: t.labelMedium?.copyWith(
                        color: PbColors.textMuted,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _overallStatusBn(worst),
                      style: t.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: PbColors.textMuted),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _lineBn('পাসপোর্ট', passportExpiry),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: PbColors.forest),
              ),
              const SizedBox(height: 4),
              Text(
                _lineBn('রেসিডেন্সি', trcExpiry),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: PbColors.forest),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileIncompleteBanner extends StatelessWidget {
  const ProfileIncompleteBanner({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [PbColors.forest.withValues(alpha: 0.1), PbColors.pastelTeal.withValues(alpha: 0.42)],
        ),
        border: Border.all(color: PbColors.forest.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: PbColors.forest.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.person_outline_rounded, color: PbColors.forest, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'প্রোফাইল শেষ করুন',
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                ),
                const SizedBox(height: 4),
                Text(
                  'ব্যক্তিগত ড্যাশবোর্ড পেতে কয়েক ধাপ',
                  style: t.labelSmall?.copyWith(color: PbColors.textMuted, fontWeight: FontWeight.w600, height: 1.25),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PbScaleWrap(
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: onComplete,
              child: const Text('চলুন', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}
