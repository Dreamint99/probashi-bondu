import 'package:probashi_bondu/utils/bn_date_format.dart';

/// আপেক্ষিক সময় বাংলায় (ইনবক্স টাইমস্ট্যাম্প)।
String bnTimeAgoBn(DateTime past, DateTime now) {
  if (past.isAfter(now)) return 'এইমাত্র';
  final d = now.difference(past);
  if (d.inSeconds < 60) return 'এইমাত্র';
  if (d.inMinutes < 60) return '${toBnNumeral(d.inMinutes)} মিনিট আগে';
  if (d.inHours < 24) return '${toBnNumeral(d.inHours)} ঘণ্টা আগে';
  if (d.inDays < 7) return '${toBnNumeral(d.inDays)} দিন আগে';
  return formatBnFullDate(past);
}
