import 'package:flutter/material.dart';

/// প্রবাসী বন্ধু — মোশন সিস্টেম (subtle, দ্রুত, low-end friendly)
abstract final class PbMotion {
  static const Duration page = Duration(milliseconds: 280);
  static const Duration tab = Duration(milliseconds: 260);
  static const Duration tap = Duration(milliseconds: 120);
  static const Duration stagger = Duration(milliseconds: 68);
  static const Duration countUp = Duration(milliseconds: 820);
  static const Duration sheet = Duration(milliseconds: 300);
  static const Duration pulse = Duration(milliseconds: 1400);
  static const Duration shake = Duration(milliseconds: 420);

  static const Curve ease = Curves.easeInOutCubic;
  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeIn = Curves.easeInCubic;
  static const Curve decel = Curves.decelerate;

  /// Reduce motion / অ্যানিমেশন বন্ধ থাকলে
  static bool reduced(BuildContext context) {
    try {
      return MediaQuery.of(context).disableAnimations;
    } catch (_) {
      return false;
    }
  }

  static Duration d(BuildContext context, Duration normal) {
    return reduced(context) ? Duration.zero : normal;
  }
}
