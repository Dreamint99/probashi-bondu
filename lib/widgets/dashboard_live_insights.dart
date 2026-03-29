import 'dart:async';

import 'package:flutter/material.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/screens/tools/prayer_qibla_screen.dart';
import 'package:probashi_bondu/services/currency_rate_service.dart';
import 'package:probashi_bondu/services/gold_price_service.dart';
import 'package:probashi_bondu/services/prayer_schedule_service.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/bn_number_format.dart';
import 'package:probashi_bondu/utils/currency_display_bn.dart';

/// বাজার ও সময় — আইকন-কেন্দ্রিক, কম টেক্সট।
class DashboardLiveInsightsSection extends StatefulWidget {
  const DashboardLiveInsightsSection({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<DashboardLiveInsightsSection> createState() => _DashboardLiveInsightsSectionState();
}

class _DashboardLiveInsightsSectionState extends State<DashboardLiveInsightsSection> {
  CurrencyRateSnapshot? _currency;
  GoldPriceSnapshot? _gold;
  bool _loading = true;
  String? _errorShort;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _refresh();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _errorShort = null;
    });
    try {
      final cur = await CurrencyRateService.fetchForProfile(widget.profile);
      final g = await GoldPriceService.fetchBdtEstimate();
      if (!mounted) return;
      setState(() {
        _currency = cur;
        _gold = g;
        _loading = false;
        if (cur == null && g == null) {
          _errorShort = 'নেটওয়ার্ক — আবার চেষ্টা';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorShort = 'লোড ব্যর্থ';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muslim = PrayerScheduleService.isMuslimUser(widget.profile.religion);
    final coords = PrayerScheduleService.coordinatesForProfile(widget.profile);
    final now = DateTime.now();
    final next = muslim ? PrayerScheduleService.nextPrayer(now, coords) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.bolt_rounded, size: 22, color: PbColors.forest.withValues(alpha: 0.85)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'বাজার ও সময়',
                style: t.titleLarge?.copyWith(
                  color: PbColors.forest,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: PbColors.pastelBlue,
                foregroundColor: PbColors.forest,
              ),
              onPressed: _loading ? null : _refresh,
              icon: _loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: PbColors.forest.withValues(alpha: 0.6),
                      ),
                    )
                  : const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        if (_errorShort != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              _errorShort!,
              style: t.labelSmall?.copyWith(color: PbColors.iconOrange, fontWeight: FontWeight.w700),
            ),
          ),
        if (muslim && next != null) ...[
          _InsightRowCard(
            icon: Icons.mosque_rounded,
            iconBg: PbColors.pastelGreen,
            iconFg: PbColors.iconGreen,
            label: 'পরবর্তী নামাজ',
            value: next.nameBn,
            meta: '${formatBnClock(next.time)} · ${PrayerScheduleService.formatRemainingBn(now, next.time)}',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => PrayerQiblaScreen(profile: widget.profile)),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (_currency != null) ...[
          _InsightRowCard(
            icon: Icons.currency_exchange_rounded,
            iconBg: PbColors.pastelBlue,
            iconFg: PbColors.iconBlue,
            label: 'মুদ্রার হার',
            value:
                '১ ${currencyUnitBn(_currency!.fromCode)} = ${formatBnDecimal(_currency!.bdtPerUnit, 2)} টাকা',
            meta: _currency!.isStale
                ? 'সর্বশেষ আপডেট · ${formatBnFullDate(_currency!.fetchedAt)}'
                : formatBnFullDate(_currency!.fetchedAt),
          ),
          const SizedBox(height: 8),
        ] else if (_loading)
          const _InsightSkeleton(),
        if (_gold != null) ...[
          _InsightRowCard(
            icon: Icons.diamond_outlined,
            iconBg: PbColors.pastelOrange,
            iconFg: PbColors.iconOrange,
            label: 'সোনা (আনুমানিক)',
            value: formatBnMoney(_gold!.bdtPerGram.round()),
            meta: _gold!.isStale
                ? 'সর্বশেষ আপডেট · ${formatBnFullDate(_gold!.fetchedAt)}'
                : 'প্রতি গ্রাম · ${formatBnFullDate(_gold!.fetchedAt)}',
          ),
        ] else if (_loading)
          const _InsightSkeleton(),
        if (_errorShort == null && !_loading && _currency == null && _gold == null)
          Text(
            'তথ্য নেই · রিফ্রেশ',
            style: t.labelSmall?.copyWith(color: Theme.of(context).hintColor),
          ),
      ],
    );
  }
}

class _InsightRowCard extends StatelessWidget {
  const _InsightRowCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.label,
    required this.value,
    required this.meta,
    this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String label;
  final String value;
  final String meta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final body = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PbColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, size: 26, color: iconFg),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: t.labelSmall?.copyWith(
                    color: PbColors.textMuted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleMedium?.copyWith(
                    color: PbColors.forest,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelSmall?.copyWith(
                    color: Theme.of(context).hintColor,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: PbColors.textMuted.withValues(alpha: 0.8)),
        ],
      ),
    );

    if (onTap == null) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: body),
    );
  }
}

class _InsightSkeleton extends StatelessWidget {
  const _InsightSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      margin: const EdgeInsets.only(bottom: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: PbColors.brandCreamDeep.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PbColors.cardStroke),
      ),
      child: SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: PbColors.forest.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
