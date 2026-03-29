import 'package:firebase_auth/firebase_auth.dart';
import 'package:probashi_bondu/utils/auth_error_messages_bn.dart';
import 'package:probashi_bondu/utils/firebase_error_messages_bn.dart';

/// ব্যবহারকারীর কাছে দেখানোর জন্য — ইংরেজি স্ট্যাক/টেক্সট এড়িয়ে বাংলা।
String userFacingErrorMessageBn(Object? error) {
  if (error == null) {
    return 'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।';
  }
  if (error is FirebaseAuthException) {
    return authErrorMessageBn(error);
  }
  if (error is FirebaseException) {
    return firebaseErrorMessageBn(error);
  }
  final s = error.toString().toLowerCase();
  if (s.contains('socketexception') ||
      s.contains('failed host lookup') ||
      s.contains('network') ||
      s.contains('connection')) {
    return 'ইন্টারনেট সংযোগ চেক করুন।';
  }
  if (s.contains('timeout')) {
    return 'সময় শেষ হয়ে গেছে। আবার চেষ্টা করুন।';
  }
  return 'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।';
}
