import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';

/// কার্ডে ট্যাপ: হালকা স্কেল + ছায়া
class PbPressableCard extends StatefulWidget {
  const PbPressableCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = 18,
    this.maxElevation = 3,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final double maxElevation;

  @override
  State<PbPressableCard> createState() => _PbPressableCardState();
}

class _PbPressableCardState extends State<PbPressableCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = PbMotion.reduced(context);
    final scale = reduced ? 1.0 : (_pressed ? 1.02 : 1.0);
    final el = reduced ? 0.0 : (_pressed ? widget.maxElevation : 0.5);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: scale,
        duration: PbMotion.d(context, PbMotion.tap),
        curve: PbMotion.easeOut,
        child: AnimatedContainer(
          duration: PbMotion.d(context, PbMotion.tap),
          curve: PbMotion.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06 + (reduced ? 0 : (el / 40))),
                blurRadius: 8 + el * 4,
                offset: Offset(0, 2 + el),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
