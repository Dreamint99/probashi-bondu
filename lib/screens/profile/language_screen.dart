import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('ভাষা'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PbColors.cardStroke),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: PbColors.pastelTeal,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.translate_rounded, color: PbColors.iconTeal, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'শুধু বাংলা',
                        style: t.titleLarge?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'প্রবাসী বন্ধু এখন সম্পূর্ণ বাংলা ইন্টারফেসে—যাতে কম টেকনিকাল মানুষও সহজে বুঝতে পারেন। অন্য ভাষা ভবিষ্যতে যোগ করা হবে।',
                  style: t.bodyLarge?.copyWith(color: PbColors.forestMuted, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
