import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/services/notifications/notification_inbox_store.dart';
import 'package:probashi_bondu/services/notifications/smart_notification_models.dart';
import 'package:probashi_bondu/state/notification_prefs_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/bn_time_ago.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static (IconData, Color, Color) _style(SmartNotificationKind k) {
    switch (k) {
      case SmartNotificationKind.prayer:
        return (Icons.mosque_rounded, PbColors.pastelTeal, PbColors.iconTeal);
      case SmartNotificationKind.document:
        return (Icons.description_rounded, PbColors.pastelOrange, PbColors.iconOrange);
      case SmartNotificationKind.dailyLife:
        return (Icons.wb_sunny_rounded, PbColors.pastelGreen, PbColors.iconGreen);
      case SmartNotificationKind.featureTip:
        return (Icons.lightbulb_rounded, PbColors.pastelPurple, PbColors.iconPurple);
      case SmartNotificationKind.activity:
        return (Icons.rocket_launch_rounded, PbColors.pastelBlue, PbColors.iconBlue);
      case SmartNotificationKind.remittance:
        return (Icons.send_rounded, PbColors.pastelGreen, PbColors.iconGreen);
      case SmartNotificationKind.system:
        return (Icons.info_rounded, PbColors.pastelBlue, PbColors.iconBlue);
    }
  }

  static String _timeLine(DateTime t, DateTime now) {
    if (t.isAfter(now)) return 'নির্ধারিত · ${formatBnClock(t)}';
    return bnTimeAgoBn(t, now);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final startToday = DateTime(now.year, now.month, now.day);

    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('অ্যালার্ট সেন্টার'),
        centerTitle: false,
        actions: [
          Consumer<NotificationInboxStore>(
            builder: (context, inbox, _) {
              if (inbox.unreadCount == 0) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => inbox.markAllRead(),
                child: const Text('সব পঠিত', style: TextStyle(fontWeight: FontWeight.w800)),
              );
            },
          ),
        ],
      ),
      body: Consumer2<NotificationPrefsStore, NotificationInboxStore>(
        builder: (context, prefs, inbox, _) {
          if (!prefs.isReady || !inbox.isReady) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = inbox.items;
          final recent = items.where((e) => !e.createdAt.isBefore(startToday)).toList();
          final earlier = items.where((e) => e.createdAt.isBefore(startToday)).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              _SectionTitle(title: 'নিয়ন্ত্রণ', subtitle: 'কী ধরনের স্মরণ চান'),
              _MasterCard(
                enabled: prefs.masterEnabled,
                onChanged: (v) => prefs.setMasterEnabled(v),
              ),
              if (prefs.masterEnabled) ...[
                const SizedBox(height: 8),
                _ToggleCard(
                  icon: Icons.mosque_outlined,
                  iconBg: PbColors.pastelTeal,
                  iconFg: PbColors.iconTeal,
                  title: 'নামাজের স্মরণ',
                  subtitle: 'ওয়াক্তের ১৫ মিনিট আগে',
                  value: prefs.prayerAlerts,
                  onChanged: (v) => prefs.setPrayerAlerts(v),
                ),
                _ToggleCard(
                  icon: Icons.folder_special_outlined,
                  iconBg: PbColors.pastelOrange,
                  iconFg: PbColors.iconOrange,
                  title: 'নথির সতর্কতা',
                  subtitle: 'পাসপোর্ট ও রেসিডেন্স মেয়াদ',
                  value: prefs.documentAlerts,
                  onChanged: (v) => prefs.setDocumentAlerts(v),
                ),
                _ToggleCard(
                  icon: Icons.favorite_outline_rounded,
                  iconBg: PbColors.pastelGreen,
                  iconFg: PbColors.iconGreen,
                  title: 'দৈনন্দিন ও অনুপ্রেরণা',
                  subtitle: 'সুপ্রভাত + প্রবাসের দিন',
                  value: prefs.dailyLifeAndMotivation,
                  onChanged: (v) => prefs.setDailyLifeAndMotivation(v),
                ),
                _ToggleCard(
                  icon: Icons.explore_outlined,
                  iconBg: PbColors.pastelPurple,
                  iconFg: PbColors.iconPurple,
                  title: 'টুল পরামর্শ',
                  subtitle: 'হালকা টিপস',
                  value: prefs.featureTips,
                  onChanged: (v) => prefs.setFeatureTips(v),
                ),
                _ToggleCard(
                  icon: Icons.schedule_send_rounded,
                  iconBg: PbColors.pastelBlue,
                  iconFg: PbColors.iconBlue,
                  title: 'নিষ্ক্রিয়তা',
                  subtitle: 'দীর্ঘদিন না এলে মনে করিয়ে দেব',
                  value: prefs.activityNudges,
                  onChanged: (v) => prefs.setActivityNudges(v),
                ),
                _ToggleCard(
                  icon: Icons.payments_rounded,
                  iconBg: PbColors.pastelGreen,
                  iconFg: PbColors.iconGreen,
                  title: 'রেমিট্যান্স',
                  subtitle: 'সাপ্তাহিক স্মরণ',
                  value: prefs.remittanceAlerts,
                  onChanged: (v) => prefs.setRemittanceAlerts(v),
                ),
              ],
              const SizedBox(height: 22),
              _SectionTitle(title: 'ইনবক্স', subtitle: 'সূচি ও সাম্প্রতিক বার্তা'),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.notifications_off_outlined, size: 56, color: PbColors.forest.withValues(alpha: 0.25)),
                      const SizedBox(height: 16),
                      Text(
                        'এখনো কিছু নেই',
                        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'প্রোফাইল ও পছন্দ অনুযায়ী স্মরণ এখানে দেখা যাবে। অ্যাপ খুললে সূচি আপডেট হয়।',
                          textAlign: TextAlign.center,
                          style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                if (recent.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                    child: Text(
                      'আজ ও শিগগির',
                      style: t.labelLarge?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w900),
                    ),
                  ),
                  ...recent.map((e) => _InboxTile(item: e, now: now, onTap: () => inbox.markRead(e.id))),
                  const SizedBox(height: 16),
                ],
                if (earlier.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                    child: Text(
                      'আগের',
                      style: t.labelLarge?.copyWith(color: PbColors.textMuted, fontWeight: FontWeight.w900),
                    ),
                  ),
                  ...earlier.map((e) => _InboxTile(item: e, now: now, onTap: () => inbox.markRead(e.id))),
                ],
              ],
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PbColors.pastelBlue.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: PbColors.pastelBlue),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.cloud_outlined, color: PbColors.iconBlue, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'ক্লাউড পুশ এখনো সংযুক্ত নয় — সব স্মরণ ফোনে স্থানীয়ভাবে সাজানো থাকে। ইন্টারনেট ছাড়াও কাজ করে।',
                        style: t.bodySmall?.copyWith(color: PbColors.forest, height: 1.35, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.titleSmall?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w900)),
          Text(subtitle, style: t.labelSmall?.copyWith(color: PbColors.textMuted, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _MasterCard extends StatelessWidget {
  const _MasterCard({required this.enabled, required this.onChanged});
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: enabled
              ? [PbColors.forest.withValues(alpha: 0.12), PbColors.pastelTeal.withValues(alpha: 0.4)]
              : [PbColors.brandCreamDeep, PbColors.brandCreamDeep],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PbColors.forest.withValues(alpha: enabled ? 0.2 : 0.12)),
      ),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.notifications_active_rounded : Icons.notifications_paused_rounded,
            color: PbColors.forest,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('সব নোটিফিকেশন', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest)),
                Text(
                  enabled ? 'চালু — স্মার্ট সূচি সক্রিয়' : 'বন্ধ — কোনো স্মরণ পাঠানো হবে না',
                  style: t.labelSmall?.copyWith(color: Theme.of(context).hintColor, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Switch.adaptive(value: enabled, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  const _ToggleCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PbColors.cardStroke),
        ),
        child: SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          secondary: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconFg, size: 22),
          ),
          title: Text(title, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest)),
          subtitle: Text(subtitle, style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.25)),
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _InboxTile extends StatelessWidget {
  const _InboxTile({required this.item, required this.now, required this.onTap});

  final NotificationInboxItem item;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final st = NotificationsScreen._style(item.kind);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: item.read ? Colors.white : st.$2.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: item.read ? PbColors.cardStroke : st.$3.withValues(alpha: 0.35),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: st.$2.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(st.$1, color: st.$3, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: t.titleSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: PbColors.forest,
                              ),
                            ),
                          ),
                          if (!item.read)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(color: PbColors.badgeRed, shape: BoxShape.circle),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(item.body, style: t.bodyMedium?.copyWith(height: 1.35)),
                      const SizedBox(height: 6),
                      Text(
                        NotificationsScreen._timeLine(item.createdAt, now),
                        style: t.labelSmall?.copyWith(color: Theme.of(context).hintColor, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
