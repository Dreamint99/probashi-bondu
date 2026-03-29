import 'package:probashi_bondu/utils/bn_date_format.dart';

/// বাংলায় পূর্ণসংখ্যার নাম (কার্ডিনাল) — ০ থেকে ৯,৯৯,৯৯৯ পর্যন্ত।
String bnCardinalWords(int n) {
  if (n < 0) return bnCardinalWords(0);
  if (n < 100) return _below100(n);
  if (n < 1000) {
    final h = n ~/ 100;
    final r = n % 100;
    final head = h == 1 ? 'একশো' : '${_unit(h)}শো';
    if (r == 0) return head;
    return '$head ${_below100(r)}';
  }
  if (n < 100000) {
    final th = n ~/ 1000;
    final r = n % 1000;
    final head = th == 1 ? 'এক হাজার' : '${_below1000(th)} হাজার';
    if (r == 0) return head;
    if (r < 100) return '$head ${_below100(r)}';
    return '$head ${bnCardinalWords(r)}';
  }
  final lk = n ~/ 100000;
  final r = n % 100000;
  final head = lk == 1 ? 'এক লক্ষ' : '${bnCardinalWords(lk)} লক্ষ';
  if (r == 0) return head;
  return '$head ${bnCardinalWords(r)}';
}

/// হিরো টেক্সট: ছোট সংখ্যায় অংক, বড় সংখ্যায় শব্দে (পড়তে সুখকর)।
String probashiDaysPrimaryPhrase(int inclusiveDays) {
  if (inclusiveDays <= 0) return '০ দিন';
  if (inclusiveDays < 1000) return '${toBnNumeral(inclusiveDays)} দিন';
  return '${bnCardinalWords(inclusiveDays)} দিন';
}

String _unit(int d) {
  const u = ['', 'এক', 'দুই', 'তিন', 'চার', 'পাঁচ', 'ছয়', 'সাত', 'আট', 'নয়'];
  return u[d];
}

String _below100(int n) {
  if (n <= 0) return 'শূন্য';
  if (n < 10) return _unit(n);
  const teens = [
    'দশ',
    'এগারো',
    'বারো',
    'তেরো',
    'চোদ্দ',
    'পনেরো',
    'সোলো',
    'সাতাশ',
    'আঠারো',
    'উনিশ',
  ];
  if (n < 20) return teens[n - 10];
  const tens = ['', '', 'বিশ', 'ত্রিশ', 'চল্লিশ', 'পঞ্চাশ', 'ষাট', 'সত্তর', 'আশি', 'নব্বই'];
  final t = n ~/ 10;
  final o = n % 10;
  if (o == 0) return tens[t];
  if (t == 2) {
    const o20 = ['', 'একুশ', 'বাইশ', 'তেইশ', 'চব্বিশ', 'পঁচিশ', 'ছাব্বিশ', 'সাতাশ', 'আটাশ', 'উনত্রিশ'];
    return o20[o];
  }
  if (t == 3) {
    const o30 = ['', 'একত্রিশ', 'বত্রিশ', 'তেত্রিশ', 'চৌত্রিশ', 'পঁয়ত্রিশ', 'ছত্রিশ', 'সাইত্রিশ', 'আটত্রিশ', 'উনচল্লিশ'];
    return o30[o];
  }
  if (t == 4) {
    const o40 = ['', 'একচল্লিশ', 'বিয়াল্লিশ', 'তেতাল্লিশ', 'চুয়াল্লিশ', 'পঁয়তাল্লিশ', 'ছেচল্লিশ', 'সাতচল্লিশ', 'আটচল্লিশ', 'উনপঞ্চাশ'];
    return o40[o];
  }
  if (t == 5) {
    const o50 = ['', 'একান্ন', 'বায়ান্ন', 'তিপ্পান্ন', 'চুয়ান্ন', 'পঞ্চান্ন', 'ছাপ্পান্ন', 'সাতান্ন', 'আটান্ন', 'উনষাট'];
    return o50[o];
  }
  if (t == 6) {
    const o60 = ['', 'একষট্টি', 'বাষট্টি', 'তেষট্টি', 'চৌষট্টি', 'পঁয়ষট্টি', 'ছেষট্টি', 'সাতষট্টি', 'আটষট্টি', 'উনসত্তর'];
    return o60[o];
  }
  if (t == 7) {
    const o70 = ['', 'একাত্তর', 'বাহাত্তর', 'তিয়াত্তর', 'চুয়াত্তর', 'পঁচাত্তর', 'ছিয়াত্তর', 'সাতাত্তর', 'আটাত্তর', 'উনআশি'];
    return o70[o];
  }
  if (t == 8) {
    const o80 = ['', 'একাশি', 'বিরাশি', 'তিরাশি', 'চুরাশি', 'পঁচাশি', 'ছিয়াশি', 'সাতাশি', 'আটাশি', 'উননব্বই'];
    return o80[o];
  }
  const o90 = ['', 'একানব্বই', 'বিরানব্বই', 'তিরানব্বই', 'চুরানব্বই', 'পঁচানব্বই', 'ছিয়ানব্বই', 'সাতানব্বই', 'আটানব্বই', 'নিরানব্বই'];
  return o90[o];
}

String _below1000(int n) {
  if (n < 100) return _below100(n);
  final h = n ~/ 100;
  final r = n % 100;
  final head = h == 1 ? 'একশো' : '${_unit(h)}শো';
  if (r == 0) return head;
  return '$head ${_below100(r)}';
}
