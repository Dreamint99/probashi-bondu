import 'package:flutter/material.dart';

/// প্রবাসী বন্ধু — লোগো-ভিত্তিক ডিজাইন টোকেন (নেভি, সবুজ, ক্রিম, সূর্য অ্যাকসেন্ট)।
///
/// বিদ্যমান কোডের সাথে সামঞ্জস্য: [forest] = প্রাথমিক ব্র্যান্ড (নেভি), [forestMuted] = সবুজ অ্যাকসেন্ট।
abstract final class PbColors {
  // ——— লোগো থেকে নেওয়া কোর ———
  /// স্যুটকেস / প্লেন নেভি
  static const brandNavy = Color(0xFF1A2F4A);
  static const brandNavyDark = Color(0xFF121E2E);
  static const brandNavyLight = Color(0xFF2A4A6E);

  /// “Bhondu” / প্রকৃতি সবুজ
  static const brandGreen = Color(0xFF2A7D4E);
  static const brandGreenMuted = Color(0xFF3D9165);
  static const brandGreenSoft = Color(0xFFB8D9C8);

  /// আকাশ / আন্ডারপেইন্ট ক্রিম
  static const brandCream = Color(0xFFF6F5F0);
  static const brandCreamDeep = Color(0xFFEDEAE3);

  /// সূর্য / উষ্ণ হাইলাইট
  static const brandSun = Color(0xFFE5B84A);
  static const brandSunSoft = Color(0xFFF5E6B8);

  static const onBrandLight = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1A2F4A);
  static const textSecondary = Color(0xFF4A5F75);
  static const textMuted = Color(0xFF6B7C8F);

  // ——— সেমান্টিক (পুরোনো নাম — নতুন রঙ ম্যাপ) ———
  static const forest = brandNavy;
  static const forestDark = brandNavyDark;
  static const forestMuted = brandGreenMuted;
  static const onForest = onBrandLight;

  /// হেডারে সফট টিন্ট টেক্সট
  static const salam = Color(0xFFC8E2D4);

  static const location = brandSun;
  static const badgeRed = Color(0xFFE63946);

  static const pageBackground = brandCream;
  static const surface = Color(0xFFFFFFFF);
  static const cardStroke = Color(0x221A2F4A);

  static const pastelGreen = Color(0xFFD4EDE0);
  static const pastelOrange = Color(0xFFFFE8D9);
  static const pastelBlue = Color(0xFFE0EBF5);
  static const pastelRed = Color(0xFFFFE4E6);
  static const pastelPurple = Color(0xFFE8E4F5);
  static const pastelTeal = Color(0xFFD0EBE8);

  static const iconGreen = brandGreen;
  static const iconOrange = Color(0xFFD97706);
  static const iconBlue = brandNavyLight;
  static const iconRed = Color(0xFFC1121F);
  static const iconPurple = Color(0xFF4C3FA8);
  static const iconTeal = Color(0xFF0F766E);

  static Color statCardBg(bool dark) => onBrandLight.withValues(alpha: dark ? 0.12 : 0.14);
}
