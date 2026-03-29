import 'dart:async';

import 'package:google_generative_ai/google_generative_ai.dart';

import 'package:probashi_bondu/services/gemini/gemini_service.dart';

String geminiErrorMessageBn(Object error) {
  if (error is String) return error;
  if (error is GeminiMissingKeyException) {
    return 'স্মার্ট সহায়কের সেটআপ এখনো শেষ হয়নি। পরে আবার চেষ্টা করুন বা সাপোর্টে জানান।';
  }
  if (error is TimeoutException) {
    return 'সময় শেষ—নেটওয়ার্ক ধীর বা সার্ভার ব্যস্ত। আবার চেষ্টা করুন।';
  }
  if (error is GenerativeAIException) {
    return 'স্মার্ট সেবায় সমস্যা হয়েছে। আবার চেষ্টা করুন।';
  }
  final s = error.toString();
  if (s.contains('SocketException') || s.contains('Network') || s.contains('Failed host lookup')) {
    return 'ইন্টারনেট সংযোগ যাচাই করুন এবং আবার চেষ্টা করুন।';
  }
  return 'কিছু একটা সমস্যা হয়েছে। একটু পরে আবার চেষ্টা করুন।';
}
