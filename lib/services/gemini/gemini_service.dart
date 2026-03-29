import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:probashi_bondu/config/app_secrets.dart';
import 'package:probashi_bondu/services/gemini/gemini_prompts.dart';

class GeminiMissingKeyException implements Exception {
  @override
  String toString() => 'Gemini API key missing';
}

/// Gemini কল — টাইমআউট, সিস্টেম প্রম্পট, মাল্টিমোডাল।
class GeminiService {
  GeminiService._();
  static const _modelId = 'gemini-1.5-flash';
  static const _requestTimeout = Duration(seconds: 90);
  static const _maxImageBytes = 4 * 1024 * 1024;

  static String _requireKey() {
    final k = AppSecrets.geminiApiKey;
    if (k == null || k.isEmpty) throw GeminiMissingKeyException();
    return k;
  }

  static GenerativeModel _model(Content? systemInstruction) {
    return GenerativeModel(
      model: _modelId,
      apiKey: _requireKey(),
      systemInstruction: systemInstruction,
    );
  }

  static Future<String> _run(
    List<Content> contents, {
    Content? systemInstruction,
  }) async {
    final model = _model(systemInstruction);
    final r = await model.generateContent(contents).timeout(_requestTimeout);
    final t = r.text?.trim();
    if (t == null || t.isEmpty) {
      throw GenerativeAIException('খালি উত্তর পাওয়া গেছে। আবার চেষ্টা করুন।');
    }
    return t;
  }

  static void assertImageSize(Uint8List bytes) {
    if (bytes.length > _maxImageBytes) {
      throw GenerativeAIException('ছবিটি খুব বড় (সর্বোচ্চ ~৪ MB)। ছোট ছবি বেছে নিন।');
    }
  }

  /// চ্যাট: ইতিহাস + নতুন ইউজার মেসেজ (ঐচ্ছিক ছবি)।
  static Future<String> chatReply({
    required List<Content> history,
    required String userText,
    Uint8List? imageBytes,
    String? imageMime,
    required String profileContext,
  }) async {
    final system = Content.system(GeminiPrompts.assistantSystem(profileContext));
    final parts = <Part>[TextPart(userText.trim())];
    if (imageBytes != null && imageBytes.isNotEmpty) {
      assertImageSize(imageBytes);
      final mime = (imageMime == null || imageMime.isEmpty) ? 'image/jpeg' : imageMime;
      parts.add(DataPart(mime, imageBytes));
    }
    final next = Content('user', parts);
    return _run([...history, next], systemInstruction: system);
  }

  /// ছবি বিশ্লেষণ (চ্যাট বা স্ট্যান্ডঅলোন)।
  static Future<String> describeImage({
    required Uint8List bytes,
    required String mimeType,
    String extraPrompt = 'এই ছবিটি বাংলায় সহজ ভাষায় ব্যাখ্যা করুন। গুরুত্বপূর্ণ টেক্সট থাকলে সংক্ষেপে তুলে ধরুন।',
  }) async {
    assertImageSize(bytes);
    final system = Content.system(GeminiPrompts.imageAnalystSystem());
    final contents = <Content>[
      Content.multi([
        TextPart(extraPrompt),
        DataPart(mimeType, bytes),
      ]),
    ];
    return _run(contents, systemInstruction: system);
  }

  /// চুক্তি / অফার লেটার — JSON স্ট্রাকচার।
  static Future<Map<String, String>> analyzeContractDocument({
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final system = Content.system(GeminiPrompts.contractJsonSystem());
    final user = Content.multi([
      TextPart(GeminiPrompts.contractUserInstruction),
      DataPart(mimeType, bytes),
    ]);
    final raw = await _run([user], systemInstruction: system);
    final map = _parseContractJson(raw);
    return map;
  }

  static Map<String, String> _parseContractJson(String raw) {
    final jsonStr = _extractJsonObject(raw);
    if (jsonStr == null) {
      return {
        'title': 'সারাংশ',
        'summary': raw,
        'salary': '—',
        'role': '—',
        'duration': '—',
        'accommodation': '—',
        'overtime': '—',
        'warnings': '—',
        'missing': '—',
      };
    }
    try {
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      String s(String k) => decoded[k]?.toString().trim() ?? '—';
      return {
        'title': s('title'),
        'summary': s('summary'),
        'salary': s('salary'),
        'role': s('role'),
        'duration': s('duration'),
        'accommodation': s('accommodation'),
        'overtime': s('overtime'),
        'warnings': s('warnings'),
        'missing': s('missing'),
      };
    } catch (_) {
      return {
        'title': 'সারাংশ',
        'summary': raw,
        'salary': '—',
        'role': '—',
        'duration': '—',
        'accommodation': '—',
        'overtime': '—',
        'warnings': '—',
        'missing': '—',
      };
    }
  }

  static String? _extractJsonObject(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) return null;
    return text.substring(start, end + 1);
  }

  /// সিভি সেকশন — বাংলা + ইংরেজি কাঠামো।
  static Future<CvGeneratedSections> generateCvSections({
    required String profileContext,
  }) async {
    final system = Content.system(GeminiPrompts.cvGeneratorSystem());
    final user = Content.text('${GeminiPrompts.cvUserInstruction}\n\n$profileContext');
    final raw = await _run([user], systemInstruction: system);
    final jsonStr = _extractJsonObject(raw);
    if (jsonStr == null) {
      return CvGeneratedSections(
        summaryBn: raw,
        summaryEn: '',
        skillsBn: '',
        skillsEn: '',
        objectiveBn: '',
        objectiveEn: '',
      );
    }
    try {
      final m = jsonDecode(jsonStr) as Map<String, dynamic>;
      return CvGeneratedSections(
        summaryBn: m['summaryBn']?.toString() ?? '',
        summaryEn: m['summaryEn']?.toString() ?? '',
        skillsBn: m['skillsBn']?.toString() ?? '',
        skillsEn: m['skillsEn']?.toString() ?? '',
        objectiveBn: m['objectiveBn']?.toString() ?? '',
        objectiveEn: m['objectiveEn']?.toString() ?? '',
      );
    } catch (_) {
      return CvGeneratedSections(
        summaryBn: raw,
        summaryEn: '',
        skillsBn: '',
        skillsEn: '',
        objectiveBn: '',
        objectiveEn: '',
      );
    }
  }

  static Future<String> translate({
    required String text,
    required String fromLabel,
    required String toLabel,
  }) async {
    final system = Content.system(GeminiPrompts.translatorSystem());
    final user = Content.text(
      'উৎস ভাষা: $fromLabel\nলক্ষ্য ভাষা: $toLabel\n\nনিচের পাঠ্য অনুবাদ করুন (শুধু অনূদিত ফলাফল, ব্যাখ্যা ছাড়া):\n\n$text',
    );
    return _run([user], systemInstruction: system);
  }

  /// Firestore থেকে লোড করা ইতিহাস → Gemini [Content]।
  static List<Content> historyFromTurns(
    Iterable<({String role, String text})> turns, {
    int maxTurns = 24,
  }) {
    final list = turns.toList();
    final start = list.length > maxTurns ? list.length - maxTurns : 0;
    final out = <Content>[];
    for (var i = start; i < list.length; i++) {
      final t = list[i];
      final r = t.role == 'model' ? 'model' : 'user';
      out.add(Content(r, [TextPart(t.text)]));
    }
    return out;
  }
}

class CvGeneratedSections {
  const CvGeneratedSections({
    required this.summaryBn,
    required this.summaryEn,
    required this.skillsBn,
    required this.skillsEn,
    required this.objectiveBn,
    required this.objectiveEn,
  });

  final String summaryBn;
  final String summaryEn;
  final String skillsBn;
  final String skillsEn;
  final String objectiveBn;
  final String objectiveEn;
}
