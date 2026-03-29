import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';

/// টুলস / মানি / ডকুমেন্টস / প্রোফাইল — একই শীর্ষ বার
class PbTabTopBar extends StatelessWidget {
  const PbTabTopBar({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      color: PbColors.pageBackground,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: t.headlineSmall?.copyWith(
                color: PbColors.forest,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor)),
            ],
          ],
        ),
      ),
    );
  }
}
