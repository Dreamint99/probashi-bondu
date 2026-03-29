import 'package:flutter/material.dart';
import 'package:probashi_bondu/models/embassy_record.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/embassy_share_text.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class EmbassyDetailScreen extends StatelessWidget {
  const EmbassyDetailScreen({super.key, required this.embassy});

  final EmbassyRecord embassy;

  static Future<void> _openTel(String? phone) async {
    if (phone == null || phone.trim().isEmpty) return;
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]+'), '');
    if (cleaned.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: cleaned);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  static Future<void> _openMail(String? email) async {
    if (email == null || email.trim().isEmpty) return;
    final uri = Uri(scheme: 'mailto', path: email.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  static Future<void> _openMap(String? url) async {
    if (url == null || url.trim().isEmpty) return;
    final uri = Uri.parse(url.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  static List<Widget> _detailBottomActions(EmbassyRecord e) {
    final parts = <Widget>[];
    void gap() {
      if (parts.isNotEmpty) parts.add(const SizedBox(width: 10));
    }

    if (e.phone != null && e.phone!.trim().isNotEmpty) {
      parts.add(
        Expanded(
          child: _BottomBtn(
            icon: Icons.call_rounded,
            label: 'কল',
            onTap: () => _openTel(e.phone),
          ),
        ),
      );
    }
    if (e.mapUrl != null && e.mapUrl!.trim().isNotEmpty) {
      gap();
      parts.add(
        Expanded(
          child: _BottomBtn(
            icon: Icons.map_outlined,
            label: 'মানচিত্র',
            onTap: () => _openMap(e.mapUrl),
          ),
        ),
      );
    }
    gap();
    parts.add(
      Expanded(
        child: _BottomBtn(
          icon: Icons.share_rounded,
          label: 'শেয়ার',
          filled: true,
          onTap: () => SharePlus.instance.share(ShareParams(text: embassyShareTextBn(e))),
        ),
      ),
    );
    return parts;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final e = embassy;

    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            backgroundColor: PbColors.forest,
            foregroundColor: PbColors.onForest,
            title: Text(
              e.nameBn,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _DetailHero(embassy: e),
                const SizedBox(height: 20),
                _SectionCard(
                  icon: Icons.place_outlined,
                  title: 'ঠিকানা',
                  child: Text(
                    e.addressBn,
                    style: t.bodyLarge?.copyWith(
                      color: PbColors.forest,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (e.phone != null && e.phone!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _SectionCard(
                    icon: Icons.phone_in_talk_rounded,
                    title: 'ফোন',
                    child: InkWell(
                      onTap: () => _openTel(e.phone),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                e.phone!,
                                style: t.titleMedium?.copyWith(
                                  color: PbColors.brandGreen,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Icon(Icons.call_rounded, color: PbColors.iconGreen),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (e.email != null && e.email!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _SectionCard(
                    icon: Icons.mail_outline_rounded,
                    title: 'ইমেইল',
                    child: InkWell(
                      onTap: () => _openMail(e.email),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          e.email!,
                          style: t.bodyLarge?.copyWith(
                            color: PbColors.brandGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                if (e.hoursBn != null && e.hoursBn!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _SectionCard(
                    icon: Icons.schedule_rounded,
                    title: 'কর্মঘণ্টা',
                    child: Text(
                      e.hoursBn!,
                      style: t.bodyMedium?.copyWith(color: PbColors.forest, height: 1.4),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _SectionCard(
                  icon: Icons.warning_amber_rounded,
                  title: 'জরুরি যোগাযোগ',
                  child: Text(
                    (e.emergencyBn != null && e.emergencyBn!.trim().isNotEmpty)
                        ? e.emergencyBn!
                        : 'জরুরিতে উপরের ফোন বা ইমেইল ব্যবহার করুন।',
                    style: t.bodyMedium?.copyWith(color: PbColors.forest, height: 1.4, fontWeight: FontWeight.w600),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: _detailBottomActions(e),
          ),
        ),
      ),
    );
  }
}

class _DetailHero extends StatelessWidget {
  const _DetailHero({required this.embassy});
  final EmbassyRecord embassy;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PbColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PbColors.pastelBlue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.account_balance_rounded, size: 32, color: PbColors.iconBlue),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  embassy.countryBn,
                  style: t.labelLarge?.copyWith(
                    color: PbColors.textMuted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  embassy.cityBn,
                  style: t.titleLarge?.copyWith(
                    color: PbColors.forest,
                    fontWeight: FontWeight.w900,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PbColors.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: PbColors.forestMuted),
              const SizedBox(width: 8),
              Text(
                title,
                style: t.titleSmall?.copyWith(
                  color: PbColors.forest,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _BottomBtn extends StatelessWidget {
  const _BottomBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? PbColors.forest : Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: filled ? PbColors.forest : PbColors.cardStroke),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: filled ? PbColors.onForest : PbColors.forest),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: filled ? PbColors.onForest : PbColors.forest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
