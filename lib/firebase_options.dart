// Firebase কনফিগ — প্রজেক্ট: probashi-bhondu
// Android: আপনার google-services.json | Web/iOS: Firebase CLI `apps:sdkconfig`
// ignore_for_file: lines_longer_than_80_chars

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        throw UnsupportedError('DefaultFirebaseOptions: এই প্ল্যাটফর্ম সাপোর্টেড নয়।');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCmG1Kl9xwNkwmgqNkLRBynjukHpMhjC-k',
    appId: '1:222052879688:android:bd2524cfa6ed33b084b77d',
    messagingSenderId: '222052879688',
    projectId: 'probashi-bhondu',
    storageBucket: 'probashi-bhondu.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCy0pIvJmMJ9XZNmttQtIX6MC2pJjKRSDM',
    appId: '1:222052879688:ios:c34fff5c372b76a684b77d',
    messagingSenderId: '222052879688',
    projectId: 'probashi-bhondu',
    storageBucket: 'probashi-bhondu.firebasestorage.app',
    iosClientId: '222052879688-esl4jivmgtbk2l7caa88sbda9mbfm1aq.apps.googleusercontent.com',
    iosBundleId: 'com.probashibondu.probashiBondu',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCy0pIvJmMJ9XZNmttQtIX6MC2pJjKRSDM',
    appId: '1:222052879688:ios:c34fff5c372b76a684b77d',
    messagingSenderId: '222052879688',
    projectId: 'probashi-bhondu',
    storageBucket: 'probashi-bhondu.firebasestorage.app',
    iosClientId: '222052879688-esl4jivmgtbk2l7caa88sbda9mbfm1aq.apps.googleusercontent.com',
    iosBundleId: 'com.probashibondu.probashiBondu',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBC8UIhI-8tsEOAZoo1hV0O1wQ7VgDL9zU',
    appId: '1:222052879688:web:283a9521ddce0c1b84b77d',
    messagingSenderId: '222052879688',
    projectId: 'probashi-bhondu',
    authDomain: 'probashi-bhondu.firebaseapp.com',
    storageBucket: 'probashi-bhondu.firebasestorage.app',
    measurementId: 'G-36ZQ8WHZR3',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBC8UIhI-8tsEOAZoo1hV0O1wQ7VgDL9zU',
    appId: '1:222052879688:web:283a9521ddce0c1b84b77d',
    messagingSenderId: '222052879688',
    projectId: 'probashi-bhondu',
    authDomain: 'probashi-bhondu.firebaseapp.com',
    storageBucket: 'probashi-bhondu.firebasestorage.app',
    measurementId: 'G-36ZQ8WHZR3',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyBC8UIhI-8tsEOAZoo1hV0O1wQ7VgDL9zU',
    appId: '1:222052879688:web:283a9521ddce0c1b84b77d',
    messagingSenderId: '222052879688',
    projectId: 'probashi-bhondu',
    authDomain: 'probashi-bhondu.firebaseapp.com',
    storageBucket: 'probashi-bhondu.firebasestorage.app',
    measurementId: 'G-36ZQ8WHZR3',
  );
}
