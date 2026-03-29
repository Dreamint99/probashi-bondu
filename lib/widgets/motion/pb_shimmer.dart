import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';

/// লো-কস্ট শিমার (গ্রেডিয়েন্ট স্লাইড)
class PbShimmer extends StatefulWidget {
  const PbShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;

  @override
  State<PbShimmer> createState() => _PbShimmerState();
}

class _PbShimmerState extends State<PbShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (PbMotion.reduced(context)) return widget.child;

    final base = widget.baseColor ?? Colors.grey.shade300;
    final hi = widget.highlightColor ?? Colors.grey.shade100;

    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final t = _c.value * 2 - 0.5;
            return LinearGradient(
              begin: Alignment(-1.0 + t * 2, 0),
              end: Alignment(1.0 + t * 2, 0),
              colors: [base, hi, base],
              stops: const [0.35, 0.5, 0.65],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

class PbShimmerBox extends StatelessWidget {
  const PbShimmerBox({super.key, this.height = 14, this.width, this.radius = 8});

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return PbShimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
