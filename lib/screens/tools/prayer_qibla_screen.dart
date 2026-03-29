import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/material.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/services/prayer_schedule_service.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

class PrayerQiblaScreen extends StatelessWidget {
  const PrayerQiblaScreen({super.key, this.profile});

  /// না দিলে ঢাকা কেন্দ্রীয় স্থানাঙ্ক।
  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final coords = PrayerScheduleService.coordinatesForProfile(profile);
    final params = CalculationMethodParameters.karachi();
    final day = DateTime(now.year, now.month, now.day);
    final pt = PrayerTimes(
      date: day,
      coordinates: coords,
      calculationParameters: params,
    );

    final slotList = PrayerScheduleService.slotsForDate(now, coords);
    final prayers = slotList.map((s) => (name: s.nameBn, time: s.time)).toList();

    int? nextIdx = prayers.indexWhere((e) => e.time.isAfter(now));
    int? curIdx;
    if (nextIdx == -1) {
      nextIdx = null;
      curIdx = prayers.length - 1;
    } else {
      curIdx = nextIdx > 0 ? nextIdx - 1 : null;
    }

    final qiblaDeg = Qibla.qibla(coords);
    final t = Theme.of(context).textTheme;

    final String? nextLine = nextIdx != null
        ? 'পরবর্তী: ${prayers[nextIdx].name} · ${formatBnClock(prayers[nextIdx].time)}'
        : (prayers.isNotEmpty ? 'দিন শেষ — আগামী ফজর: ${formatBnClock(pt.fajrAfter.toLocal())}' : null);

    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('নামাজ ও কিবলা'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: PbColors.cardStroke),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PbColors.pastelTeal.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.location_on_rounded, color: PbColors.iconTeal, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    PrayerScheduleService.locationDescriptionBn(profile),
                    style: t.bodyMedium?.copyWith(color: PbColors.forest, height: 1.4, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          if (nextLine != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    PbColors.forest.withValues(alpha: 0.88),
                    PbColors.brandNavyLight.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Icon(Icons.schedule_rounded, color: PbColors.brandSunSoft, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      nextLine,
                      style: t.titleSmall?.copyWith(color: PbColors.onForest, fontWeight: FontWeight.w800, height: 1.25),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          Row(
            children: [
              Container(width: 4, height: 20, decoration: BoxDecoration(color: PbColors.brandGreen, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 10),
              Text(
                'আজকের ওয়াক্ত',
                style: t.titleMedium?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'চলমান ওয়াক্ত হাইলাইট · পরবর্তী নামাজে হালকা জোর',
            style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.35),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: PbColors.cardStroke),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                children: [
                  for (var i = 0; i < prayers.length; i++)
                    _PrayerRow(
                      name: prayers[i].name,
                      time: formatBnClock(prayers[i].time),
                      mode: i == nextIdx
                          ? _PrayerVisualMode.next
                          : i == curIdx
                              ? _PrayerVisualMode.current
                              : _PrayerVisualMode.normal,
                    ),
                ],
              ),
            ),
          ),
          if (nextIdx == null && prayers.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'আগামী ফজর: ${formatBnClock(pt.fajrAfter.toLocal())}',
              style: t.bodySmall?.copyWith(color: PbColors.forestMuted, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 28),
          Row(
            children: [
              Container(width: 4, height: 20, decoration: BoxDecoration(color: PbColors.brandGreen, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 10),
              Text(
                'কিবলার দিক',
                style: t.titleMedium?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'ফোনের কম্পাস নয়—শুধু দিক দেখানো। উত্তর মিলিয়ে তীর ঘোরান; প্রয়োজনে বাইরে দাঁড়িয়ে ব্যবহার করুন।',
            style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.4),
          ),
          const SizedBox(height: 16),
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: PbColors.cardStroke),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size.square(200),
                  painter: _CompassPainter(),
                ),
                Transform.rotate(
                  angle: qiblaDeg * math.pi / 180,
                  child: Icon(Icons.navigation_rounded, size: 72, color: PbColors.forest),
                ),
                Positioned(
                  bottom: 16,
                  child: Text(
                    'উত্তর থেকে ${toBnNumeral(qiblaDeg.round())}° (ঘড়ির কাঁটার দিকে)',
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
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

enum _PrayerVisualMode { normal, current, next }

class _PrayerRow extends StatefulWidget {
  const _PrayerRow({required this.name, required this.time, required this.mode});
  final String name;
  final String time;
  final _PrayerVisualMode mode;

  @override
  State<_PrayerRow> createState() => _PrayerRowState();
}

class _PrayerRowState extends State<_PrayerRow> with SingleTickerProviderStateMixin {
  AnimationController? _pulse;

  @override
  void initState() {
    super.initState();
    if (widget.mode == _PrayerVisualMode.next) {
      _pulse = AnimationController(vsync: this, duration: PbMotion.pulse)..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = PbMotion.reduced(context);
    Widget row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(widget.name, style: Theme.of(context).textTheme.titleSmall),
          Text(widget.time, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    );

    if (widget.mode == _PrayerVisualMode.current) {
      row = AnimatedContainer(
        duration: PbMotion.tap,
        curve: PbMotion.easeOut,
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: PbColors.forest.withValues(alpha: 0.08),
          border: Border.all(color: PbColors.forest.withValues(alpha: 0.35)),
          boxShadow: reduced
              ? []
              : [
                  BoxShadow(
                    color: PbColors.forest.withValues(alpha: 0.18),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ],
        ),
        child: row,
      );
    }

    if (widget.mode == _PrayerVisualMode.next && _pulse != null && !reduced) {
      row = AnimatedBuilder(
        animation: _pulse!,
        child: row,
        builder: (context, child) {
          final o = 0.55 + _pulse!.value * 0.35;
          return Opacity(opacity: o, child: child);
        },
      );
    }

    return row;
  }
}

class _CompassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 8;
    final paint = Paint()
      ..color = PbColors.cardStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(c, r, paint);
    final nPaint = Paint()..color = PbColors.forest;
    canvas.drawCircle(c, 6, nPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
