import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/screens/tools/ai_assistant_screen.dart';
import 'package:probashi_bondu/screens/tools/contract_analyzer_screen.dart';
import 'package:probashi_bondu/screens/tools/cv_maker_screen.dart';
import 'package:probashi_bondu/screens/tools/embassy_list_screen.dart';
import 'package:probashi_bondu/screens/tools/emergency_numbers_screen.dart';
import 'package:probashi_bondu/screens/tools/prayer_qibla_screen.dart';
import 'package:probashi_bondu/screens/tools/translator_screen.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/widgets/tools_hub_widgets.dart';

class ToolsTab extends StatelessWidget {
  const ToolsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: PbColors.pageBackground,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: ToolsHubHeader()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                ToolsAiHeroCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AiAssistantScreen()),
                  ),
                ),
                const ToolsSectionHeader(
                  title: 'দৈনন্দিন',
                  subtitle: 'প্রতিদিনের কাজ — সময়, ভাষা ও নিরাপত্তা।',
                ),
                ToolsUtilityCard(
                  icon: Icons.translate_rounded,
                  iconBg: PbColors.pastelTeal,
                  iconFg: PbColors.iconTeal,
                  title: 'ট্রান্সলেটর',
                  subtitle: 'বাংলা, ইংরেজি, আরবি — দ্রুত অনুবাদ ও কপি',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const TranslatorScreen()),
                  ),
                ),
                ToolsUtilityCard(
                  icon: Icons.mosque_rounded,
                  iconBg: PbColors.pastelGreen,
                  iconFg: PbColors.iconGreen,
                  title: 'নামাজের সময় ও কিবলা',
                  subtitle: 'আজকের ওয়াক্ত · পরবর্তী নামাজ · কিবলার দিক',
                  onTap: () {
                    final prof = context.read<UserProfileStore>().savedProfile;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => PrayerQiblaScreen(profile: prof)),
                    );
                  },
                ),
                ToolsUtilityCard(
                  icon: Icons.emergency_rounded,
                  iconBg: PbColors.pastelRed,
                  iconFg: PbColors.iconRed,
                  title: 'ইমার্জেন্সি নম্বর',
                  subtitle: 'দেশভিত্তিক জরুরি লাইন — এক চাপে কল',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const EmergencyNumbersScreen()),
                  ),
                ),
                ToolsUtilityCard(
                  icon: Icons.account_balance_rounded,
                  iconBg: PbColors.pastelBlue,
                  iconFg: PbColors.iconBlue,
                  title: 'দূতাবাস ও মিশন',
                  subtitle: 'প্রোফাইল অনুযায়ী দেশ · কল · মানচিত্র · শেয়ার',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const EmbassyListScreen()),
                  ),
                ),
                const SizedBox(height: 6),
                const ToolsSectionHeader(
                  title: 'কর্মজীবন',
                  subtitle: 'চাকরি ও চুক্তি — স্মার্ট সহায়তা।',
                ),
                ToolsUtilityCard(
                  icon: Icons.gavel_rounded,
                  iconBg: PbColors.pastelOrange,
                  iconFg: PbColors.iconOrange,
                  title: 'চুক্তি বিশ্লেষক',
                  subtitle: 'নথি বা ছবি আপলোড — ঝুঁকি ও শর্ত বাংলায় সারাংশ',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const ContractAnalyzerScreen()),
                  ),
                ),
                ToolsUtilityCard(
                  icon: Icons.work_outline_rounded,
                  iconBg: PbColors.pastelPurple.withValues(alpha: 0.85),
                  iconFg: PbColors.iconPurple,
                  title: 'সিভি মেকার',
                  subtitle: 'পরের আপডেটে আরও উন্নত হবে',
                  compact: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const CvMakerScreen()),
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
