import 'package:probashi_bondu/utils/bn_date_format.dart';

/// দশমিকসহ বাংলা সংখ্যা (যেমন ৩০.৫২)।
String formatBnDecimal(double value, [int fractionDigits = 2]) {
  final s = value.toStringAsFixed(fractionDigits);
  final parts = s.split('.');
  final whole = int.tryParse(parts[0]) ?? 0;
  final wholeBn = toBnNumeral(whole);
  if (parts.length < 2) return wholeBn;
  final frac = parts[1];
  final fracBn = frac.split('').map((c) => toBnNumeral(int.parse(c))).join();
  return '$wholeBn.$fracBn';
}
