import 'package:firebase_auth/firebase_auth.dart';

/// FirebaseAuthException → ব্যবহারকারী-বান্ধব বাংলা বার্তা
String authErrorMessageBn(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-email':
      return 'ইমেইল ঠিকানাটি সঠিক নয়।';
    case 'user-disabled':
      return 'এই অ্যাকাউন্টটি বন্ধ করা হয়েছে। সাপোর্টে যোগাযোগ করুন।';
    case 'user-not-found':
      return 'এই ইমেইলে কোনো অ্যাকাউন্ট নেই।';
    case 'wrong-password':
      return 'পাসওয়ার্ড ভুল। আবার চেষ্টা করুন।';
    case 'email-already-in-use':
      return 'এই ইমেইল দিয়ে আগেই অ্যাকাউন্ট আছে। লগইন করুন।';
    case 'weak-password':
      return 'পাসওয়ার্ড খুব দুর্বল। কমপক্ষে ৬ অক্ষর ব্যবহার করুন।';
    case 'operation-not-allowed':
      return 'এই সাইন-ইন পদ্ধতি এখন চালু নেই। অ্যাডমিনকে জানান।';
    case 'invalid-credential':
      return 'লগইন তথ্য সঠিক নয়। আবার চেষ্টা করুন।';
    case 'too-many-requests':
      return 'অনেক বার চেষ্টা হয়েছে। কিছুক্ষণ পর আবার চেষ্টা করুন।';
    case 'aborted-by-user':
      return 'সাইন-ইন বাতিল করা হয়েছে।';
    case 'google-sign-in-failed':
      return 'গুগল সাইন-ইন সম্পূর্ণ হয়নি। আবার চেষ্টা করুন।';
    case 'network-request-failed':
      return 'ইন্টারনেট সংযোগ চেক করুন।';
    case 'firebase-unavailable':
      return 'ফায়ারবেস এখন চালু নেই। অ্যাপ পুনরায় খুলুন বা ইন্টারনেট চেক করুন।';
    case 'invalid-verification-code':
    case 'invalid-verification-id':
      return 'যাচাইকোড সঠিক নয়।';
    default:
      return 'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।';
  }
}
