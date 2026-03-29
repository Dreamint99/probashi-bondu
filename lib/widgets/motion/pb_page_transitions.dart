import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';

/// Material route: হালকা fade + নিচ থেকে সামান্য slide (~280ms, ease-in-out)
class PbFadeSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const PbFadeSlidePageTransitionsBuilder();

  static Widget buildContent(Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final curved = CurvedAnimation(parent: animation, curve: PbMotion.ease, reverseCurve: PbMotion.ease);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }

  @override
  Widget buildTransitions<T extends Object?>(
    Route<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return buildContent(animation, secondaryAnimation, child);
  }
}
