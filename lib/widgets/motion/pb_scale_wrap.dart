import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';

/// চাইল্ডের নিজস্ব ইন্টারঅ্যাকশন অক্ষুণ্ণ রেখে শুধু স্কেল ফিডব্যাক
class PbScaleWrap extends StatefulWidget {
  const PbScaleWrap({super.key, required this.child});

  final Widget child;

  @override
  State<PbScaleWrap> createState() => _PbScaleWrapState();
}

class _PbScaleWrapState extends State<PbScaleWrap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final reduced = PbMotion.reduced(context);
    return Listener(
      onPointerDown: (_) => setState(() => _down = true),
      onPointerUp: (_) => setState(() => _down = false),
      onPointerCancel: (_) => setState(() => _down = false),
      child: AnimatedScale(
        scale: reduced ? 1.0 : (_down ? 0.96 : 1.0),
        duration: PbMotion.d(context, PbMotion.tap),
        curve: PbMotion.easeOut,
        child: widget.child,
      ),
    );
  }
}
