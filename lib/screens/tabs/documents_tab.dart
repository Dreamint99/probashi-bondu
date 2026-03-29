import 'package:flutter/material.dart';
import 'package:probashi_bondu/screens/documents/passport_hub_screen.dart';
import 'package:probashi_bondu/screens/documents/trc_hub_screen.dart';
import 'package:probashi_bondu/screens/documents/vault_screen.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';

/// নথি ও নিরাপত্তা — প্রিমিয়াম হাব।
class DocumentsTab extends StatelessWidget {
  const DocumentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ColoredBox(
      color: PbColors.pageBackground,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'নথি ও নিরাপত্তা',
                    style: t.headlineSmall?.copyWith(
                      color: PbColors.forest,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ভল্ট, পাসপোর্ট ও রেসিডেন্স — স্ক্যান, মেয়াদ ও নিরাপদ সংরক্ষণ',
                    style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.35),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  'সেবাসমূহ',
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                ),
                const SizedBox(height: 12),
                _DocHubCard(
                  icon: Icons.folder_special_rounded,
                  iconBg: PbColors.pastelPurple,
                  iconFg: PbColors.iconPurple,
                  title: 'ডক / সিকিউর স্টোরেজ',
                  subtitle: 'বিভাগ · খোঁজ · সামনে-পিছে · শেয়ার',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const VaultScreen()),
                  ),
                ),
                const SizedBox(height: 10),
                _DocHubCard(
                  icon: Icons.menu_book_rounded,
                  iconBg: PbColors.pastelBlue,
                  iconFg: PbColors.iconBlue,
                  title: 'পাসপোর্ট',
                  subtitle: 'অটো স্ক্যান · মেয়াদ · সম্পাদনা',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PassportHubScreen()),
                  ),
                ),
                const SizedBox(height: 10),
                _DocHubCard(
                  icon: Icons.badge_rounded,
                  iconBg: PbColors.pastelGreen,
                  iconFg: PbColors.iconGreen,
                  title: 'রেসিডেন্স পারমিট',
                  subtitle: 'পারমিট · স্ক্যান · নবায়ন সতর্কতা',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const TrcHubScreen()),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocHubCard extends StatelessWidget {
  const _DocHubCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: PbColors.cardStroke),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 28, color: iconFg),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.3),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: PbColors.textMuted.withValues(alpha: 0.7)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
