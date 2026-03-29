import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:probashi_bondu/services/firebase_bootstrap.dart';

void _ensureFirebaseReadyForAuth() {
  if (!FirebaseBootstrap.instance.isReady) {
    throw FirebaseAuthException(
      code: 'firebase-unavailable',
      message: 'Firebase unavailable',
    );
  }
}

/// ওয়েব OAuth ক্লায়েন্ট — Android/iOS এ idToken পেতে serverClientId হিসেবে।
const String kGoogleOAuthWebClientId =
    '222052879688-32725dadms85kmtttoa1amqvg6j9bi69.apps.googleusercontent.com';

/// main() থেকে একবার কল করুন (Firebase.init এর পর)।
Future<void> initializeGoogleSignIn() async {
  await GoogleSignIn.instance.initialize(
    clientId: kIsWeb ? kGoogleOAuthWebClientId : null,
    serverClientId: kIsWeb ? null : kGoogleOAuthWebClientId,
  );
}

class AuthService extends ChangeNotifier {
  AuthService() {
    tryAttach();
  }

  bool _listening = false;

  void tryAttach() {
    if (_listening || !FirebaseBootstrap.instance.isReady) return;
    _listening = true;
    _user = FirebaseAuth.instance.currentUser;
    FirebaseAuth.instance.authStateChanges().listen((u) {
      _user = u;
      notifyListeners();
    });
    notifyListeners();
  }

  User? _user;
  User? get user => _user;

  bool get isSignedIn => _user != null;

  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    _ensureFirebaseReadyForAuth();
    return FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> registerWithEmailPassword({
    required String email,
    required String password,
  }) async {
    _ensureFirebaseReadyForAuth();
    return FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    _ensureFirebaseReadyForAuth();
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<UserCredential> signInWithGoogle() async {
    _ensureFirebaseReadyForAuth();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final auth = account.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: auth.idToken,
      );
      return FirebaseAuth.instance.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        throw FirebaseAuthException(code: 'aborted-by-user', message: 'বাতিল');
      }
      throw FirebaseAuthException(
        code: 'google-sign-in-failed',
        message: 'গুগল সাইন-ইন সম্পূর্ণ হয়নি',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    try {
      if (FirebaseBootstrap.instance.isReady) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (_) {}
    _user = null;
    notifyListeners();
  }
}
