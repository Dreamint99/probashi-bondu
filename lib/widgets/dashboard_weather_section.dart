import 'package:flutter/material.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/models/weather_snapshot.dart';
import 'package:probashi_bondu/screens/onboarding/profile_wizard_screen.dart';
import 'package:probashi_bondu/services/weather_dashboard_service.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

/// আজকের আবহাওয়া — নিজের জেলা/দেশ ও বর্তমান প্রবাস।
class DashboardWeatherSection extends StatefulWidget {
  const DashboardWeatherSection({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<DashboardWeatherSection> createState() => _DashboardWeatherSectionState();
}

class _DashboardWeatherSectionState extends State<DashboardWeatherSection> {
  WeatherSlotOutcome? _home;
  WeatherSlotOutcome? _current;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        WeatherDashboardService.fetchHome(widget.profile),
        WeatherDashboardService.fetchCurrent(widget.profile),
      ]);
      if (!mounted) return;
      setState(() {
        _home = results[0];
        _current = results[1];
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.wb_sunny_outlined, size: 22, color: PbColors.forest.withValues(alpha: 0.85)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'আবহাওয়া',
                style: t.titleLarge?.copyWith(
                  color: PbColors.forest,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: PbColors.pastelTeal,
                foregroundColor: PbColors.forest,
              ),
              onPressed: _loading ? null : _load,
              icon: _loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: PbColors.forest.withValues(alpha: 0.55),
                      ),
                    )
                  : const Icon(Icons.refresh_rounded),
              tooltip: 'আবার চেষ্টা করুন',
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 580;
            final gap = 10.0;
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _WeatherCard(
                      cardTitle: 'নিজের জেলা',
                      outcome: _home,
                      loading: _loading,
                      onOpenProfile: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProfileWizardScreen(fresh: false),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    child: _WeatherCard(
                      cardTitle: 'এখানে',
                      outcome: _current,
                      loading: _loading,
                      onOpenProfile: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProfileWizardScreen(fresh: false),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: [
                _WeatherCard(
                  cardTitle: 'নিজের জেলা',
                  outcome: _home,
                  loading: _loading,
                  onOpenProfile: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileWizardScreen(fresh: false),
                    ),
                  ),
                ),
                SizedBox(height: gap),
                _WeatherCard(
                  cardTitle: 'এখানে',
                  outcome: _current,
                  loading: _loading,
                  onOpenProfile: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileWizardScreen(fresh: false),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.cardTitle,
    required this.outcome,
    required this.loading,
    required this.onOpenProfile,
  });

  final String cardTitle;
  final WeatherSlotOutcome? outcome;
  final bool loading;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final snap = outcome?.snapshot;
    final empty = outcome?.emptyMessageBn;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PbColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: PbColors.pastelBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  cardTitle.contains('জেলা') ? Icons.home_work_outlined : Icons.pin_drop_outlined,
                  size: 22,
                  color: PbColors.iconBlue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cardTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelLarge?.copyWith(
                    color: PbColors.textMuted,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (loading && snap == null && empty == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: PbColors.forest.withValues(alpha: 0.35),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'লোড হচ্ছে…',
                    style: t.bodySmall?.copyWith(color: PbColors.textMuted),
                  ),
                ],
              ),
            )
          else if (snap != null)
            _WeatherBody(snapshot: snap)
          else if (empty != null)
            _EmptyBody(message: empty, onOpenProfile: onOpenProfile)
          else if (!loading)
            Text(
              'সাময়িক ত্রুটি। রিফ্রেশ চাপুন।',
              style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _WeatherBody extends StatelessWidget {
  const _WeatherBody({required this.snapshot});

  final WeatherSnapshot snapshot;

  String _tempBn(double c) => '${toBnNumeral(c.round())}°';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final s = snapshot;
    final stale = s.isStale ? 'সর্বশেষ আপডেট · ' : '';
    final when =
        '$stale${formatBnFullDate(s.fetchedAt)}, ${formatBnClock(s.fetchedAt)}';

    final extras = <String>[];
    final p = s.precipitationChanceMax;
    if (p != null) extras.add('বৃষ্টি ~${toBnNumeral(p)}%');
    final w = s.windKmh;
    if (w != null) extras.add('হাওয়া ${toBnNumeral(w.round())} কিমি/ঘ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.locationLabelBn,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: t.titleSmall?.copyWith(
            color: PbColors.forest,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              _tempBn(s.temperatureC),
              style: t.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: PbColors.forest,
                height: 1,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                s.conditionLabelBn,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.bodySmall?.copyWith(
                  color: PbColors.forestMuted,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${_tempBn(s.tempMinC)}–${_tempBn(s.tempMaxC)} আজ',
          style: t.labelSmall?.copyWith(color: Theme.of(context).hintColor, height: 1.3, fontWeight: FontWeight.w600),
        ),
        if (extras.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            extras.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.labelSmall?.copyWith(color: PbColors.textMuted, height: 1.2),
          ),
        ],
        const SizedBox(height: 4),
        Text(
          when,
          style: t.labelSmall?.copyWith(
            color: s.isStale ? PbColors.iconOrange.withValues(alpha: 0.9) : PbColors.textMuted,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.message, required this.onOpenProfile});

  final String message;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final showProfileCta = message.contains('প্রোফাইল');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: t.bodySmall?.copyWith(
            color: Theme.of(context).hintColor,
            height: 1.35,
          ),
        ),
        if (showProfileCta) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: onOpenProfile,
            child: const Text('প্রোফাইল সম্পাদনা'),
          ),
        ],
      ],
    );
  }
}
