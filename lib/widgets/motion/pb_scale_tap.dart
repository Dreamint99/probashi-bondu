import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';

/// ট্যাপে 1 → 0.96 → 1, নরম ripple সহ
class PbScaleTap extends StatefulWidget {
  const PbScaleTap({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final HitTestBehavior behavior;

  @override
  State<PbScaleTap> createState() => _PbScaleTapState();
}

class _PbScaleTapState extends State<PbScaleTap> {
  bool _down = false;
  bool _long = false;

  @override
  Widget build(BuildContext context) {
    final reduced = PbMotion.reduced(context);
    final dur = PbMotion.d(context, PbMotion.tap);

    Widget body = AnimatedScale(
      scale: reduced ? 1.0 : (_down ? 0.96 : 1.0),
      duration: dur,
      curve: PbMotion.easeOut,
      child: AnimatedContainer(
        duration: reduced ? Duration.zero : PbMotion.tap,
        decoration: BoxDecoration(
          boxShadow: _long && !reduced
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [],
        ),
        child: widget.child,
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.onPressed,
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                widget.onLongPress?.call();
              },
        onHighlightChanged: (v) => setState(() => _long = v),
        splashColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
        highlightColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        child: GestureDetector(
          behavior: widget.behavior,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          child: body,
        ),
      ),
    );
  }
}
