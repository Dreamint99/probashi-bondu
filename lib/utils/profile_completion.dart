import 'package:probashi_bondu/data/countries_data.dart';
import 'package:probashi_bondu/models/user_profile.dart';

class ProfileCompletionItem {
  const ProfileCompletionItem({required this.label, required this.done});
  final String label;
  final bool done;
}

/// প্রোফাইল সম্পূর্ণতা — [UserProfile.hasMinimumProfile] এর সাথে সামঞ্জস্যপূর্ণ।
List<ProfileCompletionItem> profileCompletionItems(UserProfile? p) {
  if (p == null) {
    return const [
      ProfileCompletionItem(label: 'প্রোফাইল তথ্য', done: false),
    ];
  }
  final needDistrict = isBangladeshNationality(p.nationality);
  return [
    ProfileCompletionItem(label: 'পুরো নাম', done: p.fullName.trim().isNotEmpty),
    ProfileCompletionItem(label: 'জন্মতারিখ', done: p.dateOfBirth != null),
    ProfileCompletionItem(label: 'লিঙ্গ', done: p.gender != null && p.gender!.isNotEmpty),
    ProfileCompletionItem(label: 'বর্তমান দেশ', done: p.currentCountry != null && p.currentCountry!.isNotEmpty),
    ProfileCompletionItem(label: 'জাতীয়তা', done: p.nationality != null && p.nationality!.isNotEmpty),
    if (needDistrict) ProfileCompletionItem(label: 'জেলা', done: p.district != null && p.district!.isNotEmpty),
    ProfileCompletionItem(label: 'ধর্ম', done: p.religion != null && p.religion!.isNotEmpty),
    ProfileCompletionItem(label: 'প্রবাস শুরু', done: p.firstArrivalAbroad != null),
    ProfileCompletionItem(label: 'শেষ বাংলা সফর', done: p.lastVisitHome != null),
    ProfileCompletionItem(label: 'চাকরির ধরন', done: p.jobTitle.trim().isNotEmpty),
  ];
}

int profileCompletionPercent(UserProfile? p) {
  final items = profileCompletionItems(p);
  if (items.isEmpty) return 0;
  final done = items.where((e) => e.done).length;
  return ((done / items.length) * 100).round().clamp(0, 100);
}

bool profileIsComplete(UserProfile? p) => p?.hasMinimumProfile ?? false;
