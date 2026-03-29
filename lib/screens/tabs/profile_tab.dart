import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/screens/onboarding/profile_wizard_screen.dart';
import 'package:probashi_bondu/screens/profile/edit_profile_screen.dart';
import 'package:probashi_bondu/screens/profile/notifications_screen.dart';
import 'package:probashi_bondu/screens/profile/profile_completion_screen.dart';
import 'package:probashi_bondu/screens/profile/profile_detail_screen.dart';
import 'package:probashi_bondu/screens/profile/settings_screen.dart';
import 'package:probashi_bondu/services/auth_service.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/profile_completion.dart';
import 'package:probashi_bondu/widgets/profile_hub_widgets.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  String _initial(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    return String.fromCharCodes(name.trim().runes.take(1));
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('লগআউট?'),
        content: const Text('আপনি আবার লগইন করতে পারবেন।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('না')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: PbColors.iconRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('লগআউট'),
          ),
        ],
      ),
    );
    if (go == true && context.mounted) {
      await context.read<AuthService>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: PbColors.pageBackground,
      child: Consumer<UserProfileStore>(
        builder: (context, store, _) {
          final profile = store.savedProfile;
          final name = profile != null && profile.fullName.trim().isNotEmpty
              ? profile.fullName.trim()
              : 'প্রোফাইল সেটআপ';
          final country = profile?.currentCountry ?? 'দেশ সেট করুন';
          final job = profile != null && profile.jobTitle.trim().isNotEmpty
              ? profile.jobTitle.trim()
              : 'পেশা সেট করুন';
          final meta = '$country · $job';
          final pct = profileCompletionPercent(profile);
          final complete = profileIsComplete(profile);

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: const ProfileHubHeader(),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    ProfileSummaryCard(
                      initial: _initial(profile?.fullName),
                      name: name,
                      metaLine: meta,
                      completionPercent: pct,
                      complete: complete,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const ProfileDetailScreen()),
                        );
                      },
                      onEditTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const EditProfileScreen()),
                        );
                      },
                    ),
                    const ProfileSectionLabel(
                      title: 'আমার প্রোফাইল',
                      subtitle: 'দেখুন ও সম্পাদনা',
                    ),
                    ProfileHubTile(
                      icon: Icons.person_search_rounded,
                      iconBg: PbColors.pastelBlue.withValues(alpha: 0.45),
                      iconColor: PbColors.iconBlue,
                      title: 'প্রোফাইল দেখুন',
                      subtitle: 'সব তথ্য এক জায়গায়',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const ProfileDetailScreen()),
                        );
                      },
                    ),
                    ProfileHubTile(
                      icon: Icons.edit_note_rounded,
                      iconBg: PbColors.pastelTeal.withValues(alpha: 0.45),
                      iconColor: PbColors.iconTeal,
                      title: 'এডিট প্রোফাইল',
                      subtitle: 'ফর্মে দ্রুত আপডেট',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const EditProfileScreen()),
                        );
                      },
                    ),
                    ProfileHubTile(
                      icon: complete ? Icons.verified_rounded : Icons.auto_awesome_motion_rounded,
                      iconBg: PbColors.pastelPurple.withValues(alpha: 0.45),
                      iconColor: PbColors.iconPurple,
                      title: complete ? 'সম্পূর্ণতা' : 'সম্পূর্ণ করুন',
                      subtitle: complete ? 'চেকলিস্ট দেখুন' : 'কী বাকি — ধাপে ধাপে',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const ProfileCompletionScreen()),
                        );
                      },
                    ),
                    ProfileHubTile(
                      icon: Icons.route_rounded,
                      iconBg: PbColors.pastelGreen.withValues(alpha: 0.4),
                      iconColor: PbColors.iconGreen,
                      title: 'প্রোফাইল উইজার্ড',
                      subtitle: 'ধাপে ধাপে আপডেট',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ProfileWizardScreen(prefillFromSaved: true),
                          ),
                        );
                      },
                    ),
                    const ProfileSectionLabel(
                      title: 'অ্যাকাউন্ট ও পছন্দ',
                      subtitle: 'নোটিফিকেশন ও অ্যাপ',
                    ),
                    ProfileHubTile(
                      icon: Icons.notifications_active_rounded,
                      iconBg: PbColors.pastelOrange.withValues(alpha: 0.45),
                      iconColor: PbColors.iconOrange,
                      title: 'অ্যালার্ট সেন্টার',
                      subtitle: 'নোটিফিকেশন ও পছন্দ',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
                        );
                      },
                    ),
                    ProfileHubTile(
                      icon: Icons.tune_rounded,
                      iconBg: PbColors.pastelBlue.withValues(alpha: 0.45),
                      iconColor: PbColors.iconBlue,
                      title: 'সেটিংস',
                      subtitle: 'ভাষা ও থিম',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                        );
                      },
                    ),
                    const ProfileSectionLabel(
                      title: 'সাপোর্ট ও নিরাপত্তা',
                      subtitle: 'অ্যাকাউন্ট সেশন',
                    ),
                    ProfileLogoutCard(
                      onLogout: () => _confirmLogout(context),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
