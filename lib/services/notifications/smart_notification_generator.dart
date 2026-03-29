import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/utils/bn_cardinal_words.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

/// বার্তার টেক্সট তৈরি — কোনো সাইড ইফেক্ট ছাড়াই।
abstract final class SmartNotificationGenerator {
  static const _motivation = [
    'আজ একটা ছোট লক্ষ্য সেট করুন — ধাপে ধাপে এগোবেন।',
    'নিজের যত্ন নিন; প্রবাস মানে শুধু কাজ নয়, ভারসাম্যও।',
    'আজ পরিবারকে একবার হলেও খোঁজ নিন 💙',
    'স্বাস্থ্য ও বিশ্রাম — উভয়ই আপনার অধিকার।',
    'আজ একটি কাজ আগে থেকে শেষ করে নিন, মন হালকা লাগবে।',
  ];

  static const _features = [
    ('ট্রান্সলেটর', 'আজ একটি বাক্য অনুবাদ করে দেখুন — দরকার পড়তে পারে।'),
    ('ডকুমেন্ট ভল্ট', 'গুরুত্বপূর্ণ ফাইল নিরাপদে রাখুন — একবার চেক করুন।'),
    ('নামাজ ও কিবলা', 'ওয়াক্ত ও কিবলা টুল খুলে মনটা সাজিয়ে নিন।'),
    ('জরুরি নম্বর', 'দেশ অনুযায়ী জরুরি নম্বর একবার দেখে রাখুন।'),
    ('প্রবাসী সহায়ক', 'স্মার্ট সহায়ককে একটি ছোট প্রশ্ন করুন।'),
    ('দূতাবাস', 'আপনার দেশের দূতাবাসের তথ্য হাতের কাছে রাখুন।'),
    ('রেমিট্যান্স', 'এই মাসের পাঠানোর পরিকল্পনা একবার দেখুন।'),
  ];

  static String motivationForDay(DateTime date) => _motivation[date.day % _motivation.length];

  static (String title, String body) featureTipForDay(DateTime date) {
    final i = (date.day + date.month * 3) % _features.length;
    final e = _features[i];
    return ('আজকের টিপ: ${e.$1}', e.$2);
  }

  static (String title, String body) prayerReminder(String prayerNameBn) {
    return (
      '🕌 $prayerNameBn ১৫ মিনিট পর',
      'প্রস্তুতি নিন — শান্ত মনে ওয়াক্ত আদায় করুন।',
    );
  }

  static (String title, String body)? probashiMilestone(UserProfile? p, DateTime onDate) {
    final arrival = p?.firstArrivalAbroad;
    if (arrival == null) return null;
    final start = DateTime(arrival.year, arrival.month, arrival.day);
    final end = DateTime(onDate.year, onDate.month, onDate.day);
    if (end.isBefore(start)) return null;
    final days = end.difference(start).inDays + 1;
    if (days < 1) return null;
    final phrase = probashiDaysPrimaryPhrase(days);
    return (
      'প্রবাসে আপনার দিনগুলো গণ্য হচ্ছে 💙',
      'আজ পর্যন্ত $phrase — আপনার পরিশ্রমের কথা মনে রাখব।',
    );
  }

  static (String title, String body)? passportReminder(int daysLeft) {
    if (daysLeft < 0) {
      return ('পাসপোর্ট মেয়াদ শেষ', 'নবায়ন বা নতুন পাসপোর্ট নিয়ে দ্রুত পদক্ষেপ নিন।');
    }
    if (daysLeft == 0) {
      return ('পাসপোর্ট আজ শেষ', 'আজই নবায়ন বা পরবর্তী পদক্ষেপ নিন।');
    }
    return (
      'পাসপোর্ট মেয়াদ শীঘ্রই',
      'আর ${toBnNumeral(daysLeft)} দিনে মেয়াদ শেষ — আগে থেকে ব্যবস্থা নিন।',
    );
  }

  static (String title, String body)? trcReminder(int daysLeft) {
    if (daysLeft < 0) {
      return ('রেসিডেন্স পারমিটের মেয়াদ শেষ', 'নবায়ন বা নিয়োগকর্তার সাথে যোগাযোগ করুন।');
    }
    if (daysLeft == 0) {
      return ('রেসিডেন্স পারমিট আজ শেষ', 'আজই নবায়নের ব্যবস্থা করুন।');
    }
    return (
      'রেসিডেন্স পারমিটের মেয়াদ সামনে',
      'আর ${toBnNumeral(daysLeft)} দিন বাকি — নথি আপডেট রাখুন।',
    );
  }

  static int calendarDaysUntil(DateTime today, DateTime? expiry) {
    if (expiry == null) return 9999;
    final a = DateTime(today.year, today.month, today.day);
    final b = DateTime(expiry.year, expiry.month, expiry.day);
    return b.difference(a).inDays;
  }

  static bool shouldFireDocMilestone(int daysLeft) {
    return daysLeft <= 0 || daysLeft == 1 || daysLeft == 7 || daysLeft == 30;
  }

  static (String title, String body) activityNudge() {
    return (
      'আপনাকে মিস করছি',
      'কয়েকদিন দেখা হয়নি — নতুন টুল ও আপডেট একবার দেখে যান।',
    );
  }

  static (String title, String body) remittanceWeekly() {
    return (
      'রেমিট্যান্স',
      'এই সপ্তাহে পাঠানোর পরিকল্পনা আছে? একবার ট্র্যাকার খুলে দেখুন।',
    );
  }

  static (String title, String body) embassyFutureHook() {
    return (
      'গুরুত্বপূর্ণ তথ্য',
      'দূতাবাস সংক্রান্ত আপডেট থাকলে এখানে জানানো হবে।',
    );
  }
}
