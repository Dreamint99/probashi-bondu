import 'package:adhan_dart/adhan_dart.dart';
import 'package:probashi_bondu/data/country_currency_coordinates.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

/// প্রোফাইল অনুযায়ী স্থানাঙ্ক + `adhan_dart` গণনা (অফলাইন, API নয়)।
class PrayerScheduleService {
  PrayerScheduleService._();

  static bool isMuslimUser(String? religionBn) {
    if (religionBn == null || religionBn.trim().isEmpty) return false;
    final t = religionBn.trim();
    return t == 'ইসলাম' || t.contains('মুসলিম');
  }

  static Coordinates coordinatesForProfile(UserProfile? profile) {
    final cc = resolveCoordsForProfile(profile?.currentCountry);
    return Coordinates(cc.latitude, cc.longitude);
  }

  static String locationDescriptionBn(UserProfile? profile) {
    final cc = resolveCoordsForProfile(profile?.currentCountry);
    if (profile?.currentCountry == null || profile!.currentCountry!.trim().isEmpty) {
      return 'স্থান: ${cc.labelBn} (প্রোফাইলে দেশ সেট করুন)';
    }
    return 'স্থান: ${cc.labelBn}';
  }

  static List<PrayerSlotBn> slotsForDate(DateTime localDate, Coordinates coords) {
    final date = DateTime(localDate.year, localDate.month, localDate.day);
    final params = CalculationMethodParameters.karachi();
    final pt = PrayerTimes(
      date: date,
      coordinates: coords,
      calculationParameters: params,
    );

    final isFriday = date.weekday == DateTime.friday;
    final dhuhrName = isFriday ? 'জুম্মা (যোহর)' : 'যোহর';

    return [
      PrayerSlotBn('ফজর', pt.fajr.toLocal()),
      PrayerSlotBn(dhuhrName, pt.dhuhr.toLocal()),
      PrayerSlotBn('আসর', pt.asr.toLocal()),
      PrayerSlotBn('মাগরিব', pt.maghrib.toLocal()),
      PrayerSlotBn('ইশা', pt.isha.toLocal()),
    ];
  }

  /// আগামী নামাজ ও বাকি সময়।
  static NextPrayerInfo? nextPrayer(DateTime now, Coordinates coords) {
    final todaySlots = slotsForDate(now, coords);
    for (final s in todaySlots) {
      if (s.time.isAfter(now)) {
        return NextPrayerInfo(
          nameBn: s.nameBn,
          time: s.time,
          isTomorrow: false,
        );
      }
    }
    final tomorrow = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    final tomorrowPt = PrayerTimes(
      date: tomorrow,
      coordinates: coords,
      calculationParameters: CalculationMethodParameters.karachi(),
    );
    return NextPrayerInfo(
      nameBn: 'ফজর',
      time: tomorrowPt.fajr.toLocal(),
      isTomorrow: true,
    );
  }

  static String formatRemainingBn(DateTime now, DateTime prayerTime) {
    var d = prayerTime.difference(now);
    if (d.isNegative) return 'শীঘ্রই';
    final totalMin = d.inMinutes;
    final h = totalMin ~/ 60;
    final m = totalMin % 60;
    if (h > 0 && m > 0) {
      return '${toBnNumeral(h)} ঘণ্টা ${toBnNumeral(m)} মিনিট বাকি';
    }
    if (h > 0) return '${toBnNumeral(h)} ঘণ্টা বাকি';
    if (m > 0) return '${toBnNumeral(m)} মিনিট বাকি';
    return 'শীঘ্রই';
  }
}

class PrayerSlotBn {
  const PrayerSlotBn(this.nameBn, this.time);
  final String nameBn;
  final DateTime time;
}

class NextPrayerInfo {
  const NextPrayerInfo({
    required this.nameBn,
    required this.time,
    required this.isTomorrow,
  });

  final String nameBn;
  final DateTime time;
  final bool isTomorrow;
}
