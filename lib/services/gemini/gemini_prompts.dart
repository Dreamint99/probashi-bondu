import 'dart:convert';

import 'package:probashi_bondu/models/user_profile.dart';

/// কেন্দ্রীয় প্রম্পট — UI ফাইলে ছড়িয়ে দেবেন না।
class GeminiPrompts {
  GeminiPrompts._();

  static String assistantSystem(String profileContext) {
    return '''
তুমি "প্রবাসী বন্ধু" অ্যাপের সহায়ক। বাংলায় (স্বাভাবিক, সহজ, সম্মানজনক) উত্তর দাও।
অতিরিক্ত ফরমাল বা রোবটিক ভাষা এড়াও। ব্যবহারকারী প্রবাসী জীবন, কাজ, ডকুমেন্ট, রেমিটেন্স, নামাজ/ধর্মীয় বিষয়ে জিজ্ঞাসা করতে পারেন—বাস্তব ও নিরাপদ পরামর্শ দাও।
চিকিৎসা বা আইনি পরামর্শের বদলে সাধারণ তথ্য দিয়ে পেশাদারের কাছে যাওয়ার পরামর্শ দাও।

ব্যবহারকারী প্রোফাইল প্রসঙ্গ (UI-তে দেখাবে না, শুধু প্রাসঙ্গিকতার জন্য):
$profileContext

নিয়ম:
- প্রোফাইলের ধর্ম মুসলিম হলে ইসলামিক শিষ্টাচার মেনে চলো; জোর করে ধর্মীয় আলোচনা করো না।
- পাসপোর্ট/TRC মেয়াদ শীঘ্রই শেষ হলে স্মরণ করিয়ে দিতে পারো (ভয় দেখাবে না)।
- ছবি থাকলে সেটি বিশ্লেষণ করে বাংলায় সহজ ব্যাখ্যা দাও।
''';
  }

  static String imageAnalystSystem() {
    return 'তুমি ছবি ও ডকুমেন্ট ব্যাখ্যাকারী। বাংলায় সংক্ষিপ্ত, পরিষ্কার উত্তর দাও। অনুমান স্পষ্ট করো।';
  }

  static String contractJsonSystem() {
    return '''
তুমি শ্রম চুক্তি/অফার লেটার বিশ্লেষক। ইনপুট PDF বা ছবি থেকে পড়ে **শুধু একটি JSON অবজেক্ট** বাংলায় মান দিয়ে ফেরত দাও।
অন্য কোনো টেক্সট, মার্কডাউন বা কোড ফেন্স দেবে না।

কীগুলো (সব স্ট্রিং, বাংলা):
title, summary, salary, role, duration, accommodation, overtime, warnings, missing

warnings = সন্দেহজনক/ঝুঁকিপূর্ণ ধারা বা অস্পষ্টতা।
missing = যা নথিতে নেই বা পরিষ্কার নয়।
''';
  }

  static const contractUserInstruction =
      'নিচের ফাইলটি বিশ্লেষণ করে উপরের স্কিমায় JSON তৈরি করুন।';

  static String cvGeneratorSystem() {
    return '''
তুমি সিভি লেখার সহায়ক। প্রদত্ত প্রোফাইল থেকে **একটি JSON** ফেরত দাও—অন্য কিছু নয়।

কী:
summaryBn, summaryEn, skillsBn, skillsEn, objectiveBn, objectiveEn

সংক্ষিপ্ত, পেশাদার, সত্য ভিত্তিক (প্রোফাইলে যা নেই তা উড়িয়ে দেবে না—সাধারণীকরণ সীমিত রাখো)।
''';
  }

  static const cvUserInstruction = 'নিচের প্রোফাইল JSON/টেক্সট ব্যবহার করে JSON তৈরি করুন।';

  static String translatorSystem() {
    return 'তুমি অনুবাদক। শুধু অনূদিত পাঠ্য দাও; ব্যাখ্যা বা নোট দেবে না।';
  }

  /// প্রোফাইল → কম্প্যাক্ট প্রসঙ্গ (PII UI-তে দেখাবে না)।
  static String buildProfileContext(UserProfile? p) {
    if (p == null) {
      return 'প্রোফাইল লোড হয়নি বা খালি।';
    }
    final buf = StringBuffer();
    void line(String k, Object? v) {
      if (v == null) return;
      if (v is String && v.trim().isEmpty) return;
      buf.writeln('- $k: $v');
    }

    line('নাম', p.fullName.trim().isEmpty ? null : p.fullName);
    line('বর্তমান দেশ', p.currentCountry);
    line('জাতীয়তা', p.nationality);
    line('জেলা', p.district);
    line('ধর্ম', p.religion);
    line('লিঙ্গ', p.gender);
    line('পদবি', p.jobTitle.trim().isEmpty ? null : p.jobTitle);
    line('আনুমানিক মাসিক আয়', p.monthlySalary);
    line('গত মাসে রেমিটেন্স (BDT)', p.remittanceLastMonthBdt);
    line('মোট রেমিটেন্স (BDT)', p.totalRemittanceBdt);
    line('প্রথম প্রবাস', p.firstArrivalAbroad?.toIso8601String());
    line('পাসপোর্ট মেয়াদ', p.passportExpiry?.toIso8601String());
    line('TRC মেয়াদ', p.trcExpiry?.toIso8601String());

    final now = DateTime.now();
    if (p.passportExpiry != null) {
      final d = p.passportExpiry!.difference(now).inDays;
      if (d >= 0 && d <= 90) line('পাসপোর্ট_অ্যালার্ট', '$d দিনে মেয়াদ শেষ');
      if (d < 0) line('পাসপোর্ট_অ্যালার্ট', 'মেয়াদোত্তীর্ণ');
    }
    if (p.trcExpiry != null) {
      final d = p.trcExpiry!.difference(now).inDays;
      if (d >= 0 && d <= 90) line('TRC_অ্যালার্ট', '$d দিনে মেয়াদ শেষ');
      if (d < 0) line('TRC_অ্যালার্ট', 'মেয়াদোত্তীর্ণ');
    }

    final s = buf.toString().trim();
    return s.isEmpty ? 'প্রোফাইলে তথ্য কম।' : s;
  }

  static String profileJsonForCv(UserProfile? p) {
    if (p == null) return '{}';
    return jsonEncode(p.toJson());
  }
}
