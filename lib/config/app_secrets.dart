import 'package:flutter_dotenv/flutter_dotenv.dart';

/// রানটাইম সিক্রেট: কখনো সোর্সে হার্ডকোড করবেন না।
///
/// উৎস (অগ্রাধিকার ক্রমে):
/// 1) `--dart-define=GEMINI_API_KEY=...` (রিলিজ বিল্ডের জন্য উপযুক্ত)
/// 2) `assets/env/gemini.env` (`flutter_dotenv` — `main`-এ লোড করা)
class AppSecrets {
  AppSecrets._();

  static const _placeholder = 'YOUR_GEMINI_API_KEY_HERE';

  static String? get geminiApiKey {
    const fromDefine = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
    final trimmedDefine = fromDefine.trim();
    if (trimmedDefine.isNotEmpty &&
        trimmedDefine != _placeholder) {
      return trimmedDefine;
    }
    try {
      final v = dotenv.env['GEMINI_API_KEY']?.trim();
      if (v == null || v.isEmpty || v == _placeholder) return null;
      return v;
    } catch (_) {
      return null;
    }
  }

  static bool get hasGeminiApiKey =>
      geminiApiKey != null && geminiApiKey!.isNotEmpty;
}
