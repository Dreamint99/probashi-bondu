import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/services/firebase_bootstrap.dart';

class ProfileFirestoreService {
  ProfileFirestoreService._();
  static final ProfileFirestoreService instance = ProfileFirestoreService._();

  static bool _hasFirebaseApp() {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// ক্লাউড থেকে প্রোফাইল ম্যাপ (থাকলে)। নেটওয়ার্ক/নিয়ম ত্রুতে ছুঁড়ে দেয় — কলার try/catch করবে।
  Future<UserProfile?> fetchProfileIfReady() async {
    if (!FirebaseBootstrap.instance.isReady || !_hasFirebaseApp()) return null;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final raw = doc.data()?['profile'];
    if (raw is Map) {
      try {
        return UserProfile.fromJson(Map<String, dynamic>.from(raw));
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// প্রোফাইল Firestore-এ মার্জ করে (ইউজার লগইন থাকলে)। ব্যর্থ হলে ক্র্যাশ নয় — লগ।
  Future<void> pushIfReady(UserProfile profile) async {
    if (!FirebaseBootstrap.instance.isReady || !_hasFirebaseApp()) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {
          'profile': profile.toJson(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e, st) {
      debugPrint('ProfileFirestoreService.pushIfReady: $e\n$st');
    }
  }
}
