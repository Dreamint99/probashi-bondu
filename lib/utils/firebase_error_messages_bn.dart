import 'package:firebase_core/firebase_core.dart';

/// Firestore / Firebase Core ত্রুটি → বাংলা বার্তা
String firebaseErrorMessageBn(Object error) {
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'অনুমতি নেই। আপনি সঠিকভাবে লগইন আছেন কিনা বা ফায়ারবেস নিয়ম চেক করুন।';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'সার্ভার বা নেটওয়ার্ক সমস্যা। কিছুক্ষণ পর আবার চেষ্টা করুন।';
      case 'cancelled':
        return 'অপারেশন বাতিল হয়েছে।';
      case 'not-found':
        return 'ডেটা পাওয়া যায়নি।';
      case 'already-exists':
        return 'এই রেকর্ড আগে থেকেই আছে।';
      case 'resource-exhausted':
        return 'অনুরোধ সীমা অতিক্রান্ত। পরে চেষ্টা করুন।';
      case 'failed-precondition':
        return 'অপারেশনের শর্ত পূরণ হয়নি।';
      case 'aborted':
        return 'অপারেশন থেমে গেছে। আবার চেষ্টা করুন।';
      case 'out-of-range':
        return 'অবৈধ রিকোয়েস্ট।';
      case 'unauthenticated':
        return 'লগইন প্রয়োজন। আবার সাইন-ইন করুন।';
      case 'data-loss':
      case 'unknown':
      default:
        return 'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।';
    }
  }
  return 'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।';
}
