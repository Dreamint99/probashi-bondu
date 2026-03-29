import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/screens/documents/passport_hub_screen.dart';
import 'package:probashi_bondu/screens/documents/trc_hub_screen.dart';
import 'package:probashi_bondu/screens/profile/edit_profile_screen.dart';
import 'package:probashi_bondu/services/auth_service.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/profile_completion.dart';

class ProfileDetailScreen extends StatelessWidget {
  const ProfileDetailScreen({super.key});

  String _initial(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    return String.fromCharCodes(name.trim().runes.take(1));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Consumer2<UserProfileStore, AuthService>(
      builder: (context, store, auth, _) {
        final p = store.savedProfile;
        final email = auth.user?.email;

        return Scaffold(
          backgroundColor: PbColors.pageBackground,
          appBar: AppBar(
            title: const Text('প্রোফাইল দেখুন'),
            centerTitle: false,
            actions: [
              IconButton(
                tooltip: 'সম্পাদনা',
                icon: const Icon(Icons.edit_note_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const EditProfileScreen()),
                  );
                },
              ),
            ],
          ),
          body: p == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'কোনো প্রোফাইল সংরক্ষিত নেই। উইজার্ড সম্পূর্ণ করুন।',
                      textAlign: TextAlign.center,
                      style: t.bodyLarge?.copyWith(color: Theme.of(context).hintColor),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: PbColors.cardStroke),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [PbColors.pastelGreen, PbColors.pastelTeal],
                              ),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _initial(p.fullName),
                              style: t.headlineMedium?.copyWith(
                                color: PbColors.forest,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.fullName.trim().isEmpty ? 'নাম সেট করুন' : p.fullName,
                                  style: t.titleLarge?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  p.jobTitle.trim().isEmpty ? 'চাকরির তথ্য যোগ করুন' : p.jobTitle,
                                  style: t.bodyMedium?.copyWith(color: PbColors.textMuted, fontWeight: FontWeight.w600),
                                ),
                                if (email != null && email.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    email,
                                    style: t.labelSmall?.copyWith(color: Theme.of(context).hintColor),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _GroupLabel('অবস্থান ও পরিচয়'),
                    _DetailCard(
                      children: [
                        _row(context, Icons.public_rounded, 'বর্তমান দেশ', p.currentCountry ?? '—'),
                        _row(context, Icons.flag_rounded, 'জাতীয়তা', p.nationality ?? '—'),
                        if (p.district != null && p.district!.isNotEmpty)
                          _row(context, Icons.map_rounded, 'জেলা', p.district!),
                        _row(context, Icons.wc_rounded, 'লিঙ্গ', p.gender ?? '—'),
                        _row(
                          context,
                          Icons.cake_rounded,
                          'জন্মতারিখ',
                          p.dateOfBirth != null ? formatBnFullDate(p.dateOfBirth!) : '—',
                        ),
                        _row(context, Icons.auto_awesome_rounded, 'ধর্ম', p.religion ?? '—'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _GroupLabel('প্রবাস ও ভ্রমণ'),
                    _DetailCard(
                      children: [
                        _row(
                          context,
                          Icons.flight_takeoff_rounded,
                          'প্রবাস শুরু',
                          p.firstArrivalAbroad != null ? formatBnFullDate(p.firstArrivalAbroad!) : '—',
                        ),
                        _row(
                          context,
                          Icons.home_rounded,
                          'শেষ বাংলা সফর',
                          p.lastVisitHome != null ? formatBnFullDate(p.lastVisitHome!) : '—',
                        ),
                        _row(
                          context,
                          Icons.event_rounded,
                          'পরবর্তী যাত্রা',
                          p.plannedNextMove != null ? formatBnFullDate(p.plannedNextMove!) : 'নেই',
                        ),
                        _row(context, Icons.flight_land_rounded, 'দেশে গেছেন', '${toBnNumeral(p.tripsHomeCount)} বার'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _GroupLabel('কর্ম ও অর্থ'),
                    _DetailCard(
                      children: [
                        _row(context, Icons.work_rounded, 'চাকরি', p.jobTitle.trim().isEmpty ? '—' : p.jobTitle),
                        _row(
                          context,
                          Icons.payments_rounded,
                          'মাসিক বেতন',
                          p.monthlySalary != null ? formatBnMoney(p.monthlySalary) : '—',
                        ),
                        _row(
                          context,
                          Icons.send_rounded,
                          'গত মাসে পাঠানো',
                          p.remittanceLastMonthBdt != null ? formatBnMoney(p.remittanceLastMonthBdt) : '—',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _GroupLabel('নথি'),
                    _DetailCard(
                      children: [
                        _linkRow(
                          context,
                          Icons.menu_book_rounded,
                          'পাসপোর্ট',
                          p.passportExpiry != null ? 'মেয়াদ: ${formatBnFullDate(p.passportExpiry!)}' : 'যোগ বা আপডেট',
                          () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const PassportHubScreen()),
                          ),
                        ),
                        _linkRow(
                          context,
                          Icons.badge_outlined,
                          'রেসিডেন্স পারমিট',
                          p.trcExpiry != null ? 'মেয়াদ: ${formatBnFullDate(p.trcExpiry!)}' : 'যোগ বা আপডেট',
                          () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const TrcHubScreen()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (!profileIsComplete(p))
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: PbColors.pastelOrange.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: PbColors.pastelOrange),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline_rounded, color: PbColors.iconOrange),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'কিছু তথ্য বাকি — সম্পূর্ণ করলে ড্যাশবোর্ড আরও সঠিক কাজ করবে।',
                                style: t.bodySmall?.copyWith(fontWeight: FontWeight.w600, height: 1.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: PbColors.forest.withValues(alpha: 0.55)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: t.labelSmall?.copyWith(color: PbColors.textMuted, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(value, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest, height: 1.25)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _linkRow(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: PbColors.pastelBlue.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: PbColors.iconBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest)),
                    Text(subtitle, style: t.labelSmall?.copyWith(color: Theme.of(context).hintColor)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: PbColors.textMuted.withValues(alpha: 0.6)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: PbColors.forest,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
            ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PbColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: _divide(children)),
    );
  }

  List<Widget> _divide(List<Widget> w) {
    final out = <Widget>[];
    for (var i = 0; i < w.length; i++) {
      out.add(w[i]);
      if (i < w.length - 1) {
        out.add(Divider(height: 1, color: PbColors.cardStroke.withValues(alpha: 0.6)));
      }
    }
    return out;
  }
}
