import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/screens/documents/vault_screen.dart';
import 'package:probashi_bondu/screens/money/remittance_tracker_screen.dart';
import 'package:probashi_bondu/screens/money/savings_tracker_screen.dart';
import 'package:probashi_bondu/screens/onboarding/profile_wizard_screen.dart';
import 'package:probashi_bondu/screens/tools/cv_maker_screen.dart';
import 'package:probashi_bondu/screens/tools/embassy_list_screen.dart';
import 'package:probashi_bondu/screens/tools/emergency_numbers_screen.dart';
import 'package:probashi_bondu/screens/tools/prayer_qibla_screen.dart';
import 'package:probashi_bondu/screens/tools/translator_screen.dart';
import 'package:probashi_bondu/services/notifications/notification_inbox_store.dart';
import 'package:probashi_bondu/services/probashi_expense_repository.dart';
import 'package:probashi_bondu/services/remittance_repository.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/widgets/dashboard_live_insights.dart';
import 'package:probashi_bondu/widgets/dashboard_weather_section.dart';
import 'package:probashi_bondu/widgets/home_dashboard_insights.dart';
import 'package:probashi_bondu/widgets/pb_home_header.dart';
import 'package:probashi_bondu/widgets/pb_quick_access_grid.dart';
import 'package:probashi_bondu/widgets/pb_recent_activity_card.dart';
import 'package:probashi_bondu/widgets/pb_section_title.dart';

String _shortName(String? full) {
  if (full == null || full.trim().isEmpty) return 'মিত্র';
  return full.trim().split(RegExp(r'\s+')).first;
}

int? _ageYears(DateTime? dob, DateTime now) {
  if (dob == null) return null;
  var age = now.year - dob.year;
  if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) age--;
  return age < 0 ? 0 : age;
}

/// হেডার: তিনটি আইকন-কেন্দ্রিক মিনি স্ট্যাট।
List<PbHomeHeaderStat> _headerTopStats(UserProfile? p) {
  final now = DateTime.now();
  if (p == null || !p.hasMinimumProfile) {
    return const [
      PbHomeHeaderStat(icon: Icons.cake_outlined, label: 'বয়স', value: '—'),
      PbHomeHeaderStat(icon: Icons.flight_land_rounded, label: 'গৃহ', value: '—'),
      PbHomeHeaderStat(icon: Icons.event_rounded, label: 'যাত্রা', value: '—'),
    ];
  }

  final age = _ageYears(p.dateOfBirth, now);
  final ageStat = PbHomeHeaderStat(
    icon: Icons.cake_rounded,
    label: 'বয়স',
    value: age != null ? '${toBnNumeral(age)} বছর' : '—',
  );

  final trips = PbHomeHeaderStat(
    icon: Icons.flight_land_rounded,
    label: 'গৃহযাত্রা',
    value: '${toBnNumeral(p.tripsHomeCount)} বার',
  );

  final planned = p.plannedNextMove;
  final PbHomeHeaderStat nextTrip;
  if (planned != null && planned.isAfter(now)) {
    nextTrip = PbHomeHeaderStat(
      icon: Icons.event_available_rounded,
      label: 'পরবর্তী',
      value: countdownBn(planned, now),
      subtext: formatBnFullDate(planned),
    );
  } else {
    nextTrip = const PbHomeHeaderStat(
      icon: Icons.event_rounded,
      label: 'পরবর্তী',
      value: 'নেই',
    );
  }

  return [ageStat, trips, nextTrip];
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer4<UserProfileStore, RemittanceRepository, NotificationInboxStore, ProbashiExpenseRepository>(
      builder: (context, profileStore, remittanceRepo, inbox, expenseRepo, _) {
        final p = profileStore.savedProfile;
        final profileComplete = p?.hasMinimumProfile ?? false;

        return ColoredBox(
          color: PbColors.pageBackground,
          child: CustomScrollView(
            key: const PageStorageKey<String>('home_tab_scroll'),
            slivers: [
              SliverToBoxAdapter(
                child: PbHomeHeader(
                  userName: _shortName(p?.fullName),
                  locationLabel: p?.currentCountry ?? 'দেশ সেট করুন',
                  notificationCount: inbox.isReady ? inbox.unreadCount : 0,
                  topStats: _headerTopStats(p),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (!profileComplete)
                      ProfileIncompleteBanner(
                        onComplete: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ProfileWizardScreen(fresh: false),
                            ),
                          );
                        },
                      ),
                    if (p != null && p.hasMinimumProfile) ...[
                      HomeWelcomeAndAbroad(profile: p),
                      const SizedBox(height: 22),
                      DashboardStatusSection(
                        profile: p,
                        onOpenTravelProfile: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ProfileWizardScreen(fresh: false),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      DashboardLiveInsightsSection(profile: p),
                      const SizedBox(height: 28),
                      DashboardWeatherSection(profile: p),
                      const SizedBox(height: 28),
                      DashboardFinancialSection(profile: p, remittanceRepo: remittanceRepo),
                      const SizedBox(height: 28),
                    ],
                    const PbSectionTitle(title: 'দ্রুত'),
                    PbQuickAccessGrid(
                      items: [
                        PbQuickAccessItem(
                          label: 'নথি',
                          icon: Icons.folder_open_rounded,
                          iconColor: PbColors.iconBlue,
                          background: PbColors.pastelBlue,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const VaultScreen()),
                          ),
                        ),
                        PbQuickAccessItem(
                          label: 'অনুবাদ',
                          icon: Icons.translate_rounded,
                          iconColor: PbColors.iconTeal,
                          background: PbColors.pastelTeal,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const TranslatorScreen()),
                          ),
                        ),
                        PbQuickAccessItem(
                          label: 'নামাজ',
                          icon: Icons.mosque_outlined,
                          iconColor: PbColors.iconGreen,
                          background: PbColors.pastelGreen,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => PrayerQiblaScreen(profile: p)),
                          ),
                        ),
                        PbQuickAccessItem(
                          label: 'দূতাবাস',
                          icon: Icons.account_balance_outlined,
                          iconColor: PbColors.iconRed,
                          background: PbColors.pastelRed,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const EmbassyListScreen()),
                          ),
                        ),
                        PbQuickAccessItem(
                          label: 'জরুরি',
                          icon: Icons.emergency_outlined,
                          iconColor: PbColors.iconRed,
                          background: PbColors.pastelRed,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const EmergencyNumbersScreen()),
                          ),
                        ),
                        PbQuickAccessItem(
                          label: 'রেমিট্যান্স',
                          icon: Icons.send_rounded,
                          iconColor: PbColors.iconGreen,
                          background: PbColors.pastelGreen,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const RemittanceTrackerScreen()),
                          ),
                        ),
                        PbQuickAccessItem(
                          label: 'সঞ্চয়',
                          icon: Icons.savings_outlined,
                          iconColor: PbColors.iconOrange,
                          background: PbColors.pastelOrange,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const SavingsTrackerScreen()),
                          ),
                        ),
                        PbQuickAccessItem(
                          label: 'সিভি',
                          icon: Icons.work_outline_rounded,
                          iconColor: PbColors.iconPurple,
                          background: PbColors.pastelPurple,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const CvMakerScreen()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const PbSectionTitle(title: 'সাম্প্রতিক'),
                    PbRecentActivityCard(
                      remittanceRepo: remittanceRepo,
                      expenseRepo: expenseRepo,
                    ),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
