import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';

class PbStaggeredItem extends StatelessWidget {
  const PbStaggeredItem({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (PbMotion.reduced(context)) return child;

    final start = (index * 0.07).clamp(0.0, 0.52);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: PbMotion.page,
      curve: Interval(start, 1.0, curve: PbMotion.easeOut),
      builder: (context, v, c) {
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - v)),
            child: c,
          ),
        );
      },
      child: child,
    );
  }
}
