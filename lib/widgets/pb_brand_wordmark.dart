import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';

/// ইন-অ্যাপ টেক্সট ব্র্যান্ড — শুধু «প্রবাসী বন্ধু» (বাংলা)।
class PbBrandTitleBn extends StatelessWidget {
  const PbBrandTitleBn({
    super.key,
    this.fontSize = 28,
    this.height = 1.15,
    this.textAlign = TextAlign.start,
    this.onDarkBackground = true,
  });

  final double fontSize;
  final double height;
  final TextAlign textAlign;

  /// হেডার নেভি বা ক্রিম ব্যাকগ্রাউন্ড।
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.headlineMedium;
    final c1 = onDarkBackground ? PbColors.onForest : PbColors.brandNavy;
    final c2 = onDarkBackground ? PbColors.brandSunSoft : PbColors.brandGreen;
    return Text.rich(
      TextSpan(
        style: base?.copyWith(
          fontSize: fontSize,
          height: height,
          fontWeight: FontWeight.w800,
        ),
        children: [
          TextSpan(text: 'প্রবাসী', style: TextStyle(color: c1)),
          TextSpan(text: ' ', style: TextStyle(color: c1)),
          TextSpan(text: 'বন্ধু', style: TextStyle(color: c2)),
        ],
      ),
      textAlign: textAlign,
    );
  }
}
