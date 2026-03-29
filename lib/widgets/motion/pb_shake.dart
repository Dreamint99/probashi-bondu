import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';

class PbShake extends StatefulWidget {
  const PbShake({super.key, required this.child});

  final Widget child;

  @override
  State<PbShake> createState() => PbShakeState();
}

class PbShakeState extends State<PbShake> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _offset;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: PbMotion.shake);
    _offset = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 6), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6, end: -5), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -5, end: 4), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 4, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void shake() {
    if (PbMotion.reduced(context)) return;
    _c.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offset,
      child: widget.child,
      builder: (_, child) {
        return Transform.translate(
          offset: Offset(_offset.value, 0),
          child: child,
        );
      },
    );
  }
}
