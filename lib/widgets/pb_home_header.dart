import 'package:flutter/material.dart';
import 'package:probashi_bondu/screens/profile/notifications_screen.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

/// হেডারের কমপ্যাক্ট স্ট্যাট (আইকন-প্রধান, কম টেক্সট)।
class PbHomeHeaderStat {
  const PbHomeHeaderStat({
    required this.icon,
    required this.label,
    required this.value,
    this.subtext,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtext;
}

class PbHomeHeader extends StatelessWidget {
  const PbHomeHeader({
    super.key,
    required this.userName,
    required this.locationLabel,
    this.notificationCount = 0,
    required this.topStats,
  });

  final String userName;
  final String locationLabel;
  final int notificationCount;
  final List<PbHomeHeaderStat> topStats;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final stats = topStats;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              PbColors.forest,
              PbColors.forestDark,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Spacer(),
                    Material(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: 46,
                          height: 46,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                color: PbColors.onForest.withValues(alpha: 0.88),
                                size: 22,
                              ),
                              if (notificationCount > 0)
                                Positioned(
                                  top: 7,
                                  right: 7,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: PbColors.badgeRed,
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.2),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                                    child: Text(
                                      notificationCount > 99 ? '${toBnNumeral(99)}+' : toBnNumeral(notificationCount),
                                      textAlign: TextAlign.center,
                                      style: t.labelSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 9,
                                        height: 1,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'সালাম',
                            style: t.labelLarge?.copyWith(
                              color: PbColors.salam.withValues(alpha: 0.78),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            userName,
                            style: t.headlineMedium?.copyWith(
                              color: PbColors.onForest,
                              fontWeight: FontWeight.w900,
                              height: 1.12,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.place_rounded,
                                size: 15,
                                color: PbColors.location.withValues(alpha: 0.9),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  locationLabel,
                                  style: t.bodySmall?.copyWith(
                                    color: PbColors.location.withValues(alpha: 0.95),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final narrow = constraints.maxWidth < 360;
                      final gap = narrow ? 8.0 : 10.0;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < stats.length; i++) ...[
                            if (i > 0) SizedBox(width: gap),
                            Expanded(child: _HeaderStatChip(stat: stats[i], compact: narrow)),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderStatChip extends StatelessWidget {
  const _HeaderStatChip({required this.stat, required this.compact});

  final PbHomeHeaderStat stat;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 10 : 11, horizontal: compact ? 8 : 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(compact ? 8 : 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(stat.icon, size: compact ? 20 : 22, color: PbColors.salam.withValues(alpha: 0.95)),
          ),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSmall?.copyWith(
                    color: PbColors.onForest,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  stat.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelSmall?.copyWith(
                    color: PbColors.salam.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w600,
                    fontSize: compact ? 10 : 11,
                    height: 1.15,
                  ),
                ),
                if (stat.subtext != null && stat.subtext!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    stat.subtext!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelSmall?.copyWith(
                      color: PbColors.salam.withValues(alpha: 0.55),
                      fontSize: compact ? 9 : 10,
                      height: 1.1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
