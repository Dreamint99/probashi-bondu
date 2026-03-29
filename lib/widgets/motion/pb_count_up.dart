import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';

/// 0 থেকে target পর্যন্ত সংখ্যা অ্যানিমেশন (বাংলা নাম্বার)
class PbCountUpBn extends StatefulWidget {
  const PbCountUpBn({
    super.key,
    required this.target,
    this.style,
    this.duration,
  });

  final int target;
  final TextStyle? style;
  final Duration? duration;

  @override
  State<PbCountUpBn> createState() => _PbCountUpBnState();
}

class _PbCountUpBnState extends State<PbCountUpBn> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late Animation<int> _anim;

  @override
  void initState() {
    super.initState();
    final dur = widget.duration ?? PbMotion.countUp;
    _c = AnimationController(vsync: this, duration: dur);
    _anim = IntTween(begin: 0, end: widget.target).animate(
      CurvedAnimation(parent: _c, curve: PbMotion.decel),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (PbMotion.reduced(context)) {
        _c.value = 1.0;
      } else {
        _c.forward();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PbCountUpBn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target == widget.target) return;
    _c.stop();
    final begin = oldWidget.target;
    final dur = widget.duration ?? PbMotion.countUp;
    _c.duration = dur;
    _anim = IntTween(begin: begin, end: widget.target).animate(
      CurvedAnimation(parent: _c, curve: PbMotion.decel),
    );
    if (PbMotion.reduced(context)) {
      _c.value = 1.0;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        return Text(
          toBnNumeral(_anim.value),
          style: widget.style,
        );
      },
    );
  }
}
