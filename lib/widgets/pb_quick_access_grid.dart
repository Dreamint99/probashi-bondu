import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';

class PbQuickAccessItem {
  const PbQuickAccessItem({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color background;
  final VoidCallback onTap;
}

class PbQuickAccessGrid extends StatelessWidget {
  const PbQuickAccessGrid({super.key, required this.items});

  final List<PbQuickAccessItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final count = w < 320 ? 3 : (w < 380 ? 4 : 4);
        final ratio = w < 340 ? 0.78 : (w < 400 ? 0.82 : 0.88);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: ratio,
          ),
          itemBuilder: (context, i) {
            final e = items[i];
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: e.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: PbColors.cardStroke),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: e.background,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(e.icon, color: e.iconColor, size: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        e.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: PbColors.forest,
                              height: 1.12,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
