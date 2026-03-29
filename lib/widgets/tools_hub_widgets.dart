import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';

/// টুলস ট্যাব — প্রিমিয়াম হেডার।
class ToolsHubHeader extends StatelessWidget {
  const ToolsHubHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'টুলস',
            style: t.headlineMedium?.copyWith(
              color: PbColors.forest,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'প্রবাসে দৈনন্দিন কাজ — অনুবাদ, নামাজ, জরুরি যোগাযোগ, দূতাবাস ও স্মার্ট সহায়তা এক জায়গায়।',
            style: t.bodyMedium?.copyWith(
              color: Theme.of(context).hintColor,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  PbColors.forest.withValues(alpha: 0.2),
                  PbColors.forest.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// সেকশন শিরোনাম + ঐচ্ছিক সহায়ক টেক্সট।
class ToolsSectionHeader extends StatelessWidget {
  const ToolsSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: PbColors.brandGreen,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: t.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: PbColors.forest,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Text(
                subtitle!,
                style: t.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// প্রবাসী সহায়ক — হিরো কার্ড।
class ToolsAiHeroCard extends StatelessWidget {
  const ToolsAiHeroCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          splashColor: PbColors.onForest.withValues(alpha: 0.12),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  PbColors.forest,
                  PbColors.forest.withValues(alpha: 0.88),
                  PbColors.brandNavyLight.withValues(alpha: 0.95),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: PbColors.forest.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 18, 22),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: PbColors.onForest.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.auto_awesome_rounded, color: PbColors.brandSunSoft, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'প্রবাসী সহায়ক',
                          style: t.titleLarge?.copyWith(
                            color: PbColors.onForest,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'বাংলায় জিজ্ঞাসা করুন — চাকরি, নথি, রেমিটেন্স বা ছবি বুঝিয়ে দেবে। আজকের চ্যাট আলাদা সংরক্ষিত।',
                          style: t.bodyMedium?.copyWith(
                            color: PbColors.salam.withValues(alpha: 0.95),
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                backgroundColor: PbColors.onForest.withValues(alpha: 0.2),
                                foregroundColor: PbColors.onForest,
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              ),
                              onPressed: onTap,
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('কথা শুরু করুন', style: TextStyle(fontWeight: FontWeight.w800)),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward_rounded, size: 18),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// সাধারণ টুল টাইল।
class ToolsUtilityCard extends StatefulWidget {
  const ToolsUtilityCard({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  /// সিভি মেকারের মতো সেকেন্ডারি টুল — হালকা স্টাইল।
  final bool compact;

  @override
  State<ToolsUtilityCard> createState() => _ToolsUtilityCardState();
}

class _ToolsUtilityCardState extends State<ToolsUtilityCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final radius = widget.compact ? 18.0 : 22.0;
    final padV = widget.compact ? 14.0 : 18.0;
    final padH = widget.compact ? 16.0 : 18.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: PbMotion.d(context, PbMotion.tap),
        curve: PbMotion.easeOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            borderRadius: BorderRadius.circular(radius),
            child: Ink(
              decoration: BoxDecoration(
                color: widget.compact ? PbColors.brandCreamDeep.withValues(alpha: 0.55) : Colors.white,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: widget.compact ? PbColors.cardStroke.withValues(alpha: 0.6) : PbColors.cardStroke,
                ),
                boxShadow: widget.compact
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.045),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(widget.compact ? 10 : 14),
                      decoration: BoxDecoration(
                        color: widget.iconBg,
                        borderRadius: BorderRadius.circular(widget.compact ? 14 : 16),
                      ),
                      child: Icon(widget.icon, color: widget.iconFg, size: widget.compact ? 24 : 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: (widget.compact ? t.titleSmall : t.titleMedium)?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: PbColors.forest,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodySmall?.copyWith(
                              color: Theme.of(context).hintColor,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: PbColors.textMuted.withValues(alpha: 0.65),
                      size: 28,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
