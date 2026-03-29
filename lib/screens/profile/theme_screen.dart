import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';

class ThemeScreen extends StatelessWidget {
  const ThemeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('থিম'),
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
                        color: PbColors.pastelGreen,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.wb_sunny_rounded, color: PbColors.iconGreen, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'শুধু লাইট মোড',
                        style: t.titleLarge?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'চোখের আরাম ও পরিষ্কার পড়ার অভিজ্ঞতার জন্য অ্যাপটি সবসময় উজ্জ্বল থিমে চলে। ডার্ক মোড পরে যোগ করা যাবে।',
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
