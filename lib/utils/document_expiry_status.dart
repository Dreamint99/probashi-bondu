import 'package:probashi_bondu/utils/bn_date_format.dart';

/// নথির মেয়াদ UI স্টেট।
enum DocumentExpiryStatus {
  incomplete,
  active,
  soonExpire,
  expired,
}

DocumentExpiryStatus documentExpiryStatusFor(DateTime? expiry, {int soonDays = 90}) {
  if (expiry == null) return DocumentExpiryStatus.incomplete;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final exp = DateTime(expiry.year, expiry.month, expiry.day);
  final days = exp.difference(today).inDays;
  if (days < 0) return DocumentExpiryStatus.expired;
  if (days <= soonDays) return DocumentExpiryStatus.soonExpire;
  return DocumentExpiryStatus.active;
}

String documentExpiryLabelBn(DocumentExpiryStatus s) {
  switch (s) {
    case DocumentExpiryStatus.incomplete:
      return 'তথ্য অসম্পূর্ণ';
    case DocumentExpiryStatus.active:
      return 'সক্রিয়';
    case DocumentExpiryStatus.soonExpire:
      return 'শীঘ্রই মেয়াদ শেষ';
    case DocumentExpiryStatus.expired:
      return 'মেয়াদ শেষ';
  }
}

/// দিন বাকি — মেয়াদোত্তীর্ণ হলে ঋণাত্মক।
int? daysUntilExpiry(DateTime? expiry) {
  if (expiry == null) return null;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final exp = DateTime(expiry.year, expiry.month, expiry.day);
  return exp.difference(today).inDays;
}

String expiryCountdownBn(DateTime? expiry) {
  final d = daysUntilExpiry(expiry);
  if (d == null) return 'মেয়াদ সেট করুন';
  if (d < 0) return 'মেয়াদ ${toBnNumeral(-d)} দিন আগে শেষ';
  if (d == 0) return 'আজ মেয়াদ শেষ';
  return 'আর ${toBnNumeral(d)} দিন';
}
