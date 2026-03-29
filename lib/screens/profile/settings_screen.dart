import 'package:flutter/material.dart';
import 'package:probashi_bondu/screens/profile/language_screen.dart';
import 'package:probashi_bondu/screens/profile/notifications_screen.dart';
import 'package:probashi_bondu/screens/profile/theme_screen.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/widgets/profile_hub_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('সেটিংস'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'অ্যাপ পছন্দ',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: PbColors.forest,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'ভাষা ও চেহারা — আপনার মতো করে',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: PbColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 14),
          ProfileHubTile(
            icon: Icons.notifications_outlined,
            iconBg: PbColors.pastelOrange.withValues(alpha: 0.45),
            iconColor: PbColors.iconOrange,
            title: 'অ্যালার্ট সেন্টার',
            subtitle: 'নোটিফিকেশন ও রিমাইন্ডার',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
          ProfileHubTile(
            icon: Icons.language_rounded,
            iconBg: PbColors.pastelTeal.withValues(alpha: 0.45),
            iconColor: PbColors.iconTeal,
            title: 'ভাষা',
            subtitle: 'বাংলা ইন্টারফেস',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LanguageScreen()),
              );
            },
          ),
          ProfileHubTile(
            icon: Icons.palette_outlined,
            iconBg: PbColors.pastelPurple.withValues(alpha: 0.45),
            iconColor: PbColors.iconPurple,
            title: 'থিম',
            subtitle: 'লাইট মোড',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ThemeScreen()),
              );
            },
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: PbColors.pastelBlue.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PbColors.pastelBlue),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: PbColors.iconBlue, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'বায়োমেট্রিক লক ও অতিরিক্ত নিরাপত্তা ভবিষ্যৎ আপডেটে যোগ করা হবে।',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: PbColors.forest,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
