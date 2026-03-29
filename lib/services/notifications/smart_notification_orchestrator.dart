import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/services/notifications/notification_inbox_store.dart';
import 'package:probashi_bondu/services/notifications/smart_local_notification_service.dart';
import 'package:probashi_bondu/services/notifications/smart_notification_generator.dart';
import 'package:probashi_bondu/services/notifications/smart_notification_models.dart';
import 'package:probashi_bondu/services/prayer_schedule_service.dart';
import 'package:probashi_bondu/state/notification_prefs_store.dart';

/// প্রোফাইল ও পছন্দ অনুযায়ী সূচি তৈরি, ডুপ্লিকেট এড়িয়ে ইনবক্স সিঙ্ক।
class SmartNotificationOrchestrator {
  SmartNotificationOrchestrator._();
  static final SmartNotificationOrchestrator instance = SmartNotificationOrchestrator._();

  static const _kLastResume = 'pb_last_resume_for_activity_ms';
  static const _kActivityWeek = 'pb_activity_nudge_week_v1';

  Future<void> sync({
    required UserProfile? profile,
    required NotificationPrefsStore prefs,
    required NotificationInboxStore inbox,
  }) async {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.linux) return;
    if (!prefs.isReady) return;
    final now = DateTime.now();
    await SmartLocalNotificationService.instance.init();

    if (!prefs.masterEnabled) {
      await SmartLocalNotificationService.instance.cancelAll();
      final pOff = await SharedPreferences.getInstance();
      await pOff.setInt(_kLastResume, now.millisecondsSinceEpoch);
      return;
    }

    final prefsActivity = await SharedPreferences.getInstance();
    final lastResumeMs = prefsActivity.getInt(_kLastResume);
    final lastVisit = lastResumeMs != null
        ? DateTime.fromMillisecondsSinceEpoch(lastResumeMs)
        : now;

    await SmartLocalNotificationService.instance.cancelAll();
    final svc = SmartLocalNotificationService.instance;

    Future<void> scheduleOne({
      required String dedupId,
      required String title,
      required String body,
      required DateTime when,
      required String channelId,
      required SmartNotificationKind kind,
    }) async {
      if (!when.isAfter(now.add(const Duration(seconds: 5)))) return;
      final id = SmartLocalNotificationService.stableId(dedupId);
      try {
        await svc.zonedSchedule(
          id: id,
          title: title,
          body: body,
          localWhen: when,
          channelId: channelId,
          payload: dedupId,
        );
        await inbox.upsert(
          NotificationInboxItem(
            id: dedupId,
            kind: kind,
            title: title,
            body: body,
            createdAt: when,
            read: false,
          ),
        );
      } catch (e, st) {
        debugPrint('SmartNotificationOrchestrator.scheduleOne: $e\n$st');
      }
    }

    // ——— নামাজ ———
    if (prefs.prayerAlerts && PrayerScheduleService.isMuslimUser(profile?.religion)) {
      final coords = PrayerScheduleService.coordinatesForProfile(profile);
      for (var dayOffset = 0; dayOffset < 2; dayOffset++) {
        final day = DateTime(now.year, now.month, now.day).add(Duration(days: dayOffset));
        final slots = PrayerScheduleService.slotsForDate(day, coords);
        for (final slot in slots) {
          final fireAt = slot.time.subtract(const Duration(minutes: 15));
          if (!fireAt.isAfter(now.add(const Duration(seconds: 5)))) continue;
          final dk = 'prayer_${slot.nameBn}_${day.year}_${day.month}_${day.day}';
          final msg = SmartNotificationGenerator.prayerReminder(slot.nameBn);
          await scheduleOne(
            dedupId: dk,
            title: msg.$1,
            body: msg.$2,
            when: fireAt,
            channelId: SmartLocalNotificationService.channelPrayer,
            kind: SmartNotificationKind.prayer,
          );
        }
      }
    }

    // ——— নথি ———
    if (prefs.documentAlerts && profile != null) {
      Future<void> docSide(String which, DateTime? exp) async {
        if (exp == null) return;
        final left = SmartNotificationGenerator.calendarDaysUntil(now, exp);
        if (!SmartNotificationGenerator.shouldFireDocMilestone(left)) return;
        final msg = which == 'passport'
            ? SmartNotificationGenerator.passportReminder(left)
            : SmartNotificationGenerator.trcReminder(left);
        if (msg == null) return;
        var when = DateTime(now.year, now.month, now.day, 10, 5);
        if (!when.isAfter(now.add(const Duration(minutes: 2)))) {
          when = now.add(const Duration(minutes: 3));
        }
        final dk = 'doc_${which}_${exp.year}_${exp.month}_${exp.day}_d${left.clamp(-9, 999)}';
        await scheduleOne(
          dedupId: dk,
          title: msg.$1,
          body: msg.$2,
          when: when,
          channelId: SmartLocalNotificationService.channelDoc,
          kind: SmartNotificationKind.document,
        );
      }

      await docSide('passport', profile.passportExpiry);
      await docSide('trc', profile.trcExpiry);
    }

    // ——— দৈনন্দিন (প্রবাস + অনুপ্রেরণা) ———
    if (prefs.dailyLifeAndMotivation) {
      for (var i = 0; i < 3; i++) {
        final d = DateTime(now.year, now.month, now.day).add(Duration(days: i));
        final motivWhen = DateTime(d.year, d.month, d.day, 7, 5);
        final mBody = SmartNotificationGenerator.motivationForDay(d);
        await scheduleOne(
          dedupId: 'motiv_${d.year}_${d.month}_${d.day}',
          title: 'সুপ্রভাত',
          body: mBody,
          when: motivWhen,
          channelId: SmartLocalNotificationService.channelDaily,
          kind: SmartNotificationKind.dailyLife,
        );

        final prob = SmartNotificationGenerator.probashiMilestone(profile, d);
        if (prob != null) {
          final probWhen = DateTime(d.year, d.month, d.day, 8, 35);
          await scheduleOne(
            dedupId: 'probashi_${d.year}_${d.month}_${d.day}',
            title: prob.$1,
            body: prob.$2,
            when: probWhen,
            channelId: SmartLocalNotificationService.channelDaily,
            kind: SmartNotificationKind.dailyLife,
          );
        }
      }
    }

    // ——— ফিচার টিপ ———
    if (prefs.featureTips) {
      for (var i = 0; i < 3; i++) {
        final d = DateTime(now.year, now.month, now.day).add(Duration(days: i));
        final tip = SmartNotificationGenerator.featureTipForDay(d);
        final when = DateTime(d.year, d.month, d.day, 18, 30);
        await scheduleOne(
          dedupId: 'tip_${d.year}_${d.month}_${d.day}',
          title: tip.$1,
          body: tip.$2,
          when: when,
          channelId: SmartLocalNotificationService.channelTip,
          kind: SmartNotificationKind.featureTip,
        );
      }
    }

    // ——— নিষ্ক্রিয়তা ———
    if (prefs.activityNudges) {
      final awayDays = DateTime(now.year, now.month, now.day)
          .difference(DateTime(lastVisit.year, lastVisit.month, lastVisit.day))
          .inDays;
      final week = _weekNumber(now);
      final lastWeek = prefsActivity.getInt(_kActivityWeek) ?? -1;
      if (awayDays >= 5 && week != lastWeek) {
        var when = DateTime(now.year, now.month, now.day, 11, 0);
        if (!when.isAfter(now.add(const Duration(minutes: 2)))) {
          when = when.add(const Duration(days: 1));
        }
        final msg = SmartNotificationGenerator.activityNudge();
        await scheduleOne(
          dedupId: 'activity_${now.year}_w$week',
          title: msg.$1,
          body: msg.$2,
          when: when,
          channelId: SmartLocalNotificationService.channelActivity,
          kind: SmartNotificationKind.activity,
        );
        await prefsActivity.setInt(_kActivityWeek, week);
      }
    }

    // ——— রেমিট্যান্স — সোমবার সকাল ———
    if (prefs.remittanceAlerts) {
      var d = DateTime(now.year, now.month, now.day, 10, 10);
      for (var i = 0; i < 21; i++) {
        if (d.isAfter(now.add(const Duration(seconds: 5))) && d.weekday == DateTime.monday) {
          final msg = SmartNotificationGenerator.remittanceWeekly();
          await scheduleOne(
            dedupId: 'remit_${d.year}_${d.month}_${d.day}',
            title: msg.$1,
            body: msg.$2,
            when: d,
            channelId: SmartLocalNotificationService.channelRemit,
            kind: SmartNotificationKind.remittance,
          );
          break;
        }
        d = d.add(const Duration(days: 1));
      }
    }

    await prefsActivity.setInt(_kLastResume, now.millisecondsSinceEpoch);
  }

  int _weekNumber(DateTime d) {
    final start = DateTime(d.year, 1, 1);
    return ((d.difference(start).inDays) ~/ 7) + d.year * 100;
  }
}
