const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
const _bnMonths = [
  'জানুয়ারি',
  'ফেব্রুয়ারি',
  'মার্চ',
  'এপ্রিল',
  'মে',
  'জুন',
  'জুলাই',
  'আগস্ট',
  'সেপ্টেম্বর',
  'অক্টোবর',
  'নভেম্বর',
  'ডিসেম্বর',
];

String toBnNumeral(int n) {
  return n.toString().split('').map((c) => _bnDigits[int.parse(c)]).join();
}

/// যেমন: ১৫ জানুয়ারি ২০২৪
String formatBnFullDate(DateTime d) {
  return '${toBnNumeral(d.day)} ${_bnMonths[d.month - 1]} ${toBnNumeral(d.year)}';
}

String formatBnMoney(num? v) {
  if (v == null) return '—';
  final r = v.round();
  return '৳ ${toBnNumeral(r)}';
}

/// প্রবাসে কত দিন — বছর/মাস/দিন আনুমানিক
class AbroadBreakdown {
  AbroadBreakdown({required this.years, required this.months, required this.days, required this.totalDays});
  final int years;
  final int months;
  final int days;
  final int totalDays;

  /// ক্যালেন্ডার-ভিত্তিক বয়স; একই দিন হলে খালি নয় — [totalDays] ব্যবহার করে।
  String toBnSentence() {
    final parts = <String>[];
    if (years > 0) parts.add('${toBnNumeral(years)} বছর');
    if (months > 0) parts.add('${toBnNumeral(months)} মাস');
    if (days > 0) parts.add('${toBnNumeral(days)} দিন');
    if (parts.isEmpty) {
      if (totalDays <= 0) return '০ দিন';
      return '${toBnNumeral(totalDays)} দিন';
    }
    return parts.join(' ');
  }
}

/// শুধু তারিখ (স্থানীয় দিন শুরু)।
DateTime bnDateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// প্রথম প্রবাস দিন থেকে আজ পর্যন্ত ক্যালেন্ডার দিন (আজসহ গণনা)।
int inclusiveAbroadDays(DateTime? firstArrivalAbroad, DateTime now) {
  if (firstArrivalAbroad == null) return 0;
  final start = bnDateOnly(firstArrivalAbroad);
  final end = bnDateOnly(now);
  if (end.isBefore(start)) return 0;
  return end.difference(start).inDays + 1;
}

AbroadBreakdown abroadBreakdownFrom(DateTime arrival, DateTime now) {
  final start = bnDateOnly(arrival);
  final end = bnDateOnly(now);
  if (end.isBefore(start)) {
    return AbroadBreakdown(years: 0, months: 0, days: 0, totalDays: 0);
  }
  var y = end.year - start.year;
  var m = end.month - start.month;
  var d = end.day - start.day;
  if (d < 0) {
    m--;
    final daysInPrev = DateTime(end.year, end.month, 0).day;
    d += daysInPrev;
  }
  if (m < 0) {
    y--;
    m += 12;
  }
  final totalDays = end.difference(start).inDays + 1;
  return AbroadBreakdown(years: y, months: m, days: d, totalDays: totalDays);
}

String countdownBn(DateTime target, DateTime now) {
  if (target.isBefore(now)) return 'তারিখ অতিক্রান্ত';
  final diff = target.difference(now);
  final days = diff.inDays;
  if (days >= 365) {
    final y = days ~/ 365;
    return 'আনুমানিক ${toBnNumeral(y)} বছরের মধ্যে';
  }
  if (days >= 30) {
    final mo = days ~/ 30;
    return 'আনুমানিক ${toBnNumeral(mo)} মাস';
  }
  return 'আর ${toBnNumeral(days)} দিন';
}

/// স্থানীয় সময় → বাংলা সংখ্যায় ঘণ্টা:মিনিট
String formatBnClock(DateTime local) {
  String bn2(int n) {
    if (n < 10) return '${toBnNumeral(0)}${toBnNumeral(n)}';
    return n.toString().split('').map((c) => toBnNumeral(int.parse(c))).join();
  }

  return '${bn2(local.hour)}:${bn2(local.minute)}';
}
