import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:probashi_bondu/firebase_options.dart';

/// ফায়ারবেস চালু না হলেও অ্যাপ চলবে (লোকাল ডেটা)।
class FirebaseBootstrap {
  FirebaseBootstrap._();
  static final FirebaseBootstrap instance = FirebaseBootstrap._();

  bool _ready = false;
  bool get isReady => _ready;

  Future<void> initialize() async {
    if (_ready) return;
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      _ready = true;
      debugPrint('Firebase: সংযুক্ত');
    } catch (e, st) {
      debugPrint('Firebase চালু হয়নি (লোকাল মোড): $e');
      debugPrint('$st');
    }
  }
}
